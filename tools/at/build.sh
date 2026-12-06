#!/bin/sh
# builds at into _out/at (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" at.jex -o _out/at
echo "built _out/at"
