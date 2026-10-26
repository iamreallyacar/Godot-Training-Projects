# Test Instructions

This document provides exact, click-by-click testing instructions and expected outcomes for every test scenario scene located in `scenes/debug/`.

To launch any test scenario:
- **From Title Screen**: Click **Test Maps**, select the desired scenario, and click **Launch**.
- **From Godot Editor**: Open the scene in `res://scenes/debug/` and press **F6** (Play Current Scene).
- **Controls inside test scenarios**:
  - `Ctrl + R` or click **Restart**: Instantly resets the scenario to its initial state.
  - `Esc` or click **Exit**: Returns to the Title Screen.

---

## 1. Combat & Targeting (`test_combat.tscn`)
**Features Tested**: `ACB-1` (auto-combat), `ACB-2` (right-click chase & fight), `ACB-3` (left-click single attack), `TEM-12` (neutral hostility shift upon attack), `DTH-1` & `DTH-4` (player defeat & full-health respawn at home settlement).

### Click-by-Click Instructions
1. **Left-Click Single Attack**: Left-click on tile `(26, 25)` (Training Dummy, directly 1 tile East of player).
   - **Expected Outcome**: The player executes a single melee attack. The message log records damage dealt to the Training Dummy. The dummy remains alive with high HP.
2. **Right-Click Auto-Combat**: Right-click on tile `(28, 25)` (Hostile Goblin, 3 tiles East of player).
   - **Expected Outcome**: The player automatically steps East towards the Goblin and attacks consecutively on subsequent turns until the Goblin reaches 0 HP. The Goblin disappears upon defeat, and auto-combat ends.
3. **Neutral Hostility Shift**: Left-click on tile `(24, 25)` (Neutral Villager, directly 1 tile West of player).
   - **Expected Outcome**: The player attacks the villager once. The message log records the attack, and the villager's team status shifts from Neutral to Hostile (`TEM-12`), causing its overhead name/display to turn red. Note: The villager is stationary (`StandController`) for safe testing and will not counter-attack.
4. **Player Defeat & Respawn**: Step South towards the Orc Berserker at `(25, 27)` by left-clicking tile `(25, 26)`.
   - **Expected Outcome**: Moving adjacent to the Orc Berserker at `(25, 27)` causes the Orc to attack the player with lethal damage. The player is defeated (`DTH-1`), immediately respawning at the designated home settlement at `(25, 25)` with full HP and full energy (`DTH-4`), retaining all inventory items (`DTH-3`).

---

## 2. Ranged Combat (`test_ranged_combat.tscn`)
**Features Tested**: `SKL-26` (bow attacks), `ACB-3` & `EQP-11` (weapon range limit of 4 tiles), `HIT-1` (hit/miss calculations at distance).

### Click-by-Click Instructions
1. **Close-Range Shot (2 tiles)**: Left-click on tile `(25, 23)` (Close Dummy, 2 tiles North of player).
   - **Expected Outcome**: The player fires an arrow from a distance without moving from tile `(25, 25)`. Damage and hit resolution are logged in the message log.
2. **Maximum-Range Shot (4 tiles)**: Left-click on tile `(25, 21)` (Max-Range Dummy, exactly 4 tiles North of player).
   - **Expected Outcome**: The player successfully attacks from maximum bow reach (4 tiles) without moving (`EQP-11`). The attack is registered and logged.
3. **Out-of-Range Shot (7 tiles)**: Left-click on tile `(25, 18)` (Out-of-Range Dummy, 7 tiles North of player).
   - **Expected Outcome**: Target is beyond maximum reach. The player does not fire from the current position; the pathfinding system steps the player forward towards the 4-tile firing distance (`ACB-8`).

---

## 3. Dual Wield & Equipment (`test_dual_wield_and_equipment.tscn`)
**Features Tested**: `EQP-1` to `EQP-10` (equipment slots), `SKL-24` (dual wield attack exp), `SKL-25` (two-handed weapon exp), `STA-3` & `STA-4` (equipment stat recalculations).

### Click-by-Click Instructions
1. **Open Equipment UI**: Press `I` (or click the HUD inventory button).
   - **Expected Outcome**: The Inventory Window opens, displaying the 100 inventory slots and equipment slots (Head, Main Hand, Off-Hand, Armor, etc.).
2. **Equip Main Hand Sword**: Left-click the first sword in inventory slot 0 to pick it up on the cursor, then left-click the **Main Hand** equipment slot.
   - **Expected Outcome**: The sword is equipped into Main Hand. The InfoHub displays an increase in player Atk.
3. **Equip Off-Hand Sword (Dual Wield)**: Left-click the second sword in inventory slot 1 to pick it up on the cursor, then left-click the **Off-Hand** equipment slot.
   - **Expected Outcome**: Both hands now hold swords (Dual Wielding mode).
4. **Test Dual Wield Attack**: Press `I` to close the inventory window. Left-click on tile `(26, 25)` (Sturdy Dummy, 1 tile East).
   - **Expected Outcome**: The player strikes the dummy. A single attack damage calculation is logged in the message log, awarding experience simultaneously to the main-hand weapon skill, off-hand weapon skill, and Dual Wield skill (`SKL-24`).
5. **Two-Handing Weapon**: Press `I`. Left-click the off-hand sword in the **Off-Hand** equipment slot and place it back into an empty inventory slot so the off-hand is empty. Pick up the spear in slot 2 and left-click the **Main Hand** equipment slot.
   - **Expected Outcome**: The spear is equipped in Main Hand while Off-Hand is empty, establishing Two-Handed combat style (`EQP-8`, `SKL-25`).
6. **Equip Defense Armor**: Drag the helmet from slot 4 to the **Head** slot, and drag the shield from slot 3 to the **Off-Hand** slot.
   - **Expected Outcome**: InfoHub reflects an immediate increase in Def stat modifiers.

---

## 4. Inventory & Ground Items (`test_inventory_and_ground_items.tscn`)
**Features Tested**: `GRD-1` to `GRD-6` (ground items, walk-over auto-pickup, standing tile pickup, stack merging up to 999), `INV-1` to `INV-4`, `GSC-21` to `GSC-27` (cursor dragging, dropping).

### Click-by-Click Instructions
1. **Auto-Pickup Stack (5 Wood)**: Left-click tile `(25, 24)` (1 tile North of player).
   - **Expected Outcome**: Player steps onto `(25, 24)` and automatically picks up the 5 wood without extra turn cost (`GRD-2`). Starting wood stack in slot 0 merges from 10 to 15.
2. **Auto-Pickup Stack (25 Wood)**: Left-click tile `(25, 23)` (1 tile North again).
   - **Expected Outcome**: Player walks onto `(25, 23)` and auto-picks up 25 wood. Inventory stack merges to 40 wood.
3. **Wait on Tile**: Left-click on the player's own tile `(25, 23)`.
   - **Expected Outcome**: Player waits 1 turn without moving or changing position (`MOV-4`).
4. **Drop Items from Inventory**: Press `I` to open inventory. Left-click the stack of 40 wood to hold it on the cursor. Click the **Drop All** button.
   - **Expected Outcome**: The 40 wood is placed onto the ground tile `(25, 23)` under the player, taking 1 turn (`GRD-5`).
5. **Manual Tile Pickup**: Left-click on the player's own tile `(25, 23)`.
   - **Expected Outcome**: The 40 wood on the player's tile is picked up back into the inventory (`GRD-3`, `MOV-4`).

---

## 5. Progression & Skills (`test_progression_and_skills.tscn`)
**Features Tested**: `SKL-1`, `SKL-18` to `SKL-21` (skill exp calculation, 1,000 exp level-up threshold and rollover), `SKL-27` (shield block exp), `PRG-1` to `PRG-4` (character progression).

### Click-by-Click Instructions
1. **First Attack on Dummy**: Left-click on tile `(26, 25)` (Punchbag Dummy, directly East).
   - **Expected Outcome**: Player attacks dummy. Sword skill gains ~8 exp (advancing from 990 to ~998 exp). Message log records attack and exp gain.
2. **Second Attack & Sword Level-Up**: Left-click on tile `(26, 25)` again.
   - **Expected Outcome**: Sword skill reaches and exceeds 1,000 exp (`SKL-20`). The skill levels up to **Level 2** (`SKL-21`), deducting 1,000 exp and carrying over excess experience. Message log displays level-up announcement.
3. **Shield Block Exp & Level-Up**: Left-click on the player's own tile `(25, 25)` to pass 1 turn.
   - **Expected Outcome**: The adjacent Sparring Goblin at `(25, 26)` attacks the player. The player blocks with the equipped shield, awarding experience to the Shield skill (`SKL-27`). The Shield skill crosses 1,000 exp and levels up to **Level 2**.

---

## 6. Pathfinding & Movement (`test_pathfinding_and_movement.tscn`)
**Features Tested**: `MOV-1` to `MOV-12` (4-direction cardinal movement, 1 turn per tile, A* pathfinding around static and dynamic obstacles, waiting on own tile).

### Click-by-Click Instructions
1. **Long-Distance Navigation Around Wall**: Player starts at `(25, 25)`. Left-click behind the dummy wall on tile `(25, 21)` (where the wood item is located).
   - **Expected Outcome**: The player uses 4-directional A* pathfinding (`MOV-3`, `MOV-5`), walking East along the wall to `(28, 25)`, North through the doorway gap at `(28, 23)`, around the corridor dummy at `(28, 22)`, and West to destination `(25, 21)`. Each tile walked consumes 1 turn (`MOV-12`).
2. **Auto-Pickup Goal Item**:
   - **Expected Outcome**: Upon arriving at tile `(25, 21)`, the player automatically picks up the 10 wood on that tile.
3. **Wait Action**: Left-click on the player's own tile `(25, 21)`.
   - **Expected Outcome**: The player stays in place and passes 1 turn (`MOV-4`).

---

## 7. Settlement & Claiming (`test_settlement_and_claiming.tscn`)
**Features Tested**: `CLM-1` to `CLM-8` (claiming settlement, designating home settlement), `HOM-1` to `HOM-4`, `SAT-1` (settlement danger rating 0), `ROL-20` (livestock resident status).

### Click-by-Click Instructions
1. **Verify Settlement HUD**: Hover the mouse over the Dairy Cow at `(5, 5)` and Chicken at `(6, 5)`.
   - **Expected Outcome**: The InfoHub HUD displays their names, Neutral team status, and HP (`TEM-7`, `GSC-17`), with livestock resident status tracked on the entity data (`ROL-20`). When hovering empty settlement ground tiles, the InfoHub panel hides. Settlement tiles have Danger rating 0 (`MAP-15`, `SAT-1`).
2. **Verify Resident Status**: Hover over the Settlement Farmer at `(9, 7)`.
   - **Expected Outcome**: The InfoHub identifies them as a Friendly resident with full HP (`AFL-2`).
3. **Toggle Faction Claim**: Press the `C` key.
   - **Expected Outcome**: The settlement's owning faction toggles between `player` and `unaligned` (`CLM-1`). The message log prints: `[Settlement] Claimed for: unaligned` (or `player`).
4. **Designate Home Settlement**: Press the `H` key.
   - **Expected Outcome**: The settlement is designated as the player's primary home settlement (`CLM-8`, `HOM-1`). The message log confirms: `[Settlement] Designated as Home Settlement (CLM-8)`.

---

## 8. World Map Travel (`test_world_map_travel.tscn`)
**Features Tested**: `WLM-1` to `WLM-4`, `WLM-7`, `WLM-9`, `WLM-10`, `WLM-13`, `WLM-16`, `WLM-19`, `WLM-20`, `WLM-23`, `WLM-26`, `WLM-28` (walking off edge to 200x200 world map, 5 turns/step travel cost, tile danger ratings, entering generated biome maps from world map).

### Click-by-Click Instructions
1. **Exit to World Map**: Player starts at `(48, 25)`. Left-click tile `(49, 25)`, then click off the map's eastern edge.
   - **Expected Outcome**: The player exits the local map and transitions to the 200x200 World Map (`WLM-2`), placed at the world-map coordinate corresponding to this map.
2. **Travel on World Map**: Left-click an adjacent tile on the world map.
   - **Expected Outcome**: The player takes 1 step on the world map, advancing the world clock by **5 turns** (`WLM-3`, `TR-15`). The InfoHub updates with the new tile's Danger rating (`WLM-26`, `WMS-6`), and the tile art displays the biome type (`WLM-19`).
3. **Enter Biome Map**: Left-click on the player's current tile on the world map.
   - **Expected Outcome**: The player enters the local generated map for that biome (`WLM-4`, `WLM-23`), appearing at the entry edge corresponding to their direction of arrival (`WLM-7`).

---

## 9. Playground Sandbox (`test_playground.tscn`)
**Features Tested**: General integration testbed for movement, combat, and inventory in an open field.

### Click-by-Click Instructions
1. **Movement**: Left-click tile `(26, 26)` (has 5 wood).
   - **Expected Outcome**: Player walks onto the tile and automatically picks up the 5 wood.
2. **Combat**: Right-click the Goblin at `(27, 25)`.
   - **Expected Outcome**: Player initiates auto-combat, chases the goblin, and defeats it in 1–2 turns.
3. **Friendly Interaction**: Hover over the Villager at `(23, 25)`.
   - **Expected Outcome**: InfoHub shows Friendly team status; the villager does not attack the player.

---

## 10. Edge Structures & Doors (`test_edge_structures_and_doors.tscn`)
**Features Tested**: `BLP-1` (walls block movement and vision), `BLP-2` & `BLP-7` (doors block vision, open automatically when walked through without extra turn cost), `BLP-4` & `BLP-5` (independent 4-edge boundaries), `BLP-8` & `BLP-9` (horizontal 48x54px and vertical 6x96px structures), `BLD-1` to `BLD-12`, `GSC-31` (carried furniture overhead, placement silhouette preview, middle-click rotate, right-click placing, left-click moving and canceling, empty-hands pickup, pickaxe mining).

### Click-by-Click Instructions
1. **Pass Through Door**: Player starts at `(25, 25)`. Left-click tile `(27, 24)` inside the enclosed room through the west-wall side door.
   - **Expected Outcome**: The side door between `(26, 24)` and `(27, 24)` automatically opens as the player steps through. The player enters the room in 1 turn without penalty (`BLP-2`, `BLP-7`).
2. **Wall Movement Blocking**: Inside the room, left-click outside the north wall at tile `(28, 22)`.
   - **Expected Outcome**: The north horizontal wall blocks direct crossing (`BLP-1`). Pathfinding routes the player out through the south door at `(29, 26)` and around the exterior.
3. **1x1 Enclosed Booth**: Left-click tile `(22, 25)` inside the isolated 1x1 test booth.
   - **Expected Outcome**: The player navigates to the east side door of the booth, passes through smoothly, and stands inside the 4-edge walled structure (`BLP-4`, `BLP-5`).
4. **Grab Building Part Overhead**: Press `I` to open inventory. Right-click on the stack of Walls in slot 0.
   - **Expected Outcome**: One wall is grabbed from the slot and displayed overhead above the player's head as carried furniture (`GSC-31`, `BLD-5`). The slot count decrements from 10 to 9.
5. **Silhouette Preview & Middle-Click Rotate**: Press `I` to close inventory. Move mouse cursor over tile edges.
   - **Expected Outcome**: A placement silhouette preview hovers over the edge under the mouse. It shines green for valid empty edges and red for occupied edges (`BLD-6`). Middle-click the mouse: the silhouette orientation smoothly rotates between horizontal and vertical alignment (`BLD-7`).
6. **Move While Carrying Furniture**: Left-click on an empty floor tile at `(24, 25)`.
   - **Expected Outcome**: The character walks to the target tile while continuing to carry the wall overhead without canceling placement (`BLD-9`).
7. **Place Wall**: Hover over the horizontal edge between `(24, 25)` and `(24, 26)` and right-click.
   - **Expected Outcome**: The character pathfinds adjacent to the edge if needed, places the wall on the boundary edge, and consumes the carried furniture overhead (`BLD-8`). The wall blocks movement across that boundary edge.
8. **Cancel Carried Furniture**: Press `I` and right-click on the Doors in inventory slot 1. Close inventory. Left-click directly on the player character's own tile.
   - **Expected Outcome**: Placement is canceled, the door is removed from overhead, and returned safely into inventory (`BLD-10`).
9. **Empty-Hands Retrieval**: Ensure hands are empty (press active tool key to holster if holding a tool). Right-click on the wall placed in step 7.
   - **Expected Outcome**: The wall is dismantled and removed from the map, immediately grabbed as carried furniture overhead (`BLD-11`).
10. **Pickaxe Mining**: Equip the pickaxe by pressing `1` (or right-clicking slot 2 in inventory). Right-click on an adjacent placed wall or door.
    - **Expected Outcome**: The pickaxe mines the structure, removing it from the map and returning the whole item directly into inventory (`BLD-12`).

---

## 11. Tools & Harvesting (`test_tools_and_harvesting.tscn`)
**Features Tested**: `TLS-1` (axes for trees), `TLS-2` (pickaxes for rocks), `TLS-4` (tool belt holding), `TLS-5` (infinite durability), `TLS-6` (requires matching tool), `TLS-7` (clears obstacle), `TLS-8` (inventory drops), `TLS-9` (3-turn harvesting time), `MOV-16` (clicking resource from afar pathfinds adjacent, then harvests), `SKL-1`, `SKL-10`, `SKL-18`, `SKL-19` (collection skill exp), `PRG-2`, `PRG-7`, `PRG-11` (progression and attribute feeding).

### Click-by-Click Instructions
1. **Equip Axe**: Right-click Tool Belt slot 0 (or right-click the Axe in inventory).
   - **Expected Outcome**: The Axe is highlighted as the active held tool.
2. **Harvest Adjacent Tree**: Left-click on the adjacent Tree at `(26, 25)` (1 tile East of player).
   - **Expected Outcome**: A 3-turn harvesting action begins (`TLS-9`). Each turn awards 10 raw skill EXP to Chopping (`SKL-1`, `SKL-10`, `SKL-18`, `SKL-19`) which feeds into Atk attribute EXP (`PRG-7`) and character level EXP (`PRG-2`). Progress increments over 3 turns, harvesting completes, the tree is replaced with a cleared tile (`TLS-7`), and 2 Wood is deposited into inventory (`TLS-8`).
3. **Equip Pickaxe**: Right-click Tool Belt slot 1 (or right-click the Pickaxe in inventory).
   - **Expected Outcome**: The Pickaxe becomes the active held tool.
4. **Harvest Adjacent Rock**: Left-click on the adjacent Rock at `(25, 26)` (1 tile South of player).
   - **Expected Outcome**: A 3-turn mining action begins (`TLS-9`). Each turn awards 10 raw skill EXP to Mining which feeds into Def attribute EXP (`PRG-7`) and character level EXP (`PRG-2`). After 3 turns, mining completes, obstacle is cleared (`TLS-7`), and 2 Stone is added to inventory (`TLS-8`).
5. **Mismatched Tool Warning**: While holding the Pickaxe, left-click on the distant Tree at `(28, 23)` (northeast).
   - **Expected Outcome**: The log displays `[Player] Requires a Axe to harvest`, preventing invalid action submission without passing time.
6. **Distant Resource Harvesting**: Right-click Tool Belt slot 0 to re-equip the Axe. Left-click on the distant Tree at `(28, 23)`.
   - **Expected Outcome**: Player automatically pathfinds adjacent to the tree (`MOV-16`) and seamlessly executes the 3-turn harvest upon arrival, awarding Chopping EXP and adding 2 Wood to inventory (`TLS-8`).

---

## 12. Turn Pacing & Movement (`test_turn_pacing.tscn`)
**Features Tested**: `TR-1` to `TR-20` (turn system pacing, simultaneous entity animations, continuous movement).

### Click-by-Click Instructions
1. **Single Step Pacing**: Left-click tile `(26, 25)` (1 tile East).
   - **Expected Outcome**: Player steps East. All 20 surrounding wandering NPCs take their turns simultaneously without staggered lag or frame drops.
2. **Continuous Movement**: Hold the `D` key (or Right Arrow).
   - **Expected Outcome**: Player continuously walks East across multiple turns with smooth, fluid movement.
3. **Turbo Movement**: Hold `Shift + D` (or `Shift + Right Arrow`).
   - **Expected Outcome**: Movement transitions into high-speed turbo pacing while maintaining turn synchronization.
