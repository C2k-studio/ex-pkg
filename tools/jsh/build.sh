#!/bin/sh
# builds jsh and its helper jbox into _out/ (needs jcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" jsh.jex -o _out/jsh
"${JCMP:-jexcmp}" ../jbox/jbox.jex -o _out/jbox
echo "built _out/jsh and _out/jbox"
