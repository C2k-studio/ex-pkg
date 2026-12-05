// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: selection, clipboard, undo and redo (a part of fcode.jex, imported in the order of the old file)

// ---------------------------------------------------------------- selection and clipboard
void order_sel(i64^ y1, i64^ x1, i64^ y2, i64^ x2) {
    bool swap = ay < cy || (ay == cy && ax < cx);
    if swap { y1[0] = ay; x1[0] = ax; y2[0] = cy; x2[0] = cx; }
    else { y1[0] = cy; x1[0] = cx; y2[0] = ay; x2[0] = ax; }
}
bool selected(i64 y, i64 x) {
    if mc_y.len > 0 && mc_at(y, x) { return true; }
    if !sel { return false; }
    i64 y1 = 0; i64 x1 = 0; i64 y2 = 0; i64 x2 = 0;
    order_sel(@y1, @x1, @y2, @x2);
    if y < y1 || y > y2 { return false; }
    if y == y1 && x < x1 { return false; }
    if y == y2 && x >= x2 { return false; }
    return true;
}
String selected_text() {
    i64 y1 = 0; i64 x1 = 0; i64 y2 = 0; i64 x2 = 0;
    order_sel(@y1, @x1, @y2, @x2);
    if y1 == y2 { return lines[y1].slice(x1, x2); }
    String t = lines[y1].slice(x1, lines[y1].len);
    for y in y1 + 1..y2 { t.push((char)10); t.append(lines[y]); }
    t.push((char)10);
    t.append(lines[y2].slice(0, x2));
    return t;
}
void delete_selection() {
    i64 y1 = 0; i64 x1 = 0; i64 y2 = 0; i64 x2 = 0;
    order_sel(@y1, @x1, @y2, @x2);
    String head = lines[y1].slice(0, x1);
    String tail = lines[y2].slice(x2, lines[y2].len);
    if y2 > y1 { remove_lines(y1 + 1, y2 - y1); }
    lines[y1] = head + tail;
    cy = y1;
    cx = x1;
    sel = false;
    dirty = true;
}
// the text also goes to the clipboard of the terminal (OSC 52) when the terminal knows it
void set_clip(String t) {
    clip = t;
    jout << esc() << "]52;c;" << Base64::encode(t) << (char)7;
}
// ---------------------------------------------------------------- the extension undo / redo
String join_lines() {
    String t = "";
    for i in 0..lines.len {
        if i > 0 { t.push((char)10); }
        t.append(lines[i]);
    }
    return t;
}
void set_from_text(String t) {
    lines = arr(64);
    String[] p = t.split("\n");
    for i in 0..p.len { lines.push(p[i]); }
    if lines.len == 0 { lines.push(""); }
}
// called before a change: the state is kept so that Ctrl-Z can come back to it (typing in one go, or deleting in one go, is one step)
void begin_edit(i64 kind) {
    find_show = false;                                              // the text changes: the places that were shown are not true any more
    if !ext_undo { return; }
    i64 now = Time::now_ms();
    if kind != 0 && kind == last_kind && now - last_edit_ms < 900 { last_edit_ms = now; return; }
    undo_text.push(join_lines());
    undo_cy.push(cy);
    undo_cx.push(cx);
    i64 keep = 200;                                               // the last 200 steps, fewer for a large file (32 MB in all)
    i64 each = undo_text[undo_text.len - 1].len + 1;
    if each * keep > 33554432 { keep = 33554432 / each; }
    if keep < 5 { keep = 5; }
    if undo_text.len > keep {
        String[] t2 = arr(256);
        i64[] y2 = arr(256);
        i64[] x2 = arr(256);
        for i in undo_text.len - keep..undo_text.len { t2.push(undo_text[i]); y2.push(undo_cy[i]); x2.push(undo_cx[i]); }
        undo_text = t2; undo_cy = y2; undo_cx = x2;
    }
    redo_text = arr(8);
    redo_cy = arr(8);
    redo_cx = arr(8);
    last_kind = kind;
    last_edit_ms = now;
}
void undo_step(bool redo) {
    if !ext_undo { msg = "the extension undo is off (set extensions undo j2k)"; return; }
    if redo {
        if redo_text.len == 0 { msg = "nothing to redo"; return; }
        undo_text.push(join_lines()); undo_cy.push(cy); undo_cx.push(cx);
        i64 n = redo_text.len - 1;
        set_from_text(redo_text[n]);
        cy = redo_cy[n]; cx = redo_cx[n];
        redo_text.pop(); redo_cy.pop(); redo_cx.pop();
        msg = "redo";
    } else {
        if undo_text.len == 0 { msg = "nothing to undo"; return; }
        redo_text.push(join_lines()); redo_cy.push(cy); redo_cx.push(cx);
        i64 n = undo_text.len - 1;
        set_from_text(undo_text[n]);
        cy = undo_cy[n]; cx = undo_cx[n];
        undo_text.pop(); undo_cy.pop(); undo_cx.pop();
        msg = "undo";
    }
    if cy >= lines.len { cy = lines.len - 1; }
    if cx > lines[cy].len { cx = lines[cy].len; }
    sel = false;
    dirty = true;
    last_kind = 0;
}

// ---------------------------------------------------------------- whole lines: comment, move, copy
// the mark of a comment for this file ("" : the file has none that is known)
String comment_mark() {
    String p = path.lower();
    if p.ends_with(".j") || p.ends_with(".jex") || p.ends_with(".jk") || p.ends_with(".c") || p.ends_with(".h") || p.ends_with(".rs") || p.ends_with(".java") || p.ends_with(".js") { return "//"; }
    if p.ends_with(".py") || p.ends_with(".sh") || p.ends_with(".jsh") || p.ends_with(".toml") || p.ends_with(".yml") || p.ends_with(".yaml") { return "#"; }
    return "";
}
// the lines of the selection (or the one with the cursor) get the mark, or lose it when all have it
void comment_lines() {
    String mark = comment_mark();
    if mark.len == 0 { msg = "no comment mark is known for this file"; return; }
    i64 y1 = cy;
    i64 y2 = cy;
    if sel { i64 a1 = 0; i64 x1 = 0; i64 a2 = 0; i64 x2 = 0; order_sel(@a1, @x1, @a2, @x2); y1 = a1; y2 = a2; }
    bool all = true;
    for y in y1..y2 + 1 { String t = lines[y].trim(); if t.len > 0 && !t.starts_with(mark) { all = false; } }
    begin_edit(0);
    for y in y1..y2 + 1 {
        String l = lines[y] + "";
        i64 ind = 0;
        while ind < l.len && (l[ind] == ' ' || l[ind] == '\t') { ind += 1; }
        if ind >= l.len { continue; }
        String head = l.slice(0, ind);
        String tail = l.slice(ind, l.len);
        if all {
            i64 cut = mark.len;
            if tail.len > cut && tail[cut] == ' ' { cut += 1; }
            String rest = tail.slice(cut, tail.len);
            lines[y] = head + rest;
        } else { lines[y] = head + mark + " " + tail; }
    }
    if cx > lines[cy].len { cx = lines[cy].len; }
    sel = false;
    dirty = true;
}
// the line with the cursor goes one up (step -1) or down (step 1)
void move_line(i64 step) {
    i64 to = cy + step;
    if to < 0 || to >= lines.len { return; }
    begin_edit(0);
    String a = lines[cy] + "";
    String b = lines[to] + "";
    lines[cy] = b;
    lines[to] = a;
    cy = to;
    sel = false;
    dirty = true;
}

// replace: what, with what, then at each place y (this one), n (not this), a (all that follow), q (stop)
void replace_ask() {
    String what = ask("replace: ");
    if what.len == 0 { return; }
    String with = ask("with: ");
    begin_edit(0);
    i64 done = 0;
    bool all = false;
    i64 y = 0;
    i64 x = 0;
    while y < lines.len {
        String l = lines[y] + "";
        String after = l.slice(x, l.len);
        i64 at = after.find(what);
        if at < 0 { y += 1; x = 0; continue; }
        i64 here = x + at;
        bool take = all;
        if !all {
            cy = y; cx = here + what.len; sel = true; ay = y; ax = here;
            msg = "replace? y yes, n no, a all, q stop";
            draw();
            i64 k = read_key(0 - 1);
            while k == 0 - 2 { k = read_key(0 - 1); }
            if k == K_ESC || k < 0 || (k == K_TEXT && key_text == "q") { break; }
            if k == K_TEXT && key_text == "a" { all = true; take = true; }
            if k == K_TEXT && key_text == "y" { take = true; }
        }
        if take {
            String head = l.slice(0, here);
            String tail = l.slice(here + what.len, l.len);
            lines[y] = head + with + tail;
            x = here + with.len;
            done += 1;
            dirty = true;
        } else { x = here + what.len; }
    }
    sel = false;
    if cy >= lines.len { cy = lines.len - 1; }
    if cx > lines[cy].len { cx = lines[cy].len; }
    msg = "replaced " + stg(done) + " places";
}
