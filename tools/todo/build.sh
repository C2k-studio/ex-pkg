#!/bin/sh
# builds todo into _out/todo (needs jexcmp 1.2.2.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" todo.jex -o _out/todo
echo "built _out/todo"
