#!/bin/sh
# builds serve into _out/serve (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" serve.jex -o _out/serve
echo "built _out/serve"
