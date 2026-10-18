> How this is built: [[Implementation/World]]

# Turn System

Time only moves forward when a player acts, which is what makes multiplayer possible (see [[Features/Multiplayer]]).

- [x] Faster characters act more often (a Speed 200 character acts twice as often as a Speed 100 one)
- [x] Time only advances while a player has an action to perform
- [x] A player with no action waits a turn while others act
- [x] When several characters are ready at once, players go before NPCs
- [x] Within players or NPCs, the order is fixed (player 1 before player 2, NPC 1 before NPC 2)
- [x] New characters can act right away
- [x] NPCs that become ready as the player finishes moving still take their turn before time stops

# World Clock

In Elin, time follows the player, so being faster doesn't let you do more in a day. Here, time runs on its own clock, so faster characters get more turns per hour.

- [ ] One hour passes every 100 clock turns (a day is 2,400 clock turns)
- [ ] A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- [ ] A player's blocked step never lets time pass, even when a faster NPC moves into their path while time advances

# Maps

A map is any area of the world. A map claimed by a faction is a [[Features/Settlement]].

- [x] Straight square tile grid instead of isometric, so WASD and arrow keys feel natural
- [ ] Size: maps are always square
- [ ] Danger: how strong the enemies that spawn there are
- [ ] Type: field, forest, mountain, cave, beach, ocean, etc.

# Dungeons

- [ ] Fixed dungeons
- [ ] Randomly generated dungeons
- How and when do dungeons reset?
