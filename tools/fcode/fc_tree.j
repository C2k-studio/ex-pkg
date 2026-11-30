// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
// fcode: the file tree (Ctrl-B). Below 80 columns it covers the text and closes when a file is opened; from 80 columns it is 24 columns wide
// at the left and the text starts after it.

bool tree_on;
String[] tree_paths;        // the full path of each shown row (a folder ends with /)
i64[] tree_depth;
i64 tree_sel;
i64 tree_top;
bool[] tree_open;           // which folders (by path) are unfolded; matched by name since paths are rebuilt each time

String[] open_folders;

bool folder_open(String p) { for i in 0..open_folders.len { if open_folders[i] == p { return true; } } return false; }
void folder_toggle(String p) {
    for i in 0..open_folders.len { if open_folders[i] == p { String[] r = arr(open_folders.len); for k in 0..open_folders.len { if k != i { r.push(open_folders[k]); } } open_folders = r; return; } }
    open_folders.push(p + "");
}

void tree_build_at(String dir, i64 depth) {
    Result<String[], Error> r = Dir::list(dir);
    if !r.is_ok() { return; }
    String[] names = r.take();
    names.sort();
    for i in 0..names.len {
        String name = names[i] + "";
        if name.starts_with(".") || name == "_out" || name == "node_modules" { continue; }
        String full = Path::join(dir, name);
        bool is_dir = Dir::exists(full);
        String shown = full + "";
        if is_dir { shown = shown + "/"; }
        tree_paths.push(shown);
        tree_depth.push(depth);
        if is_dir && folder_open(shown) { tree_build_at(full, depth + 1); }
    }
}
void tree_build() {
    tree_paths = arr(64);
    tree_depth = arr(64);
    tree_build_at(".", 0);
}

i64 tree_width() { if cols < 80 { return cols; } return 24; }

String tree_draw(i64 off) {
    String e = esc();
    i64 w = tree_width();
    i64 rows_here = rows - 1 - off;
    if tree_sel < tree_top { tree_top = tree_sel; }
    if tree_sel >= tree_top + rows_here { tree_top = tree_sel - rows_here + 1; }
    String out = "";
    for r in 0..rows_here {
        i64 at = tree_top + r;
        String line = "";
        if at < tree_paths.len {
            String full = tree_paths[at] + "";
            String bare = full + "";
            if bare.ends_with("/") { bare = bare.slice(0, bare.len - 1); }
            String name = Path::name(bare);
            if full.ends_with("/") { name = name + "/"; }
            line = " ".repeat(tree_depth[at] * 2) + name;
        }
        String back = bgs() + rgb(c_txt);
        if at == tree_sel { back = e + "[0m" + e + "[7m"; }
        i64 lw = col_of(line, line.len);
        if lw > w - 1 { i64 cut = byte_at_col(line, w - 2); line = line.slice(0, cut) + "~"; lw = col_of(line, line.len); }
        out = out + e + "[" + stg(off + 1 + r) + ";1H" + back + " " + line + " ".repeat(room(w - 1 - lw)) + e + "[0m";
    }
    return out;
}
// Enter on a row: a folder unfolds/folds, a file opens (the tree closes on a narrow screen)
void tree_enter() {
    if tree_sel < 0 || tree_sel >= tree_paths.len { return; }
    String full = tree_paths[tree_sel] + "";
    if full.ends_with("/") { folder_toggle(full); tree_build(); return; }
    buffer_open(full);
    if cols < 80 { tree_on = false; }
}
bool tree_key(i64 k) {
    if k == K_UP { if tree_sel > 0 { tree_sel -= 1; } return true; }
    if k == K_DOWN { if tree_sel < tree_paths.len - 1 { tree_sel += 1; } return true; }
    if k == K_ENTER { tree_enter(); return true; }
    if k == K_ESC { tree_on = false; return true; }
    if cols >= 80 { return false; }                                 // a wide screen: the text keeps the other keys
    if k >= 1 && k <= 31 { return false; }                          // a narrow screen: the commands (save, quit, ...) still work with the tree open
    return true;
}
void tree_toggle() {
    tree_on = !tree_on;
    if tree_on { tree_build(); if tree_sel >= tree_paths.len { tree_sel = 0; } }
}
