#!/bin/sh
# builds web into _out/web (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" web.jex -o _out/web
echo "built _out/web"
