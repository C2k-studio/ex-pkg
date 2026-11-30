#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
C="$PWD/_out/cal"
[ "$("$C" --version)" = "cal $(cat VERSION)" ] || { echo "cal test: --version differs from VERSION"; exit 1; }
"$C" --help > /dev/null || { echo "cal test: --help"; exit 1; }
out=$("$C" 11 2026)
echo "$out" | grep -q "November 2026" || { echo "cal test: title: $out"; exit 1; }
echo "$out" | head -3 | tail -1 | grep -q "^ 1  2  3  4  5  6  7" || { echo "cal test: Nov 1 2026 is a Sunday: $out"; exit 1; }
out2=$("$C" 2 2026)
echo "$out2" | grep -qv "29" || { echo "cal test: Feb 2026 has no 29th (not a leap year)"; exit 1; }
[ "$("$C" 2028 | grep -c 'February 2028')" = 1 ] || { echo "cal test: a whole year lists every month"; exit 1; }
rc=0; "$C" 13 2026 >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "cal test: a bad month must fail"; exit 1; }
echo "cal test: ok"
