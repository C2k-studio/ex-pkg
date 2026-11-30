#!/bin/sh
# builds split into _out/split (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" split.jk -o _out/split
echo "built _out/split"
