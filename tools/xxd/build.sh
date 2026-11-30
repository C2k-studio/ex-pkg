#!/bin/sh
# builds xxd into _out/xxd (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" xxd.jk -o _out/xxd
echo "built _out/xxd"
