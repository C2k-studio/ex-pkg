# mipo: the net side (the web and the servers)

Mipo (มิโปะ) is a character of this project that works on the net side ([who is Mipo](../../docs/MIPO.md)); this tool is Mipo's work. The words after `mipo` follow the [central standard](../../docs/STANDARD.md): a file or folder is shown, a number alone is a port, `localhost` or four numbers are an address, a web address is a page.

```
mipo open localhost:8000       a page in the web window of exshell; its console comes here
mipo open quiz.html            a file or a folder: served here while the window is open
mipo get URL --log FILE        the same, and a line of JSON in FILE for each request (MIPO_LOG=FILE; -v says them too)
mipo log [-n N] | log clear    read the log, empty it
mipo forget                    forget the logins of the web window
mipo get https://example.org   the answer of a server (-i: the head too, -H "Name: v", --no-follow)
mipo post URL 'a=1&b=2'        send data (DATA, or @FILE; --json)
mipo inspect URL               the way (redirects), the headers, the title, the links, forms and scripts
mipo scan URL                  a check of a site of yours (--strict: exit 1 when there is a warning)
mipo serve [FOLDER|FILE] [HOST] [PORT]   show a folder or a file to a web browser (it was the tool serve)
mipo learn.html 127.0.0.1 8080           the same without the word serve
mipo download URL              save a file               (the tool jurl)
mipo ip | route                the addresses and routes of this device (ifconfig, route)
mipo ssh ... | scp ...         a shell on another machine, copy files (the package dropbear)
mipo dns NAME                  the addresses of a name   (the tool dig)
mipo ports HOST                open ports                (the tool netscan, with its own care)
mipo tcp HOST PORT             talk to a port            (the tool nc)
```
**serve** gives a folder (or the folder of a file) over HTTP, GET and HEAD only; only this device reaches it unless `--lan` or another address is given, and nothing outside the folder is given out, also not through a link.

**scan** looks at one page and its links: the headers that guard a page (Content-Security-Policy, X-Content-Type-Options, framing,
Referrer-Policy, Permissions-Policy, Strict-Transport-Security), what the server tells about itself, the flags of cookies (Secure, HttpOnly,
SameSite), CORS with credentials, mixed content, links on the same site that do not answer (at most 30, one after the other, GET only),
`robots.txt` and `/.well-known/security.txt`. It guesses no passwords and sends no load. Use it for sites and machines that are yours or
that you may test.

In the web window (`open`): `r` reload, `b` back, `f` forward, `s` stop, `q` or Esc close; only `http` and `https`, plain `http` only for
`localhost`; the page gets no files, no camera and no way into the app. `dns`, `ports` and `tcp` need the tools `dig`, `netscan` and `nc`
(`ex install dig netscan nc`).

**The log** is a record of what mipo did, like a capture of its own traffic: one line of JSON for each request (`{"t":"2026-12-02T01:23:45Z","kind":"http","method":"GET","url":"...","status":200,"bytes":7,"ms":12,"error":""}`). With `mipo open ADDRESS -v --log FILE` the requests that the page makes itself (scripts, pictures, calls, in the window of the app) and its console go in too (`"kind":"page"`, `"kind":"console"`). It does not capture the traffic of other programs. It is off unless `--log` or `MIPO_LOG` asks for it, because addresses can hold secrets.

## Install
```
ex install mipo
curl -fsSL https://raw.githubusercontent.com/C2k-studio/ex-pkg/main/install.sh | sh -s mipo     # with curl 
```
Both check the SHA-256 of the file before anything is installed. Update later with the same command. It takes the place of `jrawser` and `serve`. The web window (`mipo open`) needs the newer exshell (0.1.128 or newer, not released yet).

## A short lesson
1. In your folder of pages: `mipo serve` (in another session), then `mipo open localhost:8000`.
2. `mipo inspect localhost:8000` shows what the server sent; `mipo scan localhost:8000` says what is missing.
3. `mipo post localhost:8000/api '{"a":1}' --json` sends data.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
