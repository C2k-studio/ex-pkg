# airc

A small kit to test the safety of a network or a web server **you own, or have written permission to test**. Replaces `netscan` (it still works for a
while, but says to use `airc scan` instead).

```
airc scan HOST                  which TCP ports answer (the old netscan)
airc scan HOST -p 22,80,8000-8100
airc scan 192.168.1.5 --top 20 -v -t 500
airc vuln URL                   a short, plain check of a web server: plain http, missing security headers, the Server header
airc sim HOST PORT               a safe load test: many connections at once, a report of accepted/refused/no-answer
```

* **`airc scan`** is `netscan` under a new name, with the same options (`-p`, `--top N`, `-t MS`, `--threads N`, `-v`, `-o FILE`, `--json`,
  `--service`/`--no-service`, `--interface`). On `127.0.0.1` an open port also says when it is "a program on this device" — the system does not
  let a program read *which* program without root, so that is as far as it goes.
* **`airc vuln`** fetches one page and looks for a short list of plain things: the page served over plain `http`, no `Strict-Transport-Security`,
  no `Content-Security-Policy`, no `X-Frame-Options`, no `X-Content-Type-Options`, and whether the `Server` header gives away the software. This
  is not a full security test, only a first look.
* **`airc sim`** opens many connections to one host and port at once and reports how many were accepted, refused, or never answered — a safe way
  to see whether your own server copes with load, or whether its rate limiting works. **It refuses any address that is not loopback or private**
  (`127.*`, `10.*`, `172.16–31.*`, `192.168.*`, `169.254.*`); this keeps it a tool for testing your own machine, never someone else's server.

**Made for learning and for testing what you own or have permission to test.** Every run of `scan` and `sim` prints a warning. Whatever you do
with this is yours alone; the maker is not involved. Nothing here cracks a password, floods a network, or hides who is doing it.

```
sh build.sh      # JCMP=path chooses the compiler
sh test.sh       # needs python3
```

**Licence:** Mozilla Public License 2.0 (`LICENSE` in this folder).

## Install
```
ex install airc
curl -fsSL https://raw.githubusercontent.com/J2k-studio/ex-pkg/main/install.sh | sh -s airc     # with curl
```

## A short lesson
1. `airc scan 127.0.0.1` shows which ports are open on your own phone.
2. `airc vuln https://example.org` shows a short list of missing security headers.
3. Start a server of your own on a private address, then `airc sim 127.0.0.1 8080 -n 200` to see how it copes.
