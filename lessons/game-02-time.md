# Game 02: time passes (a day clock, in the terminal)

The game keeps a number: the minute of the day. Every turn adds some. When it passes 24 hours, a new day starts.

```
i64 main() {
    i64 day = 1;
    i64 minute = 6 * 60;               // 06:00
    for tick in 0..200 {
        minute += 10;                  // each tick = 10 minutes
        if minute >= 24 * 60 { minute = 0; day += 1; jout << "--- a new day: " << day << " ---\n"; }
        if minute % 180 == 0 {         // every 3 hours: say the time
            i64 h = minute / 60;
            jout << "day " << day << ", " << h << ":00\n";
        }
    }
    return 0;
}
```
`%` is the rest of a division: `minute % 180 == 0` is true every 180 minutes.

## What to learn
* Time in a game is just a number that grows. Crops, shops and the night all read it.
* One loop turn = one **tick**. Your real game will make a tick 60 times a second; the day length is a number you choose.

## Try
1. Make night (after 20:00) print "dark". Make morning (06:00) print "rooster".
2. Add `i64 season = (day / 28) % 4;` and print the season's name.
Next: `game-03-grid.md` (a map of tiles).
