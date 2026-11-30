#!/bin/sh
# builds exai and checks it; the parts that need an NPU are passed over on a machine without one
set -eu
cd "$(dirname "$0")"
sh build.sh >/dev/null
X="$PWD/_out/exai"; export EXAI_MODEL="$PWD/model/yunet.exm"
[ "$("$X" --version)" = "exai $(cat VERSION)" ] || { echo "exai test: --version differs from VERSION"; exit 1; }
"$X" --help | grep -q "exai faces PHOTO" || { echo "exai test: help"; exit 1; }
if "$X" --help | awk 'length > 40 { bad = 1 } END { exit !bad }'; then echo "exai test: the help is wider than 40"; exit 1; fi
[ "$(sha256sum "$EXAI_MODEL" | cut -d' ' -f1)" = "$(sed -n 's/^String model_sum() { return "\(.*\)"; }/\1/p' exai.jk)" ] || { echo "exai test: the checksum of the model in exai.jk"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
printf 'not a picture' > "$T/x.jpg"; printf 'EXM1junk' > "$T/bad.exm"
no() { want=$1; shift; rc=0; out=$("$X" "$@" 2>&1) || rc=$?; [ $rc -ne 0 ] || { echo "exai test: exai $* must fail"; exit 1; }; case "$out" in *panic*|*segm*|*exception*) echo "exai test: $*: $out"; exit 1 ;; esac; case "$out" in *"$want"*) ;; *) echo "exai test: $*: wanted '$want', got: $out"; exit 1 ;; esac; }
no "unknown command" dance
no "which picture" faces
no "no such file" faces "$T/none.jpg"
no "not a JPG or PNG" faces "$T/x.jpg"
no "needs a value" faces test/face.jpg -o
no "160, 320 or 640" faces test/face.jpg -s 333
no "from 0.1 to 0.99" faces test/face.jpg --min 7
EXAI_MODEL="$T/bad.exm" no "not a model" faces test/face.jpg
if "$X" info | grep -q "NPU: yes"; then
    "$X" check test/ref_in.bin test/ref_out.bin >/dev/null || { echo "exai test: the numbers of the NPU differ from the reference"; exit 1; }
    "$X" faces test/face.jpg -o "$T/out.png" > "$T/r.txt" || { echo "exai test: faces"; cat "$T/r.txt"; exit 1; }
    grep -q "^1 face " "$T/r.txt" || { echo "exai test: one face is in the picture"; cat "$T/r.txt"; exit 1; }
    awk '/^  x /{ x=$2; y=$4; w=$5; h=$7; if (x<75||x>105||y<22||y>52||w<35||w>58||h<42||h>66) exit 1 }' "$T/r.txt" || { echo "exai test: the box of the face"; cat "$T/r.txt"; exit 1; }
    python3 -I -c "import sys; from PIL import Image; a=Image.open(sys.argv[1]).convert('RGB'); assert a.size==(256,256) and any(p==(0,255,80) for p in a.getdata())" "$T/out.png" || { echo "exai test: the drawn picture"; exit 1; }
    "$X" faces test/empty.png | grep -q "^0 faces " || { echo "exai test: no face in an empty picture"; exit 1; }
else
    echo "exai test: no NPU here, the detection was not tried"
fi
echo "exai test: ok"
