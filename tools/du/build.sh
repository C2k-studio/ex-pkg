#!/bin/sh
# builds du into _out/du (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" du.jk -o _out/du
echo "built _out/du"
