#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
N="$PWD/_out/nano"
[ "$("$N" --version)" = "nano 0.1.0 (opens fcode)" ] || { echo "nano test: --version"; exit 1; }
"$N" --help > /dev/null || { echo "nano test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "fcode got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/fcode"; chmod +x "$T/bin/fcode"
PATH="$T/bin:$PATH" "$N" x.txt > /dev/null
[ "$(cat "$T/called.txt")" = "fcode got: x.txt" ] || { echo "nano test: it must forward to fcode with the same words"; exit 1; }
rc=0; PATH="/system/bin" "$N" x.txt 2>&1 | grep -q "fcode is not here" || rc=1; [ "$rc" = 0 ] || { echo "nano test: a clear message when fcode is missing"; exit 1; }
echo "nano test: ok"
