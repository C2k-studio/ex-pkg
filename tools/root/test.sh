#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
R="$PWD/_out/root"
[ "$("$R" --version)" = "root $(cat VERSION) (forwards to ex root)" ] || { echo "root test: --version differs from VERSION"; exit 1; }
"$R" --help >/dev/null || { echo "root test: --help"; exit 1; }
# a stand-in ex that shows its arguments
M=$(mktemp -d); printf '#!/bin/sh\necho "ex $*"\n' > "$M/ex"; chmod +x "$M/ex"
[ "$(PATH="$M:$PATH" "$R" status)" = "ex root status" ] || { echo "root test: status is forwarded as ex root status"; exit 1; }
[ "$(PATH="$M:$PATH" "$R")" = "ex root" ] || { echo "root test: no word is ex root"; exit 1; }
[ "$(PATH="$M:$PATH" "$R" 60)" = "ex root 60" ] || { echo "root test: 60"; exit 1; }
rc=0; PATH="/nonexistent" "$R" status >/dev/null 2>&1 || rc=$?; [ "$rc" = 127 ] || { echo "root test: no ex must give 127 (got $rc)"; exit 1; }
rm -rf "$M"
echo "root test: ok"
