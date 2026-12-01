# Changelog

## 1.2.41.11
* **Fixed (please update):** a function that returned an array it had only been lent crashed (freed twice; all earlier releases).
* **Added:** `int[][]`, `String[][]`.

## 1.2.41.10
* **Fixed (a memory leak):** `T[] b = move(a);` and `int^ q = move(p);` free the memory with the new name.

## 1.2.41.9
* **Fixed (please update):** silent bugs of 1.2.41.4 - 1.2.41.8: a String pushed to an array after an `if`/`else` that sets a number could come out empty; an array element could be read wrong. `Regex` anchors and a crash.
* **Added:** `int[] a = [1, 2, 3];`, `Point p = {x: 1, y: 2};`, `fdiv`, `flt`. Faster counting loops.

## 1.2.41.8
* **Added:** `fnf` and `fnd` (functions that return float and double).
* **Changed:** the errors of a bad `for` head say how a good one looks; the help of the compiler names `jexcmp`.

## 1.2.41.5
* **Added:** none.
* **Fixed:** the compiler of Jexcmp 1.2.41.5: the optimiser could make wrong code in large functions (a crash); a brace in a text with a value could be lost.

## 1.2.41.4
See the CHANGELOG of Jcmp.

## 1.2.41.3
See the CHANGELOG of Jcmp.

## 1.2.41.2
See the CHANGELOG of Jcmp.

## 1.2.41.1
See the CHANGELOG of Jcmp.

## 1.2.41.0
See the CHANGELOG of Jcmp.

## 1.2.40.0
See the CHANGELOG of Jcmp.

## 1.2.39.0
See the CHANGELOG of Jcmp.

## 1.2.38.0
See the CHANGELOG of Jcmp.

## 1.2.37.0
See the CHANGELOG of Jcmp.

## 1.2.36.0
See the CHANGELOG of Jcmp.

## 1.2.35.0
See the CHANGELOG of Jcmp.

## 1.2.34.0
See the CHANGELOG of Jcmp.

## 1.2.33.0
See the CHANGELOG of Jcmp.

## 1.2.32.0
See the CHANGELOG of Jcmp.

## 1.2.31.0
See the CHANGELOG of Jcmp.

## 1.2.30.0
See the CHANGELOG of Jcmp.

## 1.2.29.0
See the CHANGELOG of Jcmp.

## 1.2.28.0
See the CHANGELOG of Jcmp.

## 1.2.27.0
See the CHANGELOG of Jcmp.

## 1.2.13.0
See the CHANGELOG of Jcmp.

## 1.2.12.0
See the CHANGELOG of Jcmp.

## 1.2.11.0
See the CHANGELOG of Jcmp.

## 1.2.10.0
See the CHANGELOG of Jcmp.

## 1.2.8.0
See the CHANGELOG of Jcmp.

## 1.2.7.0
See the CHANGELOG of Jcmp.

## 1.2.6.0
See the CHANGELOG of Jcmp.

## 1.2.5.0
See the CHANGELOG of Jcmp.

## 1.2.4.0
See the CHANGELOG of Jcmp.

## 1.2.3.0
See the CHANGELOG of Jcmp.

## 1.2.2.0
See the CHANGELOG of Jcmp.

## 1.2.1.0
See the CHANGELOG of Jcmp.

## 1.2.0.0
* **Added (the compiler):** inheritance (`struct Dog : Animal`, `virtual` / `override`), `-dyn` dynamic executables (native GPU: OpenGL ES, Vulkan), `-j N` many cores and `-progress FILE`, `Fs::read.text / bytes / lines`, `Cpu::inst` with `s0 d0 w0 v0` register names, the loop rotation pass (`-norot` switches it off).
* **Fixed:** a `bool` field of a struct used 8 bytes instead of 1.
* **Why this release of the tool:** the tools makej, mujic, neuron, jamanager and jash need jcmp 1.2.0.0 or newer (the escape `\e`, `Fs::read_bytes`, `Option`/`switch` forms). The tool had stayed at 1.0.0.0 and many phones still have jcmp 0.9.x, which fails with "unknown escape sequence". `jget tool jcmp` now installs 1.2.0.0 with its Library.

## 1.0.0.0
* The compiler 1.0.0.0 and its library as a tool.

## Unreleased
* Brings the coderin extension `jcmp` (snippets, words, commands for J2K) in coderin-extensions/.
