# Legacy Code Triage

> **Authorization.** The `Current Phase` section of `AGENTS.md` forbids reading the code and tests. For this task only, the user authorized reading the code and tests in `godot-final-project/`, only to classify them. `Documentation/Architecture.md` and `Documentation/Drafts/` were not read. No existing file was changed, moved, deleted, tagged or committed.

Phase 1 of the legacy-code plan: every folder and every script, scene and test file in `godot-final-project/`, sorted into a category with a proposed action. Nothing here is a gameplay judgement. "Gameplay" means only that the file contains a rule, number, formula, behaviour or player-facing text. It says nothing about whether that content is right.

Snapshot: commit `4fb02106`. `git status` shows no uncommitted changes under `godot-final-project/`, so a tag on that commit captures the code exactly as it is on disk.

## Proposed actions

- **keep**: stays through the clean slate.
- **keep, edit**: stays, but needs the edit listed (applied during the clean slate, with the user's approval).
- **delete**: removed in the clean slate. Recoverable with `git show legacy-v0:<path>`.
- **rewrite later**: removed in the clean slate like **delete**. A new version is needed once its requirements are Confirmed. The legacy file may still be read for engine/API technique under the proposed Legacy reference rule (see `Proposed Changes.md`).

Every deleted `.gd` or `.tscn` also takes its `.gd.uid` file. Assets that are kept keep their `.import` files.

## Root files

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `project.godot` | Mixed | Engine settings (1280x720 viewport, canvas_items stretch, nearest texture filter, GL Compatibility, typed-GDScript warnings set to error, gdUnit4 plugin enabled) are infrastructure. Baked in or tied to deleted code: `run/main_scene` points to `scenes/ui/title_screen.tscn`; `[autoload]` registers `SaveManager`, `Network` and `Settings`; `[input]` defines `toggle_inventory` bound to the I key (a player-facing control); `config/name` is "Godot Final Project" | keep, edit: remove the three autoload entries (unless the user keeps the autoloads), unset or replace `run/main_scene`, remove `toggle_inventory` (user decision) |
| `run_tests.sh` | Infrastructure | Runs `addons/gdUnit4/runtest.sh -a res://tests`, adding `--headless --ignoreHeadlessMode` when there is no display. No gameplay | keep |
| `.gitignore`, `.gitattributes`, `.editorconfig` | Infrastructure | Ignore `.godot/`, `/android/`, `/reports/`; LF line endings; UTF-8 | keep |
| `icon.svg` (+ `.import`) | Assets/Placeholders | Project icon. Also used by `resources/item_resource.gd` as `MISSING_ICON` | keep |

## Generated and local-only folders

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `.godot/` | Infrastructure (generated) | Editor cache, git-ignored. `global_script_class_cache.cfg` and `uid_cache.bin` will still list every deleted `class_name` and uid until the editor rescans | delete locally after the clean slate so Godot rebuilds it (not in git, nothing lost) |
| `reports/` (20 runs, `report_320` to `report_339`) | Infrastructure (generated) | gdUnit4 HTML reports from old test runs, git-ignored | delete locally (not in git, so not in the tag either) |
| `export_templates/` | Infrastructure | Empty folder, not tracked by git | keep (or ignore; git does not store it) |

## `addons/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `addons/gdUnit4/` (third-party, v6.2.0, 517 tracked files) | Infrastructure | Test framework. No project gameplay | keep |
| `addons/gdUnit4/GdUnitRunner.cfg` | Infrastructure (generated) | Tracked in git. Lists the old test cases (for example `res://tests/test_character_energy.gd`). The editor's test inspector rewrites it. `run_tests.sh` builds its own list from `-a res://tests`, so a stale file does not affect the command line | keep; let the editor regenerate it, or restore the upstream default (technical choice) |

## `tools/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `tools/audit_requirements.py` | Infrastructure | No gameplay. It is out of date in a way that matters: its row pattern expects `\| ID \| text \| Priority \|` tables, and the rewritten requirement files are bullet lists with no IDs. Run today, it finds **0 requirements and 0 prefixes** and passes on nothing, then prints a hardcoded "All 672 requirements, 75 prefixes" success line. It also still expects immutable Turn Rules IDs and accepts `Implemented` as a Priority, and it checks only that cited IDs exist; it does not check that every requirement is cited | keep, rewrite later to match the new requirement format, once the user settles the ID/Priority/Status format |
| `tools/check_comments.py` | Infrastructure | Globs `scripts/**/*.gd`, `resources/*.gd`, `tests/*.gd`. Always exits 0; a pass is empty output. Empty or missing folders give empty output | keep |
| `tools/check_blocks.py` | Infrastructure | Same globs and exit behaviour as above. Reports 112 blocks today, all in files marked for deletion | keep |
| `tools/check_warnings.py` | Infrastructure | Godot LSP client on port 6005. Skips `addons/` and `.godot/` | keep |
| `tools/migrate_requirements.py` | Infrastructure | Regex ID replacement across docs, `.gd`, `.tres`, `.tscn`, `.md` | keep |
| `tools/attribute_usage.py` | Infrastructure | Read-only grep over `Documentation/Requirements/` for attribute names. The attribute list (STR, END, DEX, PER, LER, WIL) mirrors the requirements; it adds no rules | keep |
| `tools/README.md` | Infrastructure | Describes the tools. Stale wording ("75 requirement prefixes", "Dual Table Standard") | keep, edit when `audit_requirements.py` is rewritten |

## `scripts/autoload/`

All three are registered as autoloads in `project.godot`. None of them refers to a gameplay class, so on their own they would still compile after the clean slate.

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scripts/autoload/network.gd` | Mixed | Infrastructure: ENet `create_server` / `create_client`, switching peers only after success, `OfflineMultiplayerPeer` on leave, peer-to-slot map. Gameplay baked in: `MAX_CLIENTS = 3` (4 players), `DEFAULT_PORT = 7777`, `HOST_SLOT = 1`, `SLOT_COUNT`, the "one character slot per peer" model, the host disconnecting every client, `disconnect_message` shown on the title screen. Uses "0" as a "no slot" / "no peer" sentinel | rewrite later (Multiplayer requirements). Good technique reference for ENet setup |
| `scripts/autoload/save_manager.gd` | Mixed | Infrastructure: `user://saves/`, atomic write (temp file then rename), JSON read, listing files, sorting by modified time. Gameplay or player-facing: `SAVE_VERSION = 10`, file names `save_N.json`, added `last_saved_time` / `last_saved_display` fields, "latest save" choice (used by Resume), `pending_host_character` (Character Creation hand-over), `current_save_file` rules. `load_game` returns `{}` on failure (a fallback by the AGENTS.md definition) | rewrite later (Save and Load requirements). Good technique reference for atomic writes |
| `scripts/autoload/settings.gd` | Mixed | Infrastructure: `ConfigFile` load and save at `user://settings.cfg`. Player-facing: the single setting `confirm_unsaved_leave` ("Don't ask again" in the Leave Dialog). A bad value warns and keeps the default (a fallback) | rewrite later |

## `scripts/game/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scripts/game/save_reader.gd` | Infrastructure | Typed reads from save and network dictionaries; no gameplay. Its whole design is a fallback: a missing key or wrong type returns a default with a warning. That conflicts with Hard Rule 5 unless a requirement defines the default | rewrite later (decide the fail-loudly approach in Architecture.md) |
| `scripts/game/save_upgrades.gd` | Mixed | Infrastructure: a version-by-version upgrade chain. Gameplay-tied: the only step (9 to 10) converts legacy species, class, item and inventory paths to ids; `OLDEST_SUPPORTED = 9`; refuses older and newer saves | delete (no legacy save format survives the rebuild) |
| `scripts/game/game_data.gd` | Mixed | Infrastructure: finds `.tres` resources by `id` in a folder, reports missing or repeated ids, sorted id lists. Gameplay baked in: `MAX_NAME_LENGTH = 16`, name trimming, `is_valid_choice` (Character Creation needs a name, a species and a class). Lookups return `null` when nothing is found | rewrite later (data layout goes in Architecture.md) |
| `scripts/game/turn_log.gd` | Mixed | Infrastructure: a 50-line ring buffer and `check()` that reports a broken rule with recent history. Gameplay-tied: `energy_text` uses `Character.SAVED_ENERGY_SCALE`; `describe` uses the player/NPC name format | rewrite later |
| `scripts/game/session.gd` | Mixed | Plumbing: start as host or client, build and apply save data, change scenes. Player-facing behaviour baked in: autosave when the host changes map, the unsaved-changes and other-players prompt, sending clients to the title screen on load, closing the window asks first, disconnect message texts. Depends on `Maps`, `Slots`, `WorldClock`, `ActionSystem` | delete |
| `scripts/game/base_game_scene.gd` | Mixed | Wiring of subsystems, HUD and camera. Gameplay baked in: generated maps reset every week, NPC AI on the host only, player controls only for the local slot, the debug view only on the host | delete |
| `scripts/game/game_scene.gd` | Mixed | 21 lines of wiring; extends `BaseGameScene` | delete |
| `scripts/game/action_system.gd` | Gameplay | Turn cycle, step kinds, `BASE_TURN_PACE = 0.20` | delete |
| `scripts/game/turn_manager.gd` | Gameplay | Turn order, readiness, tick advance | delete |
| `scripts/game/world_clock.gd` | Gameplay | Ticks per clock turn, hour, day, week and month constants; hour, day and week signals | delete |
| `scripts/game/combat.gd` | Gameplay | Damage and hit-chance rules, minimum damage, experience per attack | delete |
| `scripts/game/maps.gd` | Gameplay | Map loading and unloading, world map step cost, danger and reputation constants, settlement claiming, player defeat | delete |
| `scripts/game/slots.gd` | Gameplay | Character slots and the join flow; `NEW_PLAYER_CHARACTER` (starting name, species, class, team, inventory of 10 wood and a sword) | delete |
| `scripts/game/actions/` (13 files: `action.gd`, `actions.gd`, `attack_action.gd`, `cancel_carry_action.gd`, `dismantle_structure_action.gd`, `drop_action.gd`, `enter_action.gd`, `harvest_action.gd`, `move_action.gd`, `pick_up_action.gd`, `place_structure_action.gd`, `targeted_action.gd`, `wait_action.gd`) | Gameplay | Uniform: each is a player or NPC action with costs and rules. `action.gd` and `actions.gd` are the base class and registry, but they encode the action model | delete |
| `scripts/game/world/` (7 files: `world.gd`, `map_generator.gd`, `pathfinder.gd`, `world_boundary_manager.gd`, `world_item_manager.gd`, `world_network_sync.gd`, `world_settlement_manager.gd`) | Gameplay | Uniform: map contents, generation (map size, enemy counts and levels, biomes), pathfinding with walls and doors, ground items, settlements (fertility, population). `world_network_sync.gd` is host/client sync, but it syncs gameplay state and checks item conservation | delete (`pathfinder.gd` and `world_network_sync.gd` are useful AStar2D and RPC technique references) |

## `scripts/characters/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scripts/characters/character.gd` (713 lines) | Gameplay | Energy, HP, teams, stats, equipment, tool belt, residents and quests | delete |
| `scripts/characters/progression.gd` | Gameplay | Levels, experience curves, Potential | delete |
| `scripts/characters/skills.gd` | Gameplay | Skill names and their attributes | delete |
| `scripts/characters/stats.gd` | Gameplay | Stat names from the old stat model (for example `atk`, `def`) | delete |
| `scripts/characters/controllers/character_controller.gd` | Mixed | 14-line base class, "returns the action the character wants". No numbers, but it fixes the controller/action model and depends on `Character`, `World`, `Action` | delete |
| `scripts/characters/controllers/player_controller.gd` | Gameplay | Mouse and key input turned into actions | delete |
| `scripts/characters/controllers/npc_controller.gd` | Gameplay | The "wander" NPC behaviour | delete |
| `scripts/characters/controllers/stand_controller.gd` | Gameplay | The "stand" NPC behaviour | delete |
| `scripts/characters/controllers/npc_behaviours.gd` | Gameplay | Behaviour registry; default behaviour "wander" | delete |

## `scripts/entities/`, `scripts/items/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scripts/entities/entity.gd` | Gameplay | Base for map entities; `TILE_SIZE = 48` matches `AGENTS.md`, but the entity model is gameplay | delete |
| `scripts/entities/boundary_structure.gd` | Gameplay | Walls and doors on tile edges, sizes, door rules | delete |
| `scripts/entities/natural_resource.gd` | Gameplay | Trees and rocks, tool required, turns to harvest | delete |
| `scripts/items/inventory.gd` | Gameplay | Slot count 100, stacking, removal rules | delete |
| `scripts/items/equipment.gd` | Gameplay | Equipment slots by species, hand rules | delete |
| `scripts/items/ground_item.gd` | Gameplay | Items on the ground | delete |

## `scripts/ui/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scripts/ui/title_screen.gd` | Mixed | Menu plumbing and scene change. Player-facing: New Game, Resume (latest save), Load, Join, Quit, Test Maps button, "Let others join" box, error texts. Depends on `Character`, `Maps`, `Network`, `SaveManager`. It is the main scene | rewrite later |
| `scripts/ui/pause_menu.gd` | Mixed | Menu plumbing (open, close, Esc). Player-facing: which buttons exist, host-only Save and Load, "Notice" dialog. References `Session` | rewrite later |
| `scripts/ui/save_load_menu.gd` | Mixed | File list UI over `SaveManager`. Player-facing: list order, confirm-to-load | rewrite later |
| `scripts/ui/leave_dialog.gd` | Mixed | Dialog plumbing. Player-facing texts and the "Don't ask again" rule (covers unsaved changes only, never the other-players warning) | rewrite later |
| `scripts/ui/slot_picker.gd` | Mixed | List UI. Player-facing slot states (empty, free, taken) and texts. Depends on `Slots` | delete |
| `scripts/ui/message_log.gd` | Mixed | Log widget; `MAX_MESSAGES = 100`; follows one `World` | delete |
| `scripts/ui/health_bar.gd` | Mixed | Progress bar widget showing the local character's HP | delete |
| `scripts/ui/inventory_slot.gd` | Mixed | Button widget with right-click signal and item icon by id | delete |
| `scripts/ui/test_map_menu.gd` | Mixed | Debug tooling that lists `res://scenes/debug/`. Has a hardcoded `SCENARIO_TITLES` table and references `Combat`, `Equipment`, `Inventory`, `Progression`, `Skills`, `World` | rewrite later (when test scenarios return) |
| `scripts/ui/character_creation.gd` | Gameplay | Name, species and class choice | delete |
| `scripts/ui/info_hub.gd` | Gameplay | Hover info, team colours and priority | delete |
| `scripts/ui/inventory_window.gd` | Gameplay | Inventory and equipment UI rules | delete |
| `scripts/ui/tool_belt.gd` | Gameplay | 10-slot tool belt, active tool rules | delete |

## `scripts/debug/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scripts/debug/base_test_map.gd` | Mixed | Harness for test scenario scenes (sets up maps, HUD, player). Depends on every gameplay system | delete |
| `scripts/debug/test_*.gd` (12 files: `combat`, `dual_wield_and_equipment`, `edge_structures_and_doors`, `inventory_and_ground_items`, `pathfinding_and_movement`, `playground`, `progression_and_skills`, `ranged_combat`, `settlement_and_claiming`, `tools_and_harvesting`, `turn_pacing`, `world_map_travel`) | Gameplay | Uniform: each places old gameplay entities for a manual test | delete |

## `resources/` and `data/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `resources/item_resource.gd` | Data (schema) | Item fields (equipment type, weapon type, stat modifiers, skill). `MISSING_ICON` substitutes `icon.svg` for a missing icon (a fallback) | delete |
| `resources/species_resource.gd` | Data (schema) | Species fields (base stats, slots) | delete |
| `resources/class_resource.gd` | Data (schema) | Class fields. Default `display_name = "Unknown Class"` | delete |
| `data/items/` (12 `.tres`: axe, bow, door, helmet, mace, pickaxe, shield, spear, stone, sword, wall, wood) | Data | Uniform: old item entries. Classified from file names and field names only; the values were not read (they are per-entry data) | delete (they cannot load once `item_resource.gd` is gone) |
| `data/species/placeholder_species.tres` | Data | Placeholder species entry | delete |
| `data/classes/placeholder_class.tres` | Data | Placeholder class entry | delete |

## `scenes/`

Each scene follows the script it runs, except the map scenes, which have no script.

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `scenes/ui/title_screen.tscn` | Mixed | Main scene (`run/main_scene`). Instances `save_load_menu`, `character_creation`, `test_map_menu` | rewrite later |
| `scenes/ui/pause_menu.tscn`, `save_load_menu.tscn`, `leave_dialog.tscn`, `test_map_menu.tscn` | Mixed | Follow their scripts (above) | rewrite later |
| `scenes/ui/slot_picker.tscn`, `message_log.tscn`, `health_bar.tscn`, `inventory_slot.tscn` | Mixed | Follow their scripts (above) | delete |
| `scenes/ui/character_creation.tscn`, `info_hub.tscn`, `inventory_window.tscn`, `tool_belt.tscn` | Gameplay | Follow their scripts (above) | delete |
| `scenes/game/game_scene.tscn` | Mixed | Composes `Maps`, `ActionSystem`, `TurnManager`, `WorldClock`, `Slots`, `Session` and the whole HUD | delete |
| `scenes/game/world.tscn` | Gameplay | Runs `world.gd` | delete |
| `scenes/maps/` (3: `generated_map.tscn`, `home_settlement.tscn`, `world_map.tscn`) | Gameplay | Uniform: map layouts and tile sets built from the placeholder tiles. Map content is a gameplay decision | delete |
| `scenes/characters/character.tscn`, `scenes/characters/controllers/player_controller.tscn` | Gameplay | Run `character.gd` and `player_controller.gd` | delete |
| `scenes/entities/` (2: `boundary_structure.tscn`, `natural_resource.tscn`) | Gameplay | Follow their scripts | delete |
| `scenes/items/ground_item.tscn` | Gameplay | Runs `ground_item.gd` | delete |
| `scenes/debug/base_test_map.tscn` | Mixed | Harness scene for test scenarios; instances the HUD and gameplay nodes | delete |
| `scenes/debug/test_*.tscn` (12, matching the scripts above) | Gameplay | Each inherits `base_test_map.tscn`. All 12 are described in `Documentation/Test Instructions.md` | delete |

## `assets/`

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `assets/` (21 PNGs + `.import`: 1 character, 4 items, 2 resources, 6 structures, 8 tiles, all `_placeholder`) | Assets/Placeholders | Images only, no logic. Named in `Documentation/Asset List.md` and in the user-managed Graphics section of `Documentation/Task List.md` | keep (user decision; see Decisions) |

## `tests/`

All test suites extend `GdUnitTestSuite`. Every test, including the infrastructure ones, tests a file marked for deletion, so all are deleted. The list below only records which kind each one was.

| Path | Category | Reason | Proposed action |
| :--- | :--- | :--- | :--- |
| `tests/test_save_manager.gd` | Tests (infrastructure) | Save then load round trip, input not changed, no temp file left | delete (useful reference for the new save tests) |
| `tests/test_save_reader.gd` | Tests (infrastructure) | Checks the fallback behaviour ("missing key uses default", "wrong type uses default"), which conflicts with Hard Rule 5 | delete |
| `tests/test_save_upgrades.gd` | Tests (infrastructure) | Version chain; the 9-to-10 paths-to-ids step | delete |
| `tests/test_test_maps.gd` | Tests (infrastructure) | Test-scenario menu and harness; also checks that every scenario instantiates, plus `StandController` waiting | delete |
| `tests/test_turn_log.gd` | Tests (infrastructure, mixed) | History limit and `check()` are infrastructure. `test_energy_text` asserts the old energy display scale (gameplay) | delete |
| `tests/test_game_data.gd` | Tests (infrastructure, mixed) | Lookup by id is infrastructure. `test_choice_validation` asserts Character Creation rules (gameplay) | delete |
| `tests/test_actions.gd`, `test_carried_furniture_and_construction.gd`, `test_character_energy.gd`, `test_character_stats.gd`, `test_combat.gd`, `test_edge_structures_and_doors.gd`, `test_equipment.gd`, `test_info_hub.gd`, `test_inventory.gd`, `test_inventory_window.gd`, `test_map_actions.gd`, `test_message_log.gd`, `test_pause_menu.gd`, `test_player_controller.gd`, `test_player_transition.gd`, `test_progression.gd`, `test_reputation_and_danger.gd`, `test_save_load_menu.gd`, `test_settlement.gd`, `test_tools_and_harvesting.gd`, `test_turn_cycle.gd`, `test_turn_manager.gd`, `test_world_placement.gd`, `test_world_save.gd`, `test_world_sub_managers.gd`, `test_world_sync.gd` (26 suites) | Tests (gameplay) | Each checks old gameplay rules, and most cite old requirement IDs that no longer exist (the rewritten requirements have no IDs yet). `test_pause_menu` and `test_save_load_menu` test player-facing menu behaviour | delete |
| `tests/test_helpers.gd`, `fake_maps.gd`, `scripted_action.gd`, `wait_controller.gd` (4 helpers) | Tests (gameplay support) | Build `Character`, `World` and `Maps` fixtures; extend `Maps`, `Action`, `CharacterController` | delete |

## Summary

### Counts per category

Counted per file (`.uid` and `.import` companions not counted separately). Each grouped row is counted by its file count.

| Category | Scripts (`.gd`) | Scenes (`.tscn`) | Tests | Other | Total |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Infrastructure | 1 (`save_reader.gd`) | 0 | 0 | 12 (`run_tests.sh`, 3 dotfiles, 6 tools, `tools/README.md`, `GdUnitRunner.cfg`) + `addons/gdUnit4/` as one item | 14 |
| Mixed | 20 | 11 | 0 | 1 (`project.godot`) | 32 |
| Gameplay | 56 | 25 | 0 | 0 | 81 |
| Data | 3 (schema scripts in `resources/`) | 0 | 0 | 14 `.tres` | 17 |
| Assets/Placeholders | 0 | 0 | 0 | 22 (21 PNGs, `icon.svg`) | 22 |
| Tests (infrastructure/tooling) | 0 | 0 | 6 (2 of them partly gameplay) | 0 | 6 |
| Tests (gameplay) | 0 | 0 | 30 (26 suites + 4 helpers) | 0 | 30 |

Totals: 80 scripts, 36 scenes, 36 test files. Generated folders (`.godot/`, `reports/`, `export_templates/`) are not counted.

By action: of the 80 scripts, 0 kept, 69 deleted, 11 rewrite later. Of the 36 scenes, 0 kept, 31 deleted, 5 rewrite later. All 36 test files and 14 data entries deleted. Kept: `project.godot` (edited), `run_tests.sh`, dotfiles, `icon.svg`, `addons/gdUnit4/`, `tools/`, `assets/`.

### The project after the clean slate

```
godot-final-project/
├── project.godot        (edited: no autoloads, no main scene or a blank one, input map per decision)
├── run_tests.sh
├── .gitignore  .gitattributes  .editorconfig
├── icon.svg
├── addons/gdUnit4/
├── assets/              (21 placeholders, if kept)
├── tests/               (empty; needs a .gitkeep, since git does not store empty folders)
└── tools/
```

**Does it still boot?**
- **In the editor:** yes, if `project.godot` is edited first. Without the edit, every start reports three autoloads whose scripts are missing.
- **Run (F5):** not without a main scene. Either unset `run/main_scene` (Godot then asks for one), or add a blank `scenes/main.tscn` with no script. That is a technical choice with no gameplay. The first rebuild task that needs a screen replaces it.
- **Stale cache:** `.godot/global_script_class_cache.cfg` still lists about 70 deleted `class_name`s until the editor rescans. Delete `.godot/` (git-ignored, regenerated on next open) or open the editor once before running tests headlessly. Technical assumption: a headless run with a stale cache may report missing scripts; not verified.

**What the checks need in order to pass at 0 tests:**
- **`run_tests.sh`:** gdUnit4 6.2.0 exits 0 with "No test cases found, abort test run!" when discovery finds no test cases (`addons/gdUnit4/src/core/runners/GdUnitTestCIRunner.gd`, around line 393). Conditions: `res://tests` must exist (keep the folder with a `.gitkeep`; behaviour with the folder missing was not checked), and no leftover script may fail to parse, because script errors during discovery exit 105 first. A green run with 0 tests proves nothing. Consider one infrastructure smoke test (for example, the project's autoloads and settings load) as the first test of the rebuild.
- **`audit_requirements.py`:** passes today and will still pass, but only because it finds nothing (0 requirements, see the `tools/` table). With no `.gd` files outside `addons/` and `reports/`, the code-citation scan has nothing to check. It is not a real check until it is rewritten for the new requirement format.
- **`check_comments.py`, `check_blocks.py`:** no files means empty output, which is a pass. Both always exit 0, so "pass" has to be read from the output, not the exit code.
- **`check_warnings.py`:** needs the editor open; with no project `.gd` files it reports 0 files.

### Risks

1. **The audit is vacuous now.** `audit_requirements.py` parses 0 requirements from the rewritten files and prints a hardcoded "672 requirements, 75 prefixes" success line. The Done Checklist's first item currently proves nothing. Hard Rule 4 (every function and test cites requirement IDs) cannot be followed until the requirements have IDs again; a grep found no `ABC-12`-style IDs anywhere in `Documentation/Requirements/`.
2. **`project.godot` references.** The main scene (`title_screen.tscn`) and all three autoloads (`SaveManager`, `Network`, `Settings`, by uid) point at files marked for removal. Delete them without editing `project.godot` and the project errors on every start, including inside `run_tests.sh`.
3. **Autoloads compile on their own.** Because `network.gd`, `save_manager.gd` and `settings.gd` have no gameplay class dependencies, it is tempting to keep them. They carry gameplay (player count, port, slot model, save version, save naming, the unsaved-leave setting) and fallbacks. Keeping them is exactly the kind of precedent the clean slate is meant to avoid. This is a user decision.
4. **Stale editor cache** (`.godot/`), see above.
5. **Docs that go stale.** These existing files describe deleted things, and this task may not edit them: `Documentation/Test Instructions.md` (all 12 deleted scenario scenes), `Documentation/Bug Tracker.md` (bug IDs cited from deleted code), the Graphics section of `Documentation/Task List.md` (old requirement IDs and `home_settlement.tscn`, `res://data/items/`), and the `godot-final-project/scenes/debug/` entry in `AGENTS.md`'s Directory (the folder would be empty or gone until a test scenario is rebuilt). Once new requirements reuse an old prefix, the old IDs in the Graphics section will silently point at the wrong requirements.
6. **Order of operations.** The tag must be created before anything is deleted. Untracked `reports/` is not in the tag, which is fine. The working-tree requirement changes that are not yet committed are not in the tag either; the tag is for code.
7. **Fallback patterns worth not copying.** The infrastructure most likely to be used as a technique reference is fallback-heavy: `SaveReader` defaults, `SaveManager.load_game` returning `{}`, `Settings` keeping defaults on bad values, `GameData` lookups returning `null`, `ItemResource.MISSING_ICON`. Architecture.md should state the replacement pattern before anyone reads these.

### Decisions made by the user (2026-10-29)

1. The three autoloads are deleted with everything else, and their `project.godot` entries are removed.
2. `run/main_scene` is unset after the clean slate.
3. The `toggle_inventory` input action is removed.
4. `assets/` is kept.
5. The stale docs in Risk 5 (Test Instructions, Bug Tracker, the Graphics section of the Task List) are not important and need no action. The `godot-final-project/scenes/debug/` entry has been removed from the `AGENTS.md` Directory. Workflow step 4.4 in `AGENTS.md` still names `scenes/debug/` as the place for new test scenarios; it was left as is, since it describes where future scenarios go.

6. Requirement IDs, Priority and Status are **not** added for now. The user is still rearranging requirements, IDs would make that harder, and the extra markup costs tokens. Until IDs exist, `audit_requirements.py` stays vacuous, Hard Rule 4 (cite requirement IDs) cannot be followed as written, and "fully Confirmed" has no marker to check.
7. The clean slate was approved and carried out on 2026-10-29 (see Clean slate result).

### Clean slate result (2026-10-29)

- Annotated tag `legacy-v0` created on commit `4fb02106` (local only, not pushed). `git show legacy-v0:godot-final-project/project.godot` works; the tag holds 418 `.gd`, `.tscn` and `.tres` files under `godot-final-project/`.
- `project.godot`: removed `run/main_scene`, the `[autoload]` section (`SaveManager`, `Network`, `Settings`) and the `[input]` section (`toggle_inventory`). Nothing else changed.
- Deleted from the working tree: `scripts/`, `resources/`, `data/`, `scenes/` and every file in `tests/` (282 tracked files, `.uid` files included). `tests/` is kept with an empty `.gitkeep`. Deleted with plain `rm`; nothing was staged or committed.
- Deleted the local, git-ignored `.godot/` and `reports/`. `.godot/` was regenerated by `godot --headless --editor --quit`, which reimported the assets with no errors or warnings.
- Checks: `run_tests.sh --headless` prints "No test cases found, abort test run!" and ends with 0. `check_comments.py` and `check_blocks.py` print nothing. `audit_requirements.py` passes, still vacuously. `check_warnings.py` was not run (it needs the editor open, and no project `.gd` files remain outside `addons/`).
- Kept untouched: `addons/` (including the stale `GdUnitRunner.cfg`), `assets/`, `tools/`, `icon.svg`, dotfiles, `run_tests.sh`, `export_templates/`.

### Decisions still open

1. When infrastructure is rebuilt (network, save files, title screen, test-scenario harness). The rebuild order in `Proposed Changes.md` starts with Arithmetic, but `Turn Rules.md` already refers to saving, loading and the title screen, and `AGENTS.md` says every gameplay feature must follow the host/client rules. A task for the infrastructure skeleton may need to come before or alongside Time and Turn Rules.
2. Before the rebuild starts: how code and tests cite requirements while there are no IDs, and how an agent can tell a requirement is Confirmed. Not urgent while you are still writing requirements.
3. Whether "Map and movement" in the rebuild order means `World.md` plus the pathfinding parts of `Controls.md`.
4. Committing the clean slate (Hard Rule 7: only with your verification).

## Files read

- `godot-final-project/project.godot`, `.gitignore`, `.gitattributes`, `.editorconfig`, `run_tests.sh`
- `godot-final-project/tools/`: all 6 scripts and `README.md`
- `godot-final-project/scripts/autoload/`: all 3, in full
- `godot-final-project/scripts/game/`: `save_reader.gd`, `save_upgrades.gd`, `turn_log.gd`, `game_data.gd`, `game_scene.gd`, `session.gd`, `base_game_scene.gd` in full; `slots.gd` first 40 lines and its declarations; `maps.gd`, `action_system.gd`, `turn_manager.gd`, `world_clock.gd`, `combat.gd` headers and constants only
- `godot-final-project/scripts/characters/controllers/character_controller.gd` in full
- All other `.gd` files under `scripts/` and `resources/`: header comment, class dependencies and first constants only
- `godot-final-project/scripts/ui/`: function lists and string literals of `title_screen.gd`, `pause_menu.gd`, `save_load_menu.gd`, `leave_dialog.gd`
- All 36 `.tscn` files: external resource paths only
- `godot-final-project/tests/`: `extends` line, class usage and cited IDs of all 36; test names and comments of 7 suites; first 20 lines of `test_helpers.gd` and `fake_maps.gd`
- `godot-final-project/data/`: file names; header and field names of `items/sword.tres` and `species/placeholder_species.tres`
- `godot-final-project/addons/gdUnit4/plugin.cfg`, the start of `GdUnitRunner.cfg`, `src/core/runners/GdUnitTestCIRunner.gd` lines 300 to 400, and `GdUnitTestSessionRunner.gd` return codes
- `Documentation/Requirements/Turn Rules.md` lines 1 to 40, the start of `Stats.md`, and a grep across `Documentation/Requirements/` for IDs and status words
- `Documentation/Task List.md`, `Documentation/README.md`
- `Documentation/Test Instructions.md` and `Documentation/Asset List.md`: grep only, for scene and asset names
- `AGENTS.md` (from the session context)
- Ran (read-only): `audit_requirements.py`, `check_comments.py`, `check_blocks.py`, and `git status` / `git ls-files`
