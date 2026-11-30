#!/bin/sh
# builds column into _out/column (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" column.jk -o _out/column
echo "built _out/column"
