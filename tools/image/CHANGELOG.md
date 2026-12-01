# image changelog

## 0.3.0 (not released; it takes the place of imgj 0.2.1 and of the first `view`)
* **Changed:** the tool is called `image` (it was `imgj`); the commands are the same.
* **Added:** `image FILE | FOLDER` (also `image view`) shows PNG and JPEG pictures in the window of exshell: next, back, end by keys or touch.
* **Added:** PDF (a page at a time), GIF, BMP, WebP, HEIF and the PNG and JPEG that the tool cannot read, through the decoders of the app (`img;decode` message).

## 0.2.1
* **Added:** none.
* **Fixed:** reading a JPEG picture crashed (built without the compiler's optimiser until the compiler is fixed).

## 0.2.0
* **Added:** `image scan FILE`: reads the QR code in a PNG or JPEG picture and prints its text (the library `qr` is in the program: all versions, error correction, turned codes).
* **Fixed:** none.

## 0.1.0
* **Added:** `info`, `convert`, `cut` (background flood-fill with a soft edge, trim), `scale`, `meter`, `slice`, `normal` and `credit`; a reader for JPEG (baseline, extended sequential, grey and colour, chroma subsampling with a linear mix, restart markers) and PNG; a writer of PNG with alpha.
* **Fixed:** none (first release). Not yet: progressive JPEG.
