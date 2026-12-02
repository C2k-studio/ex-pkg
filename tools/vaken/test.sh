#!/bin/sh
# vaken: the readers (OBJ, STL text and binary, PLY text and binary) tell what they read; a pretend exshell (fake_app.py) takes the pictures
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
V="$PWD/_out/vaken"; F="$PWD/fake_app.py"
[ "$("$V" --version)" = "vaken $(cat VERSION)" ] || { echo "vaken test: --version differs from VERSION"; exit 1; }
"$V" --help | grep -q "Examples" || { echo "vaken test: --help has examples"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/w"
python3 -I - "$T" <<'PY'
import struct, sys
t = sys.argv[1]
cube = [(-1,-1,-1),(1,-1,-1),(1,1,-1),(-1,1,-1),(-1,-1,1),(1,-1,1),(1,1,1),(-1,1,1)]
faces = [(1,2,3,4),(5,6,7,8),(1,2,6,5),(2,3,7,6),(3,4,8,7),(4,1,5,8)]
open(t + '/cube.obj', 'w').write('# a cube\n' + ''.join('v %g %g %g\n' % v for v in cube) + 'vn 0 0 1\n' + ''.join('f %s\n' % ' '.join('%d//1' % i for i in f) for f in faces))
open(t + '/neg.obj', 'w').write('v 0 0 0\nv 1 0 0\nv 0 1 0\nv 0 0 1\nf -4 -3 -2\nf 1/1/1 2/2/1 4/3/1\n')
open(t + '/a.stl', 'w').write('solid x\nfacet normal 0 0 1\nouter loop\nvertex 0 0 0\nvertex 2 0 0\nvertex 0 3 0\nendloop\nendfacet\nfacet normal 0 0 1\nouter loop\nvertex 2 0 0\nvertex 2 3 0\nvertex 0 3 0\nendloop\nendfacet\nendsolid x\n')
tri = [((0,0,0),(1,0,0),(0,1,0)), ((0,0,0),(0,1,0),(0,0,1)), ((0,0,0),(0,0,1),(1,0,0)), ((1,0,0),(0,0,1),(0,1,0))]
with open(t + '/b.stl', 'wb') as f:
    f.write(b'binary stl header'.ljust(80, b' ')); f.write(struct.pack('<I', len(tri)))
    for a, b, c in tri: f.write(struct.pack('<12fH', 0, 0, 0, *a, *b, *c, 0))
open(t + '/a.ply', 'w').write('ply\nformat ascii 1.0\nelement vertex 4\nproperty float x\nproperty float y\nproperty float z\nelement face 2\nproperty list uchar int vertex_indices\nend_header\n0 0 0\n1 0 0\n1 1 0\n0 1 0\n3 0 1 2\n4 0 1 2 3\n')
with open(t + '/b.ply', 'wb') as f:
    f.write(b'ply\nformat binary_little_endian 1.0\nelement vertex 4\nproperty float x\nproperty float y\nproperty float z\nproperty uchar red\nproperty uchar green\nproperty uchar blue\nelement face 4\nproperty list uchar int vertex_indices\nend_header\n')
    for p in [(0,0,0),(1,0,0),(0,1,0),(0,0,1)]: f.write(struct.pack('<3f3B', *p, 200, 100, 50))
    for q in [(0,1,2),(0,2,3),(0,3,1),(1,3,2)]: f.write(struct.pack('<B3i', 3, *q))
open(t + '/bad.obj', 'w').write('this is not a model\n')
open(t + '/empty.obj', 'w').write('# nothing\n')
PY
fail() { echo "vaken test: $1"; echo "$out"; exit 1; }
chk() { out=$("$V" --info "$1" 2>&1) || fail "info $1"; echo "$out" | grep -q "vertices: $2" && echo "$out" | grep -q "triangles: $3" || fail "$1 wants $2 vertices and $3 triangles"; }
chk "$T/cube.obj" 8 12; chk "$T/neg.obj" 4 2; chk "$T/a.stl" 4 2; chk "$T/b.stl" 4 4; chk "$T/a.ply" 4 3; chk "$T/b.ply" 4 4
out=$("$V" --info "$T/a.stl"); echo "$out" | grep -q "size: 2.0 x 3.0 x 0.0" || fail "the size of the text STL: $out"
rc=0; out=$("$V" --info "$T/bad.obj" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a file that is no model must fail ($rc)"
rc=0; out=$("$V" --info "$T/empty.obj" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a model without triangles must fail ($rc)"
rc=0; out=$("$V" --info "$T/none.obj" 2>&1) || rc=$?; [ $rc = 1 ] || fail "a missing file must fail ($rc)"
rc=0; out=$("$V" 2>&1) || rc=$?; [ $rc = 2 ] || fail "no file ($rc)"
rc=0; out=$(env -u EXSHELL "$V" "$T/cube.obj" 2>&1) || rc=$?; [ $rc = 1 ] && echo "$out" | grep -q exshell || fail "outside exshell"
# the window
out=$(python3 -I "$F" "$V" "$T/w" one "$T/cube.obj") || fail "show"
echo "$out" | grep -q "^open 480 270" || fail "the size of the picture"
n=$(echo "$out" | grep '^present' | head -1 | sed 's/.*nonbg=\([0-9]*\).*/\1/'); [ "$n" -gt 2000 ] || fail "a cube is drawn (nonbg=$n)"
echo "$out" | grep -q "size-ok" && echo "$out" | grep -q "^close" || fail "the file has the size of the picture, q closes"
out=$(python3 -I "$F" "$V" "$T/w" turn "$T/cube.obj") || fail "turn"
hs=$(echo "$out" | grep '^present' | sed 's/present \([0-9a-f]*\) .*/\1/' | tr '\n' ' ')
set -- $hs; [ "$1" != "$2" ] || fail "a drag must turn the model ($hs)"
solid=$(echo "$out" | grep '^present' | tail -3 | head -1 | sed 's/.*nonbg=\([0-9]*\).*/\1/'); wire=$(echo "$out" | grep '^present' | tail -2 | head -1 | sed 's/.*nonbg=\([0-9]*\).*/\1/')
[ "$wire" -lt "$solid" ] || fail "wire (nonbg=$wire) shows less than solid (nonbg=$solid)"
out=$(python3 -I "$F" "$V" "$T/w" pinch "$T/cube.obj") || fail "pinch"
a=$(echo "$out" | grep '^present' | sed -n 1p | sed 's/.*nonbg=\([0-9]*\).*/\1/'); b=$(echo "$out" | grep '^present' | sed -n 2p | sed 's/.*nonbg=\([0-9]*\).*/\1/')
[ "$b" -gt "$a" ] || fail "two fingers apart make it larger ($a, $b)"
out=$(python3 -I "$F" "$V" "$T/w" keys "$T/b.ply") || fail "keys"
[ "$(echo "$out" | grep -c '^present')" -ge 5 ] || fail "each key draws again: $out"
out=$(python3 -I "$F" "$V" "$T/w" cross "$T/a.stl") || fail "the cross"
echo "$out" | grep -q "^close" && fail "the window was closed by the app: no close of ours" || true
echo "vaken tests: ok"
