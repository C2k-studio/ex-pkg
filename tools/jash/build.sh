#!/bin/sh
# builds jash into _out/jash (needs jexcmp 1.1.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" jash.jex -o _out/jash
echo "built _out/jash"
