// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: the soft colour of what belongs together: the bracket that closes the one under the cursor (and the other way), and every place of the word that was
// searched for (a part of fcode.jex, imported before the drawing). Both are drawn with the colour c_match_color(): half way between the background and the selection.

// (the variables are in fcode.jex, with the others: a global must be declared before the file that uses it)

i64 c_match_color() {
    i64 r = (((c_bg >> 16) & 255) + ((c_sel >> 16) & 255)) / 2;
    i64 g = (((c_bg >> 8) & 255) + ((c_sel >> 8) & 255)) / 2;
    i64 b = ((c_bg & 255) + (c_sel & 255)) / 2;
    return r * 65536 + g * 256 + b;
}

bool is_bracket(char c) { return c == '(' || c == ')' || c == '[' || c == ']' || c == '{' || c == '}'; }
bool is_open_bracket(char c) { return c == '(' || c == '[' || c == '{'; }
char mate_of(char c) {
    if c == '(' { return ')'; } if c == ')' { return '('; }
    if c == '[' { return ']'; } if c == ']' { return '['; }
    if c == '{' { return '}'; }
    return '{';
}

// finds the mate of the bracket the cursor is on (or just after); the scan gives up after 20000 letters
void match_update() {
    mt_y1 = 0 - 1; mt_x1 = 0 - 1; mt_y2 = 0 - 1; mt_x2 = 0 - 1;
    if cy < 0 || cy >= lines.len { return; }
    String l0 = lines[cy];
    i64 at = 0 - 1;
    if cx >= 0 && cx < l0.len && is_bracket(l0[cx]) { at = cx; }
    else if cx > 0 && cx - 1 < l0.len && is_bracket(l0[cx - 1]) { at = cx - 1; }
    if at < 0 { return; }
    char c = l0[at];
    char want = mate_of(c);
    i64 depth = 0;
    i64 budget = 20000;
    if is_open_bracket(c) {
        i64 y = cy;
        i64 x = at + 1;
        while y < lines.len && budget > 0 {
            String l = lines[y];
            while x < l.len && budget > 0 {
                char d = l[x];
                if d == c { depth += 1; }
                else if d == want { if depth == 0 { mt_y1 = cy; mt_x1 = at; mt_y2 = y; mt_x2 = x; return; } depth -= 1; }
                x += 1; budget -= 1;
            }
            y += 1; x = 0;
        }
    } else {
        i64 y = cy;
        i64 x = at - 1;
        while y >= 0 && budget > 0 {
            String l = lines[y];
            if x >= l.len { x = l.len - 1; }
            while x >= 0 && budget > 0 {
                char d = l[x];
                if d == c { depth += 1; }
                else if d == want { if depth == 0 { mt_y1 = cy; mt_x1 = at; mt_y2 = y; mt_x2 = x; return; } depth -= 1; }
                x -= 1; budget -= 1;
            }
            y -= 1;
            if y >= 0 { x = lines[y].len - 1; }
        }
    }
}

bool match_at(i64 y, i64 x) {
    if mt_y1 < 0 { return false; }
    if y == mt_y1 && x == mt_x1 { return true; }
    if y == mt_y2 && x == mt_x2 { return true; }
    return false;
}

// a word without a capital letter is searched without caring about the case (smart case, as in micro and VS Code)
bool term_has_capital(String t) {
    for i in 0..t.len { if t[i] >= 'A' && t[i] <= 'Z' { return true; } }
    return false;
}
bool same_found(String piece, String term) {
    if term_has_capital(term) { return piece == term; }
    String a = piece.lower();
    String b = term.lower();
    return a == b;
}

// 1 for every letter of the line that is a part of a place of find_term (all zeros when nothing is shown)
i64[] hits_of(String s) {
    i64[] h = arr(s.len + 1);
    if !find_show || find_term.len == 0 { return h; }
    for i in 0..s.len { h.push(0); }
    i64 n = find_term.len;
    i64 i = 0;
    while i + n <= s.len {
        String piece = s.slice(i, i + n);
        if same_found(piece, find_term) { for j in i..i + n { h[j] = 1; } i += n; }
        else { i += 1; }
    }
    return h;
}
bool is_hit(i64[] h, i64 i) { return i < h.len && h[i] == 1; }

// how many places there are in the whole text
i64 find_count(String term) {
    i64 total = 0;
    i64 n = term.len;
    if n == 0 { return 0; }
    for y in 0..lines.len {
        String s = lines[y];
        i64 i = 0;
        while i + n <= s.len {
            String piece = s.slice(i, i + n);
            if same_found(piece, term) { total += 1; i += n; } else { i += 1; }
        }
    }
    return total;
}
