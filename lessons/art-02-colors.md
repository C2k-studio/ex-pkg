# Art 02: colours (the palette)

A pixel is three numbers: red, green, blue, each 0 to 255. `(0,0,0)` is black, `(255,255,255)` is white.

Few colours look better than many. Pixel artists keep a **palette**: 8 to 16 colours for the whole game. Every picture uses only those.

## A start palette for a village (try it, change it)
| name | red green blue | use |
|---|---|---|
| grass | 96 160 72 | ground |
| dark grass | 64 120 56 | shade |
| earth | 140 100 64 | paths, fields |
| roof | 168 72 56 | houses |
| wall | 232 216 184 | house walls |
| water | 80 136 200 | pond |
| ink | 32 28 40 | outlines |
| sky | 176 208 232 | day sky |

## Rules of thumb
* Light on top-left, shade on bottom-right. Make a shade colour a little darker and a little bluer, not just darker.
* Do not use pure black for outlines; use a dark colour of your palette (`ink`).
* Same colour, same meaning: all water is one blue.

## Try
1. In `imgj` or a paint tool, draw a 16x16 tree with only 4 colours of the table.
2. Draw the same tree at night: change only the palette, not the shapes.
Next: `art-03-tile.md` (a tile that repeats without a seam).
