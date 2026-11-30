# Changelog

## 0.4.0
* **Changed:** `--own` is gone: any address may be scanned. Every run prints a warning on the error output: not for use against the law, made for learning, the maker is not involved.

## 0.3.0
* **Changed:** no limit of one address or 1024 ports any more; names are looked up (the address found must still be private, or `--own` is given).

## 0.2.0
* **Added:** `--own`: scan an address outside your network when it is a server of yours (one address, at most 1024 ports, said on the error output).

## 0.1.0
* **Added:** the first release: a TCP connect scan limited to loopback and private addresses.
