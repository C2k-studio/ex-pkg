# Changelog

## 0.1.3
* fixed: a lone Esc was held until the next key arrived (it looked like the start of a size message); after 40 ms it goes to the program as a key

## 0.1.2
* fixed: a size change (zoom) arriving while typing could leak into the program as keys and make nano close; the size message is now kept across reads and the two directions use separate buffers

## 0.1.1
* --help and -V work (the standard of the tools: docs/STANDARD.md)

## 0.1.0
* First release.
