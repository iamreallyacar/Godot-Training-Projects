# Game Design

This sheet explains what Applied Insanity is for. Requirements describe *what* the game does; this sheet describes *why*. Every feature should serve at least one pillar. When it is unclear whether a feature belongs in the game, check it against this sheet first.

## Vision

An absurd sandbox RPG whose absurdity comes from how **flexible and integrated** its mechanics are. Players discover unexpected ways to play and share those discoveries with friends. It is meant to be as absurd as Elin, or more so, while being easier to learn.

## Pillars

### 1. Discovery through integrated mechanics (core)
Systems combine in ways that let players find new solutions nobody planned for. Novel problem solving, creativity and flexible thinking are **rewarded greatly**. The absurdity comes from the systems, not from random jokes.

- The reward is **the solution working**: a novel solution is a better way to progress. The game never announces "you found a secret" or hands out a prize for finding one.
- Progression systems fit into each other and into base building. No system stands alone. For example, cultivation is not a separate mode, and feng shui affects more than cultivation.

### 2. Visible progress
Players feel they are getting stronger: stats reach higher numbers, companions grow better, items improve. Cultivation is the next peak to climb for players who have learned the general flow of the game.

### 3. Easy to learn, deep to master
The learning curve stays easy. Game mechanics are explained **in game** through tooltips and help (?) buttons. A player should never need a wiki to learn how a mechanic works; needing one means the game gave too little information. Players can still discover combinations nobody documented (Pillar 1).

### 4. Shared absurdity
Multiplayer is first class. Its fun is sharing the absurdity, trying unthinkable mechanics together and doing silly things together. The game loop and progression are designed around single player first, with first-class multiplayer support.

## Stance

| Topic | Position |
| :--- | :--- |
| Stakes | Low stakes. One wrong decision never ruins a save. |
| Recklessness | Experimentation is encouraged; recklessness is not. Death incurs penalties after the first 90 days (grace period). |
| Difficulty | Grinding can flatten difficulty, as a fallback for players weaker at strategy. Novelty is still the better reward. |
| Audience | Players who like to think. The game is not designed for people who don't want to think. |
| Time | Turn-based. Multiplayer may feel close to real time, but it is not real time. |
| Shared time / death | Defined in [[Requirements/Turn Rules]], [[Requirements/Multiplayer]] and [[Requirements/Death]]. |
| Multiplayer path | Players are expected to try multiplayer after learning the game in single player. |
| Cultivation | A later learning curve, inspired by the absurdity of Amazing Cultivation Simulator. |

## Not This Game

- Not high stakes: no save-ruining mistakes.
- Not competitive.
- Not real time.
- Not a game for players who want to switch their brain off.

## Design Tests

Before confirming a requirement, ask:

1. Which pillar does it serve?
2. Does it **connect** to other systems and to base building, or is it isolated? (Pillar 1)
3. Can the player learn it from in-game information? (Pillar 3)
4. Is it complete in single player, and does it still work with more than one player? (Pillar 4)
5. Does it punish experimentation more than recklessness? If so, rethink it.

## Open Questions

1. Which systems must interact with which? A map of the intended connections (e.g. feng shui → cultivation, farming, residents, …) would make Pillar 1 checkable.
2. Which mechanics are worth hiding at all? Mechanics are explained in game, so discovery comes from combinations, not from secret rules. Is that the intent?
