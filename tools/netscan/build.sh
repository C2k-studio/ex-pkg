#!/bin/sh
# builds netscan into _out/netscan (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" netscan.jk -o _out/netscan
echo "built _out/netscan"
