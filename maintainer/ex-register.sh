#!/bin/sh
# maintainer/ex-register.sh issue NAME DEV "one-line description"        step 1: make the codes, write a `pending` line, print the header
# maintainer/ex-register.sh pin   NAME OWNER/REPO COMMIT                 step 2: read the tarball of the commit, check the header, make the line `ok`
# The random private code and the app code are made here from /dev/urandom: nobody has to think of them (see REGISTER.md).
# TARBALL_FILE=path uses a local tarball instead of GitHub (for tests).
set -eu
cd "$(dirname "$0")/.."
usage() { echo 'usage: sh maintainer/ex-register.sh issue NAME DEV "description"  |  sh maintainer/ex-register.sh pin NAME OWNER/REPO COMMIT'; exit 2; }
[ $# -ge 3 ] || usage
MODE=$1; NAME=$2
case "$NAME" in *[!A-Za-z0-9_-]*|"") echo "register: the name has letters, digits, - and _ only"; exit 1 ;; esac
active() { awk -F' [|] ' -v n="$NAME" '$1==n && $NF!="withdrawn" && $NF!="revoked" {f=1} END{exit !f}' registry.txt; }
rnd() { LC_ALL=C tr -dc "$1" < /dev/urandom | head -c "$2"; }
if [ "$MODE" = issue ]; then
    [ $# -eq 4 ] || usage
    DEV=$3; DESC=$4
    [ -d "tools/$NAME" ] && { echo "register: $NAME is a tool of this repository"; exit 1; }
    if active; then echo "register: $NAME is already in registry.txt (mark the old line withdrawn first)"; exit 1; fi
    KEY=$(rnd 'A-HJ-NP-Z2-9' 16 | sed 's/\(....\)\(....\)\(....\)\(....\)/\1-\2-\3-\4/')
    APP="tf$(rnd '0-9' 7)ex"
    KEYSUM=$(printf '%s' "$KEY" | sha256sum | cut -d' ' -f1)
    if awk -F' [|] ' -v k="$KEYSUM" -v a="$APP" '$8==k || $7==a {f=1} END{exit f}' registry.txt; then :; else echo "register: a code collided (run again)"; exit 1; fi
    printf '%s | - | %s | - | - | %s | %s | %s | %s | pending\n' "$NAME" "$DESC" "$DEV" "$APP" "$KEYSUM" "$(date -u +%Y-%m-%d)" >> registry.txt
    echo "issued for $NAME (developer $DEV). Give the developer this line: it goes at the top of the main file, in a commit; then run the step pin."
    echo "// ex-registration: dev=$DEV item=$NAME app=$APP key=$KEY"
    exit 0
fi
[ "$MODE" = pin ] && [ $# -eq 4 ] || usage
REPO=$3; COMMIT=$4
case "$COMMIT" in *[!0-9a-f]*|"") echo "register: the commit is a full sha (lower case hex)"; exit 1 ;; esac
[ ${#COMMIT} -eq 40 ] || { echo "register: the commit must be 40 characters"; exit 1; }
LINE=$(awk -F' [|] ' -v n="$NAME" '$1==n && $NF=="pending" {print; exit}' registry.txt)
[ -n "$LINE" ] || { echo "register: no pending line for $NAME (run the step issue first)"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
if [ -n "${TARBALL_FILE:-}" ]; then cp "$TARBALL_FILE" "$T/src.tgz"
else curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$COMMIT" -o "$T/src.tgz" || { echo "register: cannot download $REPO@$COMMIT"; exit 1; }; fi
SUM=$(sha256sum "$T/src.tgz" | cut -d' ' -f1)
mkdir "$T/x" && tar xzf "$T/src.tgz" -C "$T/x"
MAIN=$(find "$T/x" -maxdepth 3 \( -path "*/$NAME.jex" -o -path "*/src/$NAME.jex" \) | head -1)
[ -n "$MAIN" ] || { echo "register: no $NAME.jex at the root or in src/ of the commit"; exit 1; }
HDR=$(head -5 "$MAIN" | awk '/^\/\/ ex-registration:/ {print; exit}')
[ -n "$HDR" ] || { echo "register: the first 5 lines of $NAME.jex have no '// ex-registration:' line"; exit 1; }
field() { printf '%s\n' "$HDR" | tr ' ' '\n' | awk -F= -v k="$1" '$1==k {print $2; exit}'; }
D=$(field dev); I=$(field item); A=$(field app); K=$(field key)
PDEV=$(printf '%s\n' "$LINE" | awk -F' [|] ' '{print $6}'); PAPP=$(printf '%s\n' "$LINE" | awk -F' [|] ' '{print $7}'); PKEY=$(printf '%s\n' "$LINE" | awk -F' [|] ' '{print $8}')
[ "$D" = "$PDEV" ] || { echo "register: check 1 failed: dev '$D' is not '$PDEV'"; exit 1; }
[ "$I" = "$NAME" ] || { echo "register: check 2 failed: item '$I' is not '$NAME'"; exit 1; }
[ "$A" = "$PAPP" ] || { echo "register: check 3 failed: app code '$A' is not '$PAPP'"; exit 1; }
[ "$(printf '%s' "$K" | sha256sum | cut -d' ' -f1)" = "$PKEY" ] || { echo "register: check 4 failed: the private code does not match"; exit 1; }
awk -F' [|] ' -v k="$PKEY" -v n="$NAME" '$8==k && !($1==n && $NF=="pending") {f=1} END{exit f}' registry.txt || { echo "register: check 4 failed: this code is on another line"; exit 1; }
awk -F' [|] ' -v n="$NAME" -v repo="$REPO" -v c="$COMMIT" -v s="$SUM" 'BEGIN{OFS=" | "} $1==n && $NF=="pending" {$2=repo; $4=c; $5=s; $NF="ok"} {print}' registry.txt > "$T/reg.new" && cp "$T/reg.new" registry.txt
echo "pinned $NAME: $REPO@$COMMIT, tarball sha256 $SUM; all four checks of the header passed (the fifth, the content, is the sha256 above)"
