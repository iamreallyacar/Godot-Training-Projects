# Turn System

- `TRN-1` Time only moves forward while at least one player has an action to perform, which is what makes multiplayer possible (see [[Features/Multiplayer]]) - [Implemented]
- `TRN-2` Faster characters act more often (a Speed 200 character acts twice as often as a Speed 100 one) - [Implemented]
- `TRN-3` When several characters are ready at once, players act before NPCs - [Implemented]
- `TRN-4` A player with no action waits a turn while another player is acting - [Implemented]
- `TRN-5` Each step is paced with a brief pause (0.1s) so movements and actions can be followed visually - [Implemented]
- `TRN-6` In real time, characters appear to act less often when more players and NPCs share turns, but every character still receives their full quota of turns per in-game day based on Speed - [Implemented]
- `TRN-7` New characters can act right away - [Implemented]
- `TRN-8` NPCs that become ready as the player finishes moving still take their turn before time stops - [Implemented]

# World Clock

In Elin, time follows the player, so being faster doesn't let you do more in a day. Here, time runs on its own clock, so faster characters get more turns per hour.

- `CLK-1` One hour passes every 100 clock turns (a day is 2,400 clock turns) - [Implemented]
- `CLK-2` A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200 - [Implemented]
- `CLK-3` There is one global clock. It moves like a Speed 100 character as long as any player in the world is acting
- `CLK-5` Only maps with a player on them tick. Maps without a player are frozen until a player enters - [Implemented]
- `CLK-6` Idea: things that grow over time, like plants, catch up on the ticks they missed when a player returns to their map
- `CLK-7` A week has 7 days, Sunday to Saturday, and starts on Sunday. A month has 28 days, so every month is exactly 4 weeks. A new world starts on Sunday, the first day of the first month - [Implemented]
- `CLK-4` A player's blocked step never lets time pass, and actions that cannot make progress are canceled before time advances - [Implemented]

# Weekly Cycle

- `WKC-1` At the start of each week, dead NPCs with a role in non-player settlements (such as towns) are replaced by a new NPC (see [[Features/NPC AI#NPC Types]])
- `WKC-2` Exploration teams automatically return to base at the end of each week (see [[Features/NPC AI#Roles]])
- `WKC-3` Humiliation drops by 1 every week (see [[Features/Relationships#Humiliation]])
- `WKC-4` Wild and random maps that do not belong to players or established towns reset completely - [Implemented]
- `WKC-5` Temporary hostility from attacking a Friendly NPC may reset (idea, see [[Features/Characters#Hostility]])
- `WKC-7` A random map that is due a reset while a player is inside it resets when the last player leaves - [Implemented]
- `WKC-6` Companion respawns (party members, slaves, pets) run on their own 7-day timer from the moment of death, independent of the weekly cycle reset (see [[Features/Characters#Companion Defeat]])

# Maps

A map is any area of the world. A map claimed by a faction is a [[Features/Settlement]].

- `MAP-1` Straight square tile grid instead of isometric, so WASD and arrow keys feel natural - [Implemented]
- `MAP-2` Size: maps are always square - [Implemented]
- `MAP-3` Danger: how strong the enemies that spawn there are
- `MAP-4` Type: field, forest, mountain, cave, beach, ocean, etc.
- `MAP-5` Random maps are 50 x 50 tiles
- `MAP-6` NPC settlements range from 50 x 50 to 100 x 100 tiles
- `MAP-7` Player settlements start at 50 x 50 tiles and can grow up to 100 x 100
- `MAP-8` A newly generated map starts hidden under fog of war, which clears as players explore it. Fog is shared, so tiles one player has explored are visible to every player

# World Map

Travel between maps happens on the world map. The world map screen is in [[Features/User Interface#World Map Screen]].

- `WLM-1` The world map is a fixed, hand-made map. Each tile shows the type of map it leads to: a tree is a forest, a plain-looking tile is a plains field, and so on - [Implemented]
- `WLM-2` Walking off any edge of a map puts the player on the world map, on the tile of the map they left. Maps never connect to each other directly - [Implemented]
- `WLM-3` Each step on the world map takes 25 of the player's own turns, half the 50 turns it takes to walk across a 50 x 50 map. Faster characters travel faster (a Speed 2,500 character crosses the world map as quickly as a Speed 100 one walks a normal map). This holds in multiplayer too, so the travelling player's steps are slow while other players act - [Implemented]
- `WLM-4` Entering the tile the player stands on takes them into its map. If the tile has no map yet, a random map of that tile's type is generated, and it stays as it is until the weekly reset (see [[Features/World#Weekly Cycle|WKC-4]]) - [Implemented]
- `WLM-5` The party moves with the player who leads it:
	- Stepping onto the world map moves every party member onto the tiles around the player, never onto the player's own tile, so it is clear who is with whom
	- Party members stay close as the player moves across the world map
	- Entering a map brings the whole party in, placed around the player
- `WLM-6` Players are never in the same party. Each player leads only their own party
- `WLM-8` Entering a map places the player on the edge facing the direction they came from - [Implemented]
- `WLM-9` Every world-map tile can be walked on; there are no impassable tiles - [Implemented]
- `WLM-10` The world map is 200 x 200 tiles - [Implemented]
- `WLM-11` The player can walk off the edge at any time, even in the middle of a fight, and come back later. The map still resets at the start of the week, so enemies left behind may be gone - [Implemented]
- `WLM-12` Each tile shows its map type, and its owner: the name of an NPC settlement, or that it is the player's land. It also shows danger once danger exists (see `MAP-3`)
- `WLM-13` The world map is fully visible, with no fog of war - [Implemented]
- `WLM-14` Leaving a map and entering the same tile again without moving puts the player back on the edge they left by - [Implemented]
- `WLM-15` Hostiles never follow the player out of a map - [Implemented]
- `WLM-16` Party members always come along when their leader leaves or enters a map, however far away or busy fighting they are
- `WLM-17` The world map ticks like any other map while a player is on it (see `CLK-5`) - [Implemented]
- `WLM-18` Every player who enters the same tile enters the same map - [Implemented]
- `WLM-19` On the world map, the player can only move and enter maps; no other action works there - [Implemented]
- `WLM-7` Idea: auto-travel to places the player has already visited

# Dungeons

- `DNG-1` Fixed dungeons
- `DNG-2` Randomly generated dungeons
