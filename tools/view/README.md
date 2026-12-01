# view: pictures in a window

```
view photo.jpg          that picture; n and p go through the pictures of its folder
view u:/DCIM/Camera     the pictures of a folder
view a.png b.png        these
```
Next: `n`, space, the right arrow, or a touch on the right half. Back: `p`, the left arrow, a touch on the left. End: `q`, Esc, or the cross of
the window. PNG and JPEG (not progressive JPEG, not interlaced PNG); a picture larger than 1920 x 1080 is made smaller for the window.
It needs the terminal of exshell (the app draws the picture; 0.1.112 or newer).

## Install
Not released yet: build it from the source (below).

## A short lesson
1. Take a picture with `cam`, then `view u:/Pictures`.
2. Drag a corner of the window to make it larger, push it into an edge to put it away.

## Build
```
sh build.sh            # needs the libraries deflate and png (jex install deflate png); JCMP=path chooses the compiler
sh test.sh             # needs python3 with Pillow
```
`jpeg.j` is the JPEG reader of the tool `imgj`.

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
