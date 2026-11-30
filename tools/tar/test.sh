#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
T2="$PWD/_out/tar"
[ "$("$T2" --version)" = "tar 0.1.0 (forwards to tarj)" ] || { echo "tar test: --version"; exit 1; }
"$T2" --help > /dev/null || { echo "tar test: --help"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"; printf '#!/bin/sh\necho "tarj got: $*" > "%s/called.txt"\n' "$T" > "$T/bin/tarj"; chmod +x "$T/bin/tarj"
PATH="$T/bin:$PATH" "$T2" -xf a.tar -C dest > /dev/null
[ "$(cat "$T/called.txt")" = "tarj got: x a.tar -o dest" ] || { echo "tar test: -xf -C: $(cat "$T/called.txt")"; exit 1; }
PATH="$T/bin:$PATH" "$T2" -tf a.tar > /dev/null
[ "$(cat "$T/called.txt")" = "tarj got: t a.tar" ] || { echo "tar test: -tf"; exit 1; }
PATH="$T/bin:$PATH" "$T2" -czf out.tar.gz f1 f2 > /dev/null
[ "$(cat "$T/called.txt")" = "tarj got: c out.tar.gz f1 f2" ] || { echo "tar test: -czf: $(cat "$T/called.txt")"; exit 1; }
echo "tar test: ok"
