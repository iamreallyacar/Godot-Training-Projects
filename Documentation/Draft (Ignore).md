This file is made for the user to write copy and paste texts. Kindly ignore this file

### Interactive Structures: Walls & Doors (Phase 5)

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

### Gathering Tools & Resource Harvesting (Phase 5)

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
