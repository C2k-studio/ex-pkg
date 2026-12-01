#!/bin/sh
# builds authj into _out/authj (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" authj.jex -o _out/authj
echo "built _out/authj"
