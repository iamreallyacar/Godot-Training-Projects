# Turn System

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| TRN-1  | World time advances only while at least one player has an action to perform (see [[Requirements/Multiplayer]])         | Implemented |
| TRN-2  | Characters with higher Speed act more often: energy gained per tick scales with Speed (see `STA-9`)                   | Implemented |
| TRN-3  | When multiple characters reach full energy on the same tick, players act before NPCs                                  | Implemented |
| TRN-4  | A player with no active action stays at full energy while other players act, and acts on the next step once given an action | Implemented |
| TRN-5  | Action ticks are paced at a simulation rate (0.2s base, governed by mean player speed) once ready characters act, allowing simultaneous animations and results | Implemented |
| TRN-6  | Multi-character time sharing ensures each character gets their full turn quota per day based on Speed                 | Implemented |
| TRN-7  | Newly created or loaded characters start with zero debt (0 energy) to act immediately                           | Implemented |
| TRN-8  | NPCs that reach full energy during a player's step act before time stops                                              | Implemented |
| TRN-9  | When multiple players are ready, actions run in slot order (Slot 1, then 2, 3, 4)                                     | Implemented |
| TRN-10 | When multiple NPCs are ready, actions run in fixed order by map and entity ID                                         | Implemented |

# World Clock

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| CLK-1 | 1 clock hour passes every 100 clock turns (2,400 clock turns per 24-hour day)                                         | Implemented |
| CLK-2 | A Speed 100 character gets 100 turns per clock hour; a Speed 200 character gets 200 turns per clock hour               | Implemented |
| CLK-3 | The world clock advances at base speed (100 Speed equivalent) whenever any player acts                                 | Implemented |
| CLK-4 | Actions that cannot make progress (like blocked movement) are canceled before time advances, costing 0 turns         | Implemented |
| CLK-5 | Only maps with at least one player advance world clock time; empty maps stay frozen                                   | Implemented |

## Calendar

| ID    | Requirements                                              | Priority    |
| ----- | --------------------------------------------------------- | ----------- |
| CLK-6 | A week has 7 days (Sunday through Saturday), starting on Sunday | Implemented |
| CLK-7 | A month has 28 days, split into 4 weeks                   | Implemented |
| CLK-8 | A new world starts on Sunday, Day 1 of Month 1            | Implemented |

# Weekly Cycle

At the start of each week (Sunday 00:00):

Also occurring on the weekly cycle: exploration teams return (`ROL-16`) and humiliation decreases (`HUM-2`). Companion respawns use a separate 7-day timer (see `DTH-11`).

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| WKC-1 | Dead NPCs with fixed roles in NPC settlements (like towns) are replaced by new NPCs (see `NPT-3`)                     | Medium      |
| WKC-2 | Maps reset completely at the start of each week, regenerating terrain (settlements do not reset, see `CLM-7`)         | Implemented |
| WKC-3 | A map due for reset that has a player on it delays resetting until all players leave                                 | Implemented |
| WKC-4 | Maps regenerate enemies on weekly reset                                                                               | Implemented |
| WKC-5 | Maps regenerate items on weekly reset                                                                                 | Medium      |
| WKC-6 | Weekly reset on unclaimed maps deletes all player-built structures and player-dropped items                           | Implemented |
| WKC-7 | Weekly reset on unclaimed maps resets fog of war back to unexplored (see `MAP-24`)                                   | Medium      |

# Maps

A map is any explorable area. A claimed map is a [[Requirements/Settlement]].

## Map Properties

Danger scales with player Reputation (10 per town quest). Overall danger level is `1 + floor(Lowest Player Reputation / 100)`. In multiplayer, the lowest player reputation decides the overall danger level. Generated wild map danger fluctuates by ±5 around the overall danger level (minimum Danger 1), while settlement maps have Danger 0.

| ID     | Requirements                                                                                | Priority    |
| ------ | ------------------------------------------------------------------------------------------- | ----------- |
| MAP-1  | Maps use a square tile grid (not isometric)                                                 | Implemented |
| MAP-2  | Maps are square, with equal width and height                                                | Implemented |
| MAP-3  | Each map has a Danger rating that decides the level and difficulty of enemies               | Implemented |
| MAP-4  | Each map has a biome type (field, forest, mountain, cave, beach, ocean)                      | Implemented |
| MAP-12 | Overall danger level equals 1 plus the lowest player's reputation divided by 100            | Implemented |
| MAP-13 | Wild map Danger rating fluctuates between -5 and +5 of the overall danger level             | Implemented |
| MAP-14 | Wild map Danger rating cannot fall below 1                                                  | Implemented |
| MAP-15 | Settlement tiles have a Danger rating of 0                                                  | Implemented |
| MAP-16 | Enemy levels on a map spawn between -3 and +3 of the map's Danger rating                    | Implemented |
| MAP-17 | Spawned enemy level cannot fall below 1                                                     | Implemented |
| MAP-18 | Wild maps spawn at most 20 enemies                                                          | Implemented |
| MAP-19 | Biomes use placeholder tile art until dedicated art is provided                             | Implemented |

## Map Sizes

| ID    | Requirements                                              | Priority    |
| ----- | --------------------------------------------------------- | ----------- |
| MAP-5 | Wild maps are 50 x 50 tiles                               | Implemented |
| MAP-6 | NPC settlements are 50 x 50 to 100 x 100 tiles            | Medium      |
| MAP-7 | Player settlements start at 50 x 50 tiles                 | Medium      |
| MAP-8 | Player settlements can expand up to 100 x 100 tiles       | Medium      |

## Fog of War

| ID     | Requirements                                                                                                   | Priority |
| ------ | -------------------------------------------------------------------------------------------------------------- | -------- |
| MAP-9  | Newly generated maps start covered in fog of war                                                               | Medium   |
| MAP-10 | Fog of war clears as players explore tiles                                                                     | Medium   |
| MAP-11 | Cleared fog of war is shared across all players                                                                | Medium   |
| MAP-20 | Tile vision is categorized into three states: Visible, Explored but not visible, and Not explored and not visible | Medium   |
| MAP-21 | Visible tiles are bright and display real-time updates                                                         | Medium   |
| MAP-22 | Explored but not visible tiles are dimmer and display their last-seen state without real-time updates until re-entering vision | Medium   |
| MAP-23 | Not explored and not visible tiles are covered in grey mist fog of war                                         | Medium   |
| MAP-24 | Weekly reset on unclaimed maps resets fog of war back to unexplored (see `WKC-7`)                              | Medium   |

# World Map

Travel between maps happens on the world map (see [[Requirements/User Interface#World Map Screen]]).

## Layout

| ID     | Requirements                                                                                                              | Priority    |
| ------ | ------------------------------------------------------------------------------------------------------------------------- | ----------- |
| WLM-1  | The world map is a single fixed, hand-crafted map                                                                         | Implemented |
| WLM-2  | Walking off the edge of a map puts the character on the world map at that map's coordinate (see `WMS-1`)                 | Implemented |
| WLM-3  | Moving 1 tile on the world map costs 5 turns (see `TR-15`)                                                                | Implemented |
| WLM-4  | Interacting with the current world map tile enters that map                                                               | Implemented |
| WLM-5  | Moving to the world map places party members on tiles around the player                                                   | Medium      |
| WLM-6  | Each player in multiplayer commands only their own party (see `CHR-7`)                                                    | Medium      |
| WLM-7  | Entering a map puts the character on the edge they arrived from                                                           | Implemented |
| WLM-8  | Leaving a map and immediately re-entering without moving places the character back on the same edge                       | Implemented |
| WLM-9  | All 200 x 200 world map tiles are walkable with no impassable barriers                                                    | Implemented |
| WLM-10 | The world map is 200 x 200 tiles                                                                                          | Implemented |
| WLM-11 | Players can walk off map edges at any time, including during combat                                                       | Implemented |
| WLM-12 | World map tiles show ownership (NPC settlement name, player land, or unclaimed)                                           | Medium      |
| WLM-13 | The entire world map is visible with no fog of war                                                                        | Implemented |
| WLM-14 | Enemies cannot follow characters onto the world map                                                                       | Implemented |
| WLM-15 | Party members follow their leader across map transitions regardless of distance or combat                                 | Medium      |
| WLM-16 | The world map advances clock time while at least one player is on it (see `CLK-5`)                                        | Implemented |
| WLM-17 | Multiple players entering the same world map coordinate enter the same map                                                | Implemented |
| WLM-18 | Characters on the world map can only move and enter maps                                                                  | Implemented |
| WLM-19 | World map tile art represents its biome type (trees for forest, grass for field)                                          | Implemented |
| WLM-20 | Maps do not connect directly to each other; all travel goes through the world map                                         | Implemented |
| WLM-21 | Speed scales travel time on the world map (a Speed 2,500 character crosses at normal walking pace)                         | Implemented |
| WLM-22 | Multi-turn world map movement is spread across turns in multiplayer while other players act                              | Implemented |
| WLM-23 | Entering an unvisited tile generates a new map for that biome                                                             | Implemented |
| WLM-24 | Party members stay close to the player while travelling on the world map                                                  | Medium      |
| WLM-25 | Entering a map brings the player's active party inside, placed beside the player                                          | Medium      |
| WLM-26 | World map tiles show their Danger rating (see `MAP-3`)                                                                    | Implemented |
| WLM-27 | If the middle tile of an arrival edge is blocked, entering characters are placed on the closest walkable tile along that edge | Medium |
| WLM-28 | NPCs do not spawn on the world map                                                                                        | Implemented |

# Dungeons

| ID    | Requirements                                  | Priority |
| ----- | --------------------------------------------- | -------- |
| DNG-1 | Handcrafted fixed dungeons                    | Medium   |
| DNG-2 | Procedurally generated random dungeons        | Medium   |
