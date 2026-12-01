# mipo: the net side (the web and the servers)

Mipo (มิโปะ) is a character of this project that works on the net side ([who is Mipo](../../docs/MIPO.md)); this tool is Mipo's work.

```
mipo open localhost:8000       a page in the web window of exshell; its console comes here
mipo get https://example.org   the answer of a server (-i: the head too, -H "Name: v", --no-follow)
mipo post URL 'a=1&b=2'        send data (DATA, or @FILE; --json)
mipo inspect URL               the way (redirects), the headers, the title, the links, forms and scripts
mipo scan URL                  a check of a site of yours (--strict: exit 1 when there is a warning)
mipo dns NAME                  the addresses of a name   (the tool dig)
mipo ports HOST                open ports                (the tool netscan, with its own care)
mipo tcp HOST PORT             talk to a port            (the tool nc)
```
**scan** looks at one page and its links: the headers that guard a page (Content-Security-Policy, X-Content-Type-Options, framing,
Referrer-Policy, Permissions-Policy, Strict-Transport-Security), what the server tells about itself, the flags of cookies (Secure, HttpOnly,
SameSite), CORS with credentials, mixed content, links on the same site that do not answer (at most 30, one after the other, GET only),
`robots.txt` and `/.well-known/security.txt`. It guesses no passwords and sends no load. Use it for sites and machines that are yours or
that you may test.

In the web window (`open`): `r` reload, `b` back, `f` forward, `s` stop, `q` or Esc close; only `http` and `https`, plain `http` only for
`localhost`; the page gets no files, no camera and no way into the app. `dns`, `ports` and `tcp` need the tools `dig`, `netscan` and `nc`
(`ex install dig netscan nc`).

## Install
Not released yet: build it from the source (below). It takes the place of `jrawser` (the browser of the old Jaric app) and of the first `web`.

## A short lesson
1. In your folder of pages: `serve` (in another session), then `mipo open localhost:8000`.
2. `mipo inspect localhost:8000` shows what the server sent; `mipo scan localhost:8000` says what is missing.
3. `mipo post localhost:8000/api '{"a":1}' --json` sends data.

## Build
```
sh build.sh            # JCMP=path chooses the compiler
sh test.sh             # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).
