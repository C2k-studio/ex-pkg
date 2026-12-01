#!/bin/sh
# builds zipj (it is also unj) into _out/zipj (needs jexcmp 1.1.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" zipj.jex -o _out/zipj
echo "built _out/zipj"
