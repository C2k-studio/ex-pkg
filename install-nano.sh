#!/bin/sh
# install-nano.sh -- install nano only (the same as  install.sh nano):
#   curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install-nano.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/J2k-studio/ex-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- nano "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- nano "$@"; fi
