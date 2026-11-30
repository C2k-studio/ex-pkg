#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
A="$PWD/_out/alarm"
[ "$("$A" --version)" = "alarm $(cat VERSION)" ] || { echo "alarm test: --version differs from VERSION"; exit 1; }
"$A" help | grep -q "alarm 10m tea" || { echo "alarm test: help"; exit 1; }
export HOME=$(mktemp -d); trap '"$A" cancel all >/dev/null 2>&1 || true; rm -rf "$HOME"' EXIT
for bad in xyz 10 5x 1h5 25:00 12:60 ""; do
  rc=0; "$A" "$bad" >/dev/null 2>&1 || rc=$?; [ "$rc" = 2 ] || { echo "alarm test: '$bad' must be refused with 2 (got $rc)"; exit 1; }
done
[ "$("$A" ls)" = "no alarms (alarm 10m tea)" ] || { echo "alarm test: ls with none"; exit 1; }
"$A" 2s quick-one | grep -q "alarm 1: in 2s  quick-one" || { echo "alarm test: set"; exit 1; }
"$A" 2h long-one | grep -q "^alarm 2: in 2h 0m" || { echo "alarm test: second alarm has number 2"; exit 1; }
"$A" 1h30m x | grep -q "in 1h 30m" || { echo "alarm test: 1h30m"; exit 1; }
"$A" ls | grep -q "^2  in 1h 59m\|^2  in 2h 0m" || { echo "alarm test: ls shows the time left: $("$A" ls)"; exit 1; }
"$A" 23:59 clock | grep -q "^alarm 4: in " || { echo "alarm test: a clock time"; exit 1; }
# the short one fires: it leaves the list and writes the log
i=0; while [ $i -lt 40 ]; do "$A" ls | grep -q "^1  " || break; sleep 0.25; i=$((i+1)); done
"$A" ls | grep -q "^1  " && { echo "alarm test: the 2 second alarm did not fire"; exit 1; }
grep -q "quick-one" "$HOME/.local/share/alarm/fired.log" || { echo "alarm test: the log"; exit 1; }
"$A" cancel 2 | grep -q "cancelled 1" || { echo "alarm test: cancel"; exit 1; }
"$A" ls | grep -q "^2  " && { echo "alarm test: cancelled alarm still listed"; exit 1; }
rc=0; "$A" cancel 99 >/dev/null 2>&1 || rc=$?; [ "$rc" = 1 ] || { echo "alarm test: cancel of nothing is 1"; exit 1; }
"$A" cancel all >/dev/null; [ "$("$A" ls)" = "no alarms (alarm 10m tea)" ] || { echo "alarm test: cancel all"; exit 1; }
echo "alarm test: ok"
