#!/bin/sh
# builds note into _out/note (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" note.jex -o _out/note
echo "built _out/note"
