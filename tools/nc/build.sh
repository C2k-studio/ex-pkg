#!/bin/sh
# builds nc into _out/nc (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" nc.jk -o _out/nc
echo "built _out/nc"
