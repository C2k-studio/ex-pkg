# drago changelog

## 0.2.0
* **Added:** `sections`, `segments` and `symbols` (ELF64; sections also for PE), `strings`, `find` (hex bytes or `s:text`), `patch` (changes bytes at an offset: `-o` writes a copy, `-y` changes the file and keeps the old as `FILE.bak`; it refuses to do either silently), `unhex` (the bytes of a hex text, also the output of `drago hex`).
* **Fixed:** `drago hex FILE` printed "hex needs a file" (the file word was never read), and printed an empty last line.

## 0.1.0
* **Added:** the first stage: hex dump and a guess of the kind of file (ELF, PE, JPEG, PNG, zip, script and others), the size, and basic ELF/PE header fields.
* **Fixed:** none.
