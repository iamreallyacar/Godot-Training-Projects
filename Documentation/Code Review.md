# Code Review

Review of `godot-final-project` (as of commit `2060f1f`, 2026-10-20), focused on good coding practice and on keeping the code easy to extend as more features are added. Ordered by how much each item blocks upcoming work in [[Task List]].

Already done well: host-side checks on every network input, explicitly numbered `Team` enum values, typed dictionaries, and one `spawn_entity` path for saved and starting entities.

# High Impact (before combat and enemy AI)

- [x] **Split `game_scene.gd` (1,065 lines).** It holds the entity registry, action pipeline, turn loop, pathfinding, ground items, save/load, leave flow, join/slot-pick flow and every network call. Combat, HP, AI, loot and the HUD would all land here by default
	- Split into child nodes, e.g. `World` (registry, spawn/despawn and their network calls), `ActionSystem`, `Grid` (A*), `JoinFlow`, `SessionFlow` (leaving and saving)
	- Network calls still work, since each child sits at the same node path on every computer
	- Decided plan:
		- `World` (Node2D containing `TileMapLayer`, `GroundItems`, `Characters`; owns a RefCounted `Pathfinder`), `ActionSystem`, `Slots`, `Session`. `GameScene` keeps startup and the local player's camera and controls
		- Layers only use the ones below them (World → ActionSystem/Slots → Session → GameScene); lower layers report upward through signals
		- References are `@export` vars assigned in the Inspector. UI signals connect directly to the owning part
		- Each part saves and loads its own section of the save; actions take `World` instead of `GameScene`
		- One part per commit, in order World, ActionSystem, Slots, Session
- [x] **Adding an action means editing four places.** Each action type is a `match` branch in `_is_action_valid`, `_can_progress` and `_perform_action`, plus a builder in `actions.gd`
	- Make an `Action` base class with `validate`, `can_progress`, `perform`, `to_dict`, `from_dict`, and a table from type to class
	- Actions still travel over the network as dictionaries, but each action's logic lives in one file
- [x] **NPC actions skip validation.** `_take_step` calls `_perform_action(actor, npc_controller.choose_action())` without `_is_action_valid`. Harmless now, but once enemies attack or drop items they could do things a player can't. Send players and NPCs through the same check
- [x] **Controllers aren't consistent.** The game finds the NPC controller by node name `"NPCController"` and pulls an action from it, while `PlayerController` pushes actions through a signal. A shared `CharacterController` base, with the character holding a typed reference to it, lets hostile/friendly/pet AI be added without touching the turn loop
- [ ] **Pathfinding ignores terrain and scales poorly.** `Pathfinder.find_path` clears the whole A* region and re-marks every character on every path lookup. The grid comes from `get_used_rect()` once and no tile is ever solid
	- For walls (Task List: map obstacles), keep two layers: static walls read from tile data and built once per map, and character positions updated as characters move

# Medium Impact (saves and data)

- [ ] **Saves and network messages store resource paths** (`res://data/...tres`). Renaming or moving one file breaks every save and Character Creation validation
	- Give each resource a stable `id` and look it up through a registry autoload that scans `data/`, or store `uid://` strings
	- Move `get_species_paths` / `is_valid_choice` into that registry; game rules currently live in a UI class (`CharacterCreation`) that the host calls for validation
- [ ] **Older saves can't be loaded.** `_apply_save_data` refuses anything below `SAVE_VERSION` (already 7), and adding HP will invalidate saves again
	- Add a chain of upgrade steps (one small function per version bump)
	- Also refuse saves with a version above `SAVE_VERSION`; they currently load silently
- [ ] **`SaveManager` fixes**
	- `save_game` modifies the dictionary passed in (adds timestamp fields)
	- Files are overwritten directly; write to a `.tmp` file and rename, so a crash mid-write can't corrupt a save
	- `get_save_time` reads and parses every whole save just to sort them on the title screen; store a small header or use the file's modified time
	- `SAVE_VERSION` should live in `SaveManager`, not the Game Scene (done)
- [ ] **Stats are text-keyed dictionaries calculated only in `_ready`.** A typo like `"spped"` silently falls back to 100. Cultivation, equipment and buffs will need recalculation. Use constants or a `StatId` enum, and add a public `recalculate_stats()` (combat's `max_hp` needs it too)
- [ ] **Updates go to players who haven't joined yet.** Spawn, despawn and move are sent to every peer, including clients still on the slot picker, who then rebuild the world on joining anyway. Send only to joined peers (overlaps with the Task List item about hiding other players' inventories)
- [x] **The turn loop can resume after the world changes.** `_start_turn_cycle` awaits a SceneTree timer. If the host returns to title mid-step, the loop resumes on a freed scene; if the host loads a save, the loop keeps running on the new world. A counter that goes up on each world rebuild, checked after each pause, fixes both

# Lower Impact (consistency and good practice)

- [ ] **Values that must stay in step**
	- `SlotPicker` hardcodes buttons for slots 2–4, so changing `Network.MAX_CLIENTS` breaks it silently. Build the buttons in a loop
	- Slot states `"empty"`, `"free"`, `"taken"` are typed out separately in two files. Use an enum
- [ ] **Entity kinds** are written in both `get_kind()` and `ENTITY_SCENES`, and `spawn_entity` puts every non-Character under `GroundItems`, so a third kind (furniture, projectiles) would land there. Let each entity say which container it belongs in
- [ ] **Team rules** in `is_hostile_to` / `can_share_tile_with` are if-chains. The Relationships feature will want a team-to-team table
- [ ] **Fragile node paths** like `$Window/MarginContainer/VBoxContainer/...` in the inventory window, save/load menu and pause menu, plus `$PauseMenu` reached directly from the Game Scene (fixed: `Session` takes it as an export, and `PauseMenu` now has a `class_name`). Use `%UniqueName` everywhere
- [ ] **Untyped variables** remain (`var file_name = ...`, `var save_data = ...`). Turn on the `untyped_declaration` warning in Project Settings → GDScript
- [ ] **Settings** are read and written by hand per key. A single table of defaults used by both load and save makes each new setting one line
- [ ] **Silent errors**: failed host/join attempts only `push_warning`, so the player sees nothing. Show them in the title screen's `message_dialog`
- [ ] **Unchecked `load()` calls** in `Slots._describe_character` and `Character.load_data`. An empty or bad path logs errors or assigns the wrong type
- [ ] **No tests.** `Inventory`, `TurnManager` and action validation are pure logic and easy to unit test with GUT or gdUnit4. Worth setting up before combat makes turn order matter more

# Suggested Order

1. ~~Split `game_scene.gd`, the `Action` class, and the shared controller base as one refactor, before combat~~ (done)
2. Stable resource IDs and save upgrade steps, before the save format changes again for HP
3. The rest as they come up
