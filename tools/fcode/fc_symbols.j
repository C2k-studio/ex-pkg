// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: symbols as in VS Code: the name of the function the cursor is in (status line), go to a symbol (F6), go to the definition of the
// word under the cursor (F12), and the list of every place of that word (F7: "which lines are the same", pick one to go there).

// the name that a line defines (a function, struct or enum at the start of the line), or ""
String sym_of(String s) {
    if s.len < 2 { return ""; }
    i64 c0 = s[0] & 255;
    if !is_word(c0) { return ""; }
    String t = s.trim();
    if t.starts_with("struct ") || t.starts_with("enum ") {
        String[] w = t.split(" ");
        if w.len >= 2 { String n = w[1] + ""; i64 j = 0; while j < n.len && is_word(n[j] & 255) { j += 1; } return n.slice(0, j); }
        return "";
    }
    if !t.ends_with("{") { return ""; }
    i64 p = 0;
    while p < t.len && t[p] != '(' { p += 1; }
    if p >= t.len || p == 0 { return ""; }
    i64 e = p;
    i64 b = e;
    while b > 0 && is_word(t[b - 1] & 255) { b -= 1; }
    if b == e { return ""; }
    String name = t.slice(b, e);
    if name == "if" || name == "for" || name == "while" || name == "switch" || name == "loop" || name == "catch" { return ""; }
    return name;
}

// the lines that define a symbol
i64[] sym_lines() {
    i64[] r = arr(64);
    for i in 0..lines.len { if sym_of(lines[i] + "").len > 0 { r.push(i); } }
    return r;
}

// the symbol the cursor is in: the last one that starts at or above the cursor line ("" before the first)
String sym_here() {
    i64 y = cy;
    while y >= 0 {
        String n = sym_of(lines[y] + "");
        if n.len > 0 { return n; }
        y -= 1;
    }
    return "";
}

// the word under (or just before) the cursor
String word_here() {
    String s = lines[cy] + "";
    i64 a = cx;
    if a > s.len { a = s.len; }
    if a >= s.len || !is_word(s[a] & 255) { if a > 0 && is_word(s[a - 1] & 255) { a -= 1; } else { return ""; } }
    i64 b = a;
    while b > 0 && is_word(s[b - 1] & 255) { b -= 1; }
    i64 e = a;
    while e < s.len && is_word(s[e] & 255) { e += 1; }
    return s.slice(b, e);
}

// the places of a whole word in a line (starts), -1 terminated by length
bool has_word(String s, String w) {
    i64 at = 0;
    while at + w.len <= s.len {
        bool hit = true;
        for k in 0..w.len { if s[at + k] != w[k] { hit = false; break; } }
        if hit && (at == 0 || !is_word(s[at - 1] & 255)) && (at + w.len >= s.len || !is_word(s[at + w.len] & 255)) { return true; }
        at += 1;
    }
    return false;
}

void sym_jump(i64 y, String what) {
    cy = y; cx = 0; sel = false;
    msg = what + "  line " + stg(y + 1);
}

void symbols_pick() {
    i64[] at = sym_lines();
    if at.len == 0 { msg = "no function, struct or enum in this file"; return; }
    String[] names = arr(at.len + 1);
    String[] hints = arr(at.len + 1);
    for i in 0..at.len { names.push(sym_of(lines[at[i]] + "")); hints.push("line " + stg(at[i] + 1)); }
    i64 r = pick("symbol:", names, hints);
    if r >= 0 { sym_jump(at[r], names[r] + ""); }
}

void definition_go() {
    String w = word_here();
    if w.len == 0 { msg = "no word under the cursor"; return; }
    i64[] at = sym_lines();
    for i in 0..at.len { if sym_of(lines[at[i]] + "") == w { sym_jump(at[i], w + " defined"); return; } }
    msg = w + ": no definition in this file";
}

void references_pick() {
    String w = word_here();
    if w.len == 0 { msg = "no word under the cursor"; return; }
    i64[] at = arr(64);
    for i in 0..lines.len { if has_word(lines[i] + "", w) { at.push(i); } }
    String[] items = arr(at.len + 1);
    String[] hints = arr(at.len + 1);
    for i in 0..at.len { items.push(stg(at[i] + 1) + ": " + (lines[at[i]] + "").trim()); hints.push(""); }
    if at.len == 0 { msg = w + ": not found"; return; }
    i64 r = pick(w + " x" + stg(at.len) + ":", items, hints);
    if r >= 0 { sym_jump(at[r], w); }
}
