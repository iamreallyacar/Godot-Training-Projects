# Codebase Investigation & Refactoring Report

This report provides a comprehensive analysis of the `godot-final-project` codebase to identify sections that are overly complex, excessively coupled, or violating separation of concerns ("messy code").

The ultimate goal of this investigation is to provide a clear, actionable roadmap to:
1. Make bugs easier to locate, isolate, and fix.
2. Enable fast, straightforward implementation of upcoming requirements (Phase 5 construction mechanics, NPC AI, survival, and combat expansions).
3. Preserve mathematical determinism, turn rules, and host-authoritative multiplayer integrity.

---

## Executive Summary & Metrics

### Codebase Overview
- **Total Scripts**: 63 GDScript files in `scripts/` (10,068 lines) + 34 GDScript files in `tests/` (5,646 lines).
- **Test Suite Status**: 30 test suites, 288 test cases. All 288 tests pass (100% pass rate in ~5.4 seconds).
- **Comment Compliance**: 0 missing function comments, 0 missing block comments (passes `check_comments.py` and `check_blocks.py`).

### Top 10 Largest Scripts
| Script Path | Lines | Primary Concern | Responsibility Count |
| :--- | :---: | :--- | :---: |
| `scripts/game/world/world.gd` | 1,012 | God Object | 6+ domains |
| `scripts/characters/character.gd` | 713 | God Class | 7+ domains |
| `scripts/ui/inventory_window.gd` | 556 | UI / State Mixing | UI + Drag/Drop + Tool Belt + Direct Mutation |
| `scripts/game/maps.gd` | 536 | Map / System Mixing | Map instances + Territory + Danger + Reset + Players |
| `scripts/game/action_system.gd` | 383 | Action Pipeline | Turn orchestration + Energy limits + Network RPC |
| `scripts/ui/info_hub.gd` | 344 | UI / Inspection | Mouse tile picking + Character inspect + Danger display |
| `scripts/characters/controllers/player_controller.gd` | 316 | Input / Action Translation | Click routing + Preview visuals + Direct mutation |
| `scripts/game/slots.gd` | 297 | Player Slots | Multiplayer slot mapping + Character persistence |
| `scripts/characters/progression.gd` | 295 | Progression | Attribute / Skill / Level calculation |
| `scripts/debug/base_test_map.gd` | 286 | Test Scenario Harness | Duplicated GameScene wiring + Scenario setup |

---

## Key Architectural Findings & Smells

### 1. `World.gd` (1,012 lines) Monolithic God Object

#### Diagnostic Analysis
`World.gd` is instantiated for every active map (`res://scenes/game/world.tscn`). Currently, it acts as an all-encompassing manager that bundles six distinct architectural domains into a single monolithic script:
1. **Entity Registry & Lifecycle**: (lines 47–59, 138–250) Manages entity IDs, spawns, despawns, and character defeat.
2. **Spatial Queries & Pathfinding**: (lines 120–125, 356–379, 411–545) TileMapLayer queries, Pathfinder integration, edge barrier registration, blocked tile checks.
3. **Boundary Structures & Construction**: (lines 53–56, 121–125, 298–354) Edge key canonicalization, wall/door lookup, construction permissions, automatic door opening, weekly structure wiping.
4. **Ground Items & Drops**: (lines 548–618) Ground item pooling, drop creation, stack merging, pickup transfer.
5. **Settlement & Faction Metrics**: (lines 20–31, 76–85, 619–696) Fertility capacity, population counts, faction ownership, resident tracking.
6. **Save / Deserialization**: (lines 698–763) Full map state serialization and entity restoration.
7. **Network RPC Synchronization**: (lines 91–95, 764–1012) Peer broadcasts, entity replication, client-to-host inventory sync, and item conservation validation (`_validate_item_conservation`).

```mermaid
flowchart TD
    subgraph WorldGodObject [World.gd - 1012 lines]
        A[Entity Registry & Spawning]
        B[Navigation & Pathfinder]
        C[Boundary Structures & Edge Keys]
        D[Ground Item Stacks & Drops]
        E[Settlement Fertility & Population]
        F[Host / Client RPC Replication]
        G[Inventory Conservation Validation]
        H[Save / Load Serialization]
    end
```

#### Consequences & Friction
- **High Blast Radius**: Any change to wall/door interaction, item drop mechanics, or settlement management requires editing the same 1,000-line file that manages core network replication and entity lifecycles.
- **Tight Coupling & Testing Difficulty**: Isolated unit testing of boundary structures or item stacking currently requires instantiating a full `World` scene with `TileMapLayer` and `Pathfinder`.
- **RPC Lifecycle Fragility**: Because network RPCs are defined directly on `World` nodes (identified by `map_id`), map transitions can cause RPC routing failures if messages arrive while a world is unloading.

---

### 2. Transient Character Lifecycle & Reference Invalidation

#### Diagnostic Analysis
In `Maps.move_player()`, whenever a player transitions between maps (e.g. stepping off a map edge to the world map, or entering a settlement from the world map):
```gdscript
func move_player(character: Character, map_id: String, tile: Vector2i) -> void:
    var slot: int = character.slot
    var data: Dictionary = despawn_player(slot)
    data.merge({"map": map_id, "grid_x": tile.x, "grid_y": tile.y}, true)
    spawn_player(data)
```
1. `save_player(character)` serializes the entire character state into a dictionary.
2. `world.despawn_entity(character.entity_id)` queues the existing `Character` node for deletion.
3. `spawn_player(data)` instantiates a completely new `Character` node from scratch, loads its inventory, equipment, progression, reconnects signals, creates a new `PlayerController`, and adds a new `Camera2D`.

#### Consequences & Friction
- **Identity & Reference Breakage**: Any system holding a `Character` reference (such as `ActionSystem`, `InfoHub`, `HealthBar`, `InventoryWindow`, `ToolBelt`, Camera, or pending actions) suddenly holds a freed/dangling instance.
- **Workaround Debt**: `ActionSystem.gd:280` explicitly includes this workaround:
  ```gdscript
  # A player who changed map is a new character object, so look them up again by slot
  var player_now: Character = maps.get_player(slot)
  ```
- **Controller Re-wiring Overhead**: Every map transition requires tearing down and recreating controllers, camera nodes, and UI signal bindings in `GameScene._on_world_character_spawned`.

---

### 3. Direct State Mutations Bypassing `ActionSystem` & Server Authority

#### Diagnostic Analysis
The core architecture (`Architecture.md`) mandates that:
> *"Only the host runs turns and changes the world. Clients send their actions to the host (`ActionSystem._host_receive_action`) and keep no turn order, queued actions or turn log."*

However, several UI and controller interactions bypass the action pipeline entirely and mutate state directly on the client:
1. **`PlayerController.gd` (lines 157–171)**: Cancelling carried furniture directly modifies `character.inventory`, calls `character.clear_carried_furniture()`, and calls `world.spawn_entity(...)` to drop items on the ground synchronously on the client.
2. **`InventoryWindow.gd` (lines 444–465)**: Right-clicking tools directly calls `character.hold_tool()` or `character.holster_tool()`. Right-clicking furniture directly calls `inventory.remove_from_slot()` and `character.carry_furniture()`.

#### Consequences & Friction
- **Multiplayer State Desync**: When a client executes `world.spawn_entity` directly, the ground item exists only on that client; the host and other peers never receive it.
- **Item Duplication / Loss Vulnerability**: Because mutations bypass the turn cycle, `World._validate_item_conservation` was introduced as a defensive patch, but desyncs remain possible during high latency or map transitions.
- **Turn Log & Determinism Blind Spots**: These actions occur outside `TurnLog`, meaning they cannot be inspected or verified through turn log checks.

---

### 4. Scene Harness Duplication (`GameScene.gd` vs `BaseTestMap.gd`)

#### Diagnostic Analysis
`BaseTestMap.gd` (286 lines) manually duplicates the entire subsystem setup and signal wiring found in `GameScene.gd` (100 lines):
- Networking local slot setup (`Network.local_slot = Network.HOST_SLOT`).
- Dependency injection between `Maps`, `WorldClock`, `TurnManager`, and `InfoHub`.
- Signal connections for clock advancement, map resets, and character spawning.
- Instantiating and attaching `PlayerController`, `Camera2D`, `InventoryWindow`, `ToolBelt`, `HealthBar`, `InfoHub`, and `MessageLog`.

#### Consequences & Friction
- **Root Cause of `BUG-8`**: Because `BaseTestMap` sets up systems standalone without a `Session` node, exiting a test scenario to the title screen leaves the game state mismatched; pressing "Resume" on the title screen attempts to load the last disk save file into `GameScene` rather than resuming or cleanly resetting the test scenario.
- **Double Maintenance**: Every time a new UI element, HUD widget, or global signal is added to `GameScene`, developers must remember to add the exact same boilerplate to `BaseTestMap.gd` and its 12 derived scenario scenes.

---

### 5. Duplicated Pathfinding & Stepping Logic Across Targeted Actions

#### Diagnostic Analysis
Four different action implementations (`AttackAction`, `HarvestAction`, `PlaceStructureAction`, `DismantleStructureAction`) independently implement identical navigation logic:
- Declaring `var _path: Array[Vector2i] = []`.
- Checking adjacency vs distant target.
- Path calculation via `world.find_path(...)` and clearing cached paths when blocked.
- Popping the first step and executing `world.step_to(actor, next_tile)`.
- Checking step energy cost based on `world.turns_per_step`.

```mermaid
flowchart TD
    subgraph CommonActionPattern [Duplicated in 4 Actions (~250 LOC)]
        CheckAdjacent{"Is Actor Adjacent to Target?"}
        CheckAdjacent -- No --> CheckPath{"Is Cached Path Valid?"}
        CheckPath -- No --> FindPath["Pathfind to Target via World"]
        CheckPath -- Yes --> StepTile["world.step_to(actor, next_tile)"]
        FindPath --> StepTile
        StepTile --> ReturnProgress["Return false (Turn Consumed, Keep Walking)"]
        CheckAdjacent -- Yes --> PerformSpecific["Execute Target Interaction (Attack/Harvest/Place/Mine)"]
    end
```

#### Consequences & Friction
- Over 250 lines of identical pathfinding, path popping, and obstacle re-evaluation logic duplicated across 4 files.
- If pathfinding rules change (e.g. diagonal movement, door navigation, hazard avoidance), all four actions must be manually updated in lockstep.

---

### 6. `Character.gd` (713 lines) Responsibility Accumulation

#### Diagnostic Analysis
`Character.gd` currently mixes:
1. Core grid entity logic (`grid_pos`, `tile_map`, `entity_id`).
2. Primary & derived stats calculation (`Stats`, `DEFAULTS`, `recalculate_stats`).
3. Progression signal binding (`Progression`, attribute exp scaling).
4. Turn energy accumulation and consumption (`current_energy`, `ENERGY_PER_TURN`).
5. Movement animation, tweening, and direction facing (`move_to_tile`, `snap_to_tile`).
6. Team alignment, hostility rules, and tile-sharing permissions.
7. Reputation, quest completion, resident status, and livestock flags.
8. Tool Belt inventory slots and active held tool state.
9. Carried furniture item state and overhead visual sprite rendering (`Sprite2D`).
10. Full dictionary serialization and deserialization.

#### Consequences & Friction
- `Character` serves as both an abstract game entity, a combatant, a presentation view (sprites, animations), and a player-specific tool belt/construction container.
- Simple entities like Townfolk or Livestock carry the full overhead and complexity of tool belts, combat calculations, and carried furniture.

---

### 7. `Maps.gd` (536 lines) Domain Bloat & `BUG-9`

#### Diagnostic Analysis
`Maps.gd` combines:
1. Map node lifecycle (loading, unloading, visibility toggling).
2. Territory management (`is_settlement_map`, `claim_settlement`, `set_home_settlement`).
3. Danger level calculation (`get_overall_danger_level`, `calculate_danger_level_from_reputation`).
4. Weekly generated map resets.
5. Player persistence, despawning, and map transitions.
6. **`BUG-9`**: Line 235 executes `return BASE_DANGER_LEVEL + (rep / REPUTATION_PER_DANGER_LEVEL)` where both operands are integers, emitting an `INTEGER_DIVISION` engine warning on startup.

---

## Prioritized Refactoring Proposals

To keep refactoring safe, non-disruptive, and strictly compliant with `AGENTS.md`, the proposed refactors are grouped into four self-contained, verifiable tasks ranked by ROI (Return on Investment):

| Priority | Task Proposal | Risk | ROI | Files Affected |
| :---: | :--- | :---: | :---: | :--- |
| **P1** | **Common `TargetedAction` Base Class** | Low | High | `action.gd`, `attack_action.gd`, `harvest_action.gd`, `place_structure_action.gd`, `dismantle_structure_action.gd` |
| **P2** | **Unified Scene Harness (`GameScene` & `BaseTestMap`) + Fix `BUG-8`** | Medium | High | `base_test_map.gd`, `game_scene.gd`, `session.gd`, `pause_menu.gd` |
| **P3** | **Enforce Server Action Authority for Carried Furniture & Tools** | Medium | High | `player_controller.gd`, `inventory_window.gd`, `action_system.gd` |
| **P4** | **Modularize `World.gd` into Focused Sub-Managers** | Medium | Very High | `world.gd`, new delegates (`world_boundary_manager.gd`, `world_item_manager.gd`, `world_network_sync.gd`) |
| **P5** | **Decouple Player Identity from Map Transition Reinstantiation** | High | Very High | `maps.gd`, `character.gd`, `action_system.gd` |
| **P6** | **Fix `BUG-9` and Extract Danger / Territory Helpers from `Maps.gd`** | Low | Medium | `maps.gd` |

---

### Task Breakdown & Verification Strategy

#### Refactor Task 1: Common `TargetedAction` Base Class (P1)
- **Scope**:
  - Create `TargetedAction` extending `Action`.
  - Encapsulate `_path`, `_step_towards(world, actor, target_tile)`, path re-calculation, and walking energy cost.
  - Subclasses (`AttackAction`, `HarvestAction`, `PlaceStructureAction`, `DismantleStructureAction`) only implement `_is_adjacent_interaction_ready()` and `_perform_interaction()`.
- **Verifiable Goals**:
  - Eliminate ~250 lines of duplicate pathfinding/stepping code.
  - All existing action unit tests (`test_actions.gd`, `test_map_actions.gd`, `test_carried_furniture_and_construction.gd`, `test_tools_and_harvesting.gd`) pass with zero regressions.

#### Refactor Task 2: Unified Scene Harness & `BUG-8` Fix (P2)
- **Scope**:
  - Extract shared HUD and manager initialization from `GameScene.gd` into a reusable composite or base harness.
  - Equip `BaseTestMap` with a lightweight testing session context so pausing, resuming, or exiting behaves deterministically without corrupting save files or triggering `BUG-8`.
- **Verifiable Goals**:
  - `BUG-8` closed: Resuming from pause inside a test map resumes the test map; returning to title screen resets cleanly.
  - `test_test_maps.gd` and all debug scenario scenes function seamlessly.

#### Refactor Task 3: Server Action Authority for Carried Furniture & Tools (P3)
- **Scope**:
  - Replace direct client mutations in `PlayerController.gd` (placement cancellation) and `InventoryWindow.gd` (tool holding/holstering, furniture carry) with discrete `ActionSystem` requests.
  - Ensure ground item drops from furniture cancellation are created authoritatively on the host and synced via RPCs.
- **Verifiable Goals**:
  - Eliminates client-only entity spawning.
  - Ensures all inventory and carried furniture operations are validated, logged in `TurnLog`, and properly synchronized in multiplayer.

#### Refactor Task 4: Modularize `World.gd` into Focused Sub-Managers (P4)
- **Scope**:
  - Progressively extract non-core responsibilities from `World.gd` into dedicated helper classes:
    - `WorldBoundaryManager`: edge key formatting, wall/door registries, automatic doors, construction permissions.
    - `WorldItemManager`: ground item pooling, drop creation, stack merging, pickups.
    - `WorldNetworkSync`: multiplayer RPC broadcast and client sync handlers.
  - Maintain `World`'s public API as a facade so existing callers do not break during extraction.
- **Verifiable Goals**:
  - Reduce `World.gd` from 1,012 lines to ~350 lines.
  - Enable direct unit testing of boundary edge canonicalization and item stack splitting without requiring full scene instantiation.

---

## Conclusion & Next Steps

The codebase exhibits strong architectural fundamentals: strict GDScript typing, 100% comment coverage, deterministic turn rules, and a fast, 100% passing test suite (288 tests in 5.4s). 

The primary friction points are architectural accumulation: `World.gd` has grown into a God Object, targeted actions duplicate pathfinding, and transient player reinstantiation on map changes creates object identity hazards.

By addressing these issues through prioritized, incremental refactoring tasks, the codebase will become significantly easier to debug and extend as Phase 5 construction, AI, and survival mechanics are introduced.
