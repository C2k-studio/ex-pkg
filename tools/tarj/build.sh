#!/bin/sh
# builds tarj (it is also gzj) into _out/tarj (needs jexcmp 1.1.0.0 or newer and the library deflate: jex lib install deflate; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" tarj.jex -o _out/tarj
echo "built _out/tarj"
