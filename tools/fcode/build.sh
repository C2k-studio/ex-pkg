#!/bin/sh
# builds fcode into _out/fcode (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" fcode.jex -o _out/fcode
echo "built _out/fcode"
