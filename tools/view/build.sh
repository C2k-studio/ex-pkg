#!/bin/sh
# builds view into _out/view (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" view.jex -o _out/view
echo "built _out/view"
