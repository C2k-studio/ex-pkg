// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// ex root: the admin rights of the system of exshell (designed by AI at the request of the owner, adjustable). With a passphrase set, installing,
// updating and removing programs needs root: ask for it with `ex root` (it stays open for 15 minutes, `ex root off` closes it). Without a passphrase nothing
// changes. It asks at a real terminal only, so a program or an AI agent that runs commands without one cannot open it by itself. It guards against
// mistakes and unwanted installs inside the app; it is not a protection from someone who has the phone unlocked and the files of the app.

String root_dir() {
    String h = env_or("HOME", ".");
    return h + "/.config/ex";
}
String root_file() { return root_dir() + "/root"; }
String root_until_file() { return root_dir() + "/root.until"; }

bool root_is_set() { return Fs::exists(root_file()); }

i64 root_now_s() { return Time::now_ms() / 1000; }

// the seconds of the unlocked time that are left (0: locked)
i64 root_left() {
    String t = "";
    switch Fs::read_text(root_until_file()) {
        Result::Ok(x): { t = x.trim() + ""; }
        Result::Err(e): { return 0; }
    }
    i64 until = 0;
    for k in 0..t.len { if t[k] < '0' || t[k] > '9' { return 0; } until = until * 10 + (t[k] - '0'); }
    i64 left = until - root_now_s();
    if left < 0 { return 0; }
    return left;
}

String root_hash(String salt, String pass) {
    String h = Sha256::hex(salt + pass);
    for i in 0..20000 { h = Sha256::hex(h + salt + pass); }
    return h;
}

String root_salt() {
    char b[16];
    Sys::call(278, (i64)@b, 16, 0, 0, 0, 0);                    // getrandom
    String hx = "0123456789abcdef";
    String s = "";
    for i in 0..16 { i64 v = b[i] & 255; s = s + hx.slice(v >> 4, (v >> 4) + 1) + hx.slice(v & 15, (v & 15) + 1); }
    return s;
}

// a line from the keyboard with no echo; false when there is no terminal
bool root_secret(String prompt, String[] out) {
    if Sys::isatty(0) != 0 { return false; }                      // (isatty gives 0 for a terminal)
    char old[64];
    Sys::call(29, 0, 21505, (i64)@old, 0, 0, 0);
    char raw[64];
    for i in 0..64 { raw[i] = old[i]; }
    raw[12] = raw[12] & 0xF7;                                     // no ECHO
    Sys::call(29, 0, 21506, (i64)@raw, 0, 0, 0);
    jout << prompt;
    Sys::write(1, null, 0);
    String s = "";
    char b[2];
    while true {
        i64 n = Sys::read(0, @b, 1);
        if n <= 0 || b[0] == 10 || b[0] == 13 { break; }
        s.push(b[0]);
    }
    Sys::call(29, 0, 21506, (i64)@old, 0, 0, 0);
    jout << nl;
    out[0] = s;
    return true;
}

bool root_check_pass(String pass) {
    String t = "";
    switch Fs::read_text(root_file()) {
        Result::Ok(x): { t = x; }
        Result::Err(e): { return false; }
    }
    String[] l = t.split("\n");
    if l.len < 3 { return false; }
    String salt = l[1] + "";
    String want = l[2] + "";
    return root_hash(salt, pass) == want;
}

void root_unlock(i64 minutes) {
    Dir::make_all(root_dir());
    Fs::write_text(root_until_file(), stg(root_now_s() + minutes * 60) + "\n");
    Sys::call(53, 0 - 100, (i64)root_until_file().c(), 384, 0, 0, 0);       // fchmodat 0600
}

// asks the passphrase up to three times; true when it was right (and root is open for `minutes`)
bool root_ask(i64 minutes) {
    for tries in 0..3 {
        String[] box = arr(1);
        box.push("");
        if !root_secret("root passphrase: ", box) { return false; }
        if root_check_pass(box[0] + "") { root_unlock(minutes); return true; }
        err("ex: wrong passphrase\n");
    }
    return false;
}

// the gate of the commands that change what is installed: true when it may go on
bool root_gate() {
    if !root_is_set() { return true; }
    if root_left() > 0 { return true; }
    err("ex: this needs root (an admin passphrase is set).\n");
    if root_ask(15) { return true; }
    if Sys::isatty(0) != 0 { err("ex: no terminal to ask: open root in a terminal first with  ex root\n"); }
    return false;
}

i64 cmd_root(String[] a) {
    String sub = "on";
    if a.len > 2 { sub = a[2] + ""; }
    if sub == "status" {
        if !root_is_set() { jout << "root: not set (ex root set makes a passphrase; until then nothing is asked)\n"; return 0; }
        i64 left = root_left();
        if left > 0 { jout << "root: open, " << (left + 59) / 60 << " minute(s) left\n"; } else { jout << "root: locked\n"; }
        return 0;
    }
    if sub == "set" {
        if root_is_set() && root_left() == 0 {
            if !root_ask(1) { err("ex: the old passphrase is needed to change it\n"); return 1; }
        }
        String[] p1 = arr(1); p1.push("");
        String[] p2 = arr(1); p2.push("");
        if !root_secret("new root passphrase: ", p1) { err("ex: root can only be set at a terminal\n"); return 1; }
        String pw = p1[0] + "";
        if pw.len < 4 { err("ex: at least 4 characters\n"); return 1; }
        root_secret("again: ", p2);
        if (p2[0] + "") != pw { err("ex: the two are not the same\n"); return 1; }
        String salt = root_salt();
        Dir::make_all(root_dir());
        Fs::write_text(root_file(), "ex-root 1\n" + salt + "\n" + root_hash(salt, pw) + "\n");
        Sys::call(53, 0 - 100, (i64)root_file().c(), 384, 0, 0, 0);
        root_unlock(15);
        jout << "root is set; installing, updating and removing now ask for it. It is open for 15 minutes.\n";
        return 0;
    }
    if sub == "off" {
        Fs::remove(root_until_file());
        jout << "root: locked\n";
        return 0;
    }
    if sub == "remove" {
        if !root_is_set() { jout << "root: not set\n"; return 0; }
        if !root_ask(1) { err("ex: the passphrase is needed to remove root\n"); return 1; }
        Fs::remove(root_file());
        Fs::remove(root_until_file());
        jout << "root: removed (nothing is asked any more)\n";
        return 0;
    }
    if sub == "on" || (a.len > 2 && whole_ok(sub)) {
        i64 minutes = 15;
        if a.len > 3 { minutes = root_whole(a[3] + "", 15); }
        if a.len > 2 && whole_ok(sub) { minutes = root_whole(sub, 15); }
        if !root_is_set() { jout << "root: not set yet. ex root set makes a passphrase.\n"; return 0; }
        if root_left() > 0 { jout << "root: open already\n"; return 0; }
        if minutes < 1 || minutes > 480 { minutes = 15; }
        if !root_ask(minutes) { err("ex: root did not open\n"); return 1; }
        jout << "root: open for " << minutes << " minutes\n";
        return 0;
    }
    jout << "ex root           open root (asks the passphrase; 15 minutes; ex root 60 for an hour)\n";
    jout << "ex root off       close it now\n";
    jout << "ex root status    open or locked\n";
    jout << "ex root set       make or change the passphrase\n";
    jout << "ex root remove    no passphrase, nothing is asked\n";
    return 2;
}

bool whole_ok(String s) { if s.len == 0 { return false; } for k in 0..s.len { if s[k] < '0' || s[k] > '9' { return false; } } return true; }
i64 root_whole(String s, i64 other) { if !whole_ok(s) || s.len > 4 { return other; } i64 v = 0; for k in 0..s.len { v = v * 10 + (s[k] - '0'); } return v; }
