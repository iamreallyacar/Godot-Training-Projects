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

| ID    | Requirements                                                    | Priority    |
| ----- | --------------------------------------------------------------- | ----------- |
| CLK-6 | A week has 7 days (Sunday through Saturday), starting on Sunday | Implemented |
| CLK-7 | A month has 28 days, split into 4 weeks                         | Implemented |
| CLK-8 | A new world starts on Sunday, Day 1 of Month 1                  | Implemented |

### World Clock & Calendar Catalog

| Time Unit | Ticks Equivalent | In-Game Duration | Related Events / Periodic Resets | Status |
| :--- | :--- | :--- | :--- | :--- |
| **1 Tick** | 1 tick | Base simulation cycle | Energy accumulation (`TR-1`) | Implemented |
| **1 Turn** | 100 ticks | 1 clock turn (Speed 100) | Turn cycle step, status ticks | Implemented |
| **1 Hour** | 100 turns | 10,000 ticks | Breakthrough duration (`BRK-6`) | Medium |
| **1 Day** | 24 hours | 240,000 ticks | Daily work outputs, livestock production, master tribute | Medium |
| **1 Week** | 7 days | 1,680,000 ticks | Weekly map reset (`WKC-2`), Humiliation decay (`HUM-2`) | Implemented |
| **1 Month** | 4 weeks (28 days) | 6,720,000 ticks | Lunar cycle, monthly merchant restocks | Medium |

# Weekly Cycle

At the start of each week (Sunday 00:00):

Also occurring on the weekly cycle: exploration teams return (`ROL-14`) and humiliation decreases (`HUM-2`). Companion respawns use a separate 7-day timer (see `DTH-11`).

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

| ID    | Requirements                                                                  | Priority    |
| ----- | ----------------------------------------------------------------------------- | ----------- |
| MAP-1 | Maps use a square tile grid (not isometric)                                   | Implemented |
| MAP-2 | Maps are square, with equal width and height                                  | Implemented |
| MAP-3 | Each map has a Danger rating that decides the level and difficulty of enemies | Implemented |
| MAP-4 | Each map has a biome type (field, forest, mountain, cave, beach, ocean)        | Implemented |

### Map Biomes Catalog

| Biome Type | Tile Texture | Primary Terrain Features | Typical Resources | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Field** | Grass / Dirt | Open flatlands, plains | Wild herbs, seeds | Implemented |
| **Forest** | Grass / Forest | Dense tree groves | Wood logs, branches | Implemented |
| **Mountain** | Mountain stone | Rocky hills, stone ridges | Stone, ore deposits | Implemented |
| **Cave** | Cave floor / wall | Enclosed subterranean caverns | Deep minerals, gems | Implemented |
| **Beach** | Sand / Beach tile | Coastal sandy shoreline | Sand, clay, shells | Implemented |
| **Ocean** | Ocean water | Water barriers, islands | Water, fish | Implemented |
| **Settlement**| Structure floor | Player or NPC towns, buildings | Stored goods, crafting stations | Implemented |

## Map Sizes

| ID    | Requirements                                        | Priority    |
| ----- | --------------------------------------------------- | ----------- |
| MAP-5 | Wild maps are 50 x 50 tiles                         | Implemented |
| MAP-6 | NPC settlements are 50 x 50 to 100 x 100 tiles      | Medium      |
| MAP-7 | Player settlements start at 50 x 50 tiles           | Medium      |
| MAP-8 | Player settlements can expand up to 100 x 100 tiles | Medium      |

## Fog of War

| ID     | Requirements                                                                                                   | Priority |
| ------ | -------------------------------------------------------------------------------------------------------------- | -------- |
| MAP-9  | Newly generated maps start covered in fog of war                                                               | Medium   |
| MAP-10 | Fog of war clears as players explore tiles                                                                     | Medium   |
| MAP-11 | Cleared fog of war is shared across all players                                                                | Medium   |

## Map Danger and Enemy Spawning

| ID     | Requirements                                                                     | Priority    |
| ------ | -------------------------------------------------------------------------------- | ----------- |
| MAP-12 | Overall danger level equals 1 plus the lowest player's reputation divided by 100 | Implemented |
| MAP-13 | Wild map Danger rating fluctuates between -5 and +5 of the overall danger level  | Implemented |
| MAP-14 | Wild map Danger rating cannot fall below 1                                       | Implemented |
| MAP-15 | Settlement tiles have a Danger rating of 0                                       | Implemented |
| MAP-16 | Enemy levels on a map spawn between -3 and +3 of the map's Danger rating         | Implemented |
| MAP-17 | Spawned enemy level cannot fall below 1                                          | Implemented |
| MAP-18 | Wild maps spawn at most 20 enemies                                               | Implemented |
| MAP-19 | Biomes use placeholder tile art until dedicated art is provided                  | Implemented |

## Tile Vision and Fog Exploration

| ID     | Requirements                                                                                                                   | Priority |
| ------ | ------------------------------------------------------------------------------------------------------------------------------ | -------- |
| MAP-20 | Tile vision is categorized into three states: Visible, Explored but not visible, and Not explored and not visible               | Medium   |
| MAP-21 | Visible tiles are bright and display real-time updates                                                                         | Medium   |
| MAP-22 | Explored but not visible tiles are dimmer and display their last-seen state without real-time updates until re-entering vision | Medium   |
| MAP-23 | Not explored and not visible tiles are covered in grey mist fog of war                                                         | Medium   |
| MAP-24 | Weekly reset on unclaimed maps resets fog of war back to unexplored (see `WKC-7`)                                              | Medium   |

# World Map

The world map connects all local maps.

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| WLM-1  | The world map uses an infinite procedural square tile grid                                                            | Implemented |
| WLM-2  | A world map step costs 5 turns (see [[Requirements/Turn Rules#What a Turn Costs\|TR-15]])                             | Implemented |
| WLM-3  | A world map step is paid up front and time passes sequentially (see [[Requirements/Turn Rules#What a Turn Costs\|TR-16]]) | Implemented |
| WLM-4  | Player characters appear on the world map as their character sprite                                                   | Implemented |
| WLM-5  | Party members move with the player character as a single unit on the world map                                        | Medium      |
| WLM-6  | Players enter a local map by clicking an icon above the player's tile or pressing 'E'                                 | Implemented |
| WLM-7  | Entering a local map costs 0 turns and generates the map if it does not exist                                         | Implemented |
| WLM-8  | Each world map tile maps to a distinct local map                                                                      | Implemented |
| WLM-9  | World map tiles generate based on Simplex noise                                                                       | Implemented |
| WLM-10 | World map generation is deterministic based on the world seed                                                         | Implemented |
| WLM-11 | World map generation creates biomes matching local map biomes (see `MAP-4`)                                           | Implemented |
| WLM-12 | Local maps generated from the world map use the tile's biome                                                          | Implemented |
| WLM-13 | Each player has their own camera view on the world map                                                                | Implemented |
| WLM-14 | Fog of war applies to the world map and clears per tile as players explore (see [[#Fog of War]])                      | Medium      |
| WLM-15 | Moving on the world map trains character progression skills based on biomes traversed                                 | Medium      |
| WLM-16 | The world map displays player position coordinates                                                                    | Implemented |
| WLM-17 | Players can open a minimap view of the explored world map                                                             | Medium      |
| WLM-18 | World map generation creates roads connecting NPC settlements                                                         | Medium      |
| WLM-19 | Moving along roads on the world map costs 3 turns per step instead of 5                                               | Medium      |
| WLM-20 | NPC settlements spawn on the world map at generated locations                                                         | Medium      |
| WLM-21 | World map tiles display icons for settlements, dungeons, and special locations                                        | Implemented |
| WLM-22 | Walking off the edge of any local map transitions the character to the world map on that tile's position             | Implemented |
| WLM-23 | Transitioning to the world map places the character on the corresponding world map tile                               | Implemented |
| WLM-24 | All party members transition to the world map together with the player                                                | Medium      |
| WLM-25 | Exiting a local map with party members maintains party formation on the world map                                     | Medium      |
| WLM-26 | World map tiles show their Danger rating (see `MAP-3`)                                                                | Implemented |
| WLM-27 | Wild map generation on the world map uses noise-based feature placement for trees, rocks, and water                   | Implemented |
| WLM-28 | Players can place map markers on the world map with custom names and icons                                            | Medium      |

# Dungeons

| ID    | Requirements                                                                                | Priority |
| ----- | ------------------------------------------------------------------------------------------- | -------- |
| DNG-1 | Dungeons spawn as special locations on the world map with higher Danger ratings             | Medium   |
| DNG-2 | Dungeons consist of multiple descending map layers connected by ladders (see [[Requirements/Settlement#Ladders]]) | Medium |
