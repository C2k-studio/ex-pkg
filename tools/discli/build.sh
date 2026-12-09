#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" discli.jex -o _out/discli
echo "built _out/discli"
