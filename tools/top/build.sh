#!/bin/sh
# builds top into _out/top (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" top.jex -o _out/top
echo "built _out/top"
