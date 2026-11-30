#!/bin/sh
# install-root.sh -- install root only (the same as  install.sh root):
#   curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install-root.sh | sh
#   (options after `sh -s --`:  --dir DIR   --version X.Y.Z)
set -eu
RAW="${JCMPTOOLS_RAW:-https://raw.githubusercontent.com/J2k-studio/ex-pkg/main}"
if command -v curl >/dev/null 2>&1; then curl -fsSL "$RAW/install.sh" | sh -s -- root "$@"; else wget -qO- "$RAW/install.sh" | sh -s -- root "$@"; fi
