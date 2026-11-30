# nano: the familiar name

Opens [fcode](../fcode/README.md), our own editor, so that habits and scripts that type `nano` still work.

```
nano FILE
```

## Install
```
ex install nano
curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install.sh | sh -s nano     # with curl
```

## A short lesson
1. `nano notes.txt` opens it in fcode.

## Build
```
sh build.sh            # needs fcode installed to actually edit; JCMP=path chooses the compiler
sh test.sh
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
