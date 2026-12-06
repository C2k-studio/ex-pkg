#!/bin/sh
# builds mixsf into _out/mixsf (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" mixsf.jex -o _out/mixsf
echo "built _out/mixsf"
