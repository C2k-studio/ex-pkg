#!/bin/sh
# builds exai into _out/exai (needs the libraries npu 0.3.0, native, png, deflate, hash; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
# -noir: jcmp 1.2.41.4 miscompiles the JPEG reader (a crash) with its optimiser
"${JCMP:-jexcmp}" exai.jex -noir -o _out/exai
echo "built _out/exai"
