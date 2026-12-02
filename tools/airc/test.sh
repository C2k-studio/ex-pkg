#!/bin/sh
# airc: tests scan (was netscan, same behaviour), vuln (against a tiny local server) and sim (safety gate + a real local load test)
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
V="$PWD/_out/airc"
fail() { echo "airc test: $1"; exit 1; }

[ "$("$V" --version)" = "airc $(cat VERSION)" ] || fail "--version differs from VERSION"
"$V" --help | grep -q "airc scan" || fail "--help has no scan"
"$V" --help | grep -q "airc sim" || fail "--help has no sim"
"$V" --help | grep -q "airc vuln" || fail "--help has no vuln"

# scan: a closed port is reported closed, the common-service name is given, and the warning always prints
out=$("$V" scan 127.0.0.1 -p 65001 -t 200 -v 2>&1) || fail "scan rc: $out"
echo "$out" | grep -q "WARNING" || fail "scan has no warning: $out"
echo "$out" | grep -q "65001/tcp closed" || fail "a free port must show closed: $out"
out=$("$V" scan 127.0.0.1 -p 22 -v -t 200 2>&1)
echo "$out" | grep -q "22/tcp .* ssh" || fail "the service name of port 22: $out"
"$V" scan not-an-address-at-all.invalid -p 80 2>&1 | grep -q "was not found" || fail "a name that does not resolve"
"$V" scan 1.2.3 -p 80 2>&1 | grep -q "not an address" || fail "a bad address"

# a listener of our own: the scan must find it open, and on 127.0.0.1 say something about the owner (or say plainly it cannot)
python3 -I - "$PWD" <<'PY' &
import socket, sys, time
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 65002))
s.listen(1)
time.sleep(3)
PY
LISTENER=$!
sleep 0.6
out=$("$V" scan 127.0.0.1 -p 65002 -t 300 2>&1) || true
echo "$out" | grep -q "65002/tcp open" || fail "a port we opened ourselves must show open: $out"
kill "$LISTENER" 2>/dev/null || true
wait "$LISTENER" 2>/dev/null || true

# sim: refuses a public address, accepts a private one, and the count is capped
"$V" sim 93.184.216.34 80 2>&1 | grep -q "only runs against a loopback or private address" || fail "sim must refuse a public address"
"$V" sim 10.1.2.3 80 -n 0 2>&1 | grep -q "safety cap" || fail "sim must refuse a bad count"
"$V" sim 10.1.2.3 80 -n 99999 2>&1 | grep -q "safety cap" || fail "sim must refuse a count over the cap"
out=$("$V" sim 127.0.0.1 65003 -n 10 --threads 5 -t 150 2>&1) || fail "sim rc: $out"
echo "$out" | grep -q "refused: 10" || fail "sim against a closed port: $out"

# vuln: a tiny plain-text HTTP server of our own, with no security headers; the check must notice
python3 -I - "$PWD" <<'PY' &
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 65004))
s.listen(1)
c, _ = s.accept()
c.recv(4096)
body = b"hi"
c.sendall(b"HTTP/1.1 200 OK\r\nContent-Length: %d\r\nServer: tinytest/1.0\r\n\r\n%s" % (len(body), body))
c.close()
PY
sleep 0.6
out=$("$V" vuln http://127.0.0.1:65004/ 2>&1) || fail "vuln rc: $out"
echo "$out" | grep -q "plain http" || fail "vuln must flag plain http: $out"
echo "$out" | grep -qi "Content-Security-Policy" || fail "vuln must flag a missing CSP: $out"
echo "$out" | grep -q "tinytest" || fail "vuln must show the Server header: $out"
out2=$("$V" vuln http://127.0.0.1:65005/ 2>&1) || true
echo "$out2" | grep -q "cannot reach" || fail "vuln against nothing listening must say so: $out2"

echo "airc tests passed"
