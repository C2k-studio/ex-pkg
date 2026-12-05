#!/bin/sh
# builds _out/python: the launcher of the Python of the Android build (it loads libpython3.14.so, so it is made with -dyn)
set -eu
cd "$(dirname "$0")"
export J2K_PATH="${J2K_PATH:-$HOME/Jcmp-libs/libs}"      # the library native (jex lib install native)
mkdir -p _out
"${JCMP:-jexcmp}" python.jex -dyn -o _out/python
echo "built _out/python"
