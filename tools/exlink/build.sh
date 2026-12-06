#!/bin/sh
# builds exlink into _out/exlink (JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" exlink.jex -o _out/exlink
echo "built _out/exlink"
