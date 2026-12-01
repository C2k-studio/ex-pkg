#!/bin/sh
# builds bc into _out/bc (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" bc.jex -o _out/bc
echo "built _out/bc"
