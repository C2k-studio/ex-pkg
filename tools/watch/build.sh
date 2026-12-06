#!/bin/sh
# builds watch into _out/watch (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" watch.jex -o _out/watch
echo "built _out/watch"
