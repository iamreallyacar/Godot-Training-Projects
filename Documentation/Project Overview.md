# Project Overview

- **Title:** undecided
- **Engine:** Godot 4.7.2, Compatibility renderer
- **Genre:** turn-based sandbox RPG with base building and roguelike elements

## Resolution

- Screen: 1280 x 720
- Tiles: 48 x 48
- Character sprite: 32 x 48
- Character portrait: 240 x 320

## Inspiration

A hobby project heavily inspired by Elin and Amazing Cultivation Simulator. It borrows a lot from Elin, but tries to fix some of its problems and cut some of its complexity to keep development manageable.

## Problems with Elin

1. **No multiplayer.** Here, time only moves when a player acts, and an idle player waits while others act. See [[World#Turn System]].
2. **The isometric view makes WASD and arrow keys awkward.** Here, the map is a straight square grid. See [[World#Maps]].
3. **Sprites don't match portraits, which breaks immersion.** Here, sprite parts map to portrait parts. See [[Characters#Appearance]].
4. **Buildings only have one floor.** Here, ladders add more floors. See [[Settlement#Ladders]].
5. **Riding and hosting (symbiosis) replace team strategy and add complexity.** Not included.

## Complexity to Cut

1. **Directional player sprites add little.** Humanoids always face forward; non-humanoids face left or right. See [[Characters#Appearance]].
2. **Each attribute affects many stats.** Here, each stat does one thing, e.g. Atk only affects physical damage. See [[Characters#Stats]].
3. **Players and NPCs gain feats differently.** Here, both share one progression system, and NPCs get another advantage so recruiting is worthwhile. See [[Characters#Character Basics]].

## Documentation

- [[Progress]]: what's implemented and what's left
- [[Inbox]]: dump new ideas here
- [[Task List]]: to-do and completed work
- Feature files in `Features/` use `- idea` → `- [ ] requirement` → `- [x] implemented`
