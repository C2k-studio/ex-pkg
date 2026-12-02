#!/bin/sh
# builds vaken into _out/vaken (needs jexcmp 1.2.2.0 or newer and the libraries deflate and png: jex lib install deflate png; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
#: jcmp 1.2.41.4 miscompiles the JPEG reader (a crash) with its optimiser
"${JCMP:-jexcmp}" vaken.jex -o _out/vaken
echo "built _out/vaken"
