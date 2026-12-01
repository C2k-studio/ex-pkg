#!/bin/sh
# builds cal into _out/cal (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" cal.jex -o _out/cal
echo "built _out/cal"
