# ARCHITECTURE

Where things are, where new code goes, and what must stay true. How one class works, and why, is in that class's top comment and function comments; the rules are in `Requirements/`.

- Holds: the structure, where new code goes, the rules every feature must follow, engine workarounds that span files, and measured limits that still affect decisions
- Never holds: history, dates, plans, session notes, test results, or how one class works inside
- Size: past about 20,000 characters, stop and review what no longer earns its place; this prompts a review, it is not a limit

## Layers

Three layers, in `godot-final-project/scripts/`. Each only talks to the one next to it.

| Layer | Folder | Job | Must not |
| --- | --- | --- | --- |
| Simulation | `simulation/` | The game's rules and state: maps, objects, turns, combat | Use nodes, draw, read input or play sounds |
| Network | `network/` | Carries player actions to the host and results to clients, over a real connection for another machine | Decide rules |
| View | `view/` | Draws what the client was told and turns input into actions | Change simulation state or read it directly |

Each system has one owner for its rules and state, and one place to change them. Systems meet through objects, tags, stats and events, never through each other's internals, so removing or breaking one affects only what uses it, a rule can be tested on its own, and a wrong result traces back to one tag, formula or system.

`scripts/main.gd` opens the Title Screen, starts or joins a game and connects the layers. `scenes/main.tscn` is the main scene.

Inside `simulation/`: `tags/` holds the tag engine and one class per mechanic tag, `rules/` holds rules and formulas with no state of their own, `actions/` one class per action type, `controllers/` what supplies an Actor's actions, `interactions/` one class per interaction, `requests/` what a client can ask the host, `content/` reads and checks content data and turns it into objects, and `save/` turns a world into a save and back.

## Host and Client

Every feature follows these rules, including in single-player, which is a host with no remote clients.

- Only `GameHost` owns the simulation, a `GameWorld` it is given, new or loaded; the rules in `simulation/` decide what happens
- A client sends actions and never changes state itself. An action names no actor, because the host knows which client sent it
- `GameClient` holds only what it was told, and the view draws from that. The host's own player is an ordinary client of its own host
- Every result has an `Audience`, so none reaches a client by default
- A value clients know about an object reaches them through `ActionContext.tell_changed`, never a new result type
- Client messages and results are plain Dictionaries with a `type`. `ActionChecks` checks a message before `ActionCatalog.make` turns it into an `Action`, as clients are not trusted
- A request asks the host something: it spends no time and changes nothing, so it goes past `TurnCycle`. Anything that changes state is an action
- The host's own client is connected directly, in one process. For clients on other machines, `HostLink` and `ClientLink` carry the same messages over ENet, so `GameHost` and `GameClient` work the same either way

## Turn Cycle

- `simulation/turn_cycle.gd` owns the turn rules, and only it adds to Next Turn. `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed
- Every Actor has a `Controller` on `ActorTag.controller`, so players and NPCs take one path through the cycle: `PlayerControl` for a player, `ComputerControl` for an NPC
- Measured, debug build: 4 maps of 60 waiting NPCs take about 26 ms a turn, over the 16.6 ms frame budget, as each ready Actor is its own pass over all Actors. With 20 enemies on each of 4 generated maps: about 11 ms a turn spread out, about 32 ms and at worst 46 ms when all 80 crowd round the players. 60 on each map in a crowd takes about 200 ms, as `Pathfinding.step_towards` runs for each chaser and one boxed in searches to its limit

## Maps

- `GameWorld` owns every object by id, wherever it is, and every map
- An object has one `Place`, which never changes: on a map, in a container, or nowhere
- `GameWorld.move` is the only way to change a place, so the maps' indexes always agree with it
- `MapExits.send_to` is the one way a rule sends an object to a tile and tells clients; `GameWorld.move` alone tells no one
- `Terrain.Ground` numbers are in saves and snapshots, so a number never changes meaning

## Tags

- A mechanic tag is one class in `simulation/tags/`; a content tag, such as a species, is a plain `ObjectTag` and needs no code
- Tags are composed and never inherit from each other, so any combination stays possible
- `GameObject.add_tag` and `remove_tag` are for creating and loading, with no hooks. A rule in play calls `GameWorld.gain_tag` or `lose_tag`, then tells clients
- Rules ask `GameObject.works`, whether a tag works where the object is now; `has_tag` is only for what an object owns
- A tag's values are declared once as a `ValueShape`, which both checks and reads them, for content, saves and client messages alike

## Events

- Events run on an `ActionContext`, first in, first out, and every `raise` names its source
- An event has two stages: every hearer gets `before_event` and may call `GameEvent.cancel`, then every hearer gets `react`
- Hearers are the object's working tags that list the event in `reacts_to`, then the world's subscribers
- A step that must wait until no event is left, such as removing a defeated object, goes in `ActionContext.run_last`

## Content Data

- `godot-final-project/data/content/` holds it as JSON, all files read as one in file name order. A file holds what belongs together: `slime.json` is everything that enemy is, so a new enemy is a new file and no code
- The sections a file can hold are in `ContentSections`. An id that is gone goes in `retired_ids` and is never used again
- Content checks return every problem at once instead of stopping at the first, and bad content stops the game with a dialog

## Saving

- `SaveFolder` is the only thing that touches save files; `WorldSave` turns a world into plain data and back
- A save holds source values only; totals such as Max HP are calculated again after loading
- A change to the save's shape, or to a tag's `to_values`, raises `WorldSave.VERSION`

## Where Things Go

| Adding | Goes in |
| --- | --- |
| A rule, formula or piece of game state | `simulation/`, with a test first |
| A new map in a new game | `NewGame.MAP_BIOMES`; a new biome also needs a `WildMapGeneration.BIOMES` row |
| A new ground | `Terrain.Ground`, with the next unused number, and a `MapView.GROUND_TILES` row |
| Ground tile art | `assets/tiles/`, 48 wide. A tile taller than 48 sits on its square's bottom edge and its extra rows overhang the tile above, as grass blades do; `MapView._draw` draws rows top to bottom so that overhang lands on top. `tools/draw_ground_tiles.py` draws the grass and dirt tiles. A ground with several art variants lists them all in its `MapView.GROUND_TILES` row; `_variant_index` picks one from the tile's position, so variants need nothing in saves or snapshots |
| Something new a map generates | `WildMapGeneration.fill`, from the world seed and never `GameWorld.rng` |
| A shared formula from `Requirements/Arithmetic.md` | `simulation/rules/arithmetic.gd` |
| A new mechanic tag | One class in `simulation/tags/`, added to `TagCatalog._init` with its `VALUES` shape |
| A new property | `PropertyCatalog`, with its merge rule |
| New saved state | On an object: a tag's `to_values`, `from_values` and the keys of its `VALUES`. Belonging to no object: a `WorldSystem`. Either raises `WorldSave.VERSION` |
| A new world system | A class extending `WorldSystem` with `save_key`, `to_data`, `data_problems`, `load_data` and any `heard_events`, a typed variable on `GameWorld`, and `add_system` in `GameWorld._init`. `WorldSave` and `SaveChecks` need no change |
| Something that happens at a time | A static function taking an `ActionContext` and a Dictionary, added to `WorldClock._effects` under a kind, then `clock.schedule_at`. Its data must be plain, as it is saved |
| Something that happens on each of an Actor's turns | A tag that lists `ActorTag.TURN_STARTED` in `reacts_to` |
| A rule that changes a relation | `ActionContext.change_relation`, which tells clients. `Relations.change` alone is for loading |
| A new way to change where an object is | A `Place` passed to `GameWorld.move`, never a new write to `place` |
| A new kind of place data | `Place`, with its `to_data` and `from_data`, and `SavePlaceChecks`; this raises `WorldSave.VERSION` |
| A property equipped objects give their wearer | `PropertyCatalog.WORN_PROPERTIES` |
| A new interaction | One class in `simulation/interactions/`, added to `InteractionCatalog`, named in the `interactions` property of the tag that contributes it |
| A new kind of action | A class in `simulation/actions/` extending `Action`. If a client can send it, a `SHAPE`, a static `problems` that asks it, a `from_message` that reads with it, and its row in `ActionCatalog`. It says what it costs in `cost` and whether it continues in `step` |
| An attack, by any route | It ends in `AttackRules.strike`, the one attack |
| Who may stand on a tile | `MoveAction.can_enter`, the one rule for it |
| A new kind of result | The rule that tells it, naming its `Audience`, then `GameClient.receive_result`. A new value on an object is not one: see the next row |
| A value clients know about an object | The tag's `told_to_clients`. The rule that changes it calls `ActionContext.tell_changed`, with no new result type |
| A new group of players to tell | A function in `Audience` that makes the list when the result is told |
| What depends on who is looking | `GameWorld._viewer_fields`, or a result for each viewer as `ActionContext.tell_added` does |
| An object a rule makes in play | `GameWorld.place`, then `ActionContext.tell_added` |
| A question a client asks the host | A class in `simulation/requests/` with `TYPE`, `problems` and `answer`, and its rows in `RequestCatalog`. It spends no time and changes nothing; anything that does is an action |
| Something an NPC decides to do | `ComputerControl.choose` returns its `Action`; what follows from Enemies goes in `EnemyBehavior`. An NPC that walks asks `Pathfinding.step_towards`, never `path_towards`, which is too slow for every turn |
| A new way to supply an Actor's actions | A class in `simulation/controllers/` extending `Controller`, set on `ActorTag.controller` |
| Something the host says that is not a result | `LinkMessage`, `RemoteClient`, then `ClientLink._read` |
| A new event | A `StringName` constant on the tag that owns it, listed in `reacts_to` by each tag that hears it; raise it on an `ActionContext`, with its source |
| A rule that stops an event | `before_event` on a tag that lists it, or on a subscriber, calling `GameEvent.cancel` |
| Something that hears an event from every object | An `EventListener` passed to `GameWorld.subscribe` |
| Something that must wait until every event has run | `ActionContext.run_last` |
| Something new players need to be told | The host's results, then `GameClient`, then the view |
| Something drawn on screen | `view/`. A node that follows the map or a value connects to `GameClient`'s signals in its `show_client`, is called from `scripts/main.gd`'s `_show_client`, and disconnects them when given another client |
| A named thing such as a species or item | A file in `godot-final-project/data/content/` |
| A new kind of content | A `ContentSection` row in `ContentSections`, its item shape check in `ContentShapeChecks`, and a stage in `ContentChecks` for what its items mean |
| A test | `tests/`, as `<name>_test.gd`, mirroring the script's name |

## State

Store each source value and calculate totals when they are needed. A total built from several tags, such as species plus class values or stat bonuses, is never stored, so adding or removing a tag cannot leave it out of date.

## Failures

There are no fallbacks. A missing value, an impossible state or a bad argument stops with `assert` and a message that names the problem. Code never substitutes a default to keep going.

A failed `assert` ends only its own function when no debugger is attached, and the caller carries on with `null`, which then fails too. So a test with `assert_error` calls the function that holds the `assert`, or the second error fails the test.

An `assert` is compiled out of a release build, so it is only for mistakes in the code. What comes from outside the code has a check that returns problems, and the code acts on those: content (`ContentFile.problems`), saves (`WorldSave.problems`), client input (`ActionChecks.problems`) and a full session (`GameHost.has_free_slot`).

## Randomness

`GameWorld.world_seed` is what map generation starts from, apart from the random numbers of play, so play cannot change what is generated. `GameWorld.rng` is the one source of random numbers for play: rules take it as an argument and never use the global random functions, so a test can fix the seed. A new `RandomNumberGenerator` starts on an unpredictable seed, so a test that compares two must set both.

## Exports

`godot-final-project/export_presets.cfg` has a Linux preset. `include_filter` holds `data/content/*.json`, because an export otherwise leaves out what Godot does not import as a resource. `--export-pack` needs no export templates, and `godot --main-pack` runs what it wrote; a release build needs export templates, which the development machine does not have.

## Tests

- Tests use gdUnit4; run them with `godot-final-project/run_tests.sh`, which also runs the requirement audit. It runs headless so no window takes focus; `--windowed` opens one on the native Wayland driver, which the user's Hyprland rule sends to workspace 9. `-c` keeps going after a failure; without it, gdUnit stops at the first failing test in a suite
- Never run two test runs at once: they overlap and fail the real-scene click tests
- After adding a new `class_name`, run `godot --headless --editor --quit --path godot-final-project` so tests can find it
- Tests build worlds and content from `tests/fixtures/content/` through `TestContent`, never from `data/content/`, except the tests that check the shipped files. A change to the content format must be copied to the fixture. Tests take `world.start_map().objects[1]` as the enemy because `slime.json` sorts ahead of `trail.json` there, and they count what is on map 1, so a placement there changes those counts
- `NewGame.from_content` gives open ground, but the real scene plays `NewGame.generated`, so a test of the real scene stays within `OPEN_RADIUS` of the center or sets up its own tiles. It calls `start_game(false)` first, as the scene opens on the Title Screen. Enemies chase, so a test that lets time pass near one uses `TestActions.remove_npcs` or a controller of its own
- Test helpers: `tests/test_events.gd` has `Hearing` and `Subscriber`, which write down what they hear and can stop events; `tests/test_actions.gd` has `hears`, `Scripted` and `Trying`, for what no game action does yet
- A test that clicks pushes its own `InputEventMouseButton` into the viewport, as the gdUnit runner's mouse scales positions by the headless window. A key read as an event is pushed as an `InputEventKey` too, as the runner's key press reaches the scene twice
- A test of the tooltip calls `TagHover.show_tile`, as only the real mouse moves `hovered_tile`
- A test of a real connection opens a port of its own and closes it in `after_test`; both ends run in the test's process
- gdUnit reads every property of an object it prints, and `tile` fails on an object on no map, so such a test checks with `assert_bool(list.has(object))`, not `not_contains`
- Bad content opens a real dialog through zenity and the game waits on it, even with `--headless`, so a script testing bad content has to close the dialog or it hangs
- A test for a requirement changes only when that requirement changes

## Tracking

Implementation is tracked by requirement heading, not by line, so requirements need no IDs: tracking about 2,000 lines one by one is not worth it.

- A test file cites each heading it checks, under its top comment: `# Covers: Requirements/Arithmetic#curve`. A test file that checks no requirement has no citation
- Slice Status in `TASKS.md` gives each heading the current slice needs a status: Done, Partial or Not started
- Done means the whole heading can be played in the real game, not only that a test passes; code that passes its tests but is not used in play yet is Partial
- Code comments and Markdown files link to a requirement as `[[Requirements/File#Heading]]`, or `[[Requirements/File]]` for a whole file
- Renaming a requirement heading means updating its citations, links and status row
- `tools/audit_requirements.py` fails on a citation or status row that names a missing heading, a Done without a test, a Partial that does not say what is missing, and a Not started that a test cites, and on a `[[Requirements/...]]` link to a missing file or heading. It cannot see whether something is playable or whether a test checks every rule under a heading; the Missing column records that
