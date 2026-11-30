// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: many cursors (Ctrl-D): the main cursor with its selection, and more places with a selection of the same length (mc_len).

void mc_clear() { mc_y = arr(8); mc_x = arr(8); mc_len = 0; }
bool mc_at(i64 y, i64 x) {
    for i in 0..mc_y.len {
        if mc_y[i] != y { continue; }
        i64 to = mc_x[i];
        if mc_len == 0 { if x == to { return true; } }
        else if x >= to - mc_len && x < to { return true; }
    }
    return false;
}

// Ctrl-D: the word under the cursor, then each time the next same text gets a cursor too
void add_next_same() {
    if !sel {
        String l = lines[cy] + "";
        i64 a = cx;
        i64 b = cx;
        while a > 0 && is_word(l[a - 1] & 255) { a -= 1; }
        while b < l.len && is_word(l[b] & 255) { b += 1; }
        if b <= a { msg = "no word at the cursor"; return; }
        mc_clear();
        sel = true; ay = cy; ax = a; cx = b;
        return;
    }
    if ay != cy || cx <= ax { msg = "select a word in one line first"; return; }
    String what = lines[cy].slice(ax, cx);
    i64 y = cy;
    i64 x = cx;
    if mc_y.len > 0 { y = mc_y[mc_y.len - 1]; x = mc_x[mc_x.len - 1]; }
    for step in 0..lines.len + 1 {
        String l = lines[y] + "";
        i64 from = 0;
        if step == 0 { from = x; }
        while from + what.len <= l.len {
            String after = l.slice(from, l.len);
            i64 at = after.find(what);
            if at < 0 { break; }
            i64 end = from + at + what.len;
            bool used = (y == cy && end == cx) || mc_has(y, end);
            if !used { mc_len = what.len; mc_y.push(y); mc_x.push(end); msg = stg(mc_y.len + 1) + " cursors"; return; }
            from = end;
        }
        y = (y + 1) % lines.len;
    }
    msg = "no more of it";
}
bool mc_has(i64 y, i64 end) { for i in 0..mc_y.len { if mc_y[i] == y && mc_x[i] == end { return true; } } return false; }

// puts text t at every cursor in place of its selection (back: with no selection, the letter before each cursor goes)
void mc_edit(String t, bool back) {
    i64 n = mc_y.len + 1;
    i64[] ys = arr(n + 1);
    i64[] froms = arr(n + 1);
    i64[] tos = arr(n + 1);
    i64 main_len = 0;
    if sel && ay == cy && cx > ax { main_len = cx - ax; }
    for i in 0..n {
        i64 y = cy;
        i64 to = cx;
        i64 len = main_len;
        if i > 0 { y = mc_y[i - 1]; to = mc_x[i - 1]; len = mc_len; }
        i64 from = to - len;
        if back && len == 0 && to > 0 { from = prev_char(lines[y], to); }
        ys.push(y); froms.push(from); tos.push(to);
    }
    // in the order of the text: an edit moves the places after it on the same line
    i64[] order = arr(n + 1);
    for i in 0..n { order.push(i); }
    for i in 1..n {
        i64 cur = order[i];
        i64 k = i - 1;
        while k >= 0 && (ys[order[k]] > ys[cur] || (ys[order[k]] == ys[cur] && tos[order[k]] > tos[cur])) { order[k + 1] = order[k]; k -= 1; }
        order[k + 1] = cur;
    }
    i64[] new_x = arr(n + 1);
    for i in 0..n { new_x.push(0); }
    i64 line = -1;
    i64 shift = 0;
    for k in 0..n {
        i64 i = order[k];
        i64 y = ys[i];
        if y != line { line = y; shift = 0; }
        i64 a = froms[i] + shift;
        i64 b = tos[i] + shift;
        String l = lines[y] + "";
        String head = l.slice(0, a);
        String tail = l.slice(b, l.len);
        lines[y] = head + t + tail;
        new_x[i] = a + t.len;
        shift += t.len - (b - a);
    }
    cx = new_x[0];
    for i in 1..n { mc_x[i - 1] = new_x[i]; }
    mc_len = 0;
    sel = false;
    dirty = true;
}
