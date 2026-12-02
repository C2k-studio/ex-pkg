#!/bin/sh
# builds airc into _out/airc (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" airc.jex -o _out/airc
echo "built _out/airc"
