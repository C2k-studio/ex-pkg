#!/bin/sh
# builds unzip into _out/unzip (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" unzip.jk -o _out/unzip
echo "built _out/unzip"
