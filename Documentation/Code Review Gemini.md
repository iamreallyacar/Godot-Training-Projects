# Code Review (Gemini)

Review conducted on 2026-10-21 following the Phase 0–6 refactor.

---

## 1. Critical & High-Priority Findings

### A. Invalid `void` assignment in `SaveManager.save_game`
* **Location:** [`scripts/autoload/save_manager.gd`](../godot-final-project/scripts/autoload/save_manager.gd) (around lines 53–58)
* **Issue:** 
  ```gdscript
  var written: bool = file.store_string(JSON.stringify(file_data, "\t"))
  file.close()
  if not written:
      push_error("Failed to write save file: " + temp_path)
      DirAccess.remove_absolute(temp_path)
      return false
  ```
  In Godot 4, `FileAccess.store_string` returns `void`, not `bool`. Assigning a `void` expression to a typed `bool` variable will fail GDScript static analysis or evaluate to falsy, which causes the error branch to trigger and remove the `.tmp` file.
* **Recommendation:**
  Call `store_string` directly and inspect `file.get_error()`:
  ```gdscript
  file.store_string(JSON.stringify(file_data, "\t"))
  var write_err: Error = file.get_error()
  file.close()
  if write_err != OK:
      push_error("Failed to write save file: " + temp_path)
      DirAccess.remove_absolute(temp_path)
      return false
  ```

---

### B. Defeat Sequence Unloading Acting NPC Mid-Turn (`ActionSystem` & `Maps`)
* **Location:** [`scripts/game/action_system.gd`](../godot-final-project/scripts/game/action_system.gd) (around lines 261–264) and [`scripts/game/maps.gd`](../godot-final-project/scripts/game/maps.gd) (around lines 218–220)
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
* **Recommendation:**
  Defer map unloading until the current turn step completes, or verify whether the map was unloaded due to player defeat before flagging rule TR-5 as violated.

---

## 2. Medium Priority & System Design

### A. Signal Avalanche in `TurnManager.advance_ticks`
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

### B. Preparation for Upcoming Roadmap Tasks
Referring to `Documentation/Task List.md` (`Next: Combat basics` & `Next: Equipment`):

1. **Combat Result Structure (`HIT-1` Acc vs. Eva):**
   `Combat.calculate_damage` currently only returns an `int` for damage. When adding accuracy, evasion, and hit/miss mechanics, returning a structured result (or dictionary/refcounted object with `hit: bool`, `damage: int`, `is_crit: bool`) will prevent `AttackAction.perform` from needing duplicated roll logic.
2. **Network Sync for Team Changes (`TEM-10` Attacking Neutral turns it Hostile):**
   `World` currently syncs HP, position, inventory, and ground items to clients via RPCs, but lacks a `_client_set_team` RPC. When an NPC turns hostile upon being attacked, clients will not know its team has changed unless a team sync RPC is added.
3. **In-game Combat Log (`GSC-7`):**
   `TurnLog` is currently an internal debugging tool for verifying engine turn rules. The upcoming in-game combat log (`GSC-7`) will need its own UI component and signal connection (e.g. `combat_event(text: String)`).

---

## 3. Architecture & Code Quality Strengths

* **Zero Linter Violations:** Both `tools/check_comments.py` and `tools/check_blocks.py` pass cleanly. Every function and code block is documented with consistent two-line spacing.
* **Type Safety Configuration:** In `project.godot`, all unsafe casts, untyped declarations, and unsafe property/method accesses are configured as fatal errors (`=2`), which ensures high reliability across all scripts.
* **Clean Authority Architecture:** Only the host runs turn cycles, advances ticks, and mutates world state. Clients strictly request actions and receive state updates.
* **Safe Save Pipeline:** `SaveReader` and `SaveUpgrades` safely validate types and gracefully migrate older save versions without data corruption.
