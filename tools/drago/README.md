# drago

A tool to look inside binary files, made here step by step (stage 0.2). It reads files and never runs them; the only command that writes is `patch`, and it never writes without `-o` or `-y`.

```
drago info FILE          kind, size, header (ELF, PE)
drago hex FILE [-s AT] [-n N]
drago sections FILE      ELF, PE
drago segments FILE      ELF
drago symbols FILE       ELF
drago strings FILE [-n MIN]
drago find FILE 7f454c46          hex bytes
drago find FILE s:text            text
drago patch FILE 0x10 "de ad be ef" -o copy     change bytes (a copy), or -y (FILE.bak keeps the old)
drago unhex dump.txt out.bin      the bytes of a hex text (also the text of drago hex)
```

Next stages (the plan): ARM64 and x86-64 disassembler, functions and the flow of a program, a debugger on top of the emulator jx86, an interactive hex editor. For files you own or may study. License: MPL-2.0.

## Install
```
ex install drago
curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install.sh | sh -s drago     # with curl
```

## A short lesson
1. `drago info FILE` says what a file is.
2. `drago hex FILE -n 64` shows the first 64 bytes.
3. `drago strings FILE` shows the texts inside it.
