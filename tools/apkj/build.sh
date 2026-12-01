#!/bin/sh
# builds apkj into _out/apkj: the zip code is the one of zipj (../zipj/zipcore.j)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" -I ../zipj apkj.jex -o _out/apkj
echo "built _out/apkj"
