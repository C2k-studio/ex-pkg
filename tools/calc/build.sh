#!/bin/sh
# builds calc into _out/calc (needs jexcmp 1.1.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" calc.jex -o _out/calc
echo "built _out/calc"
