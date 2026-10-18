> How this is built: [[Implementation/World]]

# Turn System

Time only moves forward when a player acts, which is what makes multiplayer possible (see [[Features/Multiplayer]]).

- Faster characters act more often (a Speed 200 character acts twice as often as a Speed 100 one)
- Time only advances while a player has an action to perform
- A player with no action waits a turn while others act
- When several characters are ready at once, players go before NPCs
- Within players or NPCs, the order is fixed (player 1 before player 2, NPC 1 before NPC 2)
- New characters can act right away
- NPCs that become ready as the player finishes moving still take their turn before time stops

- Do all actions cost one turn (attacking, crafting, using an item, picking something up), or do some cost more?
- What does a player see during a long action: each step, a fast-forward?
- Can the player speed up or slow down the pace of steps?
- Should the game stop automatically when something new happens, such as an enemy appearing?
- Is the turn order visible to the player in some way?
- How fast is too fast? Is there a Speed cap?

# World Clock

In Elin, time follows the player, so being faster doesn't let you do more in a day. Here, time runs on its own clock, so faster characters get more turns per hour.

- One hour passes every 100 clock turns (a day is 2,400 clock turns)
- A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- A player's blocked step never lets time pass, even when a faster NPC moves into their path while time advances

- Is there a day and night cycle? What does night change: visibility, enemies, NPC sleep?
- How are the other calendar units defined: month, season, year?
- Do seasons and weather exist, and what do they change?
- Do characters age and die of old age?
- Does time pass on maps the player isn't on (crops, production, NPC jobs, enemy respawns)? How is it caught up when the player returns?
- Does time pass the same in dungeons?
- Can the player wait or sleep to skip time? What are the limits?

# Weekly Cycle

- At the start of each week, settlement NPCs with a role that died are replaced by a new NPC (see [[Features/NPC AI#NPC Types]])
- Humiliation drops by 1 every week (see [[Features/Relationships#Humiliation]])

- What else happens at the start of a week: shop restocks, events, rent, quest refreshes?
- Does the player see the week change in some way, such as a message?

# Maps

A map is any area of the world. A map claimed by a faction is a [[Features/Settlement]].

- Straight square tile grid instead of isometric, so WASD and arrow keys feel natural
- Size: maps are always square
- Danger: how strong the enemies that spawn there are
- Type: field, forest, mountain, cave, beach, ocean, etc.

- How big is a map in tiles, and is the size the same everywhere?
- Is the world a fixed set of maps or generated? How are maps connected?
- Does danger scale with the player, or is it fixed per place?
- What does each type change: resources, enemies, buildable area, cultivation (Qi and element)?
- Do enemies respawn, and how often?
- Is there visibility, line of sight or fog of war?
- Are enemies visible before the player gets close?
- Are there underground or multi-level areas as separate maps (caves) or as floors?
- Can maps have weather?
- Which types can be settled? Can oceans?

# Dungeons

- Fixed dungeons
- Randomly generated dungeons

- How and when do dungeons reset?
- What makes a dungeon different from a cave map: levels, a boss, loot, a reason to enter?
- How many floors does a dungeon have, and how does the player move between them?
- Is there permadeath or special rules inside (the roguelike element)?
- Does time pass differently inside?
- Can multiple players be inside at once? What if only some enter?
- Are the temporary monster extermination areas from [[Features/Quests#Side Quests]] a dungeon type?
