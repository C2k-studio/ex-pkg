#!/bin/sh
# web: a pretend exshell (fake_app.py) answers like the app; what the page writes must not reach the terminal as commands
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
W="$PWD/_out/web"; F="$PWD/fake_app.py"
[ "$("$W" --version)" = "web $(cat VERSION)" ] || { echo "web test: --version differs from VERSION"; exit 1; }
"$W" --help >/dev/null || { echo "web test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail() { echo "web test: $1"; echo "$out"; exit 1; }
rc=0; out=$(env -u EXSHELL "$W" localhost:8000 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q exshell || fail "outside exshell"
rc=0; out=$("$W" 2>&1) || rc=$?; [ $rc = 2 ] || fail "no address"
rc=0; out=$("$W" a b 2>&1) || rc=$?; [ $rc = 2 ] || fail "two addresses"
out=$(python3 -I "$F" "$W" "$T" q localhost:8000) || fail "q"
echo "$out" | grep -qx "open;localhost:8000" || fail "the address goes to the app as it was typed"
echo "$out" | grep -qx "close" || fail "q closes the window"
echo "$out" | grep -q "loaded localhost:8000  (My page)" || fail "the page that was loaded: $out"
echo "$out" | grep -q "log: hello from the page  (app.js:3)" || fail "a console line"
echo "$out" | grep -qF "error: bad  [31mred [0m; and  more  (app.js:9)" || fail "control letters of the page are made harmless"
echo "$out" | grep -q "ESC" && fail "an escape letter of the page reached the terminal" || true
echo "$out" | grep -q "failed: net::ERR_CONNECTION_REFUSED  (http://localhost:9/)" || fail "an error of the page"
echo "$out" | grep -q "blocked: tel:123" || fail "an address that was not followed"
out=$(python3 -I "$F" "$W" "$T" keys localhost:1) || fail "keys"
got=$(echo "$out" | grep -v '^TEXT' | tr '\n' ' ')
[ "$got" = "open;localhost:1 reload back forward stop close " ] || fail "r b f s q: $got"
out=$(python3 -I "$F" "$W" "$T" closed localhost:1) || fail "the cross of the window"
echo "$out" | grep -qx close && fail "no close after the window was closed" || true
out=$(python3 -I "$F" "$W" "$T" esc localhost:1) || fail "Esc"
echo "$out" | grep -qx close || fail "Esc closes"
echo "web tests: ok"
