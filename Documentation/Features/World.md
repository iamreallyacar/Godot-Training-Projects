> How this is built: [[Implementation/World]]

# Turn System

Time only moves forward when a player acts, which is what makes multiplayer possible (see [[Features/Multiplayer]]).

- Each tick, characters gain Speed / 100 energy, and can act once energy reaches 100
- Faster characters act more often (a Speed 200 character gains 2 energy per tick and acts twice as often as a Speed 100 one)
- Time only advances while at least one player has an action to perform
- When several characters are ready at once, players act before NPCs, followed by stable registration order
- A player with no action waits a turn and consumes their energy while others act
- Each step is paced with a brief pause (0.1s) so movements and actions can be followed visually
- In real time, characters appear to act less often when more players and NPCs share turns, but every character still receives their full quota of turns per in-game day based on Speed
- New characters start with full energy and can act right away
- NPCs that become ready as the player finishes moving still take their turn before time stops

- Do all actions cost one turn (attacking, crafting, using an item, picking something up), or do some cost more?
- How fast is too fast? Is there a Speed cap, so a very fast cultivator doesn't leave other players waiting (see [[Features/Cultivation#Bonuses]])?

# World Clock

In Elin, time follows the player, so being faster doesn't let you do more in a day. Here, time runs on its own clock, so faster characters get more turns per hour.

- One hour passes every 100 clock turns (a day is 2,400 clock turns)
- A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- Time advances across all maps as long as any player in the world is acting
- A player's blocked step never lets time pass, and actions that cannot make progress are canceled before time advances

- Is there a day and night cycle? What does night change: visibility, enemies, NPC sleep?
- How are the other calendar units defined: month, season, year? Do seasons and weather exist, and what do they change?
- Do characters age and die of old age?
- Can the player wait or sleep to skip time? What are the limits?

# Weekly Cycle

- At the start of each week, dead NPCs with a role in non-player settlements (such as towns) are replaced by a new NPC (see [[Features/NPC AI#NPC Types]])
- Exploration teams automatically return to base at the end of each week (see [[Features/NPC AI#Roles]])
- Humiliation drops by 1 every week (see [[Features/Relationships#Humiliation]])
- Wild and random maps that do not belong to players or established towns reset completely
- Temporary hostility from attacking a Friendly NPC may reset (idea, see [[Features/Characters#Teams]])
- Companion respawns (party members, slaves, pets) operate on their own 7-day timer from the moment of death, independent of the weekly cycle reset (see [[Features/Characters#Companion Defeat]])

- What else happens at the start of a week: shop restocks, events, rent, quest refreshes? Does the player see the week change?

# Maps

A map is any area of the world. A map claimed by a faction is a [[Features/Settlement]].

- Straight square tile grid instead of isometric, so WASD and arrow keys feel natural
- Size: maps are always square
- Danger: how strong the enemies that spawn there are
- Type: field, forest, mountain, cave, beach, ocean, etc.
- Players can be on different maps at the same time, with time advancing for all maps as long as any player acts

- How big is a map in tiles, and is the size the same everywhere?
- Is the world a fixed set of maps or generated? How are maps connected?
- Does danger scale with the player or is it fixed per place?
- What does each type change: resources, enemies, buildable area, cultivation (SP (spirit) and element)? Which types can be settled, can oceans?
- Do enemies respawn, and how often? Are they visible before the player gets close, or is there line of sight or fog of war?
- Are there underground or multi-level areas as separate maps (caves) or as floors?

# Dungeons

- Fixed dungeons
- Randomly generated dungeons

- What makes a dungeon different from a cave map: levels, a boss, loot, a reason to enter? How many floors does it have?
- How and when do dungeons reset? Does time pass differently inside?
- Is there permadeath or special rules inside (the roguelike element), given the mild death penalty in [[Features/Characters#Death]]?
- Are the temporary monster extermination areas from [[Features/Quests#Side Quests]] a dungeon type?
