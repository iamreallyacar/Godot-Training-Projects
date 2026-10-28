# Terminology

- Claimed Map: Any map that is claimed
- Settlement: Player or NPC settlement
- Home Settlement: The settlement the player calls home
- NPC settlements are pre-generated towns and villages with NPC residents
- Player settlements are maps claimed by players
- A settlement is a claimed map with an active Settlement Management Board (see [[#Building]])

# Claiming a Settlement

- Any wild map can be claimed with a Land Deed
- Land Deeds can be bought from officials in NPC settlements
- NPC settlements cannot be claimed
- Other players' settlements cannot be claimed
- Claiming a map places a Settlement Management Board at the center of the map
- Players can claim multiple settlements
- Claimed settlements are persistent and do not reset on the weekly cycle (see [[Requirements/World#Weekly Cycle]])
- The first claimed settlement automatically becomes the player's Home Settlement
- Additional claimed settlements become secondary settlements unless designated as home (see [[#Home Settlement]])

# Home Settlement

- Each player has at most one Home Settlement at any time
- Defeated players respawn at their Home Settlement (see [[Requirements/Death#Player Defeat]])
- Players can change their Home Settlement using the Settlement Management Board (see `CLM-5`)
- If a player has no Home Settlement, they respawn at the starting town
- Players can fast travel to their Home Settlement from anywhere on the world map
- Fast travel to Home Settlement costs 0 turns and has a 24-hour cooldown

# Settlement Attributes

- Settlement Danger rating is always 0 (no hostile monster spawns, see [[Requirements/World#Map Properties]])
- Settlements track Prosperity, which increases with population, building quality, and completed production
- Settlements track current and max Population (NPCs with resident status: `AFL-2`; livestock excluded: `ROL-26`)

# Building

- Building can be done on any map (maps that are not settlements reset weekly, see `WKC-2`)
- Permanent facilities, stations, and houses require claimed land to avoid being reset (see `WKC-6`)
- Construction permissions apply everywhere on player-owned land
- All players have permission to construct on player-owned settlements
- Grabbing a building part or furniture as carried furniture displays it held above the character's head
- While carrying furniture, hovering the mouse cursor over the map displays a placement silhouette on tile boundary edges
- Middle-clicking while carrying furniture rotates the placement silhouette between horizontal and vertical orientations
- Right-clicking the map while carrying furniture pathfinds to the placement edge and places the structure down
- Left-clicking the map while carrying furniture moves the character to that tile without placing or canceling the carried furniture
- Left-clicking the player character while carrying furniture cancels placement and returns the item to inventory
- Placed furniture, walls, and doors can be picked up by hand with right-click when hands are empty, returning them to carried furniture
- Placed furniture, walls, and doors can be mined with an active pickaxe, returning the item whole to the player's inventory
- Dismantling placed furniture, walls, or doors into component materials requires a hammer (see [[Ideas#Dismantling Table]])

### Construction Territory & Permission Matrix

| Map Context | Construction Permitted | Retrieval Mode: Empty Hands | Retrieval Mode: Active Pickaxe | Weekly Reset Behavior | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Wild / Unclaimed Map** | Permitted (`BLD-1`) | Grabs as carried furniture (`BLD-11`) | Mines directly to inventory (`BLD-12`) | Wiped completely on weekly reset (`WKC-6`) | Implemented |
| **Player Settlement** | Permitted (`BLD-2`) | Grabs as carried furniture (`BLD-11`) | Mines directly to inventory (`BLD-12`) | Permanently preserved (`CLM-7`) | Implemented |
| **NPC Settlement / Town**| Forbidden (`BLD-3`)| Forbidden | Forbidden | Protected town structures | Implemented |

# Ladders

- Ladders can be bought or crafted
- Buildings support up to 2 vertical floors: the Ground Floor and the First Floor
- Walls of a room with a ladder cannot be mined or dismantled
- A ladder cannot be removed until the upper floor is completely empty
- Enclosing a ground-floor room with walls and doors generates a flat roof platform that acts as the First Floor foundation
- Ladders can only be placed against the visible side of a horizontal inside wall
- Stepping onto a ladder tile transitions the character to the matching ladder tile on the other floor
- Clicking a ladder tile while standing on it toggles between the Ground Floor and First Floor
- First Floor elements share the same grid coordinates as the Ground Floor, rendered dynamically above Ground Floor elements
- Entering an enclosed ground-floor room hides that room's roof to reveal interior entities and furniture
- The perimeter edges of a roof platform are impassable; characters cannot walk off the edge
- Pathfinding between floors routes characters through the ladder
- Enclosed ground-floor rooms generate roof platforms using the map biome's base floor tile
- An enclosed room can have at most one ladder

# Production Queue

- The Settlement Management Board contains a production queue for crafting orders
- Residents assigned to Crafting jobs are assigned to production stations through the Settlement Management Board (see `ROL-17`)
- Crafting orders in the queue consume materials from settlement storage
- Finished items from the production queue are deposited into settlement storage

# Storage

- Settlement storage uses physical chests placed in the settlement
- All chests in a settlement share a pooled storage accessible from the Settlement Management Board
- Storage capacity increases with each chest placed in the settlement

# NPC Roles

NPC settlement map sizes are in [[Requirements/World#Map Sizes|MAP-6]]. Weekly replacement of deceased fixed-role NPCs is in [[Requirements/World#Weekly Cycle|WKC-1]].

- NPC settlements contain a Healer NPC who revives fallen companions immediately (see `DTH-12`)
- NPC settlements contain General Merchants who buy and sell general goods
- NPC settlements contain Slave Merchant NPCs that sell slaves (see `COM-4`)
- NPC settlements contain Blacksmith NPCs who sell equipment and repair gear
- NPC settlements contain Tavern Keepers who sell food and drink
- NPC settlements contain Pet Merchant NPCs that sell pets (see `COM-8`)
- NPC settlements contain Therapist NPCs who treat Humiliation for a Moni fee (see `HUM-4`–`HUM-7`)
