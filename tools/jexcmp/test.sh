#!/bin/sh
# installs the files of dist/ in a temporary folder the way ex does (the program, and the folder Library next to it) and compiles a program
set -eu
cd "$(dirname "$0")"
D="$PWD/dist"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp "$D/jexcmp" "$T/jexcmp"; chmod +x "$T/jexcmp"
( cd "$T" && tar xf "$D/jexcmp-files.tar" )
printf 'void main() { jout << "hello from the tool\\n"; }\n' > "$T/h.jex"
( cd "$T" && ./jexcmp h.jex -o h && [ "$(./h)" = "hello from the tool" ] ) || { echo "jexcmp tool test: failed"; exit 1; }
echo "jexcmp tool test: ok"
