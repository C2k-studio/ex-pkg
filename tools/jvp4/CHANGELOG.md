# jvp4 changelog

## 0.2.1
* **Changed:** system calls are made by name (`Sys::tty_get`, `Sys::read_at` ...) instead of by number.
* **Changed:** the old `str(x)` is `stg(x)` in the source (`str` stops working in jexcmp 1.2.42.0).

## 0.2.0
* **Added:** `jvp4 play FILE` in exshell: a film or a song in a floating window (with the player of Android until our own decoders are made); `jvp4 pause | resume | stop`.

## 0.1.0
* `jvp4 info FILE`: the container (mp4 / mov; mkv and avi are named), the length, every track: codec, size, frames, sound format. The reader of the boxes is made of J2K only.
