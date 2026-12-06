// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: characters, columns, the lines of the text, errors of the compiler (a part of fcode.jex, imported in the order of the old file)

// ---------------------------------------------------------------- characters and columns
bool is_cont(String s, i64 i) { return i >= 0 && i < s.len && (s[i] & 192) == 128; }
i64 prev_char(String s, i64 at) {
    if at <= 0 { return 0; }
    at -= 1;
    while at > 0 && is_cont(s, at) { at -= 1; }
    return at;
}
i64 next_char(String s, i64 at) {
    if at >= s.len { return s.len; }
    at += 1;
    while at < s.len && is_cont(s, at) { at += 1; }
    return at;
}
// the code point of the letter that starts at s[i] and how many bytes it has
i64 cp_at(String s, i64 i, i64 n) {
    i64 c = s[i] & 255;
    if n == 2 { return ((c & 31) << 6) | (s[i + 1] & 63); }
    if n == 3 { return ((c & 15) << 12) | ((s[i + 1] & 63) << 6) | (s[i + 2] & 63); }
    if n == 4 { return ((c & 7) << 18) | ((s[i + 1] & 63) << 12) | ((s[i + 2] & 63) << 6) | (s[i + 3] & 63); }
    return c;
}
// a Thai vowel above or below a letter, a tone mark, and the other marks that take no column of their own (combining marks, zero width spaces, the variation selectors)
bool zero_width(String s, i64 i) {
    i64 c = s[i] & 255;
    if c < 128 { return false; }
    i64 n = 1;
    if c >= 240 { n = 4; } else if c >= 224 { n = 3; } else if c >= 192 { n = 2; }
    if i + n > s.len || n == 1 { return false; }
    i64 cp = cp_at(s, i, n);
    if cp == 3633 || (cp >= 3636 && cp <= 3642) || (cp >= 3655 && cp <= 3662) { return true; }          // Thai: above and below vowels, tone marks
    if cp >= 768 && cp <= 879 { return true; }                                                         // combining accents
    if cp >= 8203 && cp <= 8207 { return true; }                                                       // zero width space, joiners, direction marks
    if cp >= 65024 && cp <= 65039 { return true; }                                                     // variation selectors (the emoji form)
    if cp >= 3764 && cp <= 3772 { return true; }                                                       // Lao marks
    return false;
}
// a letter of the East Asian width (CJK, Hangul, fullwidth forms) or an emoji: two columns
bool wide_letter(String s, i64 i) {
    i64 c = s[i] & 255;
    if c < 225 { return false; }
    i64 n = 3;
    if c >= 240 { n = 4; }
    if i + n > s.len { return false; }
    i64 cp = cp_at(s, i, n);
    return (cp >= 4352 && cp <= 4447) || (cp >= 11904 && cp <= 42191) || (cp >= 44032 && cp <= 55203) || (cp >= 63744 && cp <= 64255)
        || (cp >= 65040 && cp <= 65049) || (cp >= 65072 && cp <= 65135) || (cp >= 65280 && cp <= 65376) || (cp >= 65504 && cp <= 65510) || cp >= 126976;
}
// the columns the letter that starts at s[i] takes (a tab is made by the callers)
i64 char_cols(String s, i64 i) {
    if zero_width(s, i) { return 0; }
    if wide_letter(s, i) { return 2; }
    return 1;
}
// the column on the screen of the byte at upto (a tab goes to the next multiple of 4)
i64 col_of(String s, i64 upto) {
    i64 col = 0;
    i64 i = 0;
    while i < upto && i < s.len {
        i64 c = s[i] & 255;
        if c == 9 { col = (col / tabsize + 1) * tabsize; }
        else if !is_cont(s, i) { col += char_cols(s, i); }
        i += 1;
    }
    return col;
}
// the byte of the line that is at the column (the nearest character start); one pass over the line
i64 byte_at_col(String s, i64 want) {
    i64 i = 0;
    i64 col = 0;
    while i < s.len {
        i64 n = next_char(s, i);
        i64 w = 1;
        if (s[i] & 255) == 9 { w = (col / tabsize + 1) * tabsize - col; } else { w = char_cols(s, i); }
        if col + w > want { return i; }
        col += w;
        i = n;
    }
    return s.len;
}

// ---------------------------------------------------------------- the text
// puts t (which may hold new lines) at the cursor, as it is
void insert_block(String t) {
    if sel { delete_selection(); }
    String[] parts = t.split("\n");
    String tail = lines[cy].slice(cx, lines[cy].len);
    String head = lines[cy].slice(0, cx);
    if parts.len == 1 {
        lines[cy] = head + t + tail;
        cx = head.len + t.len;
    } else {
        String[] n = arr(lines.len + parts.len + 16);
        for i in 0..cy { n.push(lines[i]); }
        n.push(head + parts[0]);
        for i in 1..parts.len - 1 { n.push(parts[i]); }
        n.push(parts[parts.len - 1] + tail);
        for i in cy + 1..lines.len { n.push(lines[i]); }
        lines = n;
        cy = cy + parts.len - 1;
        cx = parts[parts.len - 1].len;
    }
    dirty = true;
}
// the whole number a word is, or `other` when it is not one (to_int would stop the program)
i64 number_of(String s, i64 other) {
    String t = s.trim();
    if t.len == 0 { return other; }
    i64 n = 0;
    for i in 0..t.len {
        if t[i] < '0' || t[i] > '9' { return other; }
        if n < 100000000 { n = n * 10 + (t[i] - '0'); }
    }
    return n;
}
// why a file cannot be edited; "" when it can (a file that is not there yet can)
String refuse(String p) {
    if Dir::exists(p) { return "this is a folder"; }
    Result<String, Error> r = Fs::read_bytes(p);
    if r.is_err() { return ""; }
    String data = r.take();
    if data.len > 33554432 { return "the file is larger than 32 MB"; }
    for i in 0..data.len { if data[i] == 0 { return "this is not a text file"; } }          // read_text would stop there, and a save would cut the file
    return "";
}
void insert_line(i64 at, String s) {
    String[] n = arr(lines.len + 16);
    for i in 0..lines.len {
        if i == at { n.push(s); }
        n.push(lines[i]);
    }
    if at >= lines.len { n.push(s); }
    lines = n;
}
void remove_lines(i64 at, i64 count) {
    String[] n = arr(lines.len + 16);
    for i in 0..lines.len { if i < at || i >= at + count { n.push(lines[i]); } }
    if n.len == 0 { n.push(""); }
    lines = n;
}
void remove_line(i64 at) { remove_lines(at, 1); }

void load(String p) {
    lines = arr(64);
    Result<String, Error> r = Fs::read_text(p);
    String text = "";
    if r.is_ok() { text = r.take(); msg = "opened " + p; }
    else { msg = "new file " + p; }
    if text.len > 0 {
        String[] parts = text.split("\n");
        i64 n = parts.len;
        if n > 0 && parts[n - 1].len == 0 { n -= 1; }
        for i in 0..n {
            String l = parts[i];
            if l.len > 0 && l[l.len - 1] == 13 { l = l.slice(0, l.len - 1); }
            lines.push(l);
        }
    }
    if lines.len == 0 { lines.push(""); }
}

// ---------------------------------------------------------------- the extension j2k: the errors of the compiler (jcmp on the PATH)
i64[] err_line;
String[] err_msg;
i64 err_i;
bool has_err(i64 y) {
    for i in 0..err_line.len { if err_line[i] == y { return true; } }
    return false;
}
// runs the compiler on the saved file; the lines with an error get a red number, the first one is shown (next: the others)
void check_code() {
    err_line = arr(8);
    err_msg = arr(8);
    err_i = 0;
    if !is_source(path) { return; }
    String out = path + ".chk";
    String[] args = arr(4);
    args.push("-c");
    args.push("jcmp '" + path + "' -o '" + out + "' 2>&1");
    Result<String, Error> r = Proc::output("sh", args);
    Fs::remove(out);
    if !r.is_ok() { return; }
    String[] ls = r.take().split("\n");
    for i in 0..ls.len {
        String l = ls[i];
        i64 at = 0;
        bool found = false;
        while at + 9 <= l.len && !found { if l.slice(at, at + 9) == ": error: " { found = true; } else { at += 1; } }
        if !found { continue; }
        String[] parts = l.slice(0, at).split(":");
        if parts.len < 3 { continue; }
        i64 ln = number_of(parts[parts.len - 2], 0);
        if ln < 1 { continue; }
        err_line.push(ln - 1);
        err_msg.push(l.slice(at + 9, l.len) + "");
    }
    if err_line.len == 0 { msg = msg + "  no errors"; return; }
    show_error();
}
void show_error() {
    if err_line.len == 0 { msg = "no errors (save to check)"; return; }
    i64 y = err_line[err_i];
    if y >= lines.len { y = lines.len - 1; }
    move_to(y, 0, false);
    msg = "error " + stg(err_i + 1) + "/" + stg(err_line.len) + " line " + stg(y + 1) + ": " + err_msg[err_i];
}

void save() {
    String text = "";
    for i in 0..lines.len { text.append(lines[i]); text.push((char)10); }
    Result<i64, Error> r = Fs::write_text(path, text);
    if r.is_ok() { dirty = false; msg = "saved " + path + " (" + stg(lines.len) + " lines)"; if ext_j2k { check_code(); } }
    else { msg = "cannot save " + path; }
}
