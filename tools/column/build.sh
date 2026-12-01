#!/bin/sh
# builds column into _out/column (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" column.jex -o _out/column
echo "built _out/column"
