# Architecture

How the code is organised, for adding features to `godot-final-project`. The turn system's rules are in `Requirements/Turn Rules.md`.

## Where to Add Things

- **Action**: a subclass of `Action` in `scripts/game/actions/` with its own `TYPE`, rules (`is_valid`, `can_progress`, `get_step_cost`), `perform`, and network serialization (`to_dict`, `load_data`). Add it to `Actions.types`, and to `PlayerController` if a click starts it (or dispatch via `ActionSystem.request_local_action` if started by UI). Actions never spend energy themselves; the turn cycle does
- **NPC behaviour**: a `CharacterController` subclass, added to `NPCBehaviours.controllers` under a name. A character's `behaviour` (saved with it) picks it; the default is `"wander"`
- **Stat**: a constant in `Stats` (and a default in `Stats.DEFAULTS`), then the species and class `.tres` files. Read it with `Character.get_stat(Stats.X)` (or specialized getters like `get_atk(is_ranged)`). Bonuses (equipment, attribute progression, buffs) go through `Character.recalculate_stats()`
- **Skill**: a constant in `Skills` (`scripts/characters/skills.gd`), mapped to its governing attribute in `Skills.ASSOCIATED_ATTRIBUTES`, registered in `Skills.is_known()`, and given a display name in `Skills.get_skill_display_name()`
- **Attribute & Progression**: managed in `Progression` (`scripts/characters/progression.gd`), which tracks character, skill, and attribute levels. Stat bonuses from leveled attributes feed into `Character.recalculate_stats()`
- **Equipment slot**: a slot constant in `Equipment` (`scripts/items/equipment.gd`) and added to `Equipment.VALID_SLOTS`. Slots categorize hand weapons (melee), ranged weapons, and armor/accessories
- **Species, class or item**: a `.tres` file in `data/species/`, `data/classes/` or `data/items/` with a unique `id`. `GameData` finds it by scanning the folder; saves and network messages store the id, never the file path
- **Entity kind**: a script extending `Entity` with a `KIND` constant, `get_kind()` and `get_container_name()`, plus its scene in `World.ENTITY_SCENES`
- **Starting entities and generated tiles** for a map: `MapGenerator`
- **Save field**: write it in the object's `save()` and read it in `load_data()` with `SaveReader`, which falls back to a default for older saves. Renaming or removing a field means bumping `SaveManager.SAVE_VERSION` and adding one upgrade step to `SaveUpgrades`
- **Setting**: `Settings` (read and written by hand per key, until there is a second setting)
- **Map-level domain system**: A feature that introduces distinct state or mechanics on a map (e.g. settlements, weather, agriculture, fluid dynamics, zones) must not be inlined into `world.gd`. Implement it as a dedicated `RefCounted` manager in `scripts/game/world/` (`World[Domain]Manager`, like `WorldSettlementManager`, `WorldBoundaryManager`, `WorldItemManager`), instantiated in `World._init()` via `World[Domain]Manager.new(self)` and delegated to by `World`.
- **Character-level domain subsystem**: A feature introducing complex actor state or behavior (e.g. cultivation/qi pathways, status effects/buffs, needs/moods) must not be inlined into `character.gd`. Compose it as a modular `RefCounted` or `Resource` component (like `Inventory`, `Equipment`, `Progression`, `CharacterController`), initialized in `Character._init()` and delegated to by `Character`.
- **Godot Network RPCs**: In Godot, `@rpc` methods must be declared on the `Node` at the expected scene tree path (such as `World`). RPC methods on `World` must remain thin one-line delegations to `WorldNetworkSync` or relevant managers, keeping network routing separate from subsystem logic.
- **Architectural Cohesion over Arbitrary Splitting**: Never split files or create new classes purely based on line counts or file sizes. Decompositions must follow functional cohesion and single responsibility.
- **Math and balance values**: tuning parameters, equation multipliers, and threshold constants must be declared as named `const` variables at the top of the script rather than inline magic numbers, allowing balance adjustments to be made quickly in one place
- **Requirements & Catalogs**: when adding or adjusting a Stat, Skill, Equipment type, Tool, Station, or Role, update both the code constants/resources and the corresponding Entity Catalog Table in `Documentation/Requirements/`

## Reporting Problems

- **Bad outside input** (client messages, save files, settings file): `push_warning` naming the source and the bad value, then refuse it. The game keeps running
- **Should be impossible** (a broken turn rule, host and client out of step): `push_error`. No `assert`, so a known problem never halts play. Turn rules are checked with `TurnLog.check`, returning a boolean so callers stop the turn cycle if broken. Full-collection invariant scans are skipped in release builds for performance
- **Refused player clicks** (a blocked tile, nothing to pick up): a turn log line only, since they are normal play
- **Something the player must know** (hosting, joining or loading failed): a message box on the title screen or Pause Menu
- **Doing nothing on purpose** (no world yet, not the host): silent, with a comment saying why

## Host and Client

- Only the host runs turns and changes the world. Clients send their actions to the host (`ActionSystem._host_receive_action`) and keep no turn order, queued actions or turn log
- When a player enters a map, the host sends them a full copy of it (`Maps._client_enter_map`). When moving between maps, the host transfers the existing character instance directly across World nodes (`Maps.move_player`) preserving object identity, controllers, and UI bindings. After that, shared changes are broadcast to the players on that map (`World._send_to_map_peers`): spawn, despawn, move, HP, ground item count, team alignment, and message logs. Private player state (inventory, equipment) is sent directly to the owner via targeted RPCs (`World._client_receive_inventory`, `World._client_receive_equipment`). The clock is sent after every step (`WorldClock.send_to_clients`)
- Messages from clients are checked for type before use; anything wrong is refused with a warning
- A client frees its old map at once when it enters a new one. Godot keeps sending a node's messages to the old object until it is freed, so a map that is only queued for freeing would keep receiving the host's updates
- Energy on clients is only as fresh as the last map copy, which is fine while energy isn't shown to players

## Checks

- **Tests**: `godot-final-project/run_tests.sh` runs every gdUnit4 test (exit code 0 means all passed), or use the GdUnit panel in the editor. Helpers in `tests/`: `TestHelpers.make_character`, `FakeMaps`, `ScriptedAction`, `WaitController`
- **Warnings**: untyped declarations and unsafe access, casts and call arguments are errors (Project Settings → Debug → GDScript), so the game won't run with one. `python3 tools/check_warnings.py .` lists them all at once while the editor is open
- **Comments**: `python3 tools/check_comments.py` and `python3 tools/check_blocks.py` list functions and blocks without a comment above them

## Waiting for a Feature

Known limits left until the feature that needs them are listed in `Questions.md`.
