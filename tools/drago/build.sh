#!/bin/sh
# builds drago into _out/drago (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" drago.jk -o _out/drago
echo "built _out/drago"
