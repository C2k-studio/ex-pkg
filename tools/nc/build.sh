#!/bin/sh
# builds nc into _out/nc (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" nc.jex -o _out/nc
echo "built _out/nc"
