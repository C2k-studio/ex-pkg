#!/bin/sh
# exlink: a pretend app answers; apps prints the list, errors give a failure, no app gives a failure, notify sends its message
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
[ "$(./_out/exlink --version)" = "exlink $(cat VERSION)" ] || { echo "exlink test: --version"; exit 1; }
J="$PWD/_out/exlink"; F="$PWD/fake_app.py"
out=$(python3 -I "$F" "$J" ok -aps 2>&1) || { echo "exlink test: apps: $out"; exit 1; }
echo "$out" | grep -q "com.jaric.app" || { echo "exlink test: apps list: $out"; exit 1; }
out=$(python3 -I "$F" "$J" ok -viw https://example.org/a 2>&1) || { echo "exlink test: view: $out"; exit 1; }
echo "$out" | grep -q "intent;view;https://example.org/a" || { echo "exlink test: view message: $out"; exit 1; }
out=$(python3 -I "$F" "$J" ok -snd hello world 2>&1) || { echo "exlink test: send: $out"; exit 1; }
echo "$out" | grep -q "intent;send;hello world" || { echo "exlink test: send message: $out"; exit 1; }
if python3 -I "$F" "$J" error -ap nothing > /dev/null 2>&1; then echo "exlink test: an error must fail"; exit 1; fi
out=$(python3 -I "$F" "$J" ok -ntf Title some text 2>&1) || { echo "exlink test: notify: $out"; exit 1; }
echo "$out" | grep -q "notify;Title;some text" || { echo "exlink test: notify message: $out"; exit 1; }
# a file next to the person: the app gets the real path; a missing file fails; -viw FILE opens it
TD=$(mktemp -d); echo hi > "$TD/Blonde.mp3"
out=$(cd "$TD" && python3 -I "$F" "$J" ok -sh Blonde.mp3 2>&1) || { echo "exlink test: share a file here: $out"; rm -rf "$TD"; exit 1; }
echo "$out" | grep -q "intent;share;.*/Blonde.mp3" || { echo "exlink test: share path: $out"; rm -rf "$TD"; exit 1; }
if (cd "$TD" && python3 -I "$F" "$J" ok -sh nothing.mp3 > /dev/null 2>&1); then echo "exlink test: a missing file must fail"; rm -rf "$TD"; exit 1; fi
out=$(cd "$TD" && python3 -I "$F" "$J" ok -viw Blonde.mp3 2>&1) || true
echo "$out" | grep -q "open;.*/Blonde.mp3" || { echo "exlink test: view a file: $out"; rm -rf "$TD"; exit 1; }
rm -rf "$TD"
echo "exlink test: ok"
