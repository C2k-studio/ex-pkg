#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
N="$PWD/_out/netscan"
[ "$("$N" --version)" = "netscan $(cat VERSION)" ] || { echo "netscan test: --version differs from VERSION"; exit 1; }
"$N" --help >/dev/null || { echo "netscan test: --help"; exit 1; }
# the guard: public addresses and names are refused with exit 2, without any connection
for bad in 8.8.8.8 1.1.1.1 172.32.0.1 172.15.0.1 193.168.0.1 example.com 300.1.1.1 1.2.3; do
  rc=0; "$N" "$bad" >/dev/null 2>&1 || rc=$?
  [ "$rc" = 2 ] || { echo "netscan test: $bad must be refused (rc=$rc)"; exit 1; }
done
rc=0; "$N" 8.8.8.8 --own -p 1-2000 >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "netscan test: outside, more than 1024 ports must be refused (rc=$rc)"; exit 1; }
"$N" 10.255.255.1 -p 0 >/dev/null 2>&1 && { echo "netscan test: port 0"; exit 1; }
rc=0; "$N" 127.0.0.1 -p 0 >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "netscan test: port 0 must be refused"; exit 1; }
# a real open port on loopback
PORTFILE=$(mktemp)
python3 -I -c "
import socket,sys,time
s=socket.socket(); s.bind(('127.0.0.1',0)); s.listen(5)
open(sys.argv[1],'w').write(str(s.getsockname()[1]))
time.sleep(8)" "$PORTFILE" &
PID=$!
i=0; while [ ! -s "$PORTFILE" ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i+1)); done
P=$(cat "$PORTFILE")
OUT=$("$N" 127.0.0.1 -p "$P,1")
kill $PID 2>/dev/null || true; rm -f "$PORTFILE"
echo "$OUT" | grep -q "^$P/tcp open" || { echo "netscan test: the open port $P was not found: $OUT"; exit 1; }
echo "$OUT" | grep -q "1 open of 2 ports" || { echo "netscan test: the count: $OUT"; exit 1; }
echo "netscan test: ok"
