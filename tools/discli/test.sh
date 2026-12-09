#!/bin/sh
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
D="$PWD/_out/discli"
fail() { echo "discli test: $1"; exit 1; }
[ "$("$D" --version)" = "discli $(cat VERSION)" ] || fail "version"
"$D" --help | grep -q "Usage: discli" || fail "help"
rc=0; "$D" >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "no command"
rc=0; "$D" unknown 123 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "unknown command"
rc=0; "$D" read abc >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "bad channel ID"
rc=0; "$D" send 123 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "missing text"
rc=0; "$D" read 123 -n 101 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "bad count"
rc=0; DISCLI_TOKEN= "$D" read 123 >/dev/null 2>&1 || rc=$?
[ "$rc" = 2 ] || fail "missing token"
echo "discli tests: ok"
