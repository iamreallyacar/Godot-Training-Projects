# Code Review

Second review of `godot-final-project` (started at commit `594b025`, 2026-10-21). The first review (commit `2060f1f`) split `game_scene.gd`, added the `Action` class and the shared controller base; its finished items are in the git history, and its open items are carried over in Phase 0 below.

Why this review: one turn-handling bug took several attempts to find. That means broken rules don't show themselves, so making bugs obvious comes first and everything else serves it.

Each phase records its findings here, then its fixes are made and play-tested before the next phase starts (changed from fixing after the whole review, to keep the work manageable). Each finding is tagged with a goal and an impact (High, Medium, Low).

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
- [x] Questions to answer (all yes, see Proposals below):
	- Should one place own all energy changes? Energy is currently changed by `Character`, `TurnManager` and four places in `ActionSystem`
	- Can one step be worked out without the scene tree or timer, with the pause handled separately? That makes it testable
	- Can the three loop conditions plus the two clean-up passes become one clear "what happens next" decision?
- [x] Result: the rules as checks to add, a design for a turn log that can be switched on, and restructuring proposals

## Phase 2: Bug Visibility

- [x] Find every silent failure: early `return`, `return false`, `null` checks with no message. Example: an invalid action from a client is dropped without a word
- [x] Agree when to use what:
	- `assert` for "this should be impossible" (only runs in debug builds)
	- `push_error` / `push_warning` for bad input from outside (network, save files)
	- Silence only when doing nothing is the intended behaviour
- [x] Debug-only views: each character's energy and queued action (maybe in the info hub), and a switch for the turn log
- [x] Host and client: list every piece of state the host sends and when, and find state clients never receive (like `BUG-4`)
- [x] Network calls by method name (`_send_to_map_peers("_client_set_hp", ...)`): a typo only fails at runtime

## Phase 3: Modularity and Extension Points

- [x] For each script, list what it owns, what it reads and what it reaches into. Mark hidden couplings: node-path walking (`NPCController` uses `get_parent().get_parent()` to find its world, while `PlayerController` is given one), other scripts' variables changed directly, values kept matching by hand
- [x] Count how many files each likely next feature would touch:
	- A new action
	- A new NPC behaviour (flee, follow)
	- A new stat or status effect
	- A new entity kind (furniture)
	- A new save field
- [x] Check the two largest files, `world.gd` (469 lines) and `maps.gd` (314 lines), for mixed jobs

## Phase 4: Readability

- [x] File by file with [[Checking Instructions]]: function order, block spacing, a comment above each function and block, specific names
	- Every function and every block after a blank line has a comment; vague local names renamed; deep node paths now `%UniqueName`
	- Warnings: 0 (from 93), and all five warning types are now Errors

## Phase 5: Testing Foundation

- [x] Choose a framework: gdUnit4 6.2.0, in `addons/gdUnit4`
- [x] Phase 1's design makes the turn step testable without starting the game (`ActionSystem.run_step`)
- [x] First tests (34, all passing): character energy, `TurnManager` order and ticking, the turn cycle step by step (`TR-6` to `TR-8`, `TR-11` to `TR-13`, `TR-16`, `TR-18`, `TR-20`, `TR-21`), `SaveReader`, `Actions.from_dict`, `TurnLog`
- [x] Next tests (77 in total, all passing): each real action on a real map (`test_map_actions.gd`), `Inventory` edge cases (`test_inventory.gd`), saving then loading a map (`test_world_save.gd`)
- Run every test with `godot-final-project/run_tests.sh` (exit code 0 means all passed), or from the GdUnit panel in the editor. Reports go to `reports/`, which git ignores
- Test helpers live in `tests/`: `FakeMaps` (one empty world, players in a list), `ScriptedAction` (cost, length and progress set by the test), `WaitController`, `TestHelpers.make_character`

## Phase 6: Sync

- [x] Map changes can't lose a turn's energy (see Phase 1 Results)
- [x] Clients keep no turn order, queued actions or turn log
- [x] Energy on clients stays stale: only the host's debug view shows energy, so it's left until energy is shown to players
- [x] `BUG-6`: found and fixed: a client now frees its old map at once, so the host's messages can't reach it (confirmed in play)

# Phase 0 Results

## Carried Over

Open items from the first review, checked against the current code. Done since then: updates now only go to players on the same map (`World._send_to_map_peers`), the Pause Menu uses `%UniqueName`, and `SAVE_VERSION` lives in `SaveManager`.

- [x] **Saves and network messages store resource paths** (`res://data/...tres`) - Extension, High
	- Renaming or moving one file breaks every save and Character Creation validation. Starting characters in `slots.gd` hardcode the paths too
	- Give each resource a stable `id` looked up through a registry, or store `uid://` strings
	- Move `get_species_paths` / `is_valid_choice` out of `CharacterCreation` (UI) into that registry; the host calls a UI class to validate
- [x] **Older saves can't be loaded** - Extension, High
	- `Session` refuses anything below `SAVE_VERSION` (now 9), and newer versions still load silently
	- Add a chain of upgrade steps (one small function per version bump), and refuse versions above `SAVE_VERSION`
- [x] **Stats are text-keyed** (`current_stats.get("speed", 100.0)`) - Visibility, Medium
	- A typo silently falls back to the default. Use constants or a `StatId` enum
	- `_calculate_stats` is private and only runs in `_ready`; equipment, buffs and cultivation will need a public `recalculate_stats()`
- [x] **`SaveManager` fixes** - Visibility, Medium
	- `save_game` changes the dictionary passed in (adds timestamp fields)
	- Files are overwritten directly; write to a `.tmp` file and rename, so a crash mid-write can't corrupt a save
	- `get_save_time` reads and parses every whole save just to sort them; use a small header or the file's modified time
- [x] **Unchecked `load()` calls** in `Slots._describe_character`, `Character.load_data` and `CharacterCreation` - Visibility, Medium
	- An empty or bad path logs a confusing engine error or assigns the wrong type
- [x] **Silent host/join failures** - Visibility, Medium
	- `TitleScreen` only uses `push_warning`, so the player sees nothing. Show them in `message_dialog`
	- Done: hosting, joining and loading from the title screen show a message. A save that can't be loaded is refused there instead of quietly starting a new world
	- The Pause Menu now shows a message too when a save can't be read or loaded (the world stays as it was)
- Untyped variables: now counted by the warnings, see Warnings below
- [ ] **Pathfinding rebuilds the whole grid on every lookup and ignores terrain** - Extension, Medium (High once map obstacles start)
	- `Pathfinder.find_path` clears the region and re-marks every blocked tile each call. No tile is ever solid
	- Keep static walls (built once per map from tile data) separate from character positions (updated as they move)
- [x] **Slot values that must stay in step** - Extension, Low
	- `SlotPicker` hardcodes buttons for slots 2-4, so changing `Network.MAX_CLIENTS` breaks it silently. Build them in a loop
	- Slot states `"empty"`, `"free"`, `"taken"` are typed out in both `slots.gd` and `slot_picker.gd`. Use an enum
- [x] **Entity kinds** - Extension, Low
	- Kinds are written in both `get_kind()` and `World.ENTITY_SCENES`, and `spawn_entity` puts every non-Character under `GroundItems`. Let each entity say which container it belongs in
- [x] **Fragile node paths** (`$CenterContainer/PanelContainer/...`) in `save_load_menu.gd`, `title_screen.gd` and `inventory_window.gd` - Readability, Low
	- Use `%UniqueName`
	- Done, along with `info_hub.gd` and the Pause Menu's Save and Load buttons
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

- [x] **Untyped variables** (49) - Visibility, Medium
	- Each one also makes the lines that use it unsafe. Most of `save_manager.gd`'s 26 come from `var full_path = ...` and `var file = ...`. Fixing these first clears a good share of the rest
- [x] **Data read from saves and the network** (about 30, `int(data.get(...))` and similar) - Visibility, Medium
	- This is where bad data enters the game, so it is exactly where checks belong. Decide in Phase 2 how each part reads its section safely, rather than silencing each line
- [x] **Untyped collections in game logic** (about 15) - Visibility, High
	- `ActionSystem` loops over `maps.get_players().values()` untyped, so `has_path()`, `can_act()` and `consume_energy()` are never checked. A renamed method in `Character` would only fail mid-turn. This is in the turn code
	- `World`'s entity lookups cast from untyped dictionaries (5 unsafe casts), and `ENTITY_SCENES` is an untyped `Dictionary`
- [x] **Engine types not narrowed** (about 10) - Readability, Low
	- `PlayerController` reads `event.button_index` after checking the type but on the untyped `event`; `load(...).instantiate()` on a `Resource`; `PauseMenu` sets `visible` on a `Node`
- [x] Once a warning type reaches zero, raise it to Error so it can't come back
	- Done in Phase 4: all five types are at zero and set to Error

How the count was made: the open editor runs a GDScript language server (port 6005). A small script opened every `.gd` file through it and collected the warnings. It could become a check run before each commit (Phase 2)

## Open Bugs

- `BUG-1` to `BUG-5` are fixed. Open bugs are tracked in `Bug Tracker.md` (now only `BUG-6`)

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
	- **Fixed:** the code orders both groups by when each character entered the world, so a player who changed maps moves behind the others, and NPC order can change after saving and loading
- `TR-12` A player with no action is left out of the turn order. Their energy fills up to 100 and stays there, so a ready NPC can never use up their turn, and time can still pass for everyone else
- `TR-13` A player who clicks after being idle is already ready, so they act on the very next step (`TRN-4`). They gain no extra turns, since energy can't go above 100
	- **Fixed:** the code makes idle players spend a turn each time they become ready while others act, so they act within one turn of clicking, at their own pace
- `TR-14` Removed: idle players no longer wait out the last turn of a cycle, since `TR-12` leaves them out entirely
	- **Fixed:** remove `_end_idle_players_turns` and the idle-player wait in `_take_step`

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
	- **Fixed:** the code spends the turn waiting and tries again, so time keeps passing for as long as the target is alive and on the same map

### Multiplayer and Defeat

- `TR-23` Only the host decides turns. Clients send actions and are told the results
- `TR-24` Players on different maps share the turn order: while one player acts, the other player's map ticks too, its NPCs act, and the idle player waits (`TRN-4`, `CLK-3`)
- `TR-25` A defeated NPC leaves the map at once. A defeated player is moved home at once with full HP, and their current action is cancelled (`DTH-1`, `DTH-10`)
	- The defeated player wakes up with full energy
	- **Fixed:** the code keeps whatever energy they had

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

- [x] **Energy is changed from 14 places in 8 files** - Visibility, High
	- The rule "every turn taken costs energy" is only true if all 14 are right. A player action that forgets to spend gives a free turn, with no error
	- Suggested: actions report what a turn cost, and only the turn cycle spends it (see Proposals)
- [x] **A character that changes map becomes a new object** - Visibility, High
	- `Maps.move_player` despawns the character and spawns a fresh one from its saved data. Anything done to the old object after that is silently lost
	- Today this works only because every action spends energy *before* calling `exit_by_edge` / `enter_map`, and defeat happens inside an attack. Nothing enforces that order
	- So if the turn cycle took over spending energy, it must spend *before* the action runs, or look the player up again by slot afterwards. Spending afterwards on the old object would give every map change a free turn
	- Done: `ActionSystem._perform_turn` is the only place energy is spent, always before `perform`; players are looked up again by slot after their turn, and an NPC that disappears during its own turn breaks `TR-5` loudly
- [x] **"Does this player still have something to do?" has three answers** - Visibility, Medium
	- `pending_actions`, `Character.path` and `current_energy < 0` are each checked separately. The path check should never matter, since a player with a path always has a queued action, but if it ever did, the turn cycle would keep running with no action to perform
	- The path is really the `MoveAction`'s own working state. Keeping it inside the action removes `ActionSystem`'s three `clear_path` calls and the path check (Extension, Medium)
- [x] **Readiness is decided in two places** - Readability, Medium
	- `TurnManager` lists who is ready; `ActionSystem` then filters out idle players and checks for ready NPCs on its own. Under `TR-12`, idle players should be left out in one place
- [x] **Turn order comes from registration order** - Extension, Medium
	- Ties use `characters.find(...)`, so order changes when a player changes maps and after loading (the `TR-11` change). Sorting by slot for players, and by map and entity id for NPCs, makes it fixed. Entity ids are only unique within one map, so the map is needed too
	- `find` inside the sort also gets slow with many characters (100 NPCs is about 10,000 lookups per sort)
- [x] **Clients register characters in their own turn order but never use it** - Readability, Low
	- Done: `ActionSystem` only connects the turn signals on the host
	- `ActionSystem._ready` connects the signals on every computer. Harmless, but it looks as if clients run turns
- Well done: queued actions, the cycle lock and the world counter each have a single owner

## Proposals

### Rule Checks

`assert` only runs in debug builds, which includes every run from the editor, so these cost nothing in a released game. Each check names its rule, so a failure says which rule broke.

| Rule | Check | Where |
|---|---|---|
| `TR-2` | Energy is never above 100 | `Character`, wherever energy changes |
| `TR-11` | The ready list is sorted: players by slot, then NPCs by their fixed order | `TurnManager.get_ready_characters` |
| `TR-12` | The character chosen to act is never an idle player | Turn cycle, when choosing who acts |
| `TR-6` | Time only passes while a player has an action or owes turns | Turn cycle, before passing time |
| `TR-8` | Every queued player action can still make progress when time passes | Turn cycle, before passing time |
| `TR-15` | Every turn taken costs at least one turn of energy | Turn cycle, after each turn |
| `TR-5` | The character acting is on a loaded map | Turn cycle, when choosing who acts |
| Ending | Every step either passes time or spends someone's energy. A step that does neither means the cycle would never end: report it and stop the cycle instead of freezing | Turn cycle, after each step |

### Turn Log

- One line per decision, printed when the log is switched on. For example:
	- `[Turn] 41200 (11:42) Mei (P1) moves to (5, 7), energy 100 -> 0`
	- `[Turn] 41200 Goblin #12 can't attack Mei, waits instead, energy 100 -> 0`
	- `[Turn] 41200 Mei (P1) move cancelled: can't make progress`
	- `[Turn] 41200 -> 41300 time passes 100 ticks (P2 owes 23 turns)`
	- `[Turn] 41300 cycle stops: no player needs time`
- Switched on with an exported `log_turns` checkbox on `ActionSystem`, so it can be ticked in the Inspector without editing code
- The last 50 lines are always kept in memory, even with the log off, and printed when a rule check fails. Every failure then arrives with the turns that led up to it

### Reworked Turn Cycle

The cycle is built from three parts:

1. **Decide** (`_decide_next_step`): looks at the current state and returns one of three answers, checked in this order:
	1. Cancel queued player actions that can't make progress (`TR-8`)
	2. Someone is ready → **that character acts**. Idle players are left out and the list is sorted (`TR-7`, `TR-11`, `TR-12`)
	3. A player has an action or owes turns → **time passes**, by exactly the number of ticks until the next character is ready (`TR-6`)
	4. Otherwise → **stop**
2. **Step** (`run_step`): carries out that one decision, writes the log line and runs the checks. No waiting inside, so tests can call it directly
3. **Loop** (`_start_turn_cycle`): calls `run_step` until it says stop, updating the screen and pausing 0.1s after each turn (`TR-10`). The world-rebuild check stays here

Taking a turn:

- [x] **Actions say what a step will cost; the cycle spends it before the action runs** - Visibility, High
	- New `Action.get_step_cost(world, actor)` returns how many turns the next step takes (1, or the world map's 25 for a step). Actions no longer call `consume_energy`
	- Spending *before* `perform` is required, because a player who changes map becomes a new object (see Turn State Map)
	- Since stuck actions are cancelled just before (`TR-8`), every action that runs does something, so every turn costs at least one turn (`TR-15`, `TR-18`). A blocked move is cancelled for free instead (`TR-17`)
	- An NPC action that isn't valid becomes a `WaitAction`, as now
- [x] **Time passes in one jump, worked out exactly** - Visibility, High
	- For each character, the ticks needed to reach 100 is `ceil((100 - energy) / gain per tick)`. Time jumps by the smallest of these. The clock still counts every tick, so hour and day events still fire
	- This fixes `BUG-2`: a Speed 0 character simply never becomes ready and is left out of the count, so nothing loops. If no one can ever become ready, the cycle reports it and stops
	- Suggested: keep energy as a whole number (threshold 10,000, gaining Speed per tick) so the jump is exact. Decimal energy can land at 99.9999 and miss its turn by one tick. This changes the save format, so saves from version 9 would multiply their energy by 100 when loaded
- [x] **`TurnManager` owns readiness and order** - Readability, Medium
	- `get_ready_characters` leaves out idle players and sorts by a fixed key: players by slot, then NPCs by map and entity id (`TR-11`)
	- `has_ready_npcs`, `has_active_player_actions`, `_end_stuck_player_actions`, `_end_idle_players_turns` and `_can_time_stop` all go away
- [x] **The path moves into `MoveAction`** - Extension, Medium
	- `ActionSystem` no longer clears paths, and `Character.path` goes. `AttackAction` already finds a fresh path each turn
	- `AttackAction.can_progress` checks that a step can get closer, so a chase that can't ends for free (`TR-22`, `ACB-8`)
- [x] **Defeated players wake up with full energy** (`TR-25`, `DTH-15`) - set in `Maps._on_world_player_defeated` before the player is moved

### Fix Order

One commit each, playing the game after each:

1. ~~Rule checks and turn log on the *current* code~~ (done: no rule broke in play)
2. ~~Turn order by slot and fixed NPC order; full energy after defeat~~ (done)
3. ~~`get_step_cost`, with energy spent only by the turn cycle~~ (done)
4. ~~Path into `MoveAction`; a chase ends when it can't get closer~~ (done)
5. ~~Decide, step and loop; time passing in one jump; idle players left out (`TR-12`, `TR-13`, `BUG-2`)~~ (done)
6. ~~Whole-number energy~~ (done: saves keep the old scale, so the save version is unchanged)

# Phase 2 Results

## Reporting Policy (proposed)

- **Bad outside input** (client RPCs, save files, settings file): `push_warning` naming the source and the bad value, then refuse it. The game keeps running
- **Should be impossible** (broken rule, host and client out of sync): `push_error`. No `assert`, so a known problem never halts play
- **Refused player clicks** (a blocked tile, nothing to pick up): a turn log line only, since they are normal play
- **Doing nothing on purpose** (no world yet, clicking your own tile, not the host): silent, with a comment saying why
- Release builds still stop the turn cycle when a guard fails, instead of freezing (see Findings: `TurnLog.check` always returns true in release)

## Silent Failures

About 20 places drop bad outside input with no message, and about 18 hide something that should be impossible. About 75 are intended and stay silent.

Bad outside input, by where it enters:
- **Client actions**: `_host_receive_action` drops malformed actions, and `submit_action` drops actions that fail `is_valid`. One warning in `Actions.from_dict` covers every action type. The client also gets no feedback (see Host and Client)
- **Slot picks**: an already-joined peer picking again is dropped silently
- **Save data**: bad inventory entries are skipped; a missing species or class leaves default stats (100 HP, 100 Speed); an unknown map type leaves a map with no tiles; an unknown item path shows an empty slot that still holds the item
- **Settings and save files**: a corrupt settings file loads silently as defaults; a corrupt save's time silently falls back to the file date
- **Coercions**: about 45 `int()`, `str()`, `bool()` and `.get(default)` reads on save or network data. Worst: a bad `slot` silently turns a player into an NPC, `team` has no range check, `bool("false")` is true, and a ground item count of 0 or less is accepted

Should be impossible:
- **Desync on clients**: `_client_move_character`, `_client_set_hp`, `_client_set_ground_item_count`, `_client_receive_inventory` and `despawn_entity` ignore unknown entity ids. Each means host and client disagree, which is exactly the kind of bug that took several attempts to find in Phase 1
- **Maps**: `despawn_player` returns `{}` for an empty slot, and `move_player` would then spawn a default character with slot 0
- **Actions**: `DropAction` and `AttackAction` finish silently when a step fails after the checks passed
- **Wiring**: `NPCController` silently never attacks if its grandparent isn't a World; `PlayerController` silently ignores input with no tile map or world; an NPC with no controller waits silently
- **Saving**: the save folder creation and file write results are never checked, so a failed save reports success

## Host and Client

How state reaches clients: a full map snapshot each time a player enters a map, then one RPC per change (spawn, despawn, move, HP, ground item count, own inventory).

Gaps, by player impact:
1. **`BUG-4` client clock frozen**: a client's clock only ticks from its own turn cycle, which never runs on clients. The host sends the clock once, when the player joins, and never again (not even with map snapshots)
2. **No feedback for refused or cancelled actions**: a client's click can just do nothing
3. **`BUG-1`**: after loading, `_send_slot_lists` sends to peers that are still disconnecting (`disconnect_peer` isn't forced, and they are already unregistered). It only logs an error
4. **Energy on clients** comes from the snapshot only and goes stale. Harmless until energy is shown
5. **Unused client state**: clients build a turn order, pending actions and a turn log they never use, which could mislead future client code

## Network Calls by Name

Five RPCs go through `World._send_to_map_peers("_client_...", ...)` with `callv`, so a typo only fails at runtime. Every other RPC already uses the typed `method.rpc_id(...)`. Fix: pass the `Callable` (`_client_set_hp`) instead of the string.

## Fix Order (proposed)

1. ~~Client clock: the host sends the time after every step (`BUG-4`)~~ (done)
2. ~~Skip disconnecting peers in `_send_slot_lists` (`BUG-1`)~~ (done)
3. ~~Typed calls in `_send_to_map_peers`~~ (done)
4. ~~Warnings for bad client actions and slot picks; errors for client desync and the impossible cases above~~ (done)
5. ~~Turn guards stop the cycle in release builds too~~ (done)
6. ~~Safe reading of save data: one small helper per type that warns on bad values, used by `Character`, `Inventory`, `Maps`, `World` and `Slots`. Clears most of the about 30 "unsafe" warnings in save code~~ (done)
7. ~~Check save results; warn on a corrupt settings file~~ (done)
8. ~~Debug view: each character's energy and queued action, shown while developing~~ (done)

Refused actions are logged only, with nothing on screen (decided). The debug view is ticked on with `Show Debug Info` on the InfoHub node. Warnings after the fixes: 102 (from 129).

# Phase 3 Results

## Files Touched per Feature

How many places change today for each likely next feature, and what would bring it down.

| Feature | Places today | Problem | After the fixes |
|---|---|---|---|
| New action | 2-3: the action script, `Actions.types`, and `PlayerController` if a click starts it | None: actions already keep their own rules | Same |
| New NPC behaviour (flee, follow) | 3+: a new controller, and `GameScene` always creates `NPCController`, so nothing can pick another | No place says which behaviour an NPC has | 2: the controller, and one line in a behaviour table chosen by the character's data |
| New stat | 3: the `.tres` files, a getter in `Character`, and every text key like `"speed"` | A typo in a key silently uses the default | 2, with names checked by the editor |
| Status effect or equipment bonus | No place for it | Stats are only worked out once, in `_ready`, from species and class | One public `recalculate_stats()` that every bonus feeds into |
| New entity kind (furniture) | 4: script, scene, `World.ENTITY_SCENES`, and the if/else in `spawn_entity` that puts every non-character under `GroundItems`. The kind name is typed twice | | 2: script and scene. The entity names its kind and container once |
| New save field | 2, both in the same script (`save` and `load_data`). `SaveReader` defaults handle older saves | Fine for new fields. Renaming or removing one, or moving a resource file, breaks every save | An upgrade step per save version |

## Hidden Couplings

- [x] **`NPCController` finds its world by walking up two parents** - Extension, Medium
	- `PlayerController` is given its world; `NPCController` guesses it from the node tree, so moving the Characters node breaks every NPC's attacks
	- `PlayerController.on_world_map` copies `world.is_world_map`, a value kept matching by hand
	- Fix: `CharacterController` holds `world` for both, set by `GameScene`; `on_world_map` reads it from the world
- [x] **Resource paths written out in code** - Extension, High (carried from Phase 0)
	- `slots.gd` (new player) and `world.gd` (starting entities) write `res://data/...tres` paths, and saves and network messages store them
- [x] **Slot states and slot buttons** - Extension, Low (carried from Phase 0)
	- Still unchanged: `"empty"`, `"free"`, `"taken"` typed in two files; buttons for slots 2-4 hardcoded
- [x] **"Beside" is worked out three ways** - Readability, Low
	- `AttackAction._is_adjacent`, `NPCController.NEIGHBOUR_OFFSETS` and `PlayerController`'s `distance_squared_to(...) == 1`. One shared helper keeps them agreeing

## Placement (`BUG-3`)

- Characters are placed in three ways: `get_entry_tile` (entering a map, waking up after defeat), saved positions (loading, joining), and `NEW_PLAYER_CHARACTER`'s fixed (0, 0)
- None checks whether the tile is free. One `World.find_free_tile_near(tile, character)` used by `spawn_player` covers all three, since every player arrives through it

## Large Files

- **`world.gd` (494 lines)** has six jobs: tiles and map generation, the entity registry, movement checks, ground items, save, and network sync. Only generation (`GENERATED_TILE_SOURCES`, `_fill_generated_tiles`, `STARTING_ENTITIES`) is a separate concern that will grow, so it moves to its own `MapGenerator`. The rest is one map's state and stays together
- **`maps.gd` (326 lines)** is one job, the life of maps: loading, players moving between them, weekly reset and saving. It stays as it is

## Left Alone

- Team rules as if-chains, Settings per key and pathfinding rebuilds: as decided in Phase 0, they wait until the feature that needs them

## Fix Order

1. ~~`BUG-3`: `find_free_tile_near`, used whenever a player is placed, with tests~~ (done)
2. ~~Controllers are given their world; remove the parent walking and `on_world_map`~~ (done)
3. ~~Stat names as constants, and a public `recalculate_stats()`~~ (done)
4. ~~Entity kinds: each entity names its kind and container once~~ (done)
5. ~~NPC behaviours: a table from a behaviour name in the character's data to its controller (only `"wander"` for now)~~ (done)
6. ~~Save upgrades: one small function per version bump; refuse versions newer than the game~~ (done)
7. ~~Resource ids: each species, class and item has an `id`, looked up through a registry that scans `data/`. Saves store ids, with an upgrade step that turns old paths into ids. `get_species_paths` / `is_valid_choice` move out of `CharacterCreation` into the registry~~ (done)
8. ~~Slot states as an enum, slot buttons built in a loop~~ (done)
9. ~~Map generation moves out of `World` into `MapGenerator`~~ (done)

All fixes covered by tests: 51 passing. Warnings after the fixes: 93 (from 102). Save version is now 10; version 9 saves are upgraded when loaded (checked on a real save).
