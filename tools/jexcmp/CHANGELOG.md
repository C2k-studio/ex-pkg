# Changelog

The versions of jexcmp are the versions of the compiler: the details are in the CHANGELOG of the Jexcmp repository.

## 1.2.42.0
* **Removed:** `str(x)` (write `stg(x)`). **Added:** the words of the machine (`OPEN_WRITE`, `SIG_TERM`, `ERR_NOENT` ...), plain names in `Sys`, `Term::raw_*`, the glossary and the learn hub. Details: the CHANGELOG of the Jexcmp repository.

## 1.2.41.14
* **Added:** a list after `return`: `return [a, b];`.

## 1.2.41.13
* **Fixed:** an imported file with a value in a text near its end did not compile; a `local` name took its word for the whole program.
* **Changed:** `jexcmp -update` works with `jurl`.

## 1.2.41.12
* **Changed:** the compiler is `jexcmp` in every message; sources are `.jex`; a missing library says `jex install NAME`.
* **Fixed:** the "library folder not found" message says what to do.

## 1.2.41.11
* **Fixed (please update):** a function that returned an array it had only been lent crashed (freed twice; all earlier releases).
* **Added:** `int[][]`, `String[][]`.

## 1.2.41.10
* **Updated (2026-12-01, same release):** the fcode extension of Jex: new snippets, words and run commands (use with fcode 0.9.0).
* **Fixed (a memory leak):** `T[] b = move(a);` and `int^ q = move(p);` free the memory with the new name.

## 1.2.41.9
* **Fixed (please update):** silent bugs of 1.2.41.4 - 1.2.41.8: a String pushed to an array after an `if`/`else` that sets a number could come out empty; an array element could be read wrong. `Regex` anchors and a crash.
* **Added:** `int[] a = [1, 2, 3];`, `Point p = {x: 1, y: 2};`, `fdiv`, `flt`. Faster counting loops.

## 1.2.41.8
* **Added:** `fnf` and `fnd`; the errors of a bad `for` head say how a good one looks.
