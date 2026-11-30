# Code 03: many things (a list and a struct)

```
struct Crop {                          // your own kind of thing: a name and some fields
    String name;
    i64 days;                          // days until ready
    i64 price;
}

i64 main() {
    Crop[] crops = arr(4);             // a list that can grow (arr(4) = room for 4 to start)
    Crop a; a.name = "turnip";  a.days = 4; a.price = 35;
    Crop b; b.name = "potato";  b.days = 6; b.price = 80;
    crops.push(a);                     // push = add at the end
    crops.push(b);
    for i in 0..crops.len {            // .len is how many are in the list
        Crop c = crops[i];
        jout << c.name << ": ready in " << c.days << " days, sells for " << c.price << "\n";
    }
    return 0;
}
```
Save as `crops.jex`, run it like before.

## What each part is
* A **struct** groups the facts of one thing (a crop, a villager, an item).
* A **list** (array) holds many of the same kind. `crops[0]` is the first one (we count from 0).
* In your game: a list of crops, a list of villagers, a list of items in the bag.

## Try
1. Add a third crop. Print how much all of them sell for together (a total).
2. Print only the crops that are ready in 5 days or less (use `if`).
Next: `game-02-time.md` (a day passes).
