// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: several files. The file that is shown lives in the names the rest of the editor uses (lines, cy, cx ...); the others rest here.


// the state of the shown file goes into its slot
void buffer_store() {
    bufs[cur_buf].lines = lines;
    bufs[cur_buf].cy = cy; bufs[cur_buf].cx = cx; bufs[cur_buf].top = top; bufs[cur_buf].left = left;
    bufs[cur_buf].sel = sel; bufs[cur_buf].ay = ay; bufs[cur_buf].ax = ax;
    bufs[cur_buf].dirty = dirty;
    bufs[cur_buf].path = path;
    bufs[cur_buf].undo_text = undo_text; bufs[cur_buf].undo_cy = undo_cy; bufs[cur_buf].undo_cx = undo_cx;
    bufs[cur_buf].redo_text = redo_text; bufs[cur_buf].redo_cy = redo_cy; bufs[cur_buf].redo_cx = redo_cx;
    bufs[cur_buf].last_kind = last_kind; bufs[cur_buf].last_edit_ms = last_edit_ms;
    bufs[cur_buf].recovery_ms = recovery_ms;
}

// the file of slot n is shown: what belongs to the view only (the popup, the errors of a build) starts anew
void buffer_fetch(i64 n) {
    cur_buf = n;
    lines = bufs[n].lines;
    cy = bufs[n].cy; cx = bufs[n].cx; top = bufs[n].top; left = bufs[n].left;
    sel = bufs[n].sel; ay = bufs[n].ay; ax = bufs[n].ax;
    dirty = bufs[n].dirty;
    path = bufs[n].path + "";
    undo_text = bufs[n].undo_text; undo_cy = bufs[n].undo_cy; undo_cx = bufs[n].undo_cx;
    redo_text = bufs[n].redo_text; redo_cy = bufs[n].redo_cy; redo_cx = bufs[n].redo_cx;
    last_kind = bufs[n].last_kind; last_edit_ms = bufs[n].last_edit_ms;
    recovery_ms = bufs[n].recovery_ms;
    pop_on = false;
    free_scroll = false;
    err_line = arr(1);
    err_msg = arr(1);
}

void buffer_switch(i64 n) {
    if n == cur_buf || n < 0 || n >= bufs.len { return; }
    buffer_store();
    buffer_fetch(n);
}

// the next file (step 1) or the one before (step -1), round the list
void buffer_step(i64 step) {
    if bufs.len < 2 { msg = "only one file is open"; return; }
    buffer_switch((cur_buf + step + bufs.len) % bufs.len);
    msg = path + " (" + stg(cur_buf + 1) + " of " + stg(bufs.len) + ")";
}

// the first file: it is the shown one
void buffer_first(String p) {
    bufs = arr(8);
    Buffer b;
    bufs.push(b);
    cur_buf = 0;
    path = p + "";
    load(path);
    check_recovery();
}

// shows the file p: the one that is open already, or a new slot; its number
i64 buffer_open(String p) {
    for i in 0..bufs.len {
        bool same = false;
        if i == cur_buf { same = path == p; } else { same = bufs[i].path == p; }
        if same { buffer_switch(i); return i; }
    }
    buffer_store();
    Buffer b;
    bufs.push(b);
    cur_buf = bufs.len - 1;
    cy = 0; cx = 0; top = 0; left = 0; sel = false; ay = 0; ax = 0; dirty = false;
    undo_text = arr(16); undo_cy = arr(16); undo_cx = arr(16);
    redo_text = arr(8); redo_cy = arr(8); redo_cx = arr(8);
    last_kind = 0; last_edit_ms = 0;
    recovery_ms = 0;
    pop_on = false;
    path = p + "";
    load(path);
    check_recovery();
    return cur_buf;
}

// has any open file changes that are not saved
bool any_dirty() {
    if dirty { return true; }
    for i in 0..bufs.len { if i != cur_buf && bufs[i].dirty { return true; } }
    return false;
}

// slot n goes away; the one after it (or the new last one) is shown
void buffer_drop(i64 n) {
    Buffer[] kept = arr(bufs.len);
    for i in 0..bufs.len {
        if i == n { continue; }
        Buffer one = bufs[i];
        kept.push(one);
    }
    i64 last = kept.len - 1;
    i64 slot = n;
    if slot == last + 1 { slot = last; }
    bufs = kept;
    cur_buf = slot;
    buffer_fetch(slot);
}

// ---------------------------------------------------------------- a recovery copy (task 9): a crash must not lose the typing
// where the recovery copy of a path lives: ~/.cache/fcode/, the path itself with every / turned into % so it fits in one file name
String recovery_path(String p) {
    Option<String> h = Env::get("HOME");
    String home = "";
    if h.is_some() { home = h.unwrap(); }
    return home + "/.cache/fcode/" + p.replace("/", "%");
}

// the shown text, as it is now, goes to its recovery copy (the folder is made the first time)
void write_recovery() {
    Option<String> h = Env::get("HOME");
    String home = "";
    if h.is_some() { home = h.unwrap(); }
    Dir::make_all(home + "/.cache/fcode");
    String text = "";
    for i in 0..lines.len { text.append(lines[i]); text.push((char)10); }
    Fs::write_text(recovery_path(path), text);
}

// called once a loop: while the shown file stays dirty, a copy goes out every 2 seconds
void maybe_write_recovery() {
    if !dirty { return; }
    i64 now = Time::now_ms();
    if now - recovery_ms < 2000 { return; }
    recovery_ms = now;
    write_recovery();
}

// the recovery copy of the shown file is no longer needed (it was just saved)
void drop_recovery() {
    Fs::remove(recovery_path(path));
}

// every open file loses its recovery copy: a clean quit, or a quit that threw the changes away on purpose
void drop_all_recovery() {
    for i in 0..bufs.len {
        String p = "";
        if i == cur_buf { p = path; } else { p = bufs[i].path; }
        Fs::remove(recovery_path(p));
    }
}

// a file was just opened: if a recovery copy of it is there, ask before trusting the file on disk over it
void check_recovery() {
    Result<String, Error> r = Fs::read_text(recovery_path(path));
    recovery_ms = Time::now_ms();
    if r.is_err() { return; }
    String ans = ask("a recovery copy is newer: use it? [y/n] ");
    if ans == "y" {
        String text = r.take();
        String[] ls = arr(64);
        if text.len > 0 {
            String[] parts = text.split("\n");
            i64 n = parts.len;
            if n > 0 && parts[n - 1].len == 0 { n -= 1; }           // the trailing new line that every line ends with
            for i in 0..n { ls.push(parts[i]); }
        }
        if ls.len == 0 { ls.push(""); }
        lines = ls;
        dirty = true;
        msg = "loaded the recovery copy of " + path;
    } else {
        Fs::remove(recovery_path(path));
    }
}
