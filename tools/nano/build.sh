#!/bin/sh
# builds nano into _out/nano (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" nano.jk -o _out/nano
echo "built _out/nano"
