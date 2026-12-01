#!/bin/sh
# builds ex into _out/ex (needs jexcmp 1.1.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" ex.jex -o _out/ex
echo "built _out/ex"
