# exai changelog

## 0.2.0
* **Added:** `exai scan`: looks for faces through the camera of the phone (exshell 0.1.99 or newer), draws the boxes on the picture of the camera; `--once`, `--keep`, `--back`, `--timeout`.
* **Fixed:** a photo that the camera saved lying (EXIF orientation) was searched lying; large pictures were slow to prepare (4 s, now under 1 s).

## 0.1.0
* **Added:** the first release: `exai faces PHOTO` finds faces in a JPG or PNG on the NPU of the phone (`-o` draws the boxes, `-s 640` for small faces), `exai info`.
* **Fixed:** none.
