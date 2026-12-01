// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// ascode with Claude Code: the provider `claudecode` asks the program `claude` (Claude Code, made by Anthropic) instead of the API: it uses the login of
// Claude Code itself (ascode never sees a password or a key), and Claude Code does the work in this folder with its own tools. `ascode login` (or /login)
// opens the login of Claude Code. Needs the command claude (Claude Code installed, with its own requirements).

bool g_cc_started;                       // a first question was asked: the next ones go on the same session

String cc_install_hint() {
    return "claude (Claude Code) is not here. Install Claude Code first (see docs.claude.com: Claude Code), then  ascode login\n";
}

// Starts `claude`. When it comes from npm it is a script whose first line is  #!/usr/bin/env node , and a phone has no /usr/bin: the system then
// says it is not there. In that case the interpreter named in the first line is started with the script. 127: it really is not here.
i64 cc_start(String[] a) {
    Result<i64, Error> r = Proc::run("claude", a);
    if r.is_ok() { i64 c = r.take(); if c != 127 { return c; } }
    String path = "";
    switch Env::get("PATH") { Option::Some(p): { path = p + ""; } Option::None: { } }
    String[] dirs = path.split(":");
    for i in 0..dirs.len {
        String file = dirs[i] + "/claude";
        bool there = Fs::exists(file + "");
        if !there { continue; }
        String interp = cc_interpreter(file + "");
        if interp.len == 0 { continue; }
        String[] b = arr(16);
        b.push(file + "");
        for k in 0..a.len { b.push(a[k] + ""); }
        Result<i64, Error> r2 = Proc::run(interp, b);
        if r2.is_ok() { return r2.take(); }
    }
    return 127;
}

// the name of the interpreter of a script: #!/usr/bin/env NAME or #!/some/where/NAME ; "" when the file is not a script
String cc_interpreter(String file) {
    i64 fd = Sys::open_read(file.c());
    if fd < 0 { return ""; }
    char head[200];
    i64 n = Sys::read(fd, @head, 199);
    Sys::close(fd);
    if n < 3 || head[0] != '#' || head[1] != '!' { return ""; }
    String line = "";
    for i in 2..n { if head[i] == 10 || head[i] == 13 { break; } line.push(head[i]); }
    String[] parts = line.split(" ");
    String[] w = arr(4);
    for i in 0..parts.len { if parts[i].len > 0 { w.push(parts[i] + ""); } }
    if w.len == 0 { return ""; }
    String name = Path::name(w[0] + "");
    if name == "env" {
        i64 at = 1;
        while at < w.len && w[at].starts_with("-") { at += 1; }
        if at >= w.len { return ""; }
        name = w[at] + "";
    }
    return name;
}

// asks Claude Code one thing; it prints its own answer
i64 cc_run(String task) {
    String[] a = arr(12);
    a.push("-p");
    a.push(task + "");
    if g_cc_started { a.push("--continue"); }
    if cl_model.len > 0 && cl_model != "default" { a.push("--model"); a.push(cl_model + ""); }
    a.push("--permission-mode");
    if g_mode == "read" { a.push("plan"); }
    else if g_mode == "auto" { a.push("acceptEdits"); }
    else { a.push("default"); }
    i64 code = cc_start(a);
    if code == 127 { jerr << "ascode: " << cc_install_hint(); return 1; }
    if code == 0 { g_cc_started = true; }
    return code;
}

// the login of Claude Code (a browser page opens; nothing is typed into ascode)
i64 cc_login() {
    String[] a = arr(4);
    a.push("auth");
    a.push("login");
    i64 code = cc_start(a);
    if code == 127 { jerr << "ascode: " << cc_install_hint(); return 1; }
    if code != 0 {                                                   // an older Claude Code: its own screen has /login
        jout << "ascode: opening Claude Code: type  /login  there, then  /exit\n";
        String[] b = arr(2);
        i64 c2 = cc_start(b);
        if c2 == 127 { return 1; }
        return c2;
    }
    return 0;
}
