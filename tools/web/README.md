# web: a page in a window

```
web localhost:8000        your own page (serve shows a folder there)
web :8080                 the same
web https://example.org   a page of the web
```
The page opens in a floating window of exshell (0.1.125 or newer): move it, size it by the four corners, `[ ]` makes it full. This program stays
open and writes what the page says in its console and its errors here; the keys `r` reload, `b` back, `f` forward, `s` stop, `q` or Esc
close the window.

* Only `http` and `https`. Plain `http` only for `localhost` and `127.0.0.1`; other pages need `https`.
* A page cannot reach your files or the program: no file access, no camera, place or microphone, no way into the app. Links such as `tel:` or
  `intent:` are not followed (`blocked:` says so).
* The page is not kept in the cache: a change of your file shows at once when you reload.

## Install
Not released yet: build it from the source (below).

## A short lesson
1. In your folder of pages: `serve &` (or in another session) then `web localhost:8000`.
2. Change the file, press `r`.
3. `console.log("hi")` in your page shows as `log: hi` in the terminal.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
