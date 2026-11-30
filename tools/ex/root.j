// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// root in ex: the root of the shell jsh (type  root  and the password; root COMMAND runs one command as root; logout leaves). The shell tells the programs it starts
// with JC_ROOT=1. When the root password exists (jsh made it: ../.jaric/root next to the home folder), installing, updating and removing programs need root:
// without JC_ROOT=1 they are refused and say how. Without a password nothing is asked. It guards against mistakes and unwanted installs inside the app (an AI
// agent that is not root cannot install); it is not a protection from someone who holds the unlocked phone.

String root_pw_file() {
    String h = env_or("HOME", ".");
    return Path::parent(h) + "/.jaric/root";
}

bool root_is_set() { return Fs::exists(root_pw_file()); }

// the gate of the commands that change what is installed: true when it may go on
bool root_gate() {
    if !root_is_set() { return true; }
    if env_or("JC_ROOT", "") == "1" { return true; }
    err("ex: this needs root. Type  root  (and the password) in the shell, or  root ex install NAME  for this one command.\n");
    return false;
}

i64 cmd_root(String[] a) {
    if env_or("JC_ROOT", "") == "1" { jout << "root: yes (logout leaves)\n"; return 0; }
    if root_is_set() { jout << "root: no. Type  root  in the shell and the password; root COMMAND runs one command as root.\n"; }
    else { jout << "root: no password yet. Type  root  in the shell: it makes the password, then installing needs root.\n"; }
    return 0;
}
