// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// talk: a talk kept on disk (~/.local/share/ascode/last.talk, NAME.talk) so that it can go on later (--continue, --resume, /save, /talks).
// A file: the line "ascode-talk 1", the line "kind anthropic" or "kind chat" (the two forms of the messages), then one message per line.

bool g_resume;                // --continue or --resume was given
String g_resume_name;         // "" is the last talk

String talk_dir() { return Env::get("HOME").or(".") + "/.local/share/ascode"; }

void talk_mkdir() {
    String home = Env::get("HOME").or(".");
    Sys::mkdir((home + "/.local").c(), MODE_DIR);
    Sys::mkdir((home + "/.local/share").c(), MODE_DIR);
    String d = talk_dir();
    Sys::mkdir(d.c(), 448);
}

bool talk_name_ok(String n) {
    if n.len == 0 || n.len > 40 { return false; }
    for i in 0..n.len {
        char c = n[i];
        bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '-' || c == '_' || c == '.';
        if !ok { return false; }
    }
    return n[0] != '.';
}

String talk_file(String name) {
    String n = name + "";
    if n.len == 0 { n = "last"; }
    return talk_dir() + "/" + n + ".talk";
}

// keeps the talk under the name ("" is the last one); false when there is nothing to keep or it cannot be written
bool talk_save(String name) {
    if cl_messages.len == 0 { return false; }
    if name.len > 0 && !talk_name_ok(name) { return false; }
    talk_mkdir();
    String t = "ascode-talk 1\n";
    if provider_anthropic(cfg_provider) { t.append("kind anthropic\n"); } else { t.append("kind chat\n"); }
    for i in 0..cl_messages.len { t.append(cl_messages[i]); t.push('\n'); }
    String f = talk_file(name);
    Result<i64, Error> w = Fs::write_text(f, t);
    if w.is_err() { return false; }
    Sys::chmod(f.c(), MODE_PRIVATE);
    return true;
}

// takes a kept talk as the talk now; 0 done, 1 something is wrong (said)
i64 talk_load(String name) {
    if name.len > 0 && !talk_name_ok(name) { jerr << "ascode: a name has letters, digits, - _ . only\n"; return 1; }
    String f = talk_file(name);
    Result<String, Error> r = Fs::read_text(f);
    if r.is_err() {
        if name.len == 0 { jerr << "ascode: no talk to continue yet\n"; } else { jerr << "ascode: no talk named " << name << " (/talks)\n"; }
        return 1;
    }
    String[] ls = r.take().split("\n");
    if ls.len < 2 || ls[0] != "ascode-talk 1" { jerr << "ascode: " << f << " is not a kept talk\n"; return 1; }
    String kind = "chat";
    if provider_anthropic(cfg_provider) { kind = "anthropic"; }
    if ls[1] != "kind " + kind {
        jerr << "ascode: that talk was made with another kind of\nprovider; change it with /provider\n";
        return 1;
    }
    cl_messages = arr(16);
    for i in 2..ls.len { if ls[i].len > 0 { cl_messages.push(ls[i] + ""); } }
    undo_clear();
    jout << "continued: " << cl_messages.len << " messages\n";
    return 0;
}

void talk_list() {
    Result<String[], Error> r = Dir::list(talk_dir());
    if r.is_err() { jout << "no kept talks yet (/save NAME)\n"; return; }
    String[] names = r.take();
    names.sort();
    i64 n = 0;
    for i in 0..names.len {
        if names[i].ends_with(".talk") { jout << " " << names[i].slice(0, names[i].len - 5) << nl; n += 1; }
    }
    if n == 0 { jout << "no kept talks yet (/save NAME)\n"; }
}
