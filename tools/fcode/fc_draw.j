// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: drawing the text, the menu bar, the panes (a part of fcode.jex, imported in the order of the old file)

// ---------------------------------------------------------------- drawing
i64 gutter() {
    if !ruler { return 0; }
    String nstr = stg(lines.len);
    return nstr.len + 2;
}

String[] pane;                // the log of the compiler / the output of the program, under the text (Esc closes it)
String pane_title;
bool pane_on;
// the lines of the pane as the screen shows them: long lines go on in the next row; the help from its start, a log its end
String[] pane_view() {
    String[] all = arr(16);
    i64 width = cols - 2;
    for k in 0..pane.len {
        String l = pane[k] + "";
        while col_of(l, l.len) > width {
            i64 cut = byte_at_col(l, width);
            i64 space = cut;
            while space > 0 && l[space] != ' ' { space -= 1; }
            if space > cut / 2 { cut = space; }
            if cut <= 0 { break; }
            all.push(l.slice(0, cut) + "");
            while cut < l.len && l[cut] == ' ' { cut += 1; }
            l = "  " + l.slice(cut, l.len);
        }
        all.push(l);
    }
    i64 most = rows - 6;
    if pane_title != "Keys" && most > 8 { most = 8; }
    if most < 2 { most = 2; }
    if all.len <= most { return all; }
    i64 from = all.len - most;
    if pane_title == "Keys" { from = 0; }
    String[] r = arr(16);
    for i in from..from + most { r.push(all[i] + ""); }
    return r;
}
i64 pane_rows() {
    if !pane_on { return 0; }
    String[] v = pane_view();
    return v.len + 1;
}
// the rows above the text: the menu bar, then the tabs when two files or more are open
i64 tab_rows() { if bufs.len > 1 { return 1; } return 0; }
i64 row_off() { if menubar { return 1 + tab_rows(); } return tab_rows(); }
i64 tree_gutter() { if tree_on && cols >= 80 { return tree_width(); } return 0; }

i64 text_rows_count() {
    i64 t = rows - 1 - row_off() - pane_rows();
    if helpbar { t -= 1; }
    if t < 3 { t = 3; }
    return t;
}

void scroll_to_cursor() {
    if free_scroll { return; }
    i64 g = gutter();
    i64 text_rows = text_rows_count();
    if cy < top { top = cy; }
    if cy >= top + text_rows { top = cy - text_rows + 1; }
    i64 cc = col_of(lines[cy], cx);
    i64 text_cols = cols - g - tree_gutter();
    // sideways the view moves by half a screen when the cursor leaves it, not by a column at every key (the screen did not stay still on a line wider than the phone)
    i64 half = text_cols / 2;
    if cc < left { left = cc - half; if left < 0 { left = 0; } }
    if cc >= left + text_cols { left = cc - half; }
}

String draw_line(i64 y) {
    String s = lines[y];
    String e = esc();
    String out = bgs();
    i64 g = gutter();
    i64 text_cols = cols - g;
    // the part of the line that is on the screen: a very long line is not coloured or searched as a whole (every key would take a second)
    i64 b0 = 0;
    i64 col = 0;
    i64 b1 = s.len;
    if s.len > 2000 {
        i64 q = 0;
        while q < s.len {
            i64 qn = next_char(s, q);
            i64 qw = char_cols(s, q);
            if (s[q] & 255) == 9 { qw = (col / tabsize + 1) * tabsize - col; }
            if col + qw > left { break; }
            col += qw;
            q = qn;
        }
        b0 = q;
        i64 col2 = col;
        i64 r = q;
        while r < s.len && col2 < left + text_cols + 2 {
            i64 rn = next_char(s, r);
            if (s[r] & 255) == 9 { col2 = (col2 / tabsize + 1) * tabsize; } else { col2 += char_cols(s, r); }
            r = rn;
        }
        b1 = r;
    }
    String piece = s;
    if b0 > 0 || b1 < s.len { piece = s.slice(b0, b1); }
    i64[] k = kinds_of(piece);
    if ruler {
        String num = stg(y + 1);
        String pad = " ".repeat(g - 1 - num.len);
        if has_err(y) { out = out + rgb(0xFF5F5F) + pad + num + "!" + e + "[0m" + bgs(); }
        else { out = out + rgb(c_gut) + pad + num + " " + e + "[0m" + bgs(); }
    }
    i64 i = b0;
    i64 last = 0 - 1;
    i64 rev = 0;
    i64[] hit = hits_of(piece);                                   // the places of the word that was searched for
    while i < b1 {
        i64 n = next_char(s, i);
        i64 c = s[i] & 255;
        i64 w = 1;
        if c == 9 { w = (col / tabsize + 1) * tabsize - col; }
        else { w = char_cols(s, i); }
        i64 hs = 0;                                                  // 1 selected, 2 a bracket and its mate, or a place of the word that was searched for
        if col + w > left && col < left + text_cols {
            if selected(y, i) { hs = 1; } else if is_hit(hit, i - b0) || match_at(y, i) { hs = 2; }
            if k[i - b0] != last || hs != rev {
                out = out + e + "[0m" + bgs();
                if hs == 1 { out = out + e + "[48;2;" + stg((c_sel >> 16) & 255) + ";" + stg((c_sel >> 8) & 255) + ";" + stg(c_sel & 255) + "m"; }
                else if hs == 2 { i64 cm = c_match_color(); out = out + e + "[48;2;" + stg((cm >> 16) & 255) + ";" + stg((cm >> 8) & 255) + ";" + stg(cm & 255) + "m"; }
                out = out + color_of(k[i - b0]);
                last = k[i - b0];
                rev = hs;
            }
            if c == 9 { out = out + " ".repeat(w); }
            else if w == 2 && (col < left || col + 2 > left + text_cols) { out = out + " "; }          // a wide letter that is cut by the edge of the screen
            else { out = out + s.slice(i, n); }
        }
        col += w;
        i = n;
    }
    out = out + e + "[0m" + bgs() + e + "[K";
    return out;
}

String ask(String prompt) {
    String e = esc();
    String text = "";
    while true {
        String line = prompt + text;
        if line.len > cols - 1 {                                  // a line wider than the screen wraps at the bottom row and scrolls the screen at every key: show its end
            i64 from = 0;
            while line.len - from > cols - 1 { from = next_char(line, from); }
            line = line.slice(from, line.len);
        }
        jout << e << "[" << stg(rows) << ";1H" << e << "[7m" << line << " ".repeat(cols - line.len) << e << "[0m" << e << "[" << stg(rows) << ";" << stg(line.len + 1) << "H";
        i64 k = read_key(0 - 1);
        if k == K_ENTER { return text; }
        if k == K_ESC { return ""; }
        if k == K_BS { if text.len > 0 { text = text.slice(0, prev_char(text, text.len)); } }
        else if k == K_TEXT { text = text + key_text; }
        else if k == K_PASTE { i64 nl_at = key_text.find("\n"); if nl_at < 0 { text = text + key_text; } else { text = text + key_text.slice(0, nl_at); } }
    }
    return text;
}

// ---------------------------------------------------------------- the menu bar of the old programs (F10): File Edit Search Run Help
i64 menu_on;                          // the open menu, -1 none (set at the start)
i64 room(i64 n) { if n < 0 { return 0; } return n; }
i64 menu_item;
String[] menu_names() { String[] n = arr(5); n.push("File"); n.push("Edit"); n.push("Search"); n.push("Run"); n.push("Help"); return n; }
// "label|action" of the items of a menu
String[] menu_list(i64 m) {
    String[] r = arr(8);
    if m == 0 { r.push("Save|save"); r.push("Examples...|examples"); r.push("Quit|quit"); }
    else if m == 1 { r.push("Undo|undo"); r.push("Redo|redo"); r.push("Cut|cut"); r.push("Copy|copy"); r.push("Paste|paste"); r.push("Select all|selectall"); r.push("Delete line|deleteline"); }
    else if m == 2 { r.push("Find...|find"); r.push("Replace...|replace"); r.push("Go to line...|goto"); }
    else if m == 3 { r.push("Compile  F9|compile"); r.push("Run  F5|run"); r.push("Compile and run  F11|buildrun"); r.push("Next error  F8|nexterror"); }
    else { r.push("Keys  F1|keys"); r.push("About|about"); }
    return r;
}
String menu_label(String item) { i64 bar = 0 - 1; for i in 0..item.len { if item[i] == '|' { bar = i; } } return item.slice(0, bar); }
String menu_action(String item) { i64 bar = 0 - 1; for i in 0..item.len { if item[i] == '|' { bar = i; } } return item.slice(bar + 1, item.len); }
i64 menu_x(i64 m) {                    // the column (1-based) where the name of menu m starts
    String[] n = menu_names();
    i64 x = 2;
    for i in 0..m { x += n[i].len + 3; }
    return x;
}

String draw_menubar() {
    String e = esc();
    String[] n = menu_names();
    String f = e + "[1;1H" + e + "[48;2;192;192;192m" + e + "[38;2;0;0;0m";
    String line = " ";
    for i in 0..n.len { line = line + " " + n[i] + "  "; }
    f = f + line + " ".repeat(room(cols - line.len)) + e + "[0m";
    if menu_on >= 0 {
        String[] items = menu_list(menu_on);
        i64 w = 0;
        for i in 0..items.len { String lb = menu_label(items[i]); if lb.len > w { w = lb.len; } }
        w += 2;
        i64 x = menu_x(menu_on) - 1;
        if x + w > cols { x = cols - w; }
        if x < 1 { x = 1; }
        // the open name is lit
        f = f + e + "[1;" + stg(menu_x(menu_on)) + "H" + e + "[48;2;0;0;128m" + e + "[38;2;255;255;255m" + " " + n[menu_on] + " " + e + "[0m";
        for i in 0..items.len {
            String lb = " " + menu_label(items[i]);
            String t = lb + " ".repeat(w - lb.len);
            if i == menu_item { f = f + e + "[" + stg(i + 2) + ";" + stg(x) + "H" + e + "[48;2;0;0;128m" + e + "[38;2;255;255;255m" + t + e + "[0m"; }
            else { f = f + e + "[" + stg(i + 2) + ";" + stg(x) + "H" + e + "[48;2;192;192;192m" + e + "[38;2;0;0;0m" + t + e + "[0m"; }
        }
    }
    return f;
}

// the log under the text: a title bar, then the last lines (a line with an error is red)
String draw_pane(i64 row) {
    String e = esc();
    String[] view = pane_view();
    i64 show = view.len;
    String t = " " + pane_title + "     Esc closes";
    String f = e + "[" + stg(row) + ";1H" + e + "[48;2;0;0;128m" + e + "[38;2;255;255;255m" + t + " ".repeat(room(cols - t.len)) + e + "[0m";
    for i in 0..show {
        String l = view[i] + "";
        String code = e + "[48;2;192;192;192m" + e + "[38;2;0;0;0m";
        if l.contains(": error") || l.contains("error:") { code = e + "[48;2;192;192;192m" + e + "[38;2;170;0;0m"; }
        f = f + e + "[" + stg(row + 1 + i) + ";1H" + code + " " + l + " ".repeat(room(cols - col_of(l, l.len) - 1)) + e + "[0m";
    }
    return f;
}
