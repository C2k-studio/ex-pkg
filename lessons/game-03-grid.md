# Game 03: a map made of tiles (print it in the terminal)

A 2D village is a grid. Each square is a **tile**: grass, path, water, wall. We keep the grid as one list of numbers.

```
i64 W = 12;
i64 H = 6;

String tile_char(i64 t) {
    if t == 1 { return "~"; }          // 1 = water
    if t == 2 { return "#"; }          // 2 = wall
    return ".";                        // 0 = grass
}

i64 main() {
    i64[] map = arr(W * H);
    for i in 0..W * H { map.push(0); }
    for x in 0..W { map[x] = 2; map[(H - 1) * W + x] = 2; }       // a wall on the top and the bottom rows
    for y in 2..4 { for x in 5..8 { map[y * W + x] = 1; } }      // a pond
    for y in 0..H {
        String line = "";
        for x in 0..W { line = line + tile_char(map[y * W + x]); }
        jout << line << "\n";
    }
    return 0;
}
```
Row `y`, column `x` lives at place `y * W + x` in the one list. That formula is in every tile game.

## Try
1. Add a path (tile 3, `=`) from the left to the pond.
2. Put the player `@` at x=1,y=1 and print it on top of the map.
Next: `game-04-keys.md` (move with the keyboard).
