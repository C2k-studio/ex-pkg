#!/bin/sh
# builds imgj into _out/imgj (needs jexcmp 1.2.2.0 or newer and the libraries deflate and png: jex lib install deflate png; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
# -noir: jcmp 1.2.41.4 miscompiles the JPEG reader (a crash) with its optimiser
"${JCMP:-jexcmp}" imgj.jex -noir -o _out/imgj
echo "built _out/imgj"
