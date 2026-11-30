# Code 01: a thing that moves (read it line by line)

```
i64 main() {
    i64 x = 0;                        // x is the place of the player: a whole number
    String name = "farmer";           // a text
    for step in 0..5 {                // do the block 5 times: step is 0, 1, 2, 3, 4
        x += 2;                       // move 2 to the right
        jout << name << " is at " << x << "\n";   // write a line
    }
    if x > 6 { jout << "far from home\n"; } else { jout << "near home\n"; }
    return 0;
}
```
Save as `walk.jex`, run `jexcmp walk.jex -o walk && ./walk`.

## What each part is
* `i64 x = 0;` a **variable**: a box with a name, holding a number. `i64` is its type (a whole number).
* `for step in 0..5 { }` a **loop**: repeat. A game is one big loop: read the keys, move, draw, again (60 times a second).
* `if ... { } else { }` a **decision**: the game asks questions all the time (is there a wall? is it night?).
* `jout << ...` write to the screen. No import is needed.

## Try (change one thing, run, see)
1. Change `x += 2` to `x += 3`. What is printed?
2. Make the loop run 10 times. When does "far from home" appear?
3. Add `String season = "spring";` and print it in the line.
Next: `code-02-function.md` (a piece of code with a name, like `harvest`).
