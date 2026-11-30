#!/bin/sh
# builds rg into _out/rg (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" rg.jk -o _out/rg
echo "built _out/rg"
