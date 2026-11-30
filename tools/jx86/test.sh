#!/bin/sh
# jx86: every test program (freestanding C, built for x86_64 with clang at several optimisation levels) must give the same output and exit code in jx86 as in qemu-x86_64
set -eu
cd "$(dirname "$0")"; sh build.sh >/dev/null
J="$PWD/_out/jx86"
# on a phone the clang of Termux may not find libffi: give it the library folder (only for clang)
if ! clang --version >/dev/null 2>&1 && [ -d "${PREFIX:-/data/data/com.termux/files/usr}/lib" ]; then CLANG_LIB="${PREFIX:-/data/data/com.termux/files/usr}/lib"; clang() { LD_LIBRARY_PATH="$CLANG_LIB" command clang "$@"; }; fi
[ "$($J --version)" = "jx86 $(cat VERSION)" ] || { echo "jx86 test: --version differs from VERSION"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
ok=0; bad=0
for src in tests/t*.c tests/f*.c; do
    name=$(basename "$src" .c)
    case $name in t5*|t6*|t7*) nosse="";; *) nosse="-mno-sse -mno-mmx";; esac
    for opt in -O0 -O1 -O2 -O3 -Os; do
        clang --target=x86_64-linux-gnu -ffreestanding -fno-builtin -fno-stack-protector -fno-pic $nosse -mno-avx -nostdlib -static -fuse-ld=lld $opt -Itests "$src" -o "$T/p" 2>"$T/cc.err" || { echo "FAIL  $name $opt (compile)"; head -3 "$T/cc.err"; bad=$((bad+1)); continue; }
        e=0; qemu-x86_64 "$T/p" > "$T/q.out" 2>/dev/null || e=$?
        g=0; timeout 120 "$J" "$T/p" > "$T/j.out" 2> "$T/j.err" || g=$?
        if [ "$e" = "$g" ] && cmp -s "$T/q.out" "$T/j.out"; then ok=$((ok+1)); echo "PASS  $name $opt ($(wc -l < "$T/q.out") lines, exit $e)"; else bad=$((bad+1)); echo "FAIL  $name $opt: qemu exit $e, jx86 exit $g"; head -2 "$T/j.err"; diff "$T/q.out" "$T/j.out" | head -4; fi
    done
done
# arm64: the same programs built for aarch64 (no floating point yet: -mgeneral-regs-only) must give the same output as a native run (this machine is arm64) or qemu-aarch64
RUN64=""
if [ "$(uname -m)" = aarch64 ]; then RUN64=""; elif command -v qemu-aarch64 >/dev/null 2>&1; then RUN64="qemu-aarch64"; else RUN64="none"; fi
if [ "$RUN64" != none ]; then
  for src in tests/t1_arith.c tests/t2_calls.c tests/t3_arrays.c tests/t4_bits.c tests/a64_ops.c tests/f1_files.c; do
    name=$(basename "$src" .c)
    for opt in -O0 -O1 -O2 -O3 -Os; do
        clang --target=aarch64-linux-gnu -ffreestanding -fno-builtin -fno-stack-protector -fno-pic -mgeneral-regs-only -nostdlib -static -fuse-ld=lld $opt -Itests "$src" -o "$T/a" 2>"$T/cc.err" || { echo "FAIL  $name arm64 $opt (compile)"; head -3 "$T/cc.err"; bad=$((bad+1)); continue; }
        e=0; $RUN64 "$T/a" > "$T/q.out" 2>/dev/null || e=$?
        g=0; timeout 300 "$J" "$T/a" > "$T/j.out" 2> "$T/j.err" || g=$?
        if [ "$e" = "$g" ] && cmp -s "$T/q.out" "$T/j.out"; then ok=$((ok+1)); echo "PASS  $name arm64 $opt ($(wc -l < "$T/q.out") lines, exit $e)"; else bad=$((bad+1)); echo "FAIL  $name arm64 $opt: native exit $e, jx86 exit $g"; head -2 "$T/j.err"; diff "$T/q.out" "$T/j.out" | head -4; fi
    done
  done
fi
echo "passed $ok, failed $bad"; [ $bad = 0 ]
