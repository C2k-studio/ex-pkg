#!/bin/sh
# builds multi into _out/multi (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" multi.jk -o _out/multi
echo "built _out/multi"
