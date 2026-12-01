#!/bin/sh
# builds jpty into _out/jpty (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" jpty.jex -o _out/jpty
echo "built _out/jpty"
