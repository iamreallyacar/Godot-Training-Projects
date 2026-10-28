# Turn System

- World time advances only while at least one player has an action to perform (see [[Requirements/Multiplayer]])
- Characters with higher Speed act more often: energy gained per tick scales with Speed (see `STA-9`)
- When multiple characters reach full energy on the same tick, players act before NPCs
- A player with no active action stays at full energy while other players act, and acts on the next step once given an action
- Action ticks are paced at a simulation rate (0.2s base, governed by mean player speed) once ready characters act, allowing simultaneous animations and results
- Multi-character time sharing ensures each character gets their full turn quota per day based on Speed
- Newly created or loaded characters start with zero debt (0 energy) to act immediately
- NPCs that reach full energy during a player's step act before time stops
- When multiple players are ready, actions run in slot order (Slot 1, then 2, 3, 4)
- When multiple NPCs are ready, actions run in fixed order by map and entity ID

# World Clock

- 1 clock hour passes every 100 clock turns (2,400 clock turns per 24-hour day)
- A Speed 100 character gets 100 turns per clock hour; a Speed 200 character gets 200 turns per clock hour
- The world clock advances at base speed (100 Speed equivalent) whenever any player acts
- Actions that cannot make progress (like blocked movement) are canceled before time advances, costing 0 turns
- Only maps with at least one player advance world clock time; empty maps stay frozen

## Calendar

- A week has 7 days (Sunday through Saturday), starting on Sunday
- A month has 28 days, split into 4 weeks
- A new world starts on Sunday, Day 1 of Month 1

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

- Dead NPCs with fixed roles in NPC settlements (like towns) are replaced by new NPCs (see `NPT-3`)
- Maps reset completely at the start of each week, regenerating terrain (settlements do not reset, see `CLM-7`)
- A map due for reset that has a player on it delays resetting until all players leave
- Maps regenerate enemies on weekly reset
- Maps regenerate items on weekly reset
- Weekly reset on unclaimed maps deletes all player-built structures and player-dropped items
- Weekly reset on unclaimed maps resets fog of war back to unexplored (see `MAP-24`)

# Maps

A map is any explorable area. A claimed map is a [[Requirements/Settlement]].

## Map Properties

Danger scales with player Reputation (10 per town quest). Overall danger level is `1 + floor(Lowest Player Reputation / 100)`. In multiplayer, the lowest player reputation decides the overall danger level. Generated wild map danger fluctuates by ±5 around the overall danger level (minimum Danger 1), while settlement maps have Danger 0.

- Maps use a square tile grid (not isometric)
- Maps are square, with equal width and height
- Each map has a Danger rating that decides the level and difficulty of enemies
- Each map has a biome type (field, forest, mountain, cave, beach, ocean)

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

- Wild maps are 50 x 50 tiles
- NPC settlements are 50 x 50 to 100 x 100 tiles
- Player settlements start at 50 x 50 tiles
- Player settlements can expand up to 100 x 100 tiles

## Fog of War

- Newly generated maps start covered in fog of war
- Fog of war clears as players explore tiles
- Cleared fog of war is shared across all players

## Map Danger and Enemy Spawning

- Overall danger level equals 1 plus the lowest player's reputation divided by 100
- Wild map Danger rating fluctuates between -5 and +5 of the overall danger level
- Wild map Danger rating cannot fall below 1
- Settlement tiles have a Danger rating of 0
- Enemy levels on a map spawn between -3 and +3 of the map's Danger rating
- Spawned enemy level cannot fall below 1
- Wild maps spawn at most 20 enemies
- Biomes use placeholder tile art until dedicated art is provided

## Tile Vision and Fog Exploration

- Tile vision is categorized into three states: Visible, Explored but not visible, and Not explored and not visible
- Visible tiles are bright and display real-time updates
- Explored but not visible tiles are dimmer and display their last-seen state without real-time updates until re-entering vision
- Not explored and not visible tiles are covered in grey mist fog of war
- Weekly reset on unclaimed maps resets fog of war back to unexplored (see `WKC-7`)

# World Map

The world map connects all local maps.

- The world map uses an infinite procedural square tile grid
- A world map step costs 5 turns (see [[Requirements/Turn Rules#What a Turn Costs\|TR-15]])
- A world map step is paid up front and time passes sequentially (see [[Requirements/Turn Rules#What a Turn Costs\|TR-16]])
- Player characters appear on the world map as their character sprite
- Party members move with the player character as a single unit on the world map
- Players enter a local map by clicking an icon above the player's tile or pressing 'E'
- Entering a local map costs 0 turns and generates the map if it does not exist
- Each world map tile maps to a distinct local map
- World map tiles generate based on Simplex noise
- World map generation is deterministic based on the world seed
- World map generation creates biomes matching local map biomes (see `MAP-4`)
- Local maps generated from the world map use the tile's biome
- Each player has their own camera view on the world map
- Fog of war applies to the world map and clears per tile as players explore (see [[#Fog of War]])
- Moving on the world map trains character progression skills based on biomes traversed
- The world map displays player position coordinates
- Players can open a minimap view of the explored world map
- World map generation creates roads connecting NPC settlements
- Moving along roads on the world map costs 3 turns per step instead of 5
- NPC settlements spawn on the world map at generated locations
- World map tiles display icons for settlements, dungeons, and special locations
- Walking off the edge of any local map transitions the character to the world map on that tile's position
- Transitioning to the world map places the character on the corresponding world map tile
- All party members transition to the world map together with the player
- Exiting a local map with party members maintains party formation on the world map
- World map tiles show their Danger rating (see `MAP-3`)
- Wild map generation on the world map uses noise-based feature placement for trees, rocks, and water
- Players can place map markers on the world map with custom names and icons

# Dungeons

- Dungeons spawn as special locations on the world map with higher Danger ratings
- Dungeons consist of multiple descending map layers connected by ladders (see [[Requirements/Settlement#Ladders]])
