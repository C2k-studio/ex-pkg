# fcode: the plan to fix the cursor and the scrolling (2026-12-06)

The owner's words: "the cursor is all over the place, and scrolling is not good". Measured on 2026-12-06 with a terminal of 60 x 24 (scripts in `probe/`).

## What was measured
| # | Finding | Evidence | Cause |
|---|---|---|---|
| A | **The cursor is in the wrong column after a wide letter.** | A line of 8 Japanese letters (16 columns on the screen): the cursor stands at column 8. Two emoji: 2 columns short. Thai (letters with tone marks and vowels above) is right. | `col_of`, `byte_at_col` and `draw_line` give every letter one column, except the Thai marks (0). The letters of the East Asian width (CJK, Hangul, fullwidth, emoji) are 2. Everything after a wide letter is shifted, and a tap on the text puts the cursor in the wrong place for the same reason. |
| B | **A very long line makes every key slow.** | A line of 480,000 characters: 0.8 - 1.0 s per key (Right, a letter). A file of 200,000 lines is fine (5 ms per key). | `draw_line` colours the whole line and `col_of` counts from the start of the line at every key; only the visible part is needed. |
| C | **The screen moves by one column at a time at the edge.** | A line wider than the phone (about 45 columns): every key at the right edge shifts the whole screen by one column. | `scroll_to_cursor`: `left = cc - text_cols + 1`. |
| D | The view jumps back after a swipe. | by reading: the swipe sets `free_scroll`; the first key sets it off and the view snaps to the cursor. | `fcode.jex`: `free_scroll = false` on any key. |
| E | No wrapping of long lines (a phone shows 40 - 60 columns, many lines are longer). | by reading | not built |
| F | A swipe scrolls a fixed 3 lines per event; no speed. | `fc_mouse.j`: `top -= 3` | simple |

## The plan (in this order; each step has a test that fails first)
1. **Widths (A).** One function `char_cols(String s, i64 i)` (0 for the Thai marks and the other combining marks, 2 for wide letters, 1 else; the same table as `jsh` and `less`) used by `col_of`, `byte_at_col`, `draw_line` and the mouse. Test `cursor_test.py` (from `probe/cursor_probe.py`): End on lines of Latin, Thai, Japanese, emoji, tabs: the cursor column is the real one.
2. **Long lines (B).** Draw only the visible slice (start at the letter that is at column `left`, stop at the right edge); find `left` for the cursor without scanning the whole line twice; colour only the slice (the colour state of a line is local except comments that span lines: those are kept per line already). Test: a line of 500,000 characters: a key takes less than 50 ms.
3. **The edge (C).** When the cursor leaves the screen sideways, move the view by half a screen (not one column), and keep 4 columns of margin. Test: the view does not change at each key.
4. **Scrolling (D, F).** After a swipe the view stays until the cursor is moved by a key or a tap; then the view goes to the cursor. The swipe speed decides the lines per event (3 slow, up to 12 fast). PageUp / PageDown move a screen less one line; Ctrl-Up / Ctrl-Down scroll one line without the cursor. Test with scripted mouse events.
5. **Wrapping (E).** `set wrap on|off` (settings `wrap`): on by default when the screen is under 70 columns. The cursor, Home / End (the first / the last part of the line), the mouse and the line numbers are made for a wrapped line (the number only on the first part). The biggest step; its own design note before the code.
6. **Docs and release.** README (the keys and `wrap`), CHANGELOG, `docs/GUIDE.md`, the lesson in learn; fcode 0.x release when the owner says "ปล่อย".

## Not in this plan
Bidirectional text (Arabic, Hebrew), grapheme clusters of emoji (a family emoji is several code points: it will be 2 columns per code point until a table of clusters is added).
