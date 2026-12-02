# files changelog

## 0.1.0
* **New tool:** a few things cp/mv/rm (in jsh) do not.
  * `files ls` / `files du` — a listing with human-readable sizes (folders too, added up).
  * `files trash` / `files restore` / `files empty-trash` — delete by moving to `~/.trash` so it can be undone.
  * `files dup` — files in a folder that are exact copies of one another (by content, not by name).
