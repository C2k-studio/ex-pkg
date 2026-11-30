#!/bin/sh
# builds fd into _out/fd (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" fd.jk -o _out/fd
echo "built _out/fd"
