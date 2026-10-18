# Turn System

Every character builds up energy each tick and acts when it reaches 100. Time only moves forward when a player acts, which is what makes multiplayer possible.

- [x] Each tick, a character gains Speed / 100 energy (Speed 100 gives 1, Speed 200 gives 2)
- [x] A character can act once it has 100 energy
- [x] Acting uses up the 100 energy
- [x] Ticks only advance while a player has an action to perform
- [x] A player with no action waits a turn while others act
- [x] When several characters are ready at once, players go before NPCs
- [x] Within players or NPCs, the order is fixed (player 1 before player 2, NPC 1 before NPC 2)
- [x] Every character has a unique entity ID, and all player actions go through one entry point
- [x] New characters start with full energy and can act right away
- [x] NPCs that become ready as the player finishes moving still take their turn before time stops
- [x] Ticking stops with an error if nobody becomes ready after 5,000 ticks (e.g. every character has 0 Speed)
- [ ] Multiplayer
- Energy is capped at 100, so every ready character has the same energy. Sorting by energy isn't needed.

## Example

Player 1 has Speed 100. Player 2 and NPC 1 have Speed 200.

- Tick 50: Player 2 and NPC 1 reach 100 energy. Player 2 acts first because players go before NPCs, then NPC 1. Both drop to 0.
- Tick 100: all three are ready. Player 1 acts, then Player 2, then NPC 1.

# World Clock

In Elin, time follows the player, so being faster doesn't let you do more in a day. Here, time runs on its own clock, so faster characters get more turns per hour.

- [ ] A global clock gains energy as if it had Speed 100
- [ ] One hour passes every 100 clock turns (a day is 2,400 clock turns)
- [ ] A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- [ ] A player's blocked step never lets time pass, even when a faster NPC moves into their path while ticks advance
- Known bug: stuck actions are only checked before ticks advance. A faster NPC can still block the player during those ticks, so the failed step lets time pass and the NPC gets an extra turn. Fix it as part of the world clock work.

# Maps

A map is any area of the world. A map claimed by a faction is a [[Settlement]].

- [x] Straight square tile grid instead of isometric, so WASD and arrow keys feel natural
- [ ] Size: maps are always square
- [ ] Danger: how strong the enemies that spawn there are
- [ ] Type: field, forest, mountain, cave, beach, ocean, etc.

# Dungeons

- [ ] Fixed dungeons
- [ ] Randomly generated dungeons
- How and when do dungeons reset?
