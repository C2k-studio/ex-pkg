#!/bin/sh
# release.sh [JCMP]: test, build dist/serve and write SHA256SUMS. Then: gh release create serve-vX.Y.Z dist/* --repo J2k-studio/ex-pkg --title ...
set -eu
cd "$(dirname "$0")"
export JCMP=${1:-${JCMP:-jexcmp}}
sh ./test.sh > "${TMPDIR:-/tmp}/cal_test.txt" 2>&1 || { tail -5 "${TMPDIR:-/tmp}/cal_test.txt"; echo "release: the tests fail"; exit 1; }
rm -rf dist; mkdir dist
cp _out/serve dist/serve
( cd dist && sha256sum serve > SHA256SUMS && ls -l )
