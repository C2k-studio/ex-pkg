#!/bin/sh
# builds image into _out/image (needs jexcmp 1.2.2.0 or newer and the libraries deflate and png: jex lib install deflate png; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
# -noir: jcmp 1.2.41.4 miscompiles the JPEG reader (a crash) with its optimiser
"${JCMP:-jexcmp}" image.jex -noir -o _out/image
echo "built _out/image"
