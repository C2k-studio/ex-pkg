#!/bin/sh
# builds wget into _out/wget (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" wget.jex -o _out/wget
echo "built _out/wget"
