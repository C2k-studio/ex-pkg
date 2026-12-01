# rust: rustc, cargo, rustdoc and the standard library, the official builds of the Rust project for aarch64-unknown-linux-musl
# (MIT or Apache-2.0), run with the musl loader and libgcc_s of Alpine Linux (MIT; GPL-3.0 with the runtime exception). Nothing of Termux,
# and no path is built in: it works under any prefix. Programs it makes are static, so they run on Android without anything else.
# Usage:  sh rust.sh DIST_DIR        (about 200 MB are fetched; the tree needs about 1 GB while it is packed)
NAME=rust; VER=1.100.1
. "$(dirname "$0")/lib.sh"
: > "$DIST/$NAME.source"
T=aarch64-unknown-linux-musl
DAY=2026-11-27
RUST=https://static.rust-lang.org/dist/$DAY
ALPINE=https://dl-cdn.alpinelinux.org/alpine/latest-stable/main/aarch64
cd "$W"
# get URL SHA256: fetched, and refused when it is not the file that was tried when this recipe was written
get() { fetch "$1" "$(basename "$1")"; [ "$(sha256sum "$(basename "$1")" | cut -d' ' -f1)" = "$2" ] || { echo "recipe: $1 is not the expected file"; exit 1; }; }
unpack() { python3 -I -c "import tarfile,sys; tarfile.open(sys.argv[1]).extractall(sys.argv[2], filter='tar')" "$1" "$2"; }
get $RUST/rustc-$VER-$T.tar.xz eeda24a5c2077d3e9377ee223ac93810d1fe27e5b8e6b6e3475a4158dfa709d4
get $RUST/rust-std-$VER-$T.tar.xz af15016b12ee0e63c54c6142c4dd141a6cdbd98cba2ccecbc1e1ab22eadc7353
get $RUST/cargo-$VER-$T.tar.xz cbafeb3969e4a2de9ed81bcbca267f5a4a52b104410cf4fff074abcc2e471a44
get $ALPINE/musl-1.2.6-r3.apk 2e17864102278d9049c3a56f1bceed9e8cf287065617e579325123443daed8a5
get $ALPINE/libgcc-15.2.0-r5.apk 369aaa6e9d099a737bad6dd3e6c2fe7bb1547ca26d22b94ee0411228f709b403
get $ALPINE/ca-certificates-bundle-20261020-r0.apk d0a573c27d337c369ad3abe3f39f09ffe67b95af23861577a8d134738375176a
for f in *.tar.xz; do unpack "$f" . ; done
mkdir alpine; for f in *.apk; do tar -xzf "$f" -C alpine 2>/dev/null || true; done

R="$W/tree/usr/lib/rust"
mkdir -p "$R" "$W/tree/usr/bin" "$W/tree/usr/share/doc/rust" "$R/musl" "$R/etc"
cp -R rustc-$VER-$T/rustc/bin rustc-$VER-$T/rustc/lib "$R/"
cp -R rust-std-$VER-$T/rust-std-$T/lib/rustlib/$T/lib "$R/lib/rustlib/$T/"
cp cargo-$VER-$T/cargo/bin/cargo "$R/bin/cargo"
rm -f "$R/bin/rust-gdb" "$R/bin/rust-gdbgui" "$R/bin/rust-lldb" "$R/lib/rustlib/$T/bin/wasm-component-ld"
cp rustc-$VER-$T/COPYRIGHT rustc-$VER-$T/LICENSE-APACHE rustc-$VER-$T/LICENSE-MIT cargo-$VER-$T/LICENSE-THIRD-PARTY "$W/tree/usr/share/doc/rust/"

# the loader (it is the C library too) and libgcc_s. Android has no /etc/resolv.conf: the loader is told to read the file that the starting
# script has open as number 9 (the two names have the same room)
cp alpine/lib/ld-musl-aarch64.so.1 "$R/musl/"
python3 -I - "$R/musl/ld-musl-aarch64.so.1" <<'PY'
import sys
p = sys.argv[1]; d = open(p, 'rb').read(); old = b'/etc/resolv.conf\0'; new = b'/proc/self/fd/9\0\0'
assert len(old) == len(new) and d.count(old) == 1, 'the name of resolv.conf is not found once'
open(p, 'wb').write(d.replace(old, new))
PY
cp "$R/musl/ld-musl-aarch64.so.1" "$R/musl/libc.so"                    # the name that the linker asks for (proc macros)
cp alpine/usr/lib/libgcc_s.so.1 "$R/musl/"
cp "$R/musl/libgcc_s.so.1" "$R/musl/libgcc_s.so"
cp alpine/etc/ssl/certs/ca-certificates.crt "$R/etc/cert.pem"
printf 'nameserver 1.1.1.1\nnameserver 8.8.8.8\n' > "$R/etc/resolv.conf"

# the linker of rustc: its own name stays, the program stands beside it
L="$R/lib/rustlib/$T/bin"
mv "$L/rust-lld" "$L/rust-lld.bin"
cat > "$L/rust-lld" <<'SH'
#!/system/bin/sh
H=$(dirname "$(readlink -f "$0")")
R=$H/../../../..
unset LD_PRELOAD LD_LIBRARY_PATH
exec "$R/musl/ld-musl-aarch64.so.1" --library-path "$R/musl:$R/lib" "$H/rust-lld.bin" "$@"
SH
# rustc and rustdoc: the linker is rust-lld; a proc macro is a library that rustc loads, so it is not linked static
for p in rustc rustdoc; do
    link='-C linker=rust-lld'
    cat > "$W/tree/usr/bin/$p" <<SH
#!/system/bin/sh
R=\$(dirname "\$(readlink -f "\$0")")/../lib/rust
unset LD_PRELOAD LD_LIBRARY_PATH
for a in "\$@"; do
    case "\$a" in proc-macro|--crate-type=proc-macro|--proc-macro) set -- -C target-feature=-crt-static -L "native=\$R/musl" "\$@"; break ;; esac
done
exec "\$R/musl/ld-musl-aarch64.so.1" --library-path "\$R/musl:\$R/lib" "\$R/bin/$p" $link "\$@" 9<"\$R/etc/resolv.conf"
SH
done
cat > "$W/tree/usr/bin/cargo" <<'SH'
#!/system/bin/sh
B=$(dirname "$(readlink -f "$0")")
R=$B/../lib/rust
unset LD_PRELOAD LD_LIBRARY_PATH
export RUSTC="${RUSTC:-$B/rustc}" RUSTDOC="${RUSTDOC:-$B/rustdoc}"
export SSL_CERT_FILE="${SSL_CERT_FILE:-$R/etc/cert.pem}" CARGO_HTTP_CAINFO="${CARGO_HTTP_CAINFO:-$R/etc/cert.pem}"
exec "$R/musl/ld-musl-aarch64.so.1" --library-path "$R/musl:$R/lib" "$R/bin/cargo" "$@" 9<"$R/etc/resolv.conf"
SH
chmod +x "$W/tree/usr/bin/"* "$L/rust-lld"
python3 -I "$HERE/../repack_tree.py" "$NAME" "$VER" "$DIST" pkg-rust - "$W/tree"
rm -rf "$W"
