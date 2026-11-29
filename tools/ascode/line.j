// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// line: the line typed at the prompt of a session: the arrows move in it, Home, End, Delete, Up and Down bring back earlier lines, Thai and
// other letters of several bytes are one step; Ctrl-C clears the line and a second one right after it leaves.

String[] ln_history;
bool ln_leave;                       // the person wants to leave

void ln_raw(char^ old, bool on) {
    if !on { Sys::call(29, 0, 21506, (i64)old, 0, 0, 0); return; }
    Sys::call(29, 0, 21505, (i64)old, 0, 0, 0);
    char raw[64];
    for i in 0..64 { raw[i] = old[i]; }
    raw[0] = raw[0] & 0xFA;                       // no ICRNL, no IXON
    raw[1] = raw[1] & 0xFA;
    raw[12] = raw[12] & 0xF4;                     // no ISIG, no ICANON, no ECHO
    raw[23] = 1;
    raw[22] = 0;
    Sys::call(29, 0, 21506, (i64)@raw, 0, 0, 0);
}

int ln_width() {
    char w[8];
    for i in 0..8 { w[i] = 0; }
    Sys::call(29, 1, 21523, (i64)@w, 0, 0, 0);
    int c = (w[2] & 255) | ((w[3] & 255) << 8);
    if c < 12 { c = 80; }
    return c;
}

// the first byte of the letter before / after the byte `at`
int ln_prev(String s, int at) { if at <= 0 { return 0; } at -= 1; while at > 0 && (s[at] & 192) == 128 { at -= 1; } return at; }
int ln_next(String s, int at) { if at >= s.len { return s.len; } at += 1; while at < s.len && (s[at] & 192) == 128 { at += 1; } return at; }

// how many columns the letter that starts at `at` takes (the Thai marks above and below take none)
int ln_cols(String s, int at) {
    int c = s[at] & 255;
    if c == 224 && at + 2 < s.len {
        int code = ((c & 15) << 12) | ((s[at + 1] & 63) << 6) | (s[at + 2] & 63);
        if code == 3633 || (code >= 3636 && code <= 3642) || (code >= 3655 && code <= 3662) { return 0; }
    }
    return 1;
}

int ln_span(String s, int from, int to) { int n = 0; int i = from; while i < to { n += ln_cols(s, i); i = ln_next(s, i); } return n; }

// one row: the part of the line round the cursor
void ln_draw(String s, int at) {
    int room = ln_width() - 3;
    int from = 0;
    while ln_span(s, from, at) > room { from = ln_next(s, from); }
    int to = at;
    while to < s.len && ln_span(s, from, ln_next(s, to)) <= room { to = ln_next(s, to); }
    String shown = s.slice(from, to);
    jout << "\r> " << shown << "\x1b[K\r";
    int right = 2 + ln_span(s, from, at);
    if right > 0 { jout << "\x1b[" << right << "C"; }
    Sys::write(1, null, 0);
}

int ln_byte() { char b[2]; i64 n = Sys::read(0, @b, 1); if n <= 0 { return -1; } return b[0] & 255; }

// a line from the person at the prompt; ln_leave is set when they leave (Ctrl-C twice, Ctrl-D, the end of the input)
String read_prompt_line() {
    ln_leave = false;
    if Sys::isatty(0) != 0 {                                    // not a terminal: plain lines
        jout << "> ";
        String plain = read_text_line(false);
        if g_eof && plain.len == 0 { ln_leave = true; }
        return plain;
    }
    char old[64];
    ln_raw(@old, true);
    String s = "";
    int at = 0;
    int pick = ln_history.len;
    bool warned = false;
    ln_draw(s, at);
    while true {
        int c = ln_byte();
        if c < 0 { ln_leave = true; break; }
        if c == 3 {
            if warned { ln_leave = true; break; }
            warned = true;
            s = ""; at = 0;
            jout << "\r\x1b[K(Ctrl-C again to leave)\r\n";
            ln_draw(s, at);
            continue;
        }
        warned = false;
        if c == 13 || c == 10 { break; }
        if c == 4 { if s.len == 0 { ln_leave = true; break; } continue; }
        if c == 127 || c == 8 {
            if at > 0 { int p = ln_prev(s, at); String cut = s.slice(0, p); String rest = s.slice(at, s.len); s = cut + rest; at = p; }
        } else if c == 1 { at = 0; }
        else if c == 5 { at = s.len; }
        else if c == 21 { s = ""; at = 0; }
        else if c == 27 {
            int a = ln_byte();
            if a == '[' || a == 'O' {
                int num = 0;
                int k = ln_byte();
                while k >= 0 && (k == ';' || (k >= '0' && k <= '9')) { if k != ';' { num = num * 10 + (k - '0'); } k = ln_byte(); }
                if k == 'D' { at = ln_prev(s, at); }
                else if k == 'C' { at = ln_next(s, at); }
                else if k == 'H' || (k == '~' && (num == 1 || num == 7)) { at = 0; }
                else if k == 'F' || (k == '~' && (num == 4 || num == 8)) { at = s.len; }
                else if k == '~' && num == 3 { if at < s.len { int q = ln_next(s, at); String cut = s.slice(0, at); String rest = s.slice(q, s.len); s = cut + rest; } }
                else if k == 'A' || k == 'B' {
                    if k == 'A' && pick > 0 { pick -= 1; } else if k == 'B' && pick < ln_history.len { pick += 1; }
                    if pick < ln_history.len { s = ln_history[pick] + ""; } else { s = ""; }
                    at = s.len;
                }
            }
        } else if c >= 32 {
            String one = "";
            one.push((char)c);
            int more = 0;
            if c >= 240 { more = 3; } else if c >= 224 { more = 2; } else if c >= 192 { more = 1; }
            for i in 0..more { int d = ln_byte(); if d >= 0 { one.push((char)d); } }
            String left = s.slice(0, at);
            String right = s.slice(at, s.len);
            s = left + one + right;
            at += one.len;
        }
        ln_draw(s, at);
    }
    ln_raw(@old, false);
    jout << nl;
    if s.len > 0 && !ln_leave { ln_history.push(s + ""); }
    return s;
}
