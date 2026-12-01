#!/bin/sh
# serve: a real server on a free port of this machine, asked by a client of python
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
S="$PWD/_out/serve"
[ "$("$S" --version)" = "serve $(cat VERSION)" ] || { echo "serve test: --version differs from VERSION"; exit 1; }
"$S" --help >/dev/null || { echo "serve test: --help"; exit 1; }
rc=0; "$S" --nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "serve test: a wrong option must fail with 2"; exit 1; }
rc=0; "$S" /no/such/folder >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "serve test: a missing folder must fail with 1"; exit 1; }
rc=0; "$S" -p 70000 >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "serve test: a bad port must fail with 2"; exit 1; }
T=$(mktemp -d); trap 'kill $PID 2>/dev/null || true; rm -rf "$T"' EXIT
PID=
mkdir -p "$T/www/sub dir" "$T/www/page"
printf '<h1>home</h1>' > "$T/www/page/index.html"
printf 'hello file\n' > "$T/www/a.txt"
printf 'with space\n' > "$T/www/sub dir/b #1.txt"
printf '<x>' > "$T/www/<odd>&.txt"
head -c 300000 /dev/urandom > "$T/www/big.bin"
: > "$T/www/empty.css"
printf 'SECRET' > "$T/secret.txt"
ln -s ../secret.txt "$T/www/out-link"
ln -s a.txt "$T/www/in-link"
mkfifo "$T/www/pipe"
"$S" "$T/www" -p 0 > "$T/log" 2>&1 &
PID=$!
i=0; while ! grep -q 'http://' "$T/log" 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || { echo "serve test: no address was printed"; cat "$T/log"; exit 1; }; sleep 0.05; done
PORT=$(sed -n 's|.*http://localhost:\([0-9]*\)/.*|\1|p' "$T/log" | head -1)
timeout 60 python3 -I - "$PORT" "$T/www" <<'PY' || { echo "serve test: the client failed"; cat "$T/log"; exit 1; }
import socket, sys
port, www = int(sys.argv[1]), sys.argv[2]
def ask(line, extra=b''):
    s = socket.create_connection(('127.0.0.1', port), timeout=10)
    s.sendall(line.encode() + b' HTTP/1.1\r\nHost: x\r\n\r\n' if not extra else extra)
    d = b''
    while True:
        p = s.recv(65536)
        if not p: break
        d += p
    s.close()
    head, _, body = d.partition(b'\r\n\r\n')
    lines = head.decode().split('\r\n')
    h = {k.lower(): v.strip() for k, _, v in (l.partition(':') for l in lines[1:])}
    return int(lines[0].split()[1]), h, body
def check(name, ok):
    if not ok: print('FAIL', name); sys.exit(1)
# an idle connection (a browser that opens one ahead) must not stop the others
idle = socket.create_connection(('127.0.0.1', port), timeout=10)
c, h, b = ask('GET /a.txt'); check('a file', c == 200 and b == b'hello file\n')
check('its length', h['content-length'] == '11')
check('its type', h['content-type'] == 'text/plain; charset=utf-8')
c, h, b = ask('GET /big.bin?x=1'); check('a big binary file, a query', c == 200 and b == open(www + '/big.bin', 'rb').read())
check('binary type', h['content-type'] == 'application/octet-stream')
c, h, b = ask('GET /empty.css'); check('an empty file', c == 200 and b == b'' and h['content-type'].startswith('text/css'))
c, h, b = ask('GET /sub%20dir/b%20%231.txt'); check('encoded names', c == 200 and b == b'with space\n')
c, h, b = ask('HEAD /a.txt'); check('HEAD', c == 200 and b == b'' and h['content-length'] == '11')
c, h, b = ask('GET /'); check('the listing', c == 200 and b'a.txt' in b and b'sub%20dir/' in b and h['content-type'].startswith('text/html'))
check('names are safe in the page', b'<odd>' not in b and b'&lt;odd&gt;&amp;.txt' in b and b'%3Codd%3E%26.txt' in b)
c, h, b = ask('GET /page'); check('a folder without a slash', c == 301 and h['location'] == '/page/')
c, h, b = ask('GET /page/'); check('index.html', c == 200 and b == b'<h1>home</h1>')
c, h, b = ask('GET /nothing'); check('not there', c == 404)
for p in ['/../secret.txt', '/%2e%2e/secret.txt', '/sub%20dir/..%2f..%2fsecret.txt', '/..']:
    c, h, b = ask('GET ' + p); check('no way up: ' + p, c in (403, 404) and b'SECRET' not in b)
c, h, b = ask('GET /out-link'); check('a link that leaves the folder', c == 403 and b'SECRET' not in b)
c, h, b = ask('GET /in-link'); check('a link inside', c == 200 and b == b'hello file\n')
c, h, b = ask('GET /pipe'); check('a pipe is not a file', c == 403)
c, h, b = ask('GET /a.txt%00.png'); check('a zero byte', c == 400)
c, h, b = ask('POST /a.txt'); check('only GET and HEAD', c == 405 and h['allow'] == 'GET, HEAD')
c, h, b = ask('', b'nonsense\r\n\r\n'); check('nonsense', c == 400)
c, h, b = ask('GET /a.txt'); check('still serving', c == 200)
idle.close()
PY
grep -q 'GET /a.txt 200' "$T/log" || { echo "serve test: the log"; cat "$T/log"; exit 1; }
# only this machine unless --lan
grep -q 'only this device' "$T/log" || { echo "serve test: it must say that only this device reaches it"; cat "$T/log"; exit 1; }
kill $PID; wait $PID 2>/dev/null || true
"$S" "$T/www" -p 0 --lan > "$T/log2" 2>&1 &
PID=$!
i=0; while ! grep -q 'http://' "$T/log2" 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || { echo "serve test: --lan gave no address"; exit 1; }; sleep 0.05; done
grep -q 'other devices' "$T/log2" || { echo "serve test: --lan must warn"; cat "$T/log2"; exit 1; }
echo "serve tests: ok"
