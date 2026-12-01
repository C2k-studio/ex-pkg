#!/bin/sh
# builds tar into _out/tar (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" tar.jex -o _out/tar
echo "built _out/tar"
