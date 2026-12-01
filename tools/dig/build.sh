#!/bin/sh
# builds dig into _out/dig (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" dig.jex -o _out/dig
echo "built _out/dig"
