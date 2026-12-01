#!/bin/sh
# builds ascode into _out/ascode (JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" ascode.jex -o _out/ascode
echo "built _out/ascode"
