# Game 01: walk on a map and take a coin

Save as `walk.jex`. Run: `jexcmp walk.jex -o walk && ./walk` (type a letter, then Enter).

```
i64 main() {
    i64 x = 2;                            // where the player is: column
    i64 y = 1;                            // and row
    i64 coins = 0;
    String cmd = "";
    while true {                          // THE LOOP: a game repeats until you quit
        for row in 0..4 {                 // DRAW: 4 rows
            String line = "";
            for col in 0..8 {             // 8 columns
                if col == x && row == y { line = line + "@"; }          // the player
                else if col == 6 && row == 2 { line = line + "$"; }     // the coin
                else { line = line + "."; }                             // the ground
            }
            jout << line << "\n";
        }
        jout << "coins: " << coins << "   move (a s d w, q = quit): ";
        jin >> cmd;                       // INPUT: wait for a word
        if cmd == "q" { break; }          // leave the loop
        if cmd == "a" && x > 0 { x -= 1; }    // UPDATE: left, but not out of the map
        if cmd == "d" && x < 7 { x += 1; }
        if cmd == "w" && y > 0 { y -= 1; }
        if cmd == "s" && y < 3 { y += 1; }
        if x == 6 && y == 2 { coins += 1; jout << "you got a coin!\n"; x = 0; y = 0; }
    }
    jout << "bye\n";
    return 0;
}
```

## The three parts of every game (it is the same in a big game)
1. **Draw** the world from the numbers (`x`, `y`, `coins`).
2. **Input**: ask what the player wants (`jin >> cmd`).
3. **Update**: change the numbers by the rules (move, take the coin). Then back to 1.

## English words
loop (วนซ้ำ), draw (วาด), input (รับค่า), update (ปรับ), player, coin, map, quit (ออก)

## Try (change one thing)
1. Move the coin: change `col == 6 && row == 2` in the code AND in the `if` at the bottom (they must be the same place: why?).
2. Make the map 12 columns wide (what else must change? `x < 7`).
3. Add a second coin kind `*` worth 5.
4. Make a wall `#` at column 4 row 1 that the player cannot enter. (hint: move only if the new place is not the wall)
