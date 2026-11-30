# xxd

A hex dump of a file (or of the standard input) and the way back, in the format of the usual `xxd`.

```
xxd FILE            00000000: 4865 6c6c 6f2c ...  Hello,
xxd -p FILE         plain hex
xxd -r FILE         dump (or plain hex) back to bytes on the standard output
xxd -l N -s N -c N  only N bytes, start at N, N bytes in a line
xxd -u              capital letters
```
License: MPL-2.0.
