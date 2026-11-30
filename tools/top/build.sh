#!/bin/sh
# builds top into _out/top (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" top.jk -o _out/top
echo "built _out/top"
