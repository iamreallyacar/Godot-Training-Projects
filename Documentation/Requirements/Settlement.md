# Terminology

- Claimed Map: Any map that is claimed
- Settlement: Player or NPC settlement
- Home Settlement: The settlement the player calls home

| ID    | Requirements                                                                                | Priority |
| ----- | ------------------------------------------------------------------------------------------- | -------- |
| TRM-1 | NPC settlements are pre-generated towns and villages with NPC residents                     | Medium   |
| TRM-2 | Player settlements are maps claimed by players                                              | Medium   |
| TRM-3 | A settlement is a claimed map with an active Settlement Management Board (see [[#Building]]) | Medium   |

# Claiming a Settlement

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| CLM-1 | Any wild map can be claimed with a Land Deed                                                                          | Implemented |
| CLM-2 | Land Deeds can be bought from officials in NPC settlements                                                            | Medium      |
| CLM-3 | NPC settlements cannot be claimed                                                                                     | Implemented |
| CLM-4 | Other players' settlements cannot be claimed                                                                          | Implemented |
| CLM-5 | Claiming a map places a Settlement Management Board at the center of the map                                          | Implemented |
| CLM-6 | Players can claim multiple settlements                                                                                | Implemented |
| CLM-7 | Claimed settlements are persistent and do not reset on the weekly cycle (see [[Requirements/World#Weekly Cycle]])     | Implemented |
| CLM-8 | The first claimed settlement automatically becomes the player's Home Settlement                                       | Implemented |
| CLM-9 | Additional claimed settlements become secondary settlements unless designated as home (see [[#Home Settlement]])      | Medium      |

# Home Settlement

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| HOM-1 | Each player has at most one Home Settlement at any time                                                               | Implemented |
| HOM-2 | Defeated players respawn at their Home Settlement (see [[Requirements/Combat#Player Defeat]])                         | Implemented |
| HOM-3 | Players can change their Home Settlement using the Settlement Management Board (see `CLM-5`)                          | Implemented |
| HOM-4 | If a player has no Home Settlement, they respawn at the starting town                                                 | Implemented |
| HOM-5 | Players can fast travel to their Home Settlement from anywhere on the world map                                       | Low         |
| HOM-6 | Fast travel to Home Settlement costs 0 turns and has a 24-hour cooldown                                               | Low         |

# Settlement Attributes

| ID    | Requirements                                                                                                     | Priority    |
| ----- | ---------------------------------------------------------------------------------------------------------------- | ----------- |
| SAT-1 | Settlement Danger rating is always 0 (no hostile monster spawns, see [[Requirements/World#Map Properties]])       | Implemented |
| SAT-2 | Settlements track Prosperity, which increases with population, building quality, and completed production        | Low         |
| SAT-3 | Settlements track current and max Population (NPCs with resident status: `AFL-2`; livestock excluded: `ROL-26`) | Implemented |

# Building

| ID     | Requirements                                                                                                                        | Priority    |
| ------ | ----------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| BLD-1  | Building can be done on any map (maps that are not settlements reset weekly, see `WKC-2`)                                           | Implemented |
| BLD-2  | Permanent facilities, stations, and houses require claimed land to avoid being reset (see `WKC-6`)                                 | Implemented |
| BLD-3  | Construction permissions apply everywhere on player-owned land                                                                      | Implemented |
| BLD-4  | All players have permission to construct on player-owned settlements                                                                | Implemented |
| BLD-5  | Grabbing a building part or furniture as carried furniture displays it held above the character's head                             | Implemented |
| BLD-6  | While carrying furniture, hovering the mouse cursor over the map displays a placement silhouette on tile boundary edges             | Implemented |
| BLD-7  | Middle-clicking while carrying furniture rotates the placement silhouette between horizontal and vertical orientations               | Implemented |
| BLD-8  | Right-clicking the map while carrying furniture pathfinds to the placement edge and places the structure down                       | Implemented |
| BLD-9  | Left-clicking the map while carrying furniture moves the character to that tile without placing or canceling the carried furniture | Implemented |
| BLD-10 | Left-clicking the player character while carrying furniture cancels placement and returns the item to inventory                    | Implemented |
| BLD-11 | Placed furniture, walls, and doors can be picked up by hand with right-click when hands are empty, returning them to carried furniture | Implemented |
| BLD-12 | Placed furniture, walls, and doors can be mined with an active pickaxe, returning the item whole to the player's inventory           | Implemented |
| BLD-13 | Dismantling placed furniture, walls, or doors into component materials requires a hammer (see [[Ideas#Dismantling Table]])          | Low         |

### Construction Territory & Permission Matrix

| Map Context | Construction Permitted | Retrieval Mode: Empty Hands | Retrieval Mode: Active Pickaxe | Weekly Reset Behavior | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Wild / Unclaimed Map** | Permitted (`BLD-1`) | Grabs as carried furniture (`BLD-11`) | Mines directly to inventory (`BLD-12`) | Wiped completely on weekly reset (`WKC-6`) | Implemented |
| **Player Settlement** | Permitted (`BLD-2`) | Grabs as carried furniture (`BLD-11`) | Mines directly to inventory (`BLD-12`) | Permanently preserved (`CLM-7`) | Implemented |
| **NPC Settlement / Town**| Forbidden (`BLD-3`)| Forbidden | Forbidden | Protected town structures | Implemented |

# Ladders

| ID     | Requirements                                                                                                                | Priority |
| ------ | --------------------------------------------------------------------------------------------------------------------------- | -------- |
| LAD-1  | Ladders can be bought or crafted                                                                                            | Low      |
| LAD-2  | Buildings support up to 2 vertical floors: the Ground Floor and the First Floor                                             | Low      |
| LAD-3  | Walls of a room with a ladder cannot be mined or dismantled                                                                 | Low      |
| LAD-4  | A ladder cannot be removed until the upper floor is completely empty                                                        | Low      |
| LAD-5  | Enclosing a ground-floor room with walls and doors generates a flat roof platform that acts as the First Floor foundation     | Medium   |
| LAD-6  | Ladders can only be placed against the visible side of a horizontal inside wall                                             | Low      |
| LAD-7  | Stepping onto a ladder tile transitions the character to the matching ladder tile on the other floor                       | Medium   |
| LAD-8  | Clicking a ladder tile while standing on it toggles between the Ground Floor and First Floor                                | Low      |
| LAD-9  | First Floor elements share the same grid coordinates as the Ground Floor, rendered dynamically above Ground Floor elements | Medium   |
| LAD-10 | Entering an enclosed ground-floor room hides that room's roof to reveal interior entities and furniture                     | Medium   |
| LAD-11 | The perimeter edges of a roof platform are impassable; characters cannot walk off the edge                                  | Low      |
| LAD-12 | Pathfinding between floors routes characters through the ladder                                                             | Medium   |
| LAD-13 | Enclosed ground-floor rooms generate roof platforms using the map biome's base floor tile                                   | Low      |
| LAD-14 | An enclosed room can have at most one ladder                                                                                | Low      |

# Production Queue

| ID    | Requirements                                                                                                                   | Priority |
| ----- | ------------------------------------------------------------------------------------------------------------------------------ | -------- |
| PQU-1 | The Settlement Management Board contains a production queue for crafting orders                                                | Medium   |
| PQU-2 | Residents assigned to Crafting jobs are assigned to production stations through the Settlement Management Board (see `ROL-17`) | Medium   |
| PQU-3 | Crafting orders in the queue consume materials from settlement storage                                                         | Medium   |
| PQU-4 | Finished items from the production queue are deposited into settlement storage                                                 | Medium   |

# Storage

| ID    | Requirements                                                                                                  | Priority |
| ----- | ------------------------------------------------------------------------------------------------------------- | -------- |
| SST-1 | Settlement storage uses physical chests placed in the settlement                                              | Medium   |
| SST-2 | All chests in a settlement share a pooled storage accessible from the Settlement Management Board             | Medium   |
| SST-3 | Storage capacity increases with each chest placed in the settlement                                           | Medium   |

# NPC Roles

NPC settlement map sizes are in [[Requirements/World#Map Sizes|MAP-6]]. Weekly replacement of deceased fixed-role NPCs is in [[Requirements/World#Weekly Cycle|WKC-1]].

| ID    | Requirements                                                                                       | Priority |
| ----- | -------------------------------------------------------------------------------------------------- | -------- |
| NST-1 | NPC settlements contain a Healer NPC who revives fallen companions immediately (see `DTH-12`)      | Medium   |
| NST-2 | NPC settlements contain General Merchants who buy and sell general goods                           | Medium   |
| NST-3 | NPC settlements contain Slave Merchant NPCs that sell slaves (see `COM-4`)                         | Low      |
| NST-4 | NPC settlements contain Blacksmith NPCs who sell equipment and repair gear                         | Medium   |
| NST-5 | NPC settlements contain Tavern Keepers who sell food and drink                                     | Medium   |
| NST-6 | NPC settlements contain Pet Merchant NPCs that sell pets (see `COM-8`)                             | Low      |
| NST-7 | NPC settlements contain Therapist NPCs who treat Humiliation for a Moni fee (see `HUM-4`–`HUM-7`)  | Low      |
