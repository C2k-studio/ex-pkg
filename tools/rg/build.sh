#!/bin/sh
# builds rg into _out/rg (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" rg.jex -o _out/rg
echo "built _out/rg"
