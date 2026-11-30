// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: a box to pick one line from a list by typing a few of its letters: the command palette (Ctrl-E, F1) and quick open (Ctrl-P).

String pick_typed;                  // what was typed in the last pick

// are the letters of q in s, in that order (capitals alike, spaces of q ignored)
bool letters_in(String s, String q) {
    String low = s.lower();
    String want = q.lower();
    i64 k = 0;
    for i in 0..low.len {
        while k < want.len && want[k] == ' ' { k += 1; }
        if k < want.len && low[i] == want[k] { k += 1; }
    }
    while k < want.len && want[k] == ' ' { k += 1; }
    return k >= want.len;
}

String fit_to(String s, i64 width) {
    i64 w = col_of(s, s.len);
    if w > width { i64 cut = byte_at_col(s, width - 1); String head = s.slice(0, cut); return head + "~" + " ".repeat(room(width - col_of(head, head.len) - 1)); }
    return s + " ".repeat(room(width - w));
}

// the number of the line that was chosen; -1: Esc; -2: Enter when no line fits (pick_typed has the words)
i64 pick(String title, String[] items, String[] hints) {
    String e = esc();
    String typed = "";
    i64 sel_row = 0;
    i64 from = 0;
    while true {
        i64[] shown = arr(items.len + 1);
        for i in 0..items.len { String it = items[i] + ""; if letters_in(it, typed) { shown.push(i); } }
        if sel_row >= shown.len { sel_row = shown.len - 1; }
        if sel_row < 0 { sel_row = 0; }
        i64 high = rows - row_off() - 3;
        if high > 12 { high = 12; }
        if high < 1 { high = 1; }
        if sel_row < from { from = sel_row; }
        if sel_row >= from + high { from = sel_row - high + 1; }
        draw();
        i64 top_row = row_off() + 1;
        String head = " " + title + " " + typed + "_";
        String f = e + "[" + str(top_row) + ";1H" + e + "[7m" + fit_to(head, cols) + e + "[0m";
        for r in 0..high {
            i64 at = from + r;
            String line = "";
            if at < shown.len {
                i64 idx = shown[at];
                String it = items[idx] + "";
                String hint = hints[idx] + "";
                line = " " + it;
                i64 left_room = cols - col_of(hint, hint.len) - 2;
                if hint.len > 0 && col_of(line, line.len) < left_room { line = fit_to(line, left_room) + " " + hint; }
            } else if at == 0 { line = " (nothing fits; Enter runs it as a command)"; }
            String back = bgs() + rgb(c_txt);
            if at == sel_row && at < shown.len { back = e + "[0m" + e + "[7m"; }
            f = f + e + "[" + str(top_row + 1 + r) + ";1H" + back + fit_to(line, cols) + e + "[0m";
        }
        jout << f;
        i64 k = read_key(0 - 1);
        pick_typed = typed + "";
        if k == K_ESC || k < 0 { return -1; }
        if k == K_ENTER { if shown.len > 0 { return shown[sel_row]; } return -2; }
        if k == K_UP { sel_row -= 1; }
        else if k == K_DOWN { sel_row += 1; }
        else if k == K_BS { if typed.len > 0 { i64 p = prev_char(typed, typed.len); typed = typed.slice(0, p) + ""; sel_row = 0; } }
        else if k == K_TEXT { typed = typed + key_text; sel_row = 0; }
        else if k == K_PASTE { i64 nl_at = key_text.find("\n"); if nl_at < 0 { typed = typed + key_text; } }
    }
    return -1;
}

// the files below root (hidden names, _out and node_modules left out), at most limit
void files_below(String dir, String prefix, String[] out, i64 limit, i64 depth) {
    Result<String[], Error> r = Dir::list(dir);
    if !r.is_ok() { return; }
    String[] names = r.take();
    names.sort();
    for i in 0..names.len {
        String name = names[i] + "";
        if out.len >= limit { return; }
        if name.starts_with(".") || name == "_out" || name == "node_modules" { continue; }
        String full = Path::join(dir, name);
        String shown = prefix + name;
        if Dir::exists(full) { if depth < 8 { String below = shown + "/"; files_below(full, below, out, limit, depth + 1); } }
        else { out.push(shown + ""); }
    }
}
String[] workspace_files(String root, i64 limit) {
    String[] out = arr(64);
    String none = "";
    files_below(root, none, out, limit, 0);
    return out;
}

void quick_open() {
    String here = ".";
    String[] files = workspace_files(here, 3000);
    String[] hints = arr(files.len + 1);
    for i in 0..files.len { hints.push(""); }
    i64 r = pick("open:", files, hints);
    if r >= 0 { String p = files[r] + ""; buffer_open(p); msg = p; }
}

// the words that the command bar knows and that a person may type into the palette as before
bool is_bar_words(String typed) {
    String t = typed.trim();
    if t == "check" || t == "next" || t == "q!" || t == "extensions" { return true; }
    String[] w = t.split(" ");
    if w.len < 2 { return false; }
    String first = w[0] + "";
    return first == "goto" || first == "find" || first == "replace" || first == "set" || first == "bind" || first == "run";
}

void palette() {
    String[] titles = arr(cmd_ids.len + 4);
    String[] hints = arr(cmd_ids.len + 4);
    for i in 0..cmd_ids.len {
        titles.push(cmd_titles[i] + "");
        String old = cmd_olds[i] + "";
        hints.push(binding_key_of(old));
    }
    i64 r = pick(">", titles, hints);
    if r == -1 { return; }
    if is_bar_words(pick_typed) { command_run_text(pick_typed); return; }
    if r >= 0 { String id = cmd_ids[r] + ""; if id != "workbench.action.showCommands" { run_command(id); } return; }
    command_run_text(pick_typed);
}
