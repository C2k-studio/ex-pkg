#!/bin/sh
# builds mipo into _out/mipo (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" mipo.jex -o _out/mipo
echo "built _out/mipo"
