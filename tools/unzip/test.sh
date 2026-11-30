#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
U="$PWD/_out/unzip"
[ "$("$U" --version)" = "unzip 0.1.0 (forwards to zipj)" ] || { echo "unzip test: --version"; exit 1; }
"$U" --help > /dev/null || { echo "unzip test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "unj got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/unj"; chmod +x "$T/bin/unj"
PATH="$T/bin:$PATH" "$U" -d dest a.zip > /dev/null
[ "$(cat "$T/called.txt")" = "unj got: -o dest a.zip" ] || { echo "unzip test: -d becomes -o: $(cat "$T/called.txt")"; exit 1; }
PATH="$T/bin:$PATH" "$U" -l a.zip > /dev/null
[ "$(cat "$T/called.txt")" = "unj got: -l a.zip" ] || { echo "unzip test: -l"; exit 1; }
echo "unzip test: ok"
