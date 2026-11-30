#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
T="$PWD/_out/top"
[ "$("$T" --version)" = "top $(cat VERSION)" ] || { echo "top test: --version differs from VERSION"; exit 1; }
"$T" --help >/dev/null || { echo "top test: --help"; exit 1; }
out=$("$T" -n 1)
echo "$out" | grep -q "PID  *CPU%  *MEM MB  *NAME" || { echo "top test: no header: $out"; exit 1; }
echo "$out" | grep -q "^ *$$ " || { echo "top test: this shell ($$) is not in the list"; exit 1; }
rc=0; "$T" --nothing >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "top test: a wrong option must fail with 2"; exit 1; }
# live: the screen of its own is entered and left again, q leaves (needs jpty next door)
if [ -x ../jpty/_out/jpty ]; then
  OUT=$( ( sleep 1.5; printf 'q'; sleep 0.5 ) | timeout 20 ../jpty/_out/jpty -w 60 -h 15 "$T" 2>&1 | od -c | tr -d ' \n' || true)
  echo "$OUT" | grep -q '033\[?1049h' || { echo "top test: no screen of its own"; exit 1; }
  echo "$OUT" | grep -q '033\[?1049l' || { echo "top test: the old screen did not come back"; exit 1; }
fi
echo "top test: ok"
