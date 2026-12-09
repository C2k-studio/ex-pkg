#!/bin/sh
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh
mkdir -p dist
cp _out/discli dist/discli
(cd dist && sha256sum discli > SHA256SUMS)
