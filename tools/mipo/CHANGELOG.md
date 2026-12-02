# mipo changelog

## 0.2.0 (not released)
* **Added:** `forget` (the web window forgets the logins and the data of the sites; the app keeps a login between the openings).
* **Added:** `download` (jurl), `ip` and `route` (ifconfig, route of jbox), `ssh` and `scp` (dropbear): mipo hands over to the tools, the words go as they are.

## 0.1.0
* **Added:** the first version: `open` (the web window of exshell), `get`, `post`, `inspect`, `scan`, `serve` (the tool serve is folded into it; words in any order: `mipo learn.html 127.0.0.1 8080`), and `dns`, `ports`, `tcp` that hand over to dig, netscan and nc. It takes the place of jrawser, serve and the first `web`.
