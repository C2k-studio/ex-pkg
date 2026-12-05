#!/bin/sh
# builds xtorch into _out/xtorch (needs jexcmp 1.1.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
J2K_PATH="${J2K_PATH:-$HOME/Jcmp/build/libs}" "${JCMP:-jexcmp}" xtorch.jex -o _out/xtorch
echo "built _out/xtorch"
