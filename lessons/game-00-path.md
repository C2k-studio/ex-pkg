# Game 00: the way to learn to make your game

Your plan (`wgdd.md`) is a side-view life game in a Chinese village. Learn it in small pieces. **Start in the terminal:** the world is numbers, the input is keys, the loop runs again and again, and drawing is letters. Later only the drawing changes to pictures.

## What to learn, in order

| Stage | Code | Game idea | Art / English | Lessons |
|---|---|---|---|---|
| 1. Basics | variables, if, loop, function, list, struct | move, walls, a coin | words for doing; pixels, colours | code-01..03, game-01, en-01, en-02, art-01, art-02 |
| 2. A world | text map, files | time and day, tiles, keys | places and things | game-02-time, game-03-grid, game-04-keys |
| 3. Farm | states of a thing (seed, growing, ready) | plant, water, harvest, bag, shop | seasons; draw a plant in 4 stages | next |
| 4. Save | text files | save and load a day | | library `savedata` |
| 5. People | lists of data, text | a villager with a daily plan, talking with choices | polite talk; draw a person, walk in 4 pictures | libraries `dialog`, `astar` |
| 6. Pictures | sprites, camera, smooth movement | side view, gravity, jump, layers behind | tiles that repeat, light and shade | `jene`, `<gamelib>` |
| 7. Nature | random numbers with rules | weather, fishing, gathering, animals that run away | animals, water, rain | libraries `noise`, `timer` |
| 8. Finish the first small version | cleaning, testing | the MVP of your plan | sound and music | |

Rules that help: read the code, run it, change one thing, then write your own small piece from an empty file. Finish a small thing before starting a big one. Eric Barone also started small and wrote everything himself.
