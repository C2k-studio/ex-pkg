// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// chat: the session of ascode: the first time (who answers, the key, the model), then one line after the other, with the talk remembered, and
// the commands that start with /. Every line fits a screen of 40 columns.

// a line of the person, trimmed
String ask_line(String question) {
    jout << question;
    String l = read_text_line(false);
    String t = l.trim();
    return t;
}

// what was pasted without the marks a terminal may put round it, without spaces and control letters
String clean_key(String raw) {
    String s = raw.replace("\x1b[200~", "");
    String s2 = s.replace("\x1b[201~", "");
    String out = "";
    for i in 0..s2.len { char c = s2[i]; if c > 32 && c < 127 { out.push(c); } }
    return out;
}

// asks for the key of the provider and keeps it; false when none was given (a provider that works without one: an empty line is fine)
bool ask_key() {
    bool needed = provider_needs_key(cfg_provider);
    String place = provider_key_place(cfg_provider);
    if cfg_provider == "claude" { jout << "Paste your Claude API key (it\nstarts with sk-ant-), then Enter.\n"; }
    else { jout << "Paste your " << cfg_provider << " API key,\nthen Enter.\n"; }
    if place.len > 0 { jout << "make one: " << place << nl; }
    if needed { jout << "It shows as stars.  q leaves.\n"; }
    else { jout << "Enter alone: no key.  q leaves.\n"; }
    i64 empty = 0;
    while true {
        jout << "key: ";
        String raw = read_text_line(true);
        String t = clean_key(raw);
        jout << nl;
        if t == "q" || (g_eof && t.len == 0) { return false; }
        if t.len == 0 {
            if !needed { cl_key = ""; return true; }
            empty += 1;                                     // an Enter by mistake does not leave at once
            if empty >= 3 { return false; }
            jout << "nothing came. Use the Paste key,\nthen Enter  (q leaves)\n";
            continue;
        }
        cl_key = t + "";
        if save_key_of(cfg_provider, t) { String f = key_file(cfg_provider); jout << "saved in ~/.config/ascode/" << Path::name(f) << nl; }
        else { jout << "ascode: the key could not be saved\n"; }
        if cfg_provider == "claude" && !t.starts_with("sk-") { jout << "note: a Claude key starts with\nsk-ant- ; /key changes it\n"; }
        return true;
    }
    return false;
}

// the names of the models the provider offers (empty when they cannot be asked)
String[] g_last_models;                       // the list the last /models showed: a number then chooses from it

String[] fetch_models() {
    String[] out = arr(32);
    i64 status = 0;
    String url = base_url() + "/models";
    String headers = oa_headers();
    if provider_anthropic(cfg_provider) { headers = cl_headers(); url = url + "?limit=100"; }
    String body = api_send("GET", url, headers, "", @status);
    if body.len == 0 { return out; }
    Result<JsonDoc, Error> pr = Json::parse(body);
    if pr.is_err() { jerr << "ascode: the list of models is not JSON (HTTP " << status << ")\n"; return out; }
    JsonDoc d = pr.take();
    if status != 200 { api_failed(status, api_error_text(@d)); return out; }
    i64 data = d.get(0, "data");
    if data < 0 { return out; }
    for i in 0..d.len(data) {
        i64 m = d.at(data, i);
        String id = cl_str(@d, m, "id");
        if id.len > 0 { out.push(id); }
    }
    out.sort();
    return out;
}

// those that hold the word
String[] matching(String[] all, String word) {
    String[] out = arr(32);
    for i in 0..all.len { if word.len == 0 || all[i].contains(word) { out.push(all[i] + ""); } }
    return out;
}

void show_models(String[] list) {
    i64 n = list.len;
    if n > 15 { n = 15; }
    for i in 0..n { jout << " " << i + 1 << " " << list[i] << nl; }
    if list.len > n { jout << " ... " << list.len - n << " more: type a word\n"; }
}

// the person chooses a model from the list of the provider (or types its name); false when they leave
bool pick_model() {
    String[] all = fetch_models();
    String[] now = matching(all, "");
    if all.len == 0 { jout << "no list of models.\n"; } else { show_models(now); }
    while true {
        String t = ask_line("model (number, name, or a word;\nq leaves): ");
        if t == "q" || (g_eof && t.len == 0) { return false; }
        if t.len == 0 { continue; }
        i64 num = number_of(t);
        if num >= 1 && num <= now.len && num <= 15 && t.len <= 2 { cl_model = now[num - 1] + ""; break; }
        bool exact = false;
        for i in 0..all.len { if all[i] == t { exact = true; } }
        if exact { cl_model = t + ""; break; }
        String[] some = matching(all, t);
        if some.len == 0 { cl_model = t + ""; break; }          // a name that is not listed is taken as it is
        now = some;
        show_models(now);
    }
    set_model_of(cfg_provider, cl_model);
    cfg_save();
    jout << "model " << cl_model << nl;
    return true;
}

bool g_provider_named = false;               // the person named the answerer on the command line: its key is asked at once

// true when a key of the provider is saved
bool has_key(String p) { String k = read_key_of(p); return k.len > 0; }

// the key and the model of the chosen provider are made ready (asked when missing); false when the person leaves
bool provider_ready(bool ask_model) {
    cl_key = read_key_of(cfg_provider);
    cl_messages = arr(8);
    if cl_key.len == 0 && provider_needs_key(cfg_provider) {
        jout << "ascode: no API key for " << cfg_provider << " yet.\n";
        if !ask_key() { return false; }
    }
    cl_model = model_of(cfg_provider);
    if cfg_provider == "claudecode" { if cl_model.len == 0 { cl_model = "default"; } return true; }     // Claude Code chooses its own model unless /model says one
    if cl_model.len == 0 || ask_model { if !pick_model() { return false; } }
    return true;
}

// choosing who answers
bool setup() {
    String[] all = provider_list();
    jout << "\nwho answers?\n";
    for i in 0..all.len {
        String about = provider_about(all[i]);
        String pad = "";
        for k in all[i].len..11 { pad.push(' '); }
        jout << " " << i + 1 << " " << all[i] << pad << about << nl;
    }
    String chosen = "";
    while chosen.len == 0 {
        bool usable = !provider_needs_key(cfg_provider) || has_key(cfg_provider);           // Enter alone takes the set one only when it can work
        String ask_text = "number or name: ";
        if usable { ask_text = "number or name (Enter: " + cfg_provider + "): "; }
        String t = ask_line(ask_text);
        if t == "q" || (g_eof && t.len == 0) { return false; }
        if t.len == 0 { if usable { chosen = cfg_provider + ""; } else { jout << "choose one (a number)\n"; } }
        else if provider_known(t) { chosen = t + ""; }
        else { i64 n = number_of(t); if n >= 1 && n <= all.len { chosen = all[n - 1] + ""; } else { jout << "not in the list\n"; } }
    }
    cfg_provider = chosen;
    if chosen == "custom" || chosen == "local" || chosen == "ollama" {
        String usual = provider_url(chosen);
        if cfg_url.len > 0 { usual = cfg_url + ""; }
        jout << "address of the API (.../v1)\n";
        if usual.len > 0 { jout << "Enter: " << usual << nl; }
        String u = ask_line("address: ");
        if u.len > 0 { cfg_url = u + ""; }
        if base_url().len == 0 { jout << "no address\n"; return false; }
    }
    cfg_save();
    if chosen == "custom" {                          // a key (if it wants one) comes first: the list of models may need it
        String have = read_key_of(chosen);
        if have.len == 0 { cl_key = ""; if !ask_key() { return false; } }
    }
    if !provider_ready(false) { return false; }
    set_model_of(cfg_provider, cl_model);
    cfg_save();
    return true;
}

void chat_banner() {
    String folder = g_root + "";
    if folder.len > 28 { folder = "..." + folder.slice(folder.len - 25, folder.len); }
    jout << "\n+------------------------------+\n";
    jout << "| ascode " << ascode_version() << "                 |\n";
    jout << "+------------------------------+\n";
    jout << " who     " << cfg_provider << nl;
    jout << " model   " << cl_model << nl;
    jout << " mode    " << g_mode << nl;
    jout << " folder  " << folder << nl;
    jout << " /help commands   /exit leave\n";
}

void show_config() {
    String address = base_url();
    String key = "none";
    String k = read_key_of(cfg_provider);
    if k.len > 0 { key = "set"; }
    jout << "provider " << cfg_provider << nl;
    jout << "model    " << cl_model << nl;
    jout << "address  " << address << nl;
    jout << "key      " << key << nl;
    jout << "mode     " << g_mode << nl;
    if cfg_max > 0 { jout << "max      " << cfg_max << nl; } else { jout << "max      usual\n"; }
    if cfg_limit > 0 { jout << "limit    " << cfg_limit << nl; } else { jout << "limit    none\n"; }
    if cfg_note.len > 0 { jout << "note     " << cfg_note << nl; }
}

void chat_help() {
    jout << "/setup         who, key, model\n";
    jout << "/provider NAME another one\n";
    jout << "/models [word] what it offers\n";
    jout << "/model NAME    choose a model\n";
    jout << "/key           a new API key\n";
    jout << "/url ADDRESS   local or custom\n";
    jout << "/mode ask|read|auto\n";
    jout << "     ask: a change needs a y\n";
    jout << "     read: changes are refused\n";
    jout << "     auto: changes in the folder\n";
    jout << "/max N         answer length\n";
    jout << "/note TEXT     always told\n";
    jout << "/limit N       talk size, chars\n";
    jout << "/init          make ASCODE.md\n";
    jout << "/save NAME     keep this talk\n";
    jout << "/continue      the last talk\n";
    jout << "/resume NAME   a kept talk\n";
    jout << "/talks         the kept talks\n";
    jout << "/undo          take back a change\n";
    jout << "/config        the settings\n";
    jout << "/clear         a new talk\n";
    jout << "/reset [all]   forget settings\n";
    jout << "/exit          leave\n";
}

void chat_command(String line) {
    i64 sp = line.find(" ");
    String c = line + "";
    String v = "";
    if sp > 0 { c = line.slice(0, sp) + ""; v = line.slice(sp + 1, line.len).trim() + ""; }
    if c == "/help" { chat_help(); return; }
    if c == "/config" { show_config(); return; }
    if c == "/clear" { cl_messages = arr(8); undo_clear(); jout << "a new talk\n"; return; }
    if c == "/undo" { undo_last(); return; }
    if c == "/talks" { talk_list(); return; }
    if c == "/continue" { talk_load(""); return; }
    if c == "/resume" {
        if v.len == 0 { jout << "/resume NAME (/talks shows them)\n"; return; }
        talk_load(v);
        return;
    }
    if c == "/save" {
        if v.len == 0 { jout << "/save NAME\n"; return; }
        if !talk_name_ok(v) { jout << "a name has letters, digits, - _ . only\n"; return; }
        if talk_save(v) { jout << "kept as " << v << nl; } else { jout << "nothing to keep yet\n"; }
        return;
    }
    if c == "/init" { init_note(); return; }
    if c == "/limit" {
        if v.len > 0 {
            i64 n = number_of(v);
            if n < 0 { jout << "/limit N  (characters; 0: never cut)\n"; return; }
            cfg_limit = n;
            cfg_save();
        }
        if cfg_limit > 0 { jout << "limit " << cfg_limit << " characters\n"; } else { jout << "limit: none\n"; }
        return;
    }
    if c == "/key" { ask_key(); return; }
    if c == "/setup" || c == "/provider" {
        String before = cfg_provider + "";
        bool ok = false;
        if c == "/provider" && v.len > 0 {
            if !provider_known(v) { jout << "no provider " << v << " (/provider shows them)\n"; return; }
            cfg_provider = v + "";
            ok = provider_ready(false);
            if ok { cfg_save(); }
        } else { ok = setup(); }
        if !ok { cfg_provider = before + ""; provider_ready(false); jout << "still " << cfg_provider << nl; return; }
        jout << cfg_provider << ", model " << cl_model << " (a new talk)\n";
        return;
    }
    if c == "/mode" {
        if v == "ask" || v == "read" || v == "auto" { g_mode = v + ""; cfg_mode = v + ""; cfg_save(); }
        else if v.len > 0 { jout << "the mode is ask, read or auto\n"; }
        jout << "mode: " << g_mode << nl;
        return;
    }
    if c == "/models" && cfg_provider == "claudecode" { jout << "default  (what Claude Code chooses)\nsonnet\nopus\nhaiku\n(or a full model name: /model NAME)\n"; return; }
    if c == "/login" { cc_login(); return; }
    if c == "/models" {
        String[] all = fetch_models();
        String[] some = matching(all, v);
        if some.len == 0 { jout << "none\n"; return; }
        show_models(some);
        g_last_models = some;
        jout << "(a number chooses one)\n";
        return;
    }
    if c == "/model" {
        if v.len == 0 { if pick_model() { cl_messages = arr(8); } return; }
        cl_model = v + "";
        set_model_of(cfg_provider, v);
        cfg_save();
        cl_messages = arr(8);                    // the thoughts of one model are not given to another
        jout << "model " << cl_model << " (a new talk)\n";
        return;
    }
    if c == "/url" {
        if v.len > 0 {
            if cfg_provider != "custom" && cfg_provider != "local" && cfg_provider != "ollama" { jout << "only custom, local and ollama\nhave their own address\n"; return; }
            cfg_url = v + "";
            cfg_save();
        }
        String a = base_url();
        jout << "address " << a << nl;
        return;
    }
    if c == "/max" {
        if v.len > 0 { cfg_max = number_of(v); if cfg_max < 0 { cfg_max = 0; } cfg_save(); }
        if cfg_max > 0 { jout << "max " << cfg_max << " tokens\n"; } else { jout << "max: usual\n"; }
        return;
    }
    if c == "/note" {
        if v == "none" { cfg_note = ""; cfg_save(); } else if v.len > 0 { cfg_note = v + ""; cfg_save(); }
        if cfg_note.len > 0 { jout << "note: " << cfg_note << nl; } else { jout << "no note (/note TEXT, /note none)\n"; }
        return;
    }
    if c == "/reset" {
        if reset_settings(v == "all", false) == 0 && !cfg_exists { g_mode = cfg_mode + ""; }
        return;
    }
    String[] known = "/setup /provider /models /model /key /url /mode /max /note /limit /init /save /continue /resume /talks /undo /config /clear /reset /help /exit".split(" ");
    String near = "";
    for i in 0..known.len {
        bool close = c.starts_with(known[i]);
        if !close && c.len >= 3 { String head = c.slice(0, 3); close = known[i].starts_with(head); }
        if close && near.len == 0 { near = known[i] + ""; }
    }
    if near.len > 0 { jout << "no command " << c << "\ndid you mean " << near << " ?  (/help)\n"; }
    else { jout << "no command " << c << " (see /help)\n"; }
}

// /init: a short ASCODE.md in the folder (never over an existing one)
void init_note() {
    String f = g_root + "/ASCODE.md";
    if Fs::read_text(f).is_ok() { jout << "ASCODE.md is already here\n"; return; }
    String t = "# Notes for ascode\n\nWhat this project is (one or two lines):\n\nHow to build and test:\n\nRules to keep (style, folders not to touch):\n";
    Result<i64, Error> w = Fs::write_text(f, t);
    if w.is_err() { jout << "error: cannot write ASCODE.md\n"; return; }
    jout << "made ASCODE.md: fill it in; it is told to the\nmodel at the start of every talk\n";
}

i64 run_model(String task) {
    if cfg_provider == "claudecode" { return cc_run(task); }
    if provider_anthropic(cfg_provider) { return cl_run(task); }
    return oa_run(task);
}

// forgets the settings (and with everything the keys too); asks first unless yes
i64 reset_settings(bool everything, bool yes) {
    String what = "forget the settings?";
    if everything { what = "forget the settings and all keys?"; }
    if !yes {
        if Sys::isatty(0) != 0 { jerr << "ascode: say  -y  to " << what << nl; return 1; }
        if !person_says_yes(what) { jout << "nothing was changed\n"; return 0; }
    }
    String dir = cfg_dir();
    Fs::remove(dir + "/config");
    if everything {
        String[] all = provider_list();
        for i in 0..all.len { Fs::remove(key_file(all[i])); }
    }
    cfg_load();
    jout << "forgotten (ascode setup chooses again)\n";
    return 0;
}

// the session; first: nothing was chosen yet
i64 chat(bool first) {
    bool nokey = !g_provider_named && provider_needs_key(cfg_provider) && !has_key(cfg_provider);      // no key for the answerer that is set: ask WHO answers first (claude is one choice among many, not the way)
    if first || nokey { if !setup() { return 1; } }
    else { if !provider_ready(false) { return 1; } }
    if g_resume { talk_load(g_resume_name); }
    chat_banner();
    ln_history = arr(16);
    g_last_models = arr(4);
    while true {
        jout << nl;
        String line = read_prompt_line();
        if ln_leave { break; }
        String t = line.trim();
        if t.len == 0 { continue; }
        if t == "/exit" || t == "/quit" || t == "exit" { break; }
        if t.starts_with("/") { chat_command(t); continue; }
        if g_last_models.len > 0 && t.len <= 3 {                                // a number after /models: that model
            i64 num = 0;
            bool digits = true;
            for k in 0..t.len { if t[k] < '0' || t[k] > '9' { digits = false; } else { num = num * 10 + (t[k] - '0'); } }
            if digits && num >= 1 && num <= g_last_models.len { String pick_name = g_last_models[num - 1] + ""; g_last_models = arr(1); chat_command("/model " + pick_name); continue; }
        }
        i64 before = cl_messages.len;
        if run_model(t) != 0 {                      // a talk that failed is forgotten, so that the next one is whole
            while cl_messages.len > before { cl_messages.pop(); }
        } else { talk_save(""); }
    }
    jout << nl;
    return 0;
}
