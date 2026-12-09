#!/bin/sh
# builds redev into _out/redev (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" redev.jex -o _out/redev
echo "built _out/redev"
