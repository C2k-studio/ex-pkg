#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
P="$PWD/_out/note"
[ "$("$P" --version)" = "note $(cat VERSION)" ] || { echo "note test: --version differs from VERSION"; exit 1; }
"$P" --help >/dev/null || { echo "note test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export NOTE_DIR="$T/notes"
fail() { echo "note test: $1"; exit 1; }
want() { [ "$2" = "$3" ] || { echo "note test: $1"; echo "--- wanted"; echo "$2"; echo "--- got"; echo "$3"; exit 1; }; }
want "no notes yet" "no notes yet   (note add NAME WORDS)" "$("$P")"
want "add makes the note" "added to shop" "$("$P" add shop eggs and rice)"
"$P" add shop soap >/dev/null
want "show" "eggs and rice
soap" "$("$P" shop)"
want "show by the word" "eggs and rice
soap" "$("$P" show shop)"
printf 'line one\nline two\n' | "$P" add diary >/dev/null
want "add from a pipe" "line one
line two" "$("$P" diary)"
"$P" add บันทึก สวัสดี >/dev/null; want "a Thai name" "สวัสดี" "$("$P" บันทึก)"
want "the list: names and how many lines" "diary (2 lines)
shop (2 lines)
บันทึก (1 line)" "$("$P")"
want "find, any case" "shop: eggs and rice" "$("$P" find EGGS)"
rc=0; "$P" find nothing-like-it >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "find without a hit gives 1"
# a stamp of the day
"$P" add -d diary stamped >/dev/null
"$P" diary | tail -1 | grep -Eq '^20[0-9]{2}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}  stamped$' || fail "the day before a line: $("$P" diary | tail -1)"
# rm asks, -y does not; a removed note goes to .trash
rc=0; echo n | "$P" rm shop >/dev/null 2>&1 || rc=$?; [ -f "$NOTE_DIR/shop.txt" ] || fail "rm without a yes removed it"
echo y | "$P" rm shop >/dev/null || fail "rm with a yes"
[ ! -f "$NOTE_DIR/shop.txt" ] && [ -f "$NOTE_DIR/.trash/shop.txt" ] || fail "rm moves to .trash"
"$P" rm -y diary >/dev/null; [ ! -f "$NOTE_DIR/diary.txt" ] || fail "rm -y"
# edit runs the editor on the file
printf '#!/bin/sh\necho edited >> "$1"\n' > "$T/ed"; chmod +x "$T/ed"
EDITOR="$T/ed" "$P" edit new >/dev/null; want "edit" "edited" "$("$P" new)"
for bad in ../x a/b .hidden ''; do rc=0; "$P" add "$bad" words >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || fail "a bad name '$bad' must be refused ($rc)"; done
[ ! -e "$T/x.txt" ] || fail "a note outside the folder"
rc=0; "$P" show nothing >/dev/null 2>&1 || rc=$?; [ $rc = 1 ] || fail "a note that is not there"
rc=0; "$P" add >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || fail "add without a name"
rc=0; "$P" add empty </dev/null >/dev/null 2>&1 || rc=$?; [ $rc = 2 ] || fail "nothing to add"
unset NOTE_DIR; HOME="$T/h" ; mkdir -p "$T/h"; HOME="$T/h" "$P" add a b >/dev/null; [ -f "$T/h/notes/a.txt" ] || fail "the folder in the home"
echo "note tests: ok"
