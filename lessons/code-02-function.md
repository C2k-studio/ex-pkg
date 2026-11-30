# Code 02: a piece of code with a name (a function)

```
i64 double_it(i64 n) {                // a function: takes a number, gives a number back
    return n * 2;
}

void say(String who, i64 gold) {      // void: gives nothing back, only does something
    jout << who << " has " << gold << " coins\n";
}

i64 main() {
    i64 gold = 5;
    gold = double_it(gold);           // call it: gold is now 10
    say("farmer", gold);
    return 0;
}
```
Save as `fn.jex`, run `jexcmp fn.jex -o fn && ./fn`.

## What each part is
* A **function** is a recipe with a name. You write it once, then call it many times: `harvest()`, `draw_tree()`.
* `(i64 n)` is what it takes in (the **parameter**). `return n * 2;` is what it gives back.
* `void` means "gives nothing back". The short form `fnv say(...)` means the same.
* A big game is many small functions. Small and named is easy to read and to fix.

## Try
1. Write `i64 add(i64 a, i64 b)` and print `add(3, 4)`.
2. Write `void greet(String name)` that prints `hello, ` and the name.
3. Make `harvest(i64 field)` that gives back `field * 3` coins.
Next: `code-03-list.md` (many things: a list of crops).
