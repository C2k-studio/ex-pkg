# Game 04: move with the keyboard

`Input::key()` waits for one key (no Enter needed) and gives its number. Letters are their code (`'a'` is 97). `q` quits.

```
#import <stdlib>
using stdlib;                          // Input comes from the library stdlib (jout does not need it)

i64 main() {
    i64 x = 5;
    i64 y = 3;
    while true {
        String line = "";
        for col in 0..12 { if col == x { line = line + "@"; } else { line = line + "."; } }
        jout << "y=" << y << " " << line << "\n";
        i64 k = Input::key();
        if k == 'q' { break; }
        if k == 'a' && x > 0 { x -= 1; }
        if k == 'd' && x < 11 { x += 1; }
        if k == 'w' && y > 0 { y -= 1; }
        if k == 's' && y < 5 { y += 1; }
    }
    return 0;
}
```
Run it in a terminal: `a` left, `d` right, `w` up, `s` down.

## What to learn
* A game loop is: **read a key, change the numbers, draw, repeat.**
* The `&& x > 0` is the wall: the player cannot leave the map. Every rule of a game is an `if`.

## Try
1. Draw the map from `game-03-grid.md` and stop the player from walking into water (`~`).
2. Count the steps and show them.
Next: your own game plan, `/sdcard/Download/wgdd.md`: pick MVP item 1 and write it with these pieces.
