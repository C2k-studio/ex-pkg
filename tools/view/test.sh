#!/bin/sh
# view: a pretend exshell (fake_app.py) takes the pictures; python with Pillow makes them
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
V="$PWD/_out/view"; F="$PWD/fake_app.py"
[ "$("$V" --version)" = "view $(cat VERSION)" ] || { echo "view test: --version differs from VERSION"; exit 1; }
"$V" --help >/dev/null || { echo "view test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/pics" "$T/none" "$T/w"
python3 -I - "$T" <<'PY' || { echo "view test: Python needs Pillow"; exit 1; }
import sys
from PIL import Image
t = sys.argv[1]
Image.new('RGB', (40, 20), (200, 100, 50)).save(t + '/pics/a.png')
Image.new('RGB', (30, 30), (0, 0, 255)).save(t + '/pics/b.jpg', quality=100)
Image.new('RGBA', (10, 12), (0, 255, 0, 128)).save(t + '/pics/c.PNG', format='PNG')
Image.new('RGB', (4000, 2000), (9, 9, 9)).save(t + '/big.png')
open(t + '/pics/notes.txt', 'w').write('x')
open(t + '/broken.png', 'wb').write(b'\x89PNG nonsense')
PY
fail() { echo "view test: $1"; echo "$out"; exit 1; }
rc=0; out=$(env -u EXSHELL "$V" "$T/pics/a.png" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q exshell || fail "outside exshell"
rc=0; out=$(python3 -I "$F" "$V" "$T/w" one "$T/nothing.png" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "no such" || fail "a file that is not there"
rc=0; out=$(python3 -I "$F" "$V" "$T/w" one "$T/none" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "no pictures" || fail "a folder without pictures"
rc=0; out=$(python3 -I "$F" "$V" "$T/w" one "$T/broken.png" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q "cannot be read" || fail "a broken picture"
# one file: shown, blue-green-red order, q ends, nothing left behind
out=$(python3 -I "$F" "$V" "$T/w" one "$T/pics/a.png") || fail "one picture"
echo "$out" | grep -qx "open 40 20" || fail "the size"
echo "$out" | grep -qx "present 1 50,100,200,255" || fail "the dots (blue, green, red, alpha)"
echo "$out" | grep -qx "close" || fail "q closes the window"
echo "$out" | grep -qx "LEFT 0" || fail "the file of the dots stays behind"
# walk: n and the right arrow go on, p and a touch on the left go back, a touch on the right goes on
out=$(python3 -I "$F" "$V" "$T/w" walk "$T/pics/a.png") || fail "walking"
got=$(echo "$out" | grep '^open' | tr '\n' ';')
[ "$got" = "open 40 20;open 30 30;open 10 12;open 30 30;open 40 20;open 30 30;" ] || fail "the order: $got"
echo "$out" | grep -q "present 1 0,255,0,128" || fail "see-through dots"
# the folder; the cross of the window ends; Esc ends
out=$(python3 -I "$F" "$V" "$T/w" cross "$T/pics") || fail "a folder, the cross"
echo "$out" | grep -qx "open 40 20" && echo "$out" | grep -qx "LEFT 0" || fail "the folder"
out=$(python3 -I "$F" "$V" "$T/w" esc "$T/pics/b.jpg") || fail "Esc"
echo "$out" | grep -qx "open 30 30" && echo "$out" | grep -qx close || fail "a JPEG, Esc"
# a large picture is made smaller to fit the window of the app (1920 x 1080)
out=$(python3 -I "$F" "$V" "$T/w" one "$T/big.png") || fail "a large picture"
echo "$out" | grep -qx "open 1333 666" || fail "the size of a large picture"
echo "$out" | grep -qx "present 1 9,9,9,255" || fail "its dots"
echo "view tests: ok"
