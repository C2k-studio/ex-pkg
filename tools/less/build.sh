#!/bin/sh
# builds less into _out/less (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" less.jex -o _out/less
echo "built _out/less"
