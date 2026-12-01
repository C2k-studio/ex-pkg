#!/bin/sh
# builds unzip into _out/unzip (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" unzip.jex -o _out/unzip
echo "built _out/unzip"
