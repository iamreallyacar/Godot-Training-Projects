# Code Review (Gemini)

Conducted on 2026-10-21 following the Phase 0–6 refactor, and updated on 2026-10-22 following cross-model review verification and test suite audit.

---

## 1. Critical & High-Priority Findings

### A. Defeat Sequence Unloading Acting NPC Mid-Turn (`ActionSystem` & `Maps`) - [Resolved]
* **Location:** [`scripts/game/maps.gd`](../godot-final-project/scripts/game/maps.gd) (around lines 92–96 and 220–223)
* **Issue:**
  When an NPC attacks and defeats the sole player on a map:
  1. `AttackAction.perform` calls `world.defeat_character(player)`.
  2. `Maps._on_world_player_defeated` moves the player home, calling `despawn_player(player.slot)`.
  3. `despawn_player` checks `if world.players.is_empty(): unload_map(world)`.
  4. `Maps.unload_map` immediately calls `world.clear()`, which despawns and queues the acting NPC for deletion.
  5. `ActionSystem._take_turn` then checks:
     ```gdscript
     if not turn_log.check(is_instance_valid(actor) and not actor.is_queued_for_deletion(), "TR-5", "%s left its map during its own turn" % actor_name):
         return false
     ```
     Because the map unloaded while the NPC was in the middle of executing its turn, this triggers an error (`[Turn] Rule TR-5 broken: %s left its map during its own turn`) and aborts the turn cycle.
* **Resolution:**
  `unload_map` is called deferred (`unload_map.call_deferred(world)`), allowing the current turn call stack to complete cleanly without mid-turn entity deletion. In addition, `unload_map` guards against already-queued-for-deletion worlds and worlds where players were re-spawned or entered before the deferred call runs. Verified with automated test in `tests/test_map_actions.gd`.

---

## 2. Medium Priority & System Design

### A. Entering Empty World-Map Tile Spends Turn with No Effect
* **Location:** [`scripts/game/actions/enter_action.gd`](../godot-final-project/scripts/game/actions/enter_action.gd) (line 16), [`scripts/game/maps.gd`](../godot-final-project/scripts/game/maps.gd) (line 263), and [`scripts/game/action_system.gd`](../godot-final-project/scripts/game/action_system.gd) (line 277)
* **Issue:**
  1. `EnterAction.is_valid()` only checks `actor.is_player and world.is_world_map`. It does not verify whether the world-map tile actually leads to a sub-map (`world.get_map_type_at(actor.grid_pos)`).
  2. When standing on a world-map tile with no `map_type` (e.g. empty/non-enterable terrain), left-clicking the player's own tile triggers `EnterAction.new()`.
  3. In `ActionSystem._perform_turn()`, the turn cost (100 energy) is deducted before `action.perform()` is executed.
  4. `Maps._on_world_enter_requested()` checks `var map_type: String = world_map.get_map_type_at(tile)` and immediately returns when `map_type.is_empty()`.
  5. Consequently, the player consumes a full turn's energy and advances game time without entering a map or receiving feedback.
* **Recommendation:**
  Require `not world.get_map_type_at(actor.grid_pos).is_empty()` inside `EnterAction.is_valid()`, allowing `ActionSystem.submit_action()` to refuse the click upfront with zero energy cost.
  *(Note: Updating `EnterAction.is_valid()` will require updating `tests/test_map_actions.gd:143`, which currently tests `is_valid()` on a world map without tile data).*

---

### B. Signal Avalanche in `TurnManager.advance_ticks`
* **Location:** [`scripts/game/turn_manager.gd`](../godot-final-project/scripts/game/turn_manager.gd) (around lines 108–110)
* **Issue:**
  ```gdscript
  for _tick in count:
      tick_advanced.emit()
  ```
  A world map step takes 25 turns = 2,500 ticks. Emitting a signal and invoking `WorldClock.advance_tick` 2,500 times in a single frame introduces noticeable overhead.
* **Recommendation:**
  Provide a batched `advance_ticks(count: int)` on `WorldClock` that calculates passed hours/days/weeks mathematically in $O(1)$, and emit a single `ticks_advanced(count: int)` signal from `TurnManager`.

---

### C. Preparation for Upcoming Roadmap Tasks
Referring to `Documentation/Task List.md` (`Next: Combat basics` & `Next: Equipment`):

1. **Combat Result Structure (`HIT-1` Acc vs. Eva) - [Resolved]:**
   `Combat.calculate_hit_chance`, `Combat.roll_hit`, and `Combat.resolve_attack` calculate hit chance from Acc vs. Eva and determine hit/miss and damage. `AttackAction.perform` executes the roll, dealing damage only on hits and continuing auto-attacks if a miss occurs.
2. **Network Sync for Team Changes (`TEM-10` Attacking Neutral turns it Hostile):**
   `World` currently syncs HP, position, inventory, and ground items to clients via RPCs, but lacks a `_client_set_team` RPC. When an NPC turns hostile upon being attacked, clients will not know its team has changed unless a team sync RPC is added.
3. **In-game Combat Log (`GSC-7`) - [Resolved]:**
   Implemented `MessageLog` UI (`res://scenes/ui/message_log.tscn`) and connected it via `World.message_logged` and `World.log_message(text)`. `AttackAction.perform` logs hits, misses, damage, and defeat messages, synced across map peers via RPC.

---

## 3. Low Priority & Test Suite Quality

### A. Save Overwrite Behavior Not Covered by Unit Tests
* **Location:** [`scripts/autoload/save_manager.gd`](../godot-final-project/scripts/autoload/save_manager.gd) (line 38) and [`tests/test_save_manager.gd`](../godot-final-project/tests/test_save_manager.gd) (line 22)
* **Issue:**
  `SaveManager.save_game()` writes through a `.tmp` file and calls `DirAccess.rename_absolute(temp_path, full_path)` to replace the destination file. Existing tests in `test_save_manager.gd` (`test_save_then_load`, `test_save_does_not_change_input`, `test_no_temp_file_left`) only test saving to a fresh file path that is subsequently deleted by `after_test()`.
* **Recommendation:**
  Add a unit test that saves `FILE_NAME` twice with different data, asserting both calls succeed, no `.tmp` file remains, and loading retrieves the second version.

---

### B. Noisy Test Output Due to Missing Species/Class in Test Fixtures
* **Location:** [`scripts/characters/character.gd`](../godot-final-project/scripts/characters/character.gd) (line 281), [`tests/test_map_actions.gd`](../godot-final-project/tests/test_map_actions.gd) (line 23), and [`tests/test_world_save.gd`](../godot-final-project/tests/test_world_save.gd) (line 27)
* **Issue:**
  `Character.load_data()` logs `[Save] Character: no species or class, so it uses default stats` whenever character data lacks species/class. Test fixtures in `test_map_actions.gd` (the `_add_character` helper) and `test_world_save.gd` intentionally omit species and class. This generates 26 warning backtraces (over 300 lines of console output) on every test run, making genuine regression warnings harder to detect.
* **Recommendation:**
  Include valid placeholder species and class definitions in general test helpers, isolating the warning test to cases specifically asserting fallback behavior.

---

## 4. Retractions & Verified Non-Issues

### A. `FileAccess.store_string` Return Type in `SaveManager.save_game`
* **Original Concern:** It was hypothesized that `FileAccess.store_string()` returns `void` in Godot 4, making `var written: bool = file.store_string(...)` evaluate to `false` or fail GDScript static analysis.
* **Verification & Resolution:**
  Inspection of Godot 4.7.2 `ClassDB` confirms `FileAccess.store_string` returns `TYPE_BOOL` (`type: 1`). GDScript static typing accepts the assignment without error, the expression evaluates to `true` on successful writes, and all save manager unit tests pass cleanly.

---

## 5. Test Suite Verification Status

* **Script:** `godot-final-project/run_tests.sh`
* **Status:** Passed
* **Summary:** 14 test suites, 77 test cases, 0 failures, 0 errors.

---

## 6. Architecture & Code Quality Strengths

* **Zero Linter Violations:** Both `tools/check_comments.py` and `tools/check_blocks.py` pass cleanly. Every function and code block is documented with consistent two-line spacing.
* **Type Safety Configuration:** In `project.godot`, all unsafe casts, untyped declarations, and unsafe property/method accesses are configured as fatal errors (`=2`), ensuring high reliability across all scripts.
* **Clean Authority Architecture:** Only the host runs turn cycles, advances ticks, and mutates world state. Clients strictly request actions and receive state updates.
* **Safe Save Pipeline:** `SaveReader` and `SaveUpgrades` safely validate types and gracefully migrate older save versions without data corruption.
