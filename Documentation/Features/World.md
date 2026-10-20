> How this is built: [[Implementation/World]]

# Turn System

- `TRN-1` Time only moves forward while at least one player has an action to perform, which is what makes multiplayer possible (see [[Features/Multiplayer]])
- `TRN-2` Faster characters act more often (a Speed 200 character acts twice as often as a Speed 100 one)
- `TRN-3` When several characters are ready at once, players act before NPCs
- `TRN-4` A player with no action waits a turn while another player is acting
- `TRN-5` Each step is paced with a brief pause (0.1s) so movements and actions can be followed visually
- `TRN-6` In real time, characters appear to act less often when more players and NPCs share turns, but every character still receives their full quota of turns per in-game day based on Speed
- `TRN-7` New characters can act right away
- `TRN-8` NPCs that become ready as the player finishes moving still take their turn before time stops

# World Clock

In Elin, time follows the player, so being faster doesn't let you do more in a day. Here, time runs on its own clock, so faster characters get more turns per hour.

- `CLK-1` One hour passes every 100 clock turns (a day is 2,400 clock turns)
- `CLK-2` A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- `CLK-3` Time advances across all maps as long as any player in the world is acting
- `CLK-4` A player's blocked step never lets time pass, and actions that cannot make progress are canceled before time advances

# Weekly Cycle

- `WKC-1` At the start of each week, dead NPCs with a role in non-player settlements (such as towns) are replaced by a new NPC (see [[Features/NPC AI#NPC Types]])
- `WKC-2` Exploration teams automatically return to base at the end of each week (see [[Features/NPC AI#Roles]])
- `WKC-3` Humiliation drops by 1 every week (see [[Features/Relationships#Humiliation]])
- `WKC-4` Wild and random maps that do not belong to players or established towns reset completely
- `WKC-5` Temporary hostility from attacking a Friendly NPC may reset (idea, see [[Features/Characters#Hostility]])
- `WKC-6` Companion respawns (party members, slaves, pets) run on their own 7-day timer from the moment of death, independent of the weekly cycle reset (see [[Features/Characters#Companion Defeat]])

# Maps

A map is any area of the world. A map claimed by a faction is a [[Features/Settlement]].

- `MAP-1` Straight square tile grid instead of isometric, so WASD and arrow keys feel natural
- `MAP-2` Size: maps are always square
- `MAP-3` Danger: how strong the enemies that spawn there are
- `MAP-4` Type: field, forest, mountain, cave, beach, ocean, etc.

# Dungeons

- `DNG-1` Fixed dungeons
- `DNG-2` Randomly generated dungeons
