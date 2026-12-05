#!/bin/sh
# builds airn into _out/airn (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" airn.jex -o _out/airn
echo "built _out/airn"
