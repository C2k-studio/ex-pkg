#!/bin/sh
# builds hash into _out/hash (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" hash.jex -o _out/hash
echo "built _out/hash"
