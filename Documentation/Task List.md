# Task List

## Current Tasks

- All current tasks are done

## Long Term Plan

1. Phase 1 – Finish equipment
2. Phase 2 – Progression
3. Phase 3 – Map variety and danger
4. Phase 4 – Home settlement
5. Phase 5 – Building and tools

## Graphics

- This section is managed by the user, ignore this section

1. Figure out art development pipeline
2. Texture for map tiles 48 x 48:
	1. Grass Tile
	2. Dirt Tile
3. Texture for world map tiles 48 x 48:
	1. Field
	2. Forest
	3. Home
4. Draw icons 32 x 32 for:
	1. Sword
5. Draw tree and wood
6. Adjust UI
7. Figure out how cultivation fits into the game

## Development

- This section is managed by the user, ignore this section

1. Considering refactoring project code
2. Considering checking test cases, and removing unmeaningful tests
3. Considering answering questions
4. Considering migrating ideas to features

### **2. Map Danger Rating & Biomes (Phase 3)**

Currently, wild maps generate uniform tiles and static enemies without danger scaling or environmental rules.

- **Fundamental Requirements:**
    - `MAP-3` `[High]` – Each map has a Danger rating that decides the level and difficulty of enemies.
    - `MAP-4` `[High]` – Each map has a biome type (field, forest, mountain, cave, beach, ocean).
- **What They Enable:**
    - **Enemy Scaling & Resets** (`WKC-4` `[High]`): Spawning and regenerating appropriate enemy levels and compositions on weekly reset.
    - **World Map UI** (`WLM-26` `[Medium]`): Displaying danger ratings on world map tiles.
    - **Dungeons** (`DNG-1`, `DNG-2`): Danger-based dungeon generation and difficulty scaling.
    - **Biome Resource Spawning**: Defining tile layouts, resource gathering drops, and exploration team yields (`ROL-10`).

---

### **3. Starting Settlement & Claimed Land System (Phase 4)**

All maps currently operate as wild, transient maps. There is no data structure for claimed settlements or settlement persistence.

- **Fundamental Requirements:**
    - `CLM-1` `[High]` – Every playthrough starts with one fixed starting settlement owned by the player.
    - `HOM-1` `[High]` – The starting settlement is the default Home Settlement.
    - `HOM-3` `[High]` – New games spawn the player at the center of their Home Settlement.
    - `CLM-7` `[Medium]` – Claimed settlements do not reset weekly (exempt from `WKC-2`).
- **What They Enable:**
    - **Defeat Respawn Anchor** (`DTH-1`, `DTH-5`): Respawning the player and companions at their actual home settlement rather than a fallback coordinate.
    - **Settlement State & Attributes** (`SAT-1`–`SAT-3`): Faction ownership, fertility, and population caps.
    - **Resident & Housing Systems** (`CLM-5`, `HOM-2`, `ROL-5`, `ROL-6`, `ROL-20`): Assigning NPCs to jobs and housing.
    - **Permanent Construction** (`BLD-1`, `BLD-2`): Preventing buildings and facilities from being wiped on weekly map resets.
    - **Automated Production & Storage** (`CLM-6`, `PQU-1`–`PQU-4`, `PST-1`, `STG-1`, `SST-1`–`SST-3`): Settlement management boards and storage filters.

---

### **4. Interactive Structures: Walls & Doors (Phase 5)**

Movement and tile blocking exist, but dynamic structures with line-of-sight and stateful blocking do not.

- **Fundamental Requirements:**
    - `BLP-1` `[High]` – Walls block movement and vision.
    - `BLP-2` `[High]` – Doors can be open (passable) or closed (blocks movement and vision).
- **What They Enable:**
    - **Building System** (`BLD-1`, `BLD-2`): Constructing houses and rooms.
    - **Ladders & Multi-floor Buildings** (`LAD-2`–`LAD-4`): Placing ladders against walls to create upper floors.
    - **Room Validation for Residents**: Enclosing rooms to satisfy resident housing requirements.
    - **Tactical Vision & Combat Line of Sight**: Blocking ranged attacks and auto-combat targeting through obstacles.

---

### **5. Gathering Tools & Resource Harvesting (Phase 5)**

Tile interaction currently only covers walking, picking up, and dropping items.

- **Fundamental Requirements:**
    - `TLS-1` `[High]` – Axes chop trees.
    - `TLS-2` `[High]` – Pickaxes mine rocks.
- **What They Enable:**
    - **Material Acquisition**: Sourcing wood and stone needed for construction (`BLD-1`), ladders (`LAD-1`), and crafting stations (`PST-1`).
    - **Collection Skill Training** (`SKL-10`, `SKL-1`): Leveling chopping and mining skills through active use.
    - **Land Clearing**: Clearing map tiles for base expansion and building.

---

### **6. Party Following & Companion AI**

NPC AI currently only supports wandering and attacking when hostile.

- **Fundamental Requirements:**
    - `CHR-7` `[Medium]` – A player can lead a party of up to 8 friendly NPCs.
    - `TEM-10` `[High]` – Friendlies automatically fight Hostiles without waiting for the player.
    - `ROL-3` `[Medium]` – Party members follow the player instead of wandering.
- **What They Enable:**
    - **World Map Travel** (`WLM-5`, `WLM-15`, `WLM-24`, `WLM-25`): Party members following across map transitions and on the world map.
    - **Party Combat** (`ROL-4`, `ACB-5`–`ACB-7`): Companion auto-combat execution.
    - **Party Defeat & Healing** (`DTH-5`, `DTH-11`, `DTH-12`): Companion death, town healer revivals, and 7-day respawn timers.