#!/bin/sh
# builds hash into _out/hash (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" hash.jk -o _out/hash
echo "built _out/hash"
