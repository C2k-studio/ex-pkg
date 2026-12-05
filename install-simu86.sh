#!/bin/sh
# install-simu86.sh -- install simu86 only (the same as  install.sh simu86):
#   curl -fsSL https://raw.githubusercontent.com/C2k-studio/ex-pkg/main/install-simu86.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/C2k-studio/ex-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- simu86 "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- simu86 "$@"; fi
