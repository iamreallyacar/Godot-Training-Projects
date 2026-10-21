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

- [x] Write the turn rules as a short section (agreed 2026-10-21, see Turn Rules below). Candidates:
	- Energy never goes above the threshold
	- Each step spends exactly one character's turn, or advances time
	- An NPC never makes a player lose a turn
	- The turn cycle always ends
	- Turn order is the same on every run
- [x] Map who reads and writes each piece of turn state: energy, `pending_actions`, paths, the lock and the world counter (see Turn State Map below)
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

# Phase 1 Results

## Turn Rules

How turns should work, agreed with the user on 2026-10-21. Rules marked **Change** differ from the current code; they get fixed after the review. Once fixed, each rule becomes a check in the code and later a test. Once agreed, each rule becomes a check in the code and later a test.

### Energy and Time

- `TR-1` A character acts when its energy reaches 100. Acting spends energy, and each tick every acting character gains Speed / 100 energy (`TRN-2`)
- `TR-2` Energy never goes above 100, so turns can't be saved up while idle
- `TR-3` Every 100 ticks is one clock turn, so the clock moves like a Speed 100 character (`CLK-1` to `CLK-3`)
- `TR-4` New characters start with full energy and can act at once (`TRN-7`). Energy is kept through saving, loading and changing maps (`SDT-3`), except after defeat (see `TR-25`)
- `TR-5` Only characters on loaded maps (maps with a player on them) gain energy and act (`CLK-5`). All loaded maps share one clock and one turn order

### When Time Moves

- `TR-6` Time moves only while a player has an action, or is still paying off a multi-turn action such as a world-map step (`TRN-1`)
- `TR-7` Once no player needs time, it stops straight away, but NPCs who are already ready still take their turns first (`TRN-8`)
- `TR-8` Before any time passes, player actions that can't make progress are cancelled (`CLK-4`)
- `TR-9` Only one turn cycle runs at a time. Loading a save or returning to title stops it
- `TR-10` Each step lets one character act, followed by a 0.1s pause if someone acted (`TRN-5`)

### Who Acts

- `TR-11` When several characters are ready on the same tick, players go before NPCs (`TRN-3`). Players go in slot order (1, 2, 3, 4). NPCs go in any order, as long as it is always the same
	- **Change:** the code orders both groups by when each character entered the world, so a player who changed maps moves behind the others, and NPC order can change after saving and loading
- `TR-12` A player with no action is left out of the turn order. Their energy fills up to 100 and stays there, so a ready NPC can never use up their turn, and time can still pass for everyone else
- `TR-13` A player who clicks after being idle is already ready, so they act on the very next step (`TRN-4`). They gain no extra turns, since energy can't go above 100
	- **Change:** the code makes idle players spend a turn each time they become ready while others act, so they act within one turn of clicking, at their own pace
- `TR-14` Removed: idle players no longer wait out the last turn of a cycle, since `TR-12` leaves them out entirely
	- **Change:** remove `_end_idle_players_turns` and the idle-player wait in `_take_step`

### What a Turn Costs

- `TR-15` An action that does something costs one turn. A step on the world map costs 25 turns (`WLM-3`), and so does an auto attack's chasing step when made on the world map
- `TR-16` Multi-turn costs are paid up front. The world-map step happens at once and the player then waits 25 turns, rather than waiting first and stepping at the end
- `TR-17` A player action that ends up doing nothing costs nothing and the player keeps their turn (blocked move `MOV-12`; a drop whose items are already gone). Waiting is not doing nothing: clicking your own tile waits one turn and costs one turn (`MOV-14`)
- `TR-18` An NPC's turn always costs at least one turn, even if its action did nothing. An NPC action that can't happen becomes a wait
- `TR-19` Walking onto items picks them up as part of the step, at no extra cost (`GRD-2`)

### Player Actions Over Several Turns

- `TR-20` A player's action continues over their turns, one step per turn (walking a path, chasing with an auto attack), until it finishes or is cancelled
- `TR-21` A new click replaces the current action and starts on the player's next turn; the old path is dropped
- `TR-22` An auto attack hits the target if it is beside the actor, otherwise takes one step closer; each costs one turn. Once no step can get it any closer, the action ends without spending a turn, like any other action that can't make progress (`TR-8`)
	- **Change:** the code spends the turn waiting and tries again, so time keeps passing for as long as the target is alive and on the same map

### Multiplayer and Defeat

- `TR-23` Only the host decides turns. Clients send actions and are told the results
- `TR-24` Players on different maps share the turn order: while one player acts, the other player's map ticks too, its NPCs act, and the idle player waits (`TRN-4`, `CLK-3`)
- `TR-25` A defeated NPC leaves the map at once. A defeated player is moved home at once with full HP, and their current action is cancelled (`DTH-1`, `DTH-10`)
	- The defeated player wakes up with full energy
	- **Change:** the code keeps whatever energy they had

## Turn State Map

Who reads and changes each piece of turn state.

| State | Kept in | Changed by | Read by |
|---|---|---|---|
| Energy | `Character.current_energy` (public) | `Character.gain_tick_energy` (called by `TurnManager`); `consume_energy` from 7 action files (11 calls) and `ActionSystem` (3 calls); save/load | `Character.can_act`, `TurnManager`, `ActionSystem` (reads `current_energy < 0` directly for debt) |
| Queued actions | `ActionSystem.pending_actions` | `ActionSystem` only | `ActionSystem` only |
| Path | `Character.path` (public) | `MoveAction`, `AttackAction` (set), `ActionSystem` (clears in 3 places), `Character.continue_path` | `MoveAction` (reads `path[0]` directly), `ActionSystem.has_active_player_actions` |
| Turn order | `TurnManager.characters` | `TurnManager.register_character` / `unregister_character`, through spawn and remove signals from `World` → `Maps` → `ActionSystem` | `TurnManager`, `ActionSystem.has_ready_npcs` |
| Who is ready | Worked out on demand | - | `TurnManager.get_ready_characters`, then filtered again in `ActionSystem._take_step` (idle players) and `has_ready_npcs` |
| Cycle lock, world counter | `ActionSystem` | `ActionSystem` only (`_on_world_cleared` resets both) | `ActionSystem` only |
| Clock | `WorldClock.total_ticks` | `TurnManager.tick_advanced` → `WorldClock.advance_tick` (connected in `GameScene`) | Calendar, weekly reset |

Findings:

- [ ] **Energy is changed from 14 places in 8 files** - Visibility, High
	- The rule "every turn taken costs energy" is only true if all 14 are right. A player action that forgets to spend gives a free turn, with no error
	- Suggested: actions report what a turn cost, and only the turn cycle spends it (see Proposals)
- [ ] **A character that changes map becomes a new object** - Visibility, High
	- `Maps.move_player` despawns the character and spawns a fresh one from its saved data. Anything done to the old object after that is silently lost
	- Today this works only because every action spends energy *before* calling `exit_by_edge` / `enter_map`, and defeat happens inside an attack. Nothing enforces that order
	- So if the turn cycle took over spending energy, it must spend *before* the action runs, or look the player up again by slot afterwards. Spending afterwards on the old object would give every map change a free turn
- [ ] **"Does this player still have something to do?" has three answers** - Visibility, Medium
	- `pending_actions`, `Character.path` and `current_energy < 0` are each checked separately. The path check should never matter, since a player with a path always has a queued action, but if it ever did, the turn cycle would keep running with no action to perform
	- The path is really the `MoveAction`'s own working state. Keeping it inside the action removes `ActionSystem`'s three `clear_path` calls and the path check (Extension, Medium)
- [ ] **Readiness is decided in two places** - Readability, Medium
	- `TurnManager` lists who is ready; `ActionSystem` then filters out idle players and checks for ready NPCs on its own. Under `TR-12`, idle players should be left out in one place
- [ ] **Turn order comes from registration order** - Extension, Medium
	- Ties use `characters.find(...)`, so order changes when a player changes maps and after loading (the `TR-11` change). Sorting by slot for players, and by map and entity id for NPCs, makes it fixed. Entity ids are only unique within one map, so the map is needed too
	- `find` inside the sort also gets slow with many characters (100 NPCs is about 10,000 lookups per sort)
- [ ] **Clients register characters in their own turn order but never use it** - Readability, Low
	- `ActionSystem._ready` connects the signals on every computer. Harmless, but it looks as if clients run turns
- Well done: queued actions, the cycle lock and the world counter each have a single owner
