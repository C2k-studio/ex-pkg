# Art 03: animation (pictures that change, and the code that shows them)

An animation is a few pictures (**frames**) shown one after the other. A walk of a small game character needs only 4.

Here a frame is a picture of letters, 8 wide and 8 tall. Each letter is one pixel: `.` nothing, `k` hair, `s` skin, `b` shirt, `d` trousers.

```
#import <stdlib>
using stdlib;

String pixel(char c) {                 // the colour of one pixel: two spaces with a coloured background
    String e = "";
    e.push((char)27);                  // the Esc character starts a colour command
    if c == 'k' { return e + "[48;2;40;30;30m  " + e + "[0m"; }
    if c == 's' { return e + "[48;2;232;184;144m  " + e + "[0m"; }
    if c == 'b' { return e + "[48;2;72;120;184m  " + e + "[0m"; }
    if c == 'd' { return e + "[48;2;96;72;56m  " + e + "[0m"; }
    return "  ";
}

void draw(String frame) {              // a frame is 64 letters: 8 rows of 8
    for y in 0..8 {
        String line = "";
        for x in 0..8 { line = line + pixel(frame[y * 8 + x]); }
        jout << line << "\n";
    }
}

i64 main() {
    String stand = "";
    stand += "..kkkk..";
    stand += "..ssss..";
    stand += "..ssss..";
    stand += "..bbbb..";
    stand += ".sbbbbs.";
    stand += "..bbbb..";
    stand += "..d..d..";
    stand += "..d..d..";
    String step = "";
    step += "..kkkk..";
    step += "..ssss..";
    step += "..ssss..";
    step += "..bbbb..";
    step += ".sbbbbs.";
    step += "..bbbb..";
    step += "..dd.d..";
    step += ".d....d.";
    String clear = "";
    clear.push((char)27);
    for t in 0..12 {
        jout << clear << "[2J" << clear << "[H";       // wipe the screen, cursor to the top
        if t % 2 == 0 { draw(stand); } else { draw(step); }
        Time::sleep_ms(250);                           // 4 pictures a second
    }
    return 0;
}
```
Save as `walk_anim.jex`, run `jexcmp walk_anim.jex -o walk_anim && ./walk_anim`.

## What to learn
* `t % 2` gives 0, 1, 0, 1 ...: it picks the frame. With 4 frames it is `t % 4`.
* `sleep_ms(250)` is the speed. A smaller number is faster.
* The picture is **data** (letters, one row to a line, so you can see it); the code only shows it. Change the letters and the art changes.

## The 4 frames of a walk (the order every game uses)
1. **contact**: legs apart, one foot in front
2. **passing**: legs together, the body 1 pixel higher
3. **contact** with the other foot in front
4. **passing** again

## Try
1. Change the shirt colour (the three numbers are red, green, blue).
2. Add the frame "passing" with the whole body moved 1 row up, and use `t % 4`.
3. Draw your own 8x8 chicken, 2 frames.
Next: `art-04-light.md` (one light, three tones).
