// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: the tabs: a line on top when two files or more are open.

i64 close_asked;                    // Ctrl-W was pressed once on a changed file

bool buffer_dirty(i64 i) { if i == cur_buf { return dirty; } return bufs[i].dirty; }
String buffer_path(i64 i) { if i == cur_buf { return path + ""; } return bufs[i].path + ""; }

// the name shown on a tab: the last part of the path, at most `most` columns, cut at a letter; a dot before it when changed
String tab_name(i64 i, i64 most) {
    String full = buffer_path(i);
    String name = Path::name(full);
    if col_of(name, name.len) > most { i64 cut = byte_at_col(name, most - 1); String head = name.slice(0, cut); name = head + "~"; }
    String mark = " ";
    if buffer_dirty(i) { mark = "●"; }
    return mark + name + " ";
}
// the tabs from the one that fits, so that the shown file is always there; the columns where each begins (for a touch)
i64[] tab_x;
i64[] tab_n;
String tab_line(i64 width) {
    String e = esc();
    tab_x = arr(bufs.len + 1);
    tab_n = arr(bufs.len + 1);
    i64 most = width / 2;
    if most > 18 { most = 18; }
    if most < 4 { most = 4; }
    i64 first = 0;
    while first < cur_buf {
        i64 need = 0;
        for i in first..cur_buf + 1 { String t = tab_name(i, most); need += col_of(t, t.len) + 1; }
        if need <= width { break; }
        first += 1;
    }
    String out = "";
    i64 used = 0;
    for i in first..bufs.len {
        String t = tab_name(i, most);
        i64 w = col_of(t, t.len);
        if used + w > width { break; }
        tab_x.push(used + 1);
        tab_n.push(i);
        if i == cur_buf { out = out + e + "[7m" + t + e + "[0m" + bgs() + rgb(c_txt); }
        else { out = out + bgs() + rgb(c_gut) + t; }
        used += w;
        if used < width { out = out + bgs() + " "; used += 1; }
    }
    return out + bgs() + e + "[K" + e + "[0m";
}
// a touch on the tab line, in column x
void tab_click(i64 x) {
    i64 hit = -1;
    for k in 0..tab_x.len { if x >= tab_x[k] { hit = tab_n[k]; } }
    if hit >= 0 { buffer_switch(hit); msg = path + ""; }
}

// closes the shown file (a changed one only when asked twice); the last one ends the editor
void buffer_close() {
    if dirty && close_asked == 0 { msg = "unsaved changes: Ctrl-W again closes it without saving"; close_asked = 1; return; }
    close_asked = 0;
    i64 count = bufs.len;
    if count == 1 { quit_asked = 2; return; }
    buffer_store();
    buffer_drop(cur_buf);
    pop_on = false;
    msg = path + " (" + stg(cur_buf + 1) + " of " + stg(count - 1) + ")";
}
