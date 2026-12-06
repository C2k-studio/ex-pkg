#!/bin/sh
# builds denoise into _out/denoise (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" denoise.jex -o _out/denoise
echo "built _out/denoise"
