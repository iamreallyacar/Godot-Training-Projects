# Code Review

Second review of `godot-final-project` (started at commit `594b025`, 2026-10-21). The first review (commit `2060f1f`) split `game_scene.gd`, added the `Action` class and the shared controller base; its finished items are in the git history, and its open items are carried over in Phase 0 below.

Why this review: one turn-handling bug took several attempts to find. That means broken rules don't show themselves, so making bugs obvious comes first and everything else serves it.

Findings are recorded here only; fixes come after the review, one finding per commit, turn system first. Each finding is tagged with a goal and an impact (High, Medium, Low).

# Goals

1. **Visibility** - Bugs show themselves. A broken rule fails loudly at the moment it breaks, not three turns later as odd behaviour
2. **Testing** - Bugs can be caught before you play. Core rules (turns, energy, actions, inventory) can be checked automatically
3. **Extension** - Adding a feature changes only a few files. Each piece of state has one clear owner, and there's a known place to add a new action, NPC behaviour, stat or entity kind
4. **Readability** - The same conventions in every file, following [[Checking Instructions]]
5. **Rules** - The turn system's rules are written down once, so they can become checks and tests
6. **Sync** - Host and client stay in step; every piece of state a client needs reaches it

# Plan

## Phase 0: Starting Point

- [x] Check each open item from the first review against the current code (see Carried Over below)
- [x] Turn on GDScript warnings and record how many there are (see Warnings below)
- [x] Sort open bugs into one-line fixes and design problems (see Open Bugs below)

## Phase 1: Turn System

- [ ] Write the turn rules as a short section. Candidates:
	- Energy never goes above the threshold
	- Each step spends exactly one character's turn, or advances time
	- An NPC never makes a player lose a turn
	- The turn cycle always ends
	- Turn order is the same on every run
- [ ] Map who reads and writes each piece of turn state: energy, `pending_actions`, paths, the lock and the world counter
- [ ] Questions to answer:
	- Should one place own all energy changes? Energy is currently changed by `Character`, `TurnManager` and four places in `ActionSystem`
	- Can one step be worked out without the scene tree or timer, with the pause handled separately? That makes it testable
	- Can the three loop conditions plus the two clean-up passes become one clear "what happens next" decision?
- [ ] Result: the rules as checks to add, a design for a turn log that can be switched on, and restructuring proposals

## Phase 2: Bug Visibility

- [ ] Find every silent failure: early `return`, `return false`, `null` checks with no message. Example: an invalid action from a client is dropped without a word
- [ ] Agree when to use what:
	- `assert` for "this should be impossible" (only runs in debug builds)
	- `push_error` / `push_warning` for bad input from outside (network, save files)
	- Silence only when doing nothing is the intended behaviour
- [ ] Debug-only views: each character's energy and queued action (maybe in the info hub), and a switch for the turn log
- [ ] Host and client: list every piece of state the host sends and when, and find state clients never receive (like `BUG-4`)
- [ ] Network calls by method name (`_send_to_map_peers("_client_set_hp", ...)`): a typo only fails at runtime

## Phase 3: Modularity and Extension Points

- [ ] For each script, list what it owns, what it reads and what it reaches into. Mark hidden couplings: node-path walking (`NPCController` uses `get_parent().get_parent()` to find its world, while `PlayerController` is given one), other scripts' variables changed directly, values kept matching by hand
- [ ] Count how many files each likely next feature would touch:
	- A new action
	- A new NPC behaviour (flee, follow)
	- A new stat or status effect
	- A new entity kind (furniture)
	- A new save field
- [ ] Check the two largest files, `world.gd` (469 lines) and `maps.gd` (314 lines), for mixed jobs

## Phase 4: Readability

- [ ] File by file with [[Checking Instructions]]: function order, block spacing, a comment above each function and block, specific names

## Phase 5: Testing Foundation

- [ ] Choose a framework: GUT or gdUnit4 (leaning gdUnit4: better with typed GDScript, runs from the command line)
- [ ] First tests: `TurnManager` order and ticking, energy debt, `is_valid` / `can_progress` for each action, `Inventory`
- [ ] Phase 1's design should make the turn step testable without starting the game

# Phase 0 Results

## Carried Over

Open items from the first review, checked against the current code. Done since then: updates now only go to players on the same map (`World._send_to_map_peers`), the Pause Menu uses `%UniqueName`, and `SAVE_VERSION` lives in `SaveManager`.

- [ ] **Saves and network messages store resource paths** (`res://data/...tres`) - Extension, High
	- Renaming or moving one file breaks every save and Character Creation validation. Starting characters in `slots.gd` hardcode the paths too
	- Give each resource a stable `id` looked up through a registry, or store `uid://` strings
	- Move `get_species_paths` / `is_valid_choice` out of `CharacterCreation` (UI) into that registry; the host calls a UI class to validate
- [ ] **Older saves can't be loaded** - Extension, High
	- `Session` refuses anything below `SAVE_VERSION` (now 9), and newer versions still load silently
	- Add a chain of upgrade steps (one small function per version bump), and refuse versions above `SAVE_VERSION`
- [ ] **Stats are text-keyed** (`current_stats.get("speed", 100.0)`) - Visibility, Medium
	- A typo silently falls back to the default. Use constants or a `StatId` enum
	- `_calculate_stats` is private and only runs in `_ready`; equipment, buffs and cultivation will need a public `recalculate_stats()`
- [ ] **`SaveManager` fixes** - Visibility, Medium
	- `save_game` changes the dictionary passed in (adds timestamp fields)
	- Files are overwritten directly; write to a `.tmp` file and rename, so a crash mid-write can't corrupt a save
	- `get_save_time` reads and parses every whole save just to sort them; use a small header or the file's modified time
- [ ] **Unchecked `load()` calls** in `Slots._describe_character`, `Character.load_data` and `CharacterCreation` - Visibility, Medium
	- An empty or bad path logs a confusing engine error or assigns the wrong type
- [ ] **Silent host/join failures** - Visibility, Medium
	- `TitleScreen` only uses `push_warning`, so the player sees nothing. Show them in `message_dialog`
- Untyped variables: now counted by the warnings, see Warnings below
- [ ] **Pathfinding rebuilds the whole grid on every lookup and ignores terrain** - Extension, Medium (High once map obstacles start)
	- `Pathfinder.find_path` clears the region and re-marks every blocked tile each call. No tile is ever solid
	- Keep static walls (built once per map from tile data) separate from character positions (updated as they move)
- [ ] **Slot values that must stay in step** - Extension, Low
	- `SlotPicker` hardcodes buttons for slots 2-4, so changing `Network.MAX_CLIENTS` breaks it silently. Build them in a loop
	- Slot states `"empty"`, `"free"`, `"taken"` are typed out in both `slots.gd` and `slot_picker.gd`. Use an enum
- [ ] **Entity kinds** - Extension, Low
	- Kinds are written in both `get_kind()` and `World.ENTITY_SCENES`, and `spawn_entity` puts every non-Character under `GroundItems`. Let each entity say which container it belongs in
- [ ] **Fragile node paths** (`$CenterContainer/PanelContainer/...`) in `save_load_menu.gd`, `title_screen.gd` and `inventory_window.gd` - Readability, Low
	- Use `%UniqueName`
- [ ] **Team rules** in `is_hostile_to` / `can_share_tile_with` are if-chains - Extension, Low
	- The Relationships feature will want a team-to-team table. Leave until then
- [ ] **Settings** are read and written by hand per key - Extension, Low
	- Only one setting exists. Leave until a second one is added
- No tests: moved into Phase 5

## Warnings

Turned on in Project Settings → Debug → GDScript: `untyped_declaration`, `unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument` (all Warn). Starting count: **140 warnings in 21 of 41 scripts, no errors**.

By type: 59 unsafe call argument, 49 untyped declaration, 18 unsafe method access, 8 unsafe cast, 6 unsafe property access.

Most per file: `save_manager.gd` 26, `world.gd` 19, `slots.gd` 19, `character.gd` 14, then 8 or fewer each.

What they come from:

- [ ] **Untyped variables** (49) - Visibility, Medium
	- Each one also makes the lines that use it unsafe. Most of `save_manager.gd`'s 26 come from `var full_path = ...` and `var file = ...`. Fixing these first clears a good share of the rest
- [ ] **Data read from saves and the network** (about 30, `int(data.get(...))` and similar) - Visibility, Medium
	- This is where bad data enters the game, so it is exactly where checks belong. Decide in Phase 2 how each part reads its section safely, rather than silencing each line
- [ ] **Untyped collections in game logic** (about 15) - Visibility, High
	- `ActionSystem` loops over `maps.get_players().values()` untyped, so `has_path()`, `can_act()` and `consume_energy()` are never checked. A renamed method in `Character` would only fail mid-turn. This is in the turn code
	- `World`'s entity lookups cast from untyped dictionaries (5 unsafe casts), and `ENTITY_SCENES` is an untyped `Dictionary`
- [ ] **Engine types not narrowed** (about 10) - Readability, Low
	- `PlayerController` reads `event.button_index` after checking the type but on the untyped `event`; `load(...).instantiate()` on a `Resource`; `PauseMenu` sets `visible` on a `Node`
- [ ] Once a warning type reaches zero, raise it to Error so it can't come back

How the count was made: the open editor runs a GDScript language server (port 6005). A small script opened every `.gd` file through it and collected the warnings. It could become a check run before each commit (Phase 2)

## Open Bugs

- `BUG-1` (error when loading with clients connected) - one-line fix in `Slots._send_slot_lists`. Part of Phase 2's host/client list
- `BUG-2` (Speed 0 freezes the game) - design problem: tick counting one at a time and the turn cycle looping with no progress. Part of Phase 1
- `BUG-3` (player placed on a hostile's tile) - small fix, but check in Phase 3 whether there is one shared "nearest free tile" helper or several placement paths
- `BUG-4` (client clock stops) - design problem: no rule for what state is sent to clients and when. Part of Phase 2's host/client list
