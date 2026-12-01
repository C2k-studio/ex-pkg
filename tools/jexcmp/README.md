# jexcmp

The Jex compiler under its new name: the same program as `jcmp`, with its Library. `ex install jexcmp`. The old name `jcmp` keeps working.
Source and releases of the compiler: see the Jexcmp repository.

## Install
```
ex install jexcmp
curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install.sh | sh -s jexcmp     # with curl
```

## A short lesson
1. `ex install jexcmp` installs it (the commands `jexcmp`, `jexc` and `jcmp` are the same program).
2. Save `fnv main() { jout << "hi\n"; }` as `hi.jex`.
3. `jexcmp hi.jex -o hi && ./hi` prints hi.

**License:** Mozilla Public License 2.0.
