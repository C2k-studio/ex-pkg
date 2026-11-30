# Changelog

## 0.2.0
* **Added:** floating point (step E2 of design 29): the SSE/SSE2 registers xmm0-15, scalar and packed single and double arithmetic (add sub mul div sqrt min max), conversions to and from integers and between single and double, comparisons (`ucomis`/`comis`, also with NaN), moves (`movss movsd movaps movups movdqa movd movq movlps movhps`), `and/andn/or/xor` and `pxor`, `unpcklps/pd`; a test of 4 optimisation levels against `qemu-x86_64`.
* **Fixed:** the tests found no `libffi` for clang on a phone: `test.sh` now gives clang the library folder of Termux.

## 0.1.0
* **Added:** first release (step E1 of design 29): the loader of static x86_64 ELF programs, the integer core with flags, the string instructions, `cpuid`, the common Linux system calls, `--count` and `--limit`; 16 tests against `qemu-x86_64`.
* **Fixed:** none.
