# Items

| ID    | Requirements                                                             | Priority    |
| ----- | ------------------------------------------------------------------------ | ----------- |
| ITM-1 | Eating food gives exp to the food's related attribute (see `PRG-3`)       | Medium      |
| ITM-2 | Items have a stack limit between 1 (unstackable) and 999                 | Implemented |
| ITM-3 | All items have a material                                                | Medium      |
| ITM-4 | All items have a quality                                                 | Medium      |
| ITM-5 | Item value is calculated from item type, material, and quality           | Medium      |
| ITM-6 | Pasture is a farmable crop consumed by livestock for production (see `ROL-29`) | Medium      |

# Inventory

| ID     | Requirements                                                                                                   | Priority    |
| ------ | -------------------------------------------------------------------------------------------------------------- | ----------- |
| INV-1  | Inventory is limited only by slots (100 slots, see `GSC-19`), with no weight limit                              | Implemented |
| INV-2  | Picking up items merges into matching stacks before using empty slots                                          | Implemented |
| INV-3  | Moving items between inventory or equipment slots costs 0 turns                                                | Implemented |
| INV-4  | Left-clicking an inventory item picks it up with the cursor                                                    | Implemented |
| INV-5  | Right-clicking an inventory item fast-equips it                                                                | High        |
| INV-6  | Middle-clicking an inventory item opens a context menu with actions not handled by left or right click         | High        |
| INV-7  | Selecting Grab from the middle-click context menu makes the player character hold the item                     | High        |
| INV-8  | Right-clicking a Friendly NPC while holding an item gives that item to the NPC as a gift or tribute (see `COM-6`) | High     |
| INV-9  | Gifting or offering tribute to an NPC is capped at once per in-game day per NPC (see `RCT-5`)                  | Medium      |
| INV-10 | Each 100 Moni of calculated item value from tribute or confiscation grants 1 point of Affinity (`ITM-5`) | Medium |

# Ground Items

| ID    | Requirements                                                                                | Priority    |
| ----- | ------------------------------------------------------------------------------------------- | ----------- |
| GRD-1 | Items on the ground sit on a map tile with a stack count                                    | Implemented |
| GRD-2 | Walking onto a tile with items picks them up automatically without extra turn cost          | Implemented |
| GRD-3 | Clicking your own tile picks up items on that tile, costing one turn                        | Implemented |
| GRD-4 | If inventory is full, as much as fits is picked up and the rest stays on the ground         | Implemented |
| GRD-5 | Dropping an item puts it on the player's tile, costing one turn                             | Implemented |
| GRD-6 | Dropping an item onto matching items merges stacks up to the stack limit                    | Implemented |

# Production Stations

Used by production skills and the [[Requirements/Settlement#Production Queue|production queue]].

| ID    | Requirements                                                                                      | Priority |
| ----- | ------------------------------------------------------------------------------------------------- | -------- |
| PST-1 | Production stations exist for Crafting, Carpentry, Stonework, Blacksmithing, and Cooking          | Medium   |

### Production Station Catalog

| Station | Production Skill | Primary Crafting Outputs / Function | Placement Requirement | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Crafting Station** | Crafting | General tools, basic survival items, cloth, primitive gear | Settlement or indoor tile | Medium |
| **Carpentry Station**| Carpentry | Wooden furniture, wooden walls, wooden doors, chests | Settlement or indoor tile | Medium |
| **Stonework Station**| Stonework | Stone blocks, stone walls, stone statues, masonry parts | Settlement or indoor tile | Medium |
| **Blacksmith Station**| Blacksmithing | Metal weapons (swords, maces, spears), metal armor, shields | Settlement or indoor tile | Medium |
| **Cooking Station**  | Cooking | Prepared meals, dried rations, brewed tea, medicine | Settlement or indoor tile | Medium |

# Storage

| ID    | Requirements                                                                     | Priority |
| ----- | -------------------------------------------------------------------------------- | -------- |
| STG-1 | Chests store items on settlement maps (see [[Requirements/Settlement#Storage]]) | Medium   |

# Settlement Management

| ID    | Requirements                                                                | Priority |
| ----- | --------------------------------------------------------------------------- | -------- |
| SMB-1 | The Settlement Management Board is an object used to manage the settlement | Medium   |

# Building Parts

| ID    | Requirements                                                                                                    | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------- | ----------- |
| BLP-1 | Walls block movement and vision across their tile boundary edge (see `BLP-4`)                                   | Implemented |
| BLP-2 | Doors block vision and automatically open when walked through, allowing movement without costing an extra turn  | Implemented |
| BLP-3 | Ladders connect map layers (see [[Requirements/Settlement#Ladders]])                                            | Medium      |
| BLP-4 | Walls and doors are placed on the boundary edge between two adjacent tiles rather than occupying a full tile    | Implemented |
| BLP-5 | Walls block movement and vision strictly across their shared tile edge, allowing movement along adjacent tiles  | Implemented |
| BLP-6 | Wall corners join seamlessly with horizontal walls rendering over vertical walls, blocking passage through the corner | Implemented |
| BLP-7 | Doors display an open visual when a character occupies an adjacent tile, and display a closed visual when unoccupied | Implemented |
| BLP-8 | Front-facing wall and door sprites are 48 px wide and 54 px tall                                                | Implemented |
| BLP-9 | Side-facing wall and door sprites are 6 px wide and 96 px tall                                                  | Implemented |

### Building Parts Catalog

| Structure Type | Placement Geometry | Blocks Movement | Blocks Vision | Interaction / Openable | Sprite Dimensions | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Wall (Front)** | Horizontal tile edge | Yes | Yes | No | 48 x 54 px | Implemented |
| **Wall (Side)** | Vertical tile edge | Yes | Yes | No | 6 x 96 px | Implemented |
| **Door (Front)** | Horizontal tile edge | Opens on pass | Yes (closed) | Auto-opens when adjacent | 48 x 54 px | Implemented |
| **Door (Side)** | Vertical tile edge | Opens on pass | Yes (closed) | Auto-opens when adjacent | 6 x 96 px | Implemented |
| **Ladder** | Tile surface | No | No | Transitions layer | 48 x 48 px | Medium |

# Tools

| ID    | Requirements                                                                                                              | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------------------------- | ----------- |
| TLS-1 | Axes chop trees                                                                                                           | Implemented |
| TLS-2 | Pickaxes mine rocks                                                                                                       | Implemented |
| TLS-3 | Shovels dig ground                                                                                                        | Medium      |
| TLS-4 | Tools are held in hand from the Tool Belt or inventory without occupying equipment weapon slots (see `GSC-37`, `GSC-40`) | Implemented |
| TLS-5 | Tools have infinite durability and do not break or degrade from use                                                       | Implemented |
| TLS-6 | Natural resources (trees, rocks, ore deposits) cannot be picked up by hand and require the appropriate tool to harvest   | Implemented |
| TLS-7 | Chopping a tree or mining a rock removes the obstacle and converts the tile into an empty walkable tile                  | Implemented |
| TLS-8 | Resources collected from tools automatically enter the player's inventory, with excess dropping onto the player's tile (see `GRD-4`) | Implemented |
| TLS-9 | Natural resources require 3 turns of harvesting to collect                                                                | Implemented |

### Tool Archetypes Catalog

| Tool | Target Obstacle / Tile | Primary Harvest Output | Turns Required | Trained Skill | Durability | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Axe** | Trees, wooden stumps | Wood logs, branches | 3 turns | Chopping (`SKL-10`) | Infinite (`TLS-5`) | Implemented |
| **Pickaxe** | Rocks, stone walls, ore veins | Stone, ore, minerals | 3 turns | Mining (`SKL-10`) | Infinite (`TLS-5`) | Implemented |
| **Shovel** | Soil, mud, sand tiles | Dirt, clay, sand | 3 turns | Digging (`SKL-10`) | Infinite (`TLS-5`) | Medium |

# Equipment

## Equipment Types

| ID    | Requirements                                                      | Priority    |
| ----- | ----------------------------------------------------------------- | ----------- |
| EQP-1 | Weapon types: Sword, Mace, Spear (melee), Bow (ranged), Shield    | Implemented |
| EQP-2 | Armour types: Helmet, Chestplate, Leggings, Boots                 | Medium      |
| EQP-3 | Accessory types: Necklace, Ring, Cape                             | Low         |
| EQP-4 | Equipment gives no bonuses to magic or mystical arts              | Low         |

## Equipment Slots

| ID    | Requirements                                                        | Priority    |
| ----- | ------------------------------------------------------------------- | ----------- |
| EQP-5 | Dedicated ranged slot for bows, separate from hand slots            | Implemented |
| EQP-6 | Main hand holds melee weapons only                                  | Implemented |
| EQP-7 | Off hand holds melee weapons or shields                             | Implemented |

## Wielding Styles

Each style has its own skill (see `SKL-14`).

| ID     | Requirements                                                                                | Priority    |
| ------ | ------------------------------------------------------------------------------------------- | ----------- |
| EQP-8  | Two-handed style applies when one hand has a melee weapon and the other is empty            | Medium      |
| EQP-9  | Characters can equip a melee weapon in each hand simultaneously                             | Implemented |
| EQP-10 | Any melee weapon can be dual wielded, including two spears                                  | Implemented |
| EQP-11 | Ranged attacks use the ranged slot without swapping weapons                                 | Implemented |
| EQP-12 | Dual wield style applies combat bonuses when a melee weapon is in each hand (see `SKL-14`) | Medium      |

### Equipment Archetypes & Slots Catalog

| Equipment Subtype | Category | Slot | Hand / Equip Rule | Associated Skill | Primary Benefit | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Sword** | Melee Weapon | Main hand / Off hand | 1-Handed or 2-Handed | Sword (`SKL-11`) | Balanced physical damage | Implemented |
| **Mace** | Melee Weapon | Main hand / Off hand | 1-Handed or 2-Handed | Mace (`SKL-11`) | High base damage, armor penetration | Implemented |
| **Spear** | Melee Weapon | Main hand / Off hand | 1-Handed or 2-Handed | Spear (`SKL-11`) | High reach / critical strike chance | Implemented |
| **Bow** | Ranged Weapon| Ranged slot | Ranged slot only (`EQP-5`)| Bow (`SKL-13`) | Distance physical attack (range 5) | Implemented |
| **Shield** | Off Hand Armor| Off hand | Off hand only (`EQP-7`) | Shield (`SKL-14`) | Def bonus, incoming attack blocking | Implemented |
| **Helmet** | Armour | Head | 1 per humanoid | — | Def, head protection | Medium |
| **Chestplate** | Armour | Body | 1 per humanoid/creature | — | Def, torso protection | Medium |
| **Leggings** | Armour | Legs | 1 per humanoid | — | Def, leg protection | Medium |
| **Boots** | Armour | Feet | 1 per humanoid | — | Def, movement bonus | Medium |
| **Necklace** | Accessory | Neck | 1 per character | — | Stat bonuses / traits | Low |
| **Ring** | Accessory | Finger | Up to 2 per character | — | Stat bonuses / traits | Low |
| **Cape** | Accessory | Back | 1 per character | — | Eva / defense | Low |

# Currency

Quest currencies are in `SQS-9`.

| ID    | Requirements                       | Priority |
| ----- | ---------------------------------- | -------- |
| CUR-1 | Moni is the main currency          | Medium   |
| CUR-2 | Merchants trade using Moni         | Medium   |
