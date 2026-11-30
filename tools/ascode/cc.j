// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// ascode with Claude Code: the provider `claudecode` asks the program `claude` (Claude Code, made by Anthropic) instead of the API: it uses the login of
// Claude Code itself (ascode never sees a password or a key), and Claude Code does the work in this folder with its own tools. `ascode login` (or /login)
// opens the login of Claude Code. Needs the command claude (Claude Code installed, with its own requirements).

bool g_cc_started;                       // a first question was asked: the next ones go on the same session

String cc_install_hint() {
    return "claude (Claude Code) is not here. Install Claude Code first (see docs.claude.com: Claude Code), then  ascode login\n";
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
    Result<i64, Error> r = Proc::run("claude", a);
    i64 code = 127;
    if r.is_ok() { code = r.take(); }
    if code == 127 { jerr << "ascode: " << cc_install_hint(); return 1; }
    if code == 0 { g_cc_started = true; }
    return code;
}

// the login of Claude Code (a browser page opens; nothing is typed into ascode)
i64 cc_login() {
    String[] a = arr(4);
    a.push("auth");
    a.push("login");
    Result<i64, Error> r = Proc::run("claude", a);
    i64 code = 127;
    if r.is_ok() { code = r.take(); }
    if code == 127 { jerr << "ascode: " << cc_install_hint(); return 1; }
    if code != 0 {                                                   // an older Claude Code: its own screen has /login
        jout << "ascode: opening Claude Code: type  /login  there, then  /exit\n";
        String[] b = arr(2);
        Result<i64, Error> r2 = Proc::run("claude", b);
        if r2.is_ok() { return r2.take(); }
        return 1;
    }
    return 0;
}
