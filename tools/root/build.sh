#!/bin/sh
# builds root into _out/root (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jcmp}" root.jk -o _out/root
echo "built _out/root"
