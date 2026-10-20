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

1. **No multiplayer.** Here, time only moves when a player acts, and an idle player waits while others act. See [[Features/World#Turn System|Turn System]].
2. **The isometric view makes WASD and arrow keys awkward.** Here, the map is a straight square grid. See [[Features/World#Maps|Maps]].
3. **Sprites don't match portraits, which breaks immersion.** Here, sprite parts map to portrait parts. See [[Features/Characters#Appearance|Appearance]].
4. **Buildings only have one floor.** Here, ladders add more floors. See [[Features/Settlement#Ladders|Ladders]].
5. **Riding and hosting (symbiosis) replace team strategy and add complexity.** Not included.

## Complexity to Cut

1. **Directional player sprites add little.** Humanoids always face forward; non-humanoids face left or right. See [[Features/Characters#Appearance|Appearance]].
2. **Each attribute affects many stats.** Here, each stat does one thing, e.g. Atk only affects physical damage. See [[Features/Characters#Stats|Stats]].
3. **Players and NPCs gain feats differently.** Here, both share one progression system, and NPCs get another advantage so recruiting is worthwhile. See [[Features/Characters#Character Basics|Character Basics]].

## Documentation

- `Features/`: what the player experiences, as tagged bullets (e.g. `TRN-2`). Only decided statements; no questions
- `Implementation/`: the requirement list for each feature, with a checkbox (`- [x]` built, `- [ ]` to do) and the feature's tag. Same files and `#`/`##` headings as `Features/`. Plus short notes on decisions that aren't obvious from the code, and why
- [[Open Questions]]: undecided design questions, grouped like the Features files
- [[Task List]]: what to work on next. Finished work lives in git history
- [[Checking Instructions]]: code and documentation quality checks

Both folders have one file per category: Characters, Controls, Cultivation, Minigames, Multiplayer, NPC AI, Objects, Quests, Relationships, Save and Load, Settlement, User Interface and World. A new idea goes into the `Features/` file for its category with the next free tag, plus a `- [ ]` requirement in the matching `Implementation/` file.
