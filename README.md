# Applied Insanity

## OVERVIEW

Applied Insanity is a multiplayer, turn-based roguelike dungeon sandbox where players overcome obstacles and enemies by manipulating the environment rather than grinding stats. Every object can gain, lose, and chain gameplay tags, so a locked door, a puddle, a fire, or a hungry creature can become the solution or the weapon.

## PURPOSE

Dungeon roguelikes often reduce progress to a single comparison: higher stats beat lower stats. This project gives small groups of players a shared sandbox where the interesting decisions come from reading the environment and combining its reactions, and it exists to let those players feel and playtest that core idea quickly before the design grows. The five-floor dungeon is a sandbox test map, not a puzzle game: every rule and mechanic should make physical sense in a real systemic sandbox rather than being bent to force a contrived puzzle.

## SCOPE

In scope:

- A compact, curated five-floor dungeon connected by stairs, with a goal at the bottom
- A tag and reaction system that lets players add, strip, and chain environmental tags on any object
- Turn-based play with a way to hold time so players can inspect and plan together
- Sessions for one to four players, hosted by one player for the others, including players spread across different floors
- Fully mouse-only play for every gameplay and interface action
- Immediate respawn at the dungeon entrance on death, with no forced end to the run
- An option for the host to reset the dungeon to its starting state
- Programmatically generated placeholder visuals and readable in-world tag indicators

Out of scope:

- Procedurally generated maps or content
- Saving and loading sessions
- Base building, settlements, economy, shops, quests, or branching dialogue
- Companions, party recruitment, and relationship or affinity systems
- Complex RPG progression such as stat trees, classes, or multi-slot equipment
- Permadeath or any hard game-over that ends the run
- Hand-drawn or externally produced art assets

## USE CASE FLOW

```mermaid
flowchart TD
  A[Start a session as host or join as client] --> B[Enter Floor 1 as a ready character]
  B --> C[Explore the current floor]
  C --> D{Obstacle, enemy, or opportunity}
  D --> E[Inspect objects and their active tags]
  E --> F[Add, strip, or chain tags through the environment]
  F --> G[Reactions open a path, defeat a foe, or create an advantage]
  G --> C
  C --> H[Hold time to plan or coordinate with the party]
  H --> C
  C --> I[Step onto stairs to change floor]
  I --> J{Reached the goal on Floor 5?}
  J -->|No| C
  J -->|Yes| K[Victory banner shown, players keep experimenting]
  D --> L[Player drops to 0 HP]
  L --> M[Respawn at the Floor 1 entrance with full HP]
  M --> C
```
