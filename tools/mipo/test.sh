#!/bin/sh
# mipo: a small server of python (server.py) answers; a pretend exshell (fake_app.py) takes the window
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
M="$PWD/_out/mipo"; F="$PWD/fake_app.py"
[ "$("$M" --version)" = "mipo $(cat VERSION)" ] || { echo "mipo test: --version differs from VERSION"; exit 1; }
"$M" --help >/dev/null || { echo "mipo test: --help"; exit 1; }
T=$(mktemp -d); trap 'kill $SPID 2>/dev/null || true; rm -rf "$T"' EXIT
SPID=
python3 -I server.py > "$T/port" &
SPID=$!
i=0; while [ ! -s "$T/port" ]; do i=$((i+1)); [ $i -lt 100 ] || { echo "mipo test: no server"; exit 1; }; sleep 0.05; done
U="http://127.0.0.1:$(cat "$T/port")"
fail() { echo "mipo test: $1"; echo "$out"; exit 1; }
has() { echo "$out" | grep -qF -- "$1" || fail "wanted: $1"; }
hasnt() { echo "$out" | grep -qF -- "$1" && fail "not wanted: $1" || true; }
# ---- get
out=$("$M" get "$U/ok") || fail "get"; [ "$out" = "ok body" ] || fail "the body"
out=$("$M" get -i "$U/ok") || fail "get -i"; has "HTTP/1.1 200"; has "Content-Type: text/plain"; has "ok body"
out=$("$M" get "$U/redir") || fail "get follows"; [ "$out" = "ok body" ] || fail "a redirect is followed"
out=$("$M" get -i --no-follow "$U/redir") || fail "no-follow"; has "302"; has "Location: /ok"
rc=0; out=$("$M" get "$U/missing" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a 404 gives 1 ($rc)"; has "404"
out=$("$M" get -H "X-T: yes" "$U/ok") || fail "get with a header"
# ---- post
out=$("$M" post "$U/echo" 'a=1&b=2' -H "X-T: yes") || fail "post"; has '"body": "a=1&b=2"'; has '"x": "yes"'; has '"method": "POST"'
out=$("$M" post --json "$U/echo" '{"k":1}') || fail "post json"; has 'application/json'
printf 'from a file' > "$T/data.txt"; out=$("$M" post "$U/echo" "@$T/data.txt") || fail "post @file"; has '"body": "from a file"'
# ---- inspect
out=$("$M" inspect "$U/") || fail "inspect"
has "200"; has "title: Mipo Test"; has "links: 3 on this site, 1 elsewhere"; has "forms: 1"; has "scripts: 1"; has "Server: TestSrv/1.2.3"
out=$("$M" inspect "$U/redir") || fail "inspect a redirect"; has "-> 302"; has "$U/ok"
# ---- scan
out=$("$M" scan "$U/") || fail "scan"
has "warn  no Content-Security-Policy"; has "warn  no X-Content-Type-Options"; has "warn  no X-Frame-Options"; has "warn  no Referrer-Policy"
has "warn  the Server header tells the version: TestSrv/1.2.3"; has "warn  X-Powered-By tells what runs the site: Py"
has "warn  cookie sid has no HttpOnly"; has "warn  cookie sid has no SameSite"
has "warn  Access-Control-Allow-Origin is * together with credentials"
has "warn  broken link: /missing (404)"; hasnt "broken link: /ok"; hasnt "broken link: /redir"; hasnt "other.example"
has "info  robots.txt is there"; has "info  /.well-known/security.txt is not there"
has "warnings: "
n=$(echo "$out" | grep -c '^warn'); [ "$n" -ge 9 ] || fail "the number of warnings: $n"
rc=0; "$M" scan --strict "$U/" >/dev/null || rc=$?; [ $rc = 1 ] || fail "--strict with warnings gives 1"
out=$("$M" scan "$U/good") || fail "scan good"
hasnt "warn  "; has "ok    Content-Security-Policy"; has "ok    the page cannot be framed"; has "warnings: 0"
"$M" scan --strict "$U/good" >/dev/null || fail "--strict without warnings gives 0"
# ---- errors
rc=0; out=$("$M" get "http://127.0.0.1:1/" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a server that is not there"
rc=0; out=$("$M" get "ftp://x/y" 2>&1) || rc=$?; [ $rc = 2 ] || fail "a kind of address that is not taken"
rc=0; out=$("$M" get 2>&1) || rc=$?; [ $rc = 2 ] || fail "get without an address"
rc=0; out=$("$M" nonsense 2>&1) || rc=$?; [ $rc = 2 ] || fail "an unknown word"
rc=0; out=$("$M" scan "javascript:1" 2>&1) || rc=$?; [ $rc = 2 ] || fail "scan takes only http and https"
# ---- open (the window of exshell)
rc=0; out=$(env -u EXSHELL "$M" open localhost:8000 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q exshell || fail "open outside exshell"
out=$(python3 -I "$F" "$M" "$T" q open localhost:8000) || fail "open, q"
has "open;localhost:8000"; has "close"; has "loaded localhost:8000  (My page)"; has "log: hello from the page  (app.js:3)"
echo "$out" | grep -q "ESC" && fail "an escape letter of the page reached the terminal" || true
out=$(python3 -I "$F" "$M" "$T" keys open localhost:1) || fail "keys"
got=$(echo "$out" | grep -v '^TEXT' | tr '\n' ' '); [ "$got" = "open;localhost:1 reload back forward stop close " ] || fail "r b f s q: $got"
echo "mipo tests: ok"
