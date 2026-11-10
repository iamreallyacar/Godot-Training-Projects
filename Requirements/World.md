# World

## Maps

A map is any explorable area. A local map is a map that is entered from the world map.

### Map Properties

- Maps use a square tile grid, not isometric
- Tiles: 48 x 48
- Maps are square, with equal width and height
- Each map has a biome
- Each map has a Danger rating
- A settlement is any map claimed by a faction (see [[Requirements/Settlement]])
- Settlements have a Danger rating of 0

### Map Sizes

- Wild maps are 50 x 50 tiles
- Dungeon layers are 50 x 50 tiles
- NPC settlements are hand-designed maps with a fixed size each
- Player settlements start at 50 x 50 tiles
- Player settlements can expand up to 100 x 100 tiles
- Player settlement expansion: method [?], steps [?], cost [?]

### Terrain

- Every tile has a ground
- [Provisional] The grounds are grass, forest floor, dirt and water
- [Provisional] Grass is drawn as one of 3 variants, flat, medium and tall, picked from the tile's position so every player sees the same one
- [Provisional] Nothing can stand on water
- [Provisional] A map's ground is kept in the save, as it is not worked out again from the seed: rules can change it

### Biomes

Biomes use placeholder tile art until dedicated art is provided. A settlement is not a biome.

This table is content, to be moved to content data.

| Biome | Tile Texture | Terrain Features | Typical Resources |
| :--- | :--- | :--- | :--- |
| Field | Grass / Dirt | Open flatlands, plains | Wild herbs, seeds |
| Forest | Grass / Forest | Dense tree groves | Wood logs, branches |
| Mountain | Mountain stone | Rocky hills, stone ridges | Stone, ore deposits |
| Cave | Cave floor / wall | Enclosed subterranean caverns | Deep minerals, gems |
| Beach | Sand / Beach tile | Coastal sandy shoreline | Sand, clay, shells |
| Ocean | Ocean water | Water barriers, islands | Water, fish |

- NPC settlements have a biome

### Wild Map Generation

- [Provisional] Until the world map exists, a new game is two wild maps, a Field map and a Forest map, and the player starts on the center tile of the Field map
- [Provisional] A Slime stands 3 tiles right and 2 up from the center of each First Slice map
- [Provisional] A Troll stands 5 tiles left and 3 up from the center of the Forest map
- Wild maps place trees, rocks and water using noise
- [Provisional] A wild map is generated from the world seed and its map id, so the same seed gives the same map; the random numbers of play are separate
- [Provisional] A map's ground is noise-shaped patches of its biome's two tile textures: Field is grass with dirt patches, and Forest is forest floor with grass patches
- [Provisional] Trees grow on 1 tile in 2 of noise-shaped groves, which comes to about 1 tile in 18 of a Field and 1 tile in 3 of a Forest
- [Provisional] Of the tiles with no tree or water, a rock lies on 1 in 67 of a Field and 1 in 33 of a Forest
- [Provisional] Water fills the top of a noise layer, about 1 tile in 18 of either biome
- [Provisional] Nothing is generated within 4 tiles of the center, nor on a straight line from the center to each object content places, so a player can always reach the Trail and the enemies
- A wild map is generated from its tile's biome
- A wild map is generated from its tile's Danger rating

### Danger

- The overall danger level is 1 plus the lowest Reputation among player characters in play, divided by 100 and rounded down
- A wild map's Danger rating is the overall danger level plus a random whole number from -5 to +5
- Every whole number from -5 to +5 is equally likely
- A wild map's Danger rating cannot fall below 1
- A map's Danger rating is generated when a player first walks onto its world map tile
- A map's Danger rating stays fixed until the map resets
- After a reset, a map's Danger rating is generated again when a player next walks onto its world map tile
- Reputation rules are in [[Requirements/Quests#Reputation]]

### Enemy Spawning

- Enemy levels on a map are the map's Danger rating plus a random whole number from -3 to +3
- Every whole number from -3 to +3 is equally likely
- Enemy levels cannot fall below 1
- Wild maps spawn at most 20 enemies
- [Provisional] A wild map spawns `min(20, 5 + Danger Rating / 2 + rnd(6))` enemies
- Which content entries spawn in each biome is content

### Fog of War

- Fog of war applies to local maps only
- Each player has their own fog of war
- A newly generated map starts fully unexplored for every player
- Tiles a player sees become explored for that player only
- Fog of war is cleared when a map resets (see [[Requirements/Time#Weekly Cycle]])

#### Tile Vision

- Each tile is in one of three states for each player: Visible, Explored but not visible, or Not explored
- Visible tiles are bright
- Visible tiles show real-time updates
- Explored but not visible tiles are dimmer
- Explored but not visible tiles show their last seen state
- Explored but not visible tiles do not show real-time updates until they become Visible again
- Not explored tiles are covered in grey mist

## World Map

The world map connects all local maps. It has no fog of war and is fully visible.

### Layout

- The world map is an infinite grid of square tiles
- The world map is generated procedurally using Simplex noise
- World map generation is deterministic from the world seed
- Each world map tile has exactly one local map
- A world map tile's biome is one of the biomes in the Biomes table
- A local map uses the biome of its world map tile
- NPC settlements spawn on the world map at generated locations
- Dungeons spawn on the world map at generated locations (deferred, see [[Requirements/World#Dungeons]])
- Dungeons have higher Danger ratings than wild maps
- A player settlement is a world map tile that has been claimed

### Roads

- Roads are generated on the world map
- Roads connect only NPC settlements
- Roads look different from other world map tiles
- Roads have no gameplay effect

### Movement

- A world map step is fast in map time and advances the clock by a large amount
- A world map step costs 1 turn (see [[Requirements/Turn Rules#What a Turn Costs]])
- A world map step advances the clock by 3 hours
- Roads do not change a world map step
- A world map step drains Hunger and Sleep and runs down buffs by those 3 hours for the player and their party members
- A world map step is paid up front and time passes sequentially (see [[Requirements/Turn Rules#What a Turn Costs]])
- Each player is shown on the world map as their character sprite
- Players can be on different world map tiles at the same time
- Each player has their own camera on the world map
- Party members move with their player as a single unit
- Party members are NPCs that a player has allowed to follow them

### Entering and Leaving Maps

- A player enters a local map by clicking the enter icon above their tile or pressing E
- Entering a local map costs 0 turns
- Entering a local map generates it if it does not exist yet
- Party members enter the local map together with their player
- Walking off the edge of a local map moves the player to that map's tile on the world map
- Party members leave the local map together with their player
- Party formation is kept when entering or leaving a local map
- [Provisional] Until the world map exists, the two First Slice maps are joined by a Trail: one fixed object on each map, 3 tiles left and 2 down from the Field map's center and on the Forest map's center
- [Provisional] Stepping onto a Trail moves the character to the Trail on the other map, as a building ladder does (see [[Requirements/Settlement#Ladders]]); arriving on a Trail does not take it
- [Provisional] Taking a Trail is an ordinary step and costs its one turn
- [Provisional] A Trail with an enemy character on its far side blocks the step

## Dungeons

- Deferred: not in the first version (see [[README#First-Version Scope]])
- Each dungeon has several layers
- Layers per dungeon, fixed or random: [?]; Danger rises per layer: [?]
- Each layer is a separate map
- Each dungeon layer has a ladder up
- Each dungeon layer except the deepest has a ladder down
- A ladder down leads to the ladder up of the next deeper layer
- A ladder up leads to the ladder down of the previous layer
- The ladder up of the first layer leads to the dungeon's world map tile
- The ladder up of the first layer is the dungeon's only exit
- Dungeon ladders are different from building ladders
- Walking off the edge of a dungeon layer does not leave the dungeon
