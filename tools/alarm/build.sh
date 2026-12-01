#!/bin/sh
# builds alarm into _out/alarm (needs jexcmp 1.0.0.0 or newer; JCMP=path chooses the compiler)
set -eu
cd "$(dirname "$0")"
mkdir -p _out
"${JCMP:-jexcmp}" alarm.jex -o _out/alarm
echo "built _out/alarm"
