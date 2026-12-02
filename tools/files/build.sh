#!/bin/sh
# builds files into _out/files (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" files.jex -o _out/files
echo "built _out/files"
