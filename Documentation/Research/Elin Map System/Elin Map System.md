# Elin Map Dimensions & World Navigation System

This document outlines the map sizing conventions, world map dimensions, and time/turn travel mechanics in *Elin*.

---

## 1. Map Sizing Breakdown

All local maps in *Elin* are 2D tile-grid matrices with vertical elevation layers.

| Map Type | Typical Grid Dimensions | Details / Constraints |
| :--- | :--- | :--- |
| **Player Base (Starting)** | **31 × 31 tiles** | Starting usable boundary (e.g. Meadows base). Centered on an odd grid coordinate. |
| **Player Base (Max Expanded)** | **~98 × 98 to 100 × 100 tiles** | Expanded perimeter using gold bars via Home Ledger / Maid. Max vanilla boundary. |
| **Random Wilderness Encounters** | **~50 × 50 to 60 × 60 tiles** | Generated when stepping into an unmapped overworld tile (plains, forest, snow). |
| **Nefia (Procedural Dungeons)** | **~40 × 40 to 60 × 60 tiles** | Varies by floor archetype (caverns vs corridors). Boss arenas/Great Halls are ~25×25 to 35×35. |
| **Small / Medium Towns** | **~50 × 50 to 65 × 65 tiles** | Fixed hand-crafted layout (e.g., Vernis, Port Kapul, Derphy). |
| **Large Cities (Lumiest, Palmia)** | **~75 × 75 to 90 × 90 tiles** | Palmia is one of the largest maps (~80×80 to 90×90) to house palace grounds, plaza, and shops. |

> [!NOTE]
> **Enclosed Room Size Limit**: In player bases/settlements, an enclosed room recognized by the engine cannot exceed **2,000 tiles** in area; exceeding this threshold breaks room designation unless subdivided with walls/doors.

---

## 2. World Map (Overworld) Dimensions

* **Grid Size:** Approximately **184 × 184 tiles** (~33,856 total global tiles).
* **Scope:** Contains the entire region of North Tyris, fixed storyline landmarks, major cities, player base plots, and dynamic procedural dungeons (Nefia) that refresh and despawn.

---

## 3. World Map Movement & Time Conversion

### In-Game Time per Tile
* **Base Travel Time:** **180 minutes (3 in-game hours)** per tile step under clear weather and standard terrain.
* **Turn Equivalent (at 100 Speed):**
  * Baseline speed (100) advances the world clock at roughly **~96 turns per hour** (~1.6 turns/minute).
  * Stepping across **1 world map tile** simulates roughly **~288 turns** in a single instantaneous step:
    $$\text{Turns} \approx 3\text{ hours} \times 96\text{ turns/hour} \approx \mathbf{288\text{ turns}}$$
  * This large turn advancement per step explains rapid hunger depletion, torch burnout, and fast status/spoilage ticks while traveling overworld.

### Modifiers to Overworld Travel Speed
1. **Travel Skill (Merchants Guild):**
   * Decreases the in-game minutes consumed per tile at specific level milestones (Lv 3, 26, 45, 68, 97, 137, 185...).
2. **【Fast Journey】 Enchantment:**
   * Found on gear (e.g. boots). Must be equipped directly on the **player**, not a mount/pet.
   * Stacks with Travel skill, bringing transit down to **~35–40 minutes per tile** (roughly **5× faster** than baseline).
3. **Terrain & Weather Penalties:**
   * Stepping onto snow, deep mountains, swamps, or moving during bad weather (storms/etherwind) significantly increases travel minutes per tile.
4. **Stats with No Effect on World Map Transit:**
   * The player's standard **Speed stat**, **Riding skill**, and **Mount speed** do **not** reduce time taken per world map tile (they only apply to local tactical maps).
