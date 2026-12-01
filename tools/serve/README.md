# serve: show a folder to a web browser

```
serve                 this folder at http://localhost:8000/
serve site -p 8080    that folder, another port (-p 0: any free one)
serve --lan           other devices of the network reach it too
```
A folder shows its `index.html`, else the list of its files. Only this device reaches it unless `--lan` is given (then every file of the folder
can be read by the others). Nothing outside the folder is given out, also not through a link. GET and HEAD only; for trying your own pages,
not a server for the internet. Ctrl-C ends it.

## Install
Not released yet: build it from the source (below).

## A short lesson
1. In a folder with your pages: `serve`.
2. Open `http://localhost:8000/` in the browser of the phone.
3. Change a file and load the page again: nothing is kept by the browser.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
