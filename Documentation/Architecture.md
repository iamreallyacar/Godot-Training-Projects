# Architecture

This covers what the First Slice (the framework) needs. Later systems add to it when they are built.

## Layers

Three layers, in `godot-final-project/scripts/`. Each only talks to the one next to it.

| Layer | Folder | Job | Must not |
| :--- | :--- | :--- | :--- |
| Simulation | `simulation/` | The game's rules and state: maps, objects, turns, combat | Use nodes, draw, read input or play sounds |
| Network | `network/` | Carries player actions to the host and results to clients, over a real connection for another machine | Decide rules |
| View | `view/` | Draws what the client was told and turns input into actions | Change simulation state or read it directly |

`scripts/main.gd` opens the Title Screen, starts or joins a game and connects the layers. `scenes/main.tscn` is the main scene.

Inside `simulation/`: `tags/` holds the tag engine and one class per mechanic tag, `rules/` holds rules and formulas with no state of their own, `actions/` holds one class per action type, `interactions/` holds one class per interaction, `content/` reads and checks content data and turns it into objects, and `save/` turns a world into a save and back. `simulation/game_map.gd` is one map, `simulation/new_game.gd` builds the world a new game starts in, and `simulation/action_context.gd` carries one action's results and events.

## Host and Client

Every feature follows these rules, including in single-player, which is a host with no remote clients.

- Only `GameHost` owns the simulation, a `GameWorld` it is given, new or loaded; it passes actions in and sends results out, and the rules in `simulation/` decide what happens
- A client sends actions to the host and never changes state itself; an action names no actor, because the host knows which client sent it
- `GameHost.join` gives a client the character in the lowest slot no client plays, making one if the slot is empty, and tells clients already there with an `added` result
- `GameHost.leave` takes a character off its map: `GameWorld.take_off_map` remembers where it stood, and its slot and tile stay. `join` puts it back with `put_back`. `GameWorld.players()` still lists it, and `players_on_maps()` is what `TurnCycle` counts
- `GameWorld` holds the character slots. `NewGame.add_player` makes a character and `GameWorld.assign_slot` moves it to that player's group. `GameWorld.players()` is in slot order
- What a client is told about an object depends on who looks: `GameWorld.object_snapshot` adds `seen_as`, a `Relations.Seen`, and `is_player` to `GameObject.snapshot`. Results that mean the same to everyone go alike to every client on the map they happened on
- Actions and results are plain Dictionaries with a `type`, so they go over a real connection as they are; `GameWorld.apply_action` hands an action to its class in `actions/` with an `ActionContext`, runs the events it raised and returns its results; an action that does nothing returns none
- `view/player_input.gd` turns held keys into actions and `view/click_input.gd` turns clicks into actions; the client's `action_sent` signal carries them, so the client holds no reference to the host
- The host gives an action to `TurnCycle`, which runs it when the player's turn comes; a `ready` result tells a client its player can act again
- `GameWorld.apply_action` stamps each result with the map it happened on, and `GameHost` sends it only to clients on that map. A result with no map, such as `ready`, goes to every client
- `GameHost._shown_maps` is the map each client was last told about, not where its character is now. Results go out in order after the cycle has run the whole batch, so the two can differ for a moment
- A `changed_map` result stays with the host: the player's client gets its snapshot, taken when the player arrived so later results in the batch still fit it, clients on the map left get `removed`, and clients on the map reached get `added`
- `GameClient` holds only what it was told; the view draws from that
- The host's own player is an ordinary client of its own host
- `GameClient.object_at` and `objects_in_draw_order` work out the Focus order from `seen_as`, so the view never asks the simulation
- Only a window with a `GameHost` can save and load: a window that joined has no host, and `PauseMenu.offer_saving` hides the two buttons there
- `show_client` on a view replaces the client it had, so a window can join again after returning to the Title Screen. The views run only while a client is shown: on the Title Screen `scripts/main.gd` disables them
- The host's own client is connected directly, in one process. The link below replaces that only for clients on other machines, so `GameHost` and `GameClient` are the same either way

### Network Link

`Requirements/Multiplayer.md` holds the rules; this is how the code carries them out.

- ENet, reading packets directly from `ENetMultiplayerPeer` with `put_var` and `get_var`, not `@rpc`. Actions and results are already Dictionaries, this needs no node paths matching in both windows, and two links can run in one process, which is how the tests use a real connection
- `HostLink` is the host's end. It makes a `RemoteClient` for each peer, a `GameClient` whose `receive_` functions send a message, so `GameHost` tells every client alike. `ClientLink` is the joining end, holding a plain `GameClient`. `scripts/main.gd` polls both each frame
- Messages are in `LinkMessage`: a Dictionary with a `kind` of player, map, result or closed. The only thing a peer sends the host is an action
- A peer can send anything. Objects are never decoded, `HostLink` drops what is not a Dictionary, and `GameHost._on_action_sent` drops what fails `ActionChecks`, which asks each action class for its `problems`. Those drops log with `push_error` and the client stays connected
- The port's limit is `GameWorld.MAX_PLAYERS`, one above the 3 clients a session can have, so one extra client can be told the session is full. ENet leaves any connection beyond the limit waiting until it times out
- `HostLink._send_away` uses `peer_disconnect_later`, because a disconnect makes `ENetMultiplayerPeer` drop what the client has not read, and the message saying why would go with it
- `GameHost.client_dropped` is how a load reaches `HostLink`, as `GameHost` knows nothing of peers
- A client's connection ends in `ClientLink.closed` with the reason, for a message from the host, the host going away or no answer. ENet takes about 30 seconds to give up on an address that does not answer
- `scripts/main.gd` holds the link in a local variable while polling it, because its `closed` handler clears the field in the middle of that call

## Turn Cycle

`simulation/turn_cycle.gd` owns the rules in `Requirements/Turn Rules.md`, and only it adds to Next Turn.

- `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed
- `GameWorld.can_apply` says whether an action would do anything; the cycle cancels one that would not, then pays the cost before `GameWorld.apply_action` runs
- The cycle checks twice: before any time passes, and again just before paying, because a player who acted first on this tick may have defeated the target. Both end in `_cancel_action`
- Next Turn is a float, because `10,000 / SPD` is not always a whole number; a value under `READY_SNAP_TICKS` counts as 0, so rounding errors cannot split Actors ready on the same tick
- A cancelled action leaves a ready player ready, and they are told, so a key held against the map edge resends its step every frame; for a remote client the round trip limits that to one step each way
- An NPC's turn is a wait until NPC behaviour exists
- A map is active while a player on it needs time; `_active_maps` is worked out afresh each pass. Only Actors on active maps count down or act
- NPCs act on the maps where time just moved as well as those active now, so one ready when its map stops, or when the player leaves, still takes its turn
- `advance` keeps what is left in seconds, not ticks, because the rate is the mean SPD of players on active maps and can change between passes
- `actors_on` sorts by map, then id, on its own: a map's `objects` are in arrival order

## Maps

- `GameWorld` holds the maps and gives objects their ids, so an id stays the same on every map. `GameWorld.place` is for a new object and `move_to_map` for one already in the world
- An object's `map_id`, `tile` and `location` say where it is; `map_id` is `GameObject.NO_MAP` when it is on none
- `NewGame.MAP_BIOMES` lists the maps a new game has, so map ids in content data can be checked. `GameWorld.START_MAP` is where a new character stands
- An exit is an object with the `MapExitTag` mechanic tag, whose values name a map and a tile. `Trail` in `data/content/trail.json` is the content that uses it. `MoveAction` asks `MapExits.exit_at` about the tile it steps to, so a step onto an exit ends on its far side

## Tags

`Requirements/Objects.md` holds the rules; this is how the code carries them out.

- `TagDefinition` is what a tag declares, shared by every object that has it. `TagDefinition.from_data` is the only way to make one: every key is required, and tags in code and in content data pass the same checks
- `ObjectTag` is one object's copy of a tag. A mechanic tag is one class in `tags/`, with a `static var DEFINITION` and its own typed state. A content tag, such as a species, is a plain `ObjectTag`, so it needs no code
- Tags are composed and never inherit from each other, so any combination stays possible
- `TagCatalog` knows every tag and belongs to the world. A new mechanic tag is added to its `_init`. `TagCatalog.give` adds required tags; a required tag comes from the same list if that has it, otherwise it is made with no values, and a tag that cannot go without a value fails
- `GameObject.add_tag` is the checked low-level step: requirements present, exclusive group free
- A tag's values have one shape for content data and saves: `from_values` reads what `to_values` writes. JSON gives every number as a float, so `from_values` turns them back. Godot writes a float exactly but parses it up to a few 1e-12 away, far below `READY_SNAP_TICKS`
- `ObjectBuilder` calls `on_created` once every tag is on a new object, so tag order in an entry does not matter. Loading a save does not go through it: `TagCatalog.restore` adds saved tags in saved order and brings nothing along
- A property is anything a tag gives its object: name, sprite, interactions, attribute levels. `PropertyCatalog` states each one's merge rule, and `Properties` works out the result from the working tags
- An entry can give a tag its own property values, on top of what the tag declares
- `GameObject.works` is whether a tag works where the object is now. Rules ask this; `has_tag` is only for what an object owns
- `told_to_clients` is how a tag adds to the object's snapshot, so `GameObject` knows no tag by name

### Interactions

`Requirements/Objects.md`, Click Resolution holds the rules; this is how the code carries them out.

- A click action names its button, its tile and the object the client had in focus, 0 for none. The client says what the player clicked; `ClickAction` decides what that does. An object no longer on the tile means the click does nothing and costs nothing
- A tag lists what it offers in its `interactions` property, so it merges like any other property and stops when the tag stops working. What "The player" contributes is in `InteractionCatalog.PLAYER_INTERACTIONS`
- `Interaction` is the base class, and each one is a class in `interactions/` with its button and its rank from the ranking tables. A new one is added to `InteractionCatalog`
- `is_active` is the ranking row's condition and decides which interaction a click chooses. `can_perform` is whether the chosen one can happen now: Attack stays chosen for an Enemy out of range, and only costs nothing because walking there does not exist yet
- `Stats.skill`, `dodge`, `protection` and `armor_skill` read 0 until their systems exist; each is the one function that system changes

### Events

- `ActionContext` lives for one action. Rules add what clients are told with `tell` and raise events on an object with `raise`
- `run` takes events first in, first out, until none are left. Each goes to the object's working tags that list it in `reacts_to`, in the order the tags were added
- So an event raised during another waits its turn: `defeated`, raised while tags hear `damaged`, cannot remove an object while they are still hearing it
- A tag that lists an event overrides `react`; one that does not fails at `ObjectTag.react`
- `HealthTag` reacts to `damaged` and raises `defeated` when HP reaches 0; `DefeatRules` then takes the object out through `GameWorld.remove`. A hit for 0 raises nothing

### Lifetime

Every tag declares its lifetime and what happens when it is added again, so the data shape is fixed. The user decided on 2026-10-31 that the rest waits for the first status effect that needs it: temporary tags, resetting and stacking stop at `TagDefinition.data_problems`, and nothing removes a tag yet.

## Content Data

`Requirements/Objects.md`, Content Entries holds the rules; this is how the code carries them out.

- `godot-final-project/data/content/` holds it. Every file there must be JSON, and all of them are read as one, in file name order. A file holds what belongs together: `slime.json` is everything the enemy is, so a new enemy is a new file and no code
- Every file has exactly four lists:

| Key | Holds |
| :--- | :--- |
| `tags` | Tag declarations, in the shape `TagDefinition.DATA_TYPES` states |
| `objects` | Content entries: an `id` and `tags`, each with `tag`, `properties` and `values` |
| `new_game` | What a new game places: an `entry`, a `map` id and an `offset` from that map's center, as `[x, y]` |
| `retired_ids` | Ids that are gone. Removing a tag or object means adding its id here, and it is never used again |

- Ids are a field and not a JSON key, because the parser keeps only the last of two equal keys and a repeated id would vanish
- `ContentFile.load_folder` reads the folder, runs `ContentChecks`, then returns one Dictionary with `objects` by id; `ObjectBuilder` and `NewGame.from_content` work from that, so a test can hand them changed content
- A check returns problems and does not stop, so whoever edits content sees all of them at once. `ContentFile.problems` is everything wrong with a folder, and `scripts/main.gd` asks it first: bad content shows a dialog with `OS.alert`, logs the list and closes the game with exit code 1. `load_folder` also asserts on it, for callers such as tests
- The checks run in stages, each relying on the one before, and any problem ends the load:

| Class | Checks |
| :--- | :--- |
| `ContentShapeChecks` | Keys and types of everything; offsets are two whole numbers; a placement's map is one `NewGame.has_map` knows; ids are not empty |
| `ContentIdChecks` | A tag name or object id is used once across all files, a tag does not take a mechanic tag's name, and no id is retired |
| `ContentTagChecks` | `TagDefinition.data_problems`; properties have a merge rule and the right type; sprites and interactions exist; required tags exist and do not loop; a content tag lists no events, as only a mechanic tag has code to react |
| `ContentEntryChecks` | An entry lists tags, each known and once, and its own properties pass the same checks; values suit their tag; no exclusive group holds two; in every location the object can be, each exclusive property has at most one working giver and the name and sprite have one; placements name real objects |

- An entry is checked as `TagCatalog.give` will make it, so required tags count
- A mechanic tag that takes values from content has a `value_problems`, named in `TagCatalog._init`; any other tag takes none. Health takes none because creating an object fills its HP, and a value there would be silently lost
- `TagDefinition.data_problems` and `Location.problems` are what `from_data` and `parse` assert on, so code and content share one set of rules
- Off-map placements stop at `GameMap.place`, as checks do not know the map size. `NewGame.PLAYER_ENTRY` stops at `ObjectBuilder.build`
- `GameWorld.builder` keeps the content's `ObjectBuilder`, because a player can join after the world is made

## Saving

`Requirements/Save and Load.md` holds the rules; this is how the code carries them out.

- `WorldSave.to_data` turns a world into plain data and `from_data` turns it back. `SaveFolder` is the only thing that touches files: JSON at `user://saves/save_<number>.json`. `scripts/main.gd` connects them to the Pause Menu
- A save holds source values only. Merged properties and totals such as Max HP are calculated again after loading
- Objects are found through the maps. A character taken off the maps is written on the map it left, from `GameWorld.left_from`, in the location it had. Nothing in the save marks it, because a load takes every character but slot 1 off the maps anyway
- Queued actions are not saved, and nothing of `TurnCycle` is: Next Turn lives on `ActorTag`

| Key | Holds |
| :--- | :--- |
| `version` | `WorldSave.VERSION` |
| `saved_at` | Local time as `YYYY-MM-DD HH:MM:SS`, so dates sort as text |
| `rng` | `seed` and `state` of `GameWorld.rng`, as text: both are 64-bit, and a JSON number is not exact that high. The seed is set first, as setting it resets the state |
| `next_object_id` | The id the next object gets, so a defeated object's id is never used again |
| `maps` | In id order: `id`, `size`, `biome` and `objects`, which stay in arrival order |
| `slots` | `slot` and `object`, an object id |

Each object has `id`, `tile` as `[x, y]`, `location` as a `Location.NAMES` key, and `tags`. `tags` is an array, because add order decides event order, and an entry has the shape of a content entry's tag: `tag`, `properties` and `values`.

- `properties` is only what this copy has on top of the declaration, `ObjectTag.own_properties`. What a tag declares always comes from content data, so a balance change reaches existing saves. A save names tags, so a tag gone from content data makes the save fail its checks
- `values` is `to_values`. A mechanic tag whose saved values differ from its content values has a `saved_value_problems`, named in `TagCatalog._init`

### Versioning

- `WorldSave.VERSION` goes up by one whenever the shape above changes, or a tag's `to_values` does
- Only that exact number loads, and nothing upgrades an old save. Upgrading can be added ahead of the checks once there are saves worth keeping
- The version is checked first, as the rest of another version's save can have any shape

### Loading

- `WorldSave.problems` returns everything wrong with a save, as content checks do, in `SaveChecks` and `SaveObjectChecks`. An object must also pass `ContentEntryChecks.listing_problems` and `working_problems`, so it has a name and a sprite and no clashing tags
- A bad save is a problem with a file, not with the code, so `scripts/main.gd` asks `problems` first, logs it with `push_error`, and shows it in the Save List. The running game is left alone. `from_data` asserts on the same checks, so nothing skips them
- `GameHost.load_world` swaps the world and makes a new `TurnCycle`, which is what stops the old cycle and clears queued actions. Every client but the host's own is forgotten and goes out through `client_dropped`, and every character but slot 1's goes off the map until someone joins. The host's client gets its character and map, and `ready` if its Next Turn is 0; a player still paying hears it when they finish
- `GameHost._init` takes the same characters off the maps, so a host can start from a loaded world
- A loaded world gets its `builder` from content data, as a player can join it later

## Where Things Go

| Adding | Goes in |
| :--- | :--- |
| A rule, formula or piece of game state | `simulation/`, with a test first |
| A new map in a new game | `NewGame.MAP_BIOMES`; the view needs a `BIOME_TILES` row for a new biome |
| A shared formula from `Requirements/Arithmetic.md` | `simulation/rules/arithmetic.gd` |
| A new mechanic tag | One class in `simulation/tags/`, added to `TagCatalog._init`, with `value_problems` if content gives it values |
| A new property | `PropertyCatalog`, with its merge rule |
| New saved state | A tag's `to_values`, `from_values` and `saved_value_problems`; anything outside tags goes in `WorldSave` and `SaveChecks`. Either raises `WorldSave.VERSION` |
| A new interaction | One class in `simulation/interactions/`, added to `InteractionCatalog`, named in the `interactions` property of the tag that contributes it |
| A new kind of action or result | A class in `simulation/actions/` with its `problems`, `ActionChecks`, `GameWorld`, then `GameClient.receive_result` |
| Something the host says that is not a result | `LinkMessage`, `RemoteClient`, then `ClientLink._read` |
| A new event | A `StringName` constant on the tag that owns it, listed in `reacts_to` by each tag that hears it; raise it on an `ActionContext` |
| Something new players need to be told | The host's results, then `GameClient`, then the view |
| Something drawn on screen | `view/` |
| A named thing such as a species or item | A file in `godot-final-project/data/content/` (see Content Data) |
| A test | `tests/`, as `<name>_test.gd`, mirroring the script's name |

## State

Store each source value and calculate totals when they are needed. A total built from several tags, such as species plus class values or stat bonuses, is never stored, so adding or removing a tag cannot leave it out of date.

## Failures

There are no fallbacks. A missing value, an impossible state or a bad argument stops with `assert` and a message that names the problem. Code never substitutes a default to keep going.

A failed `assert` ends only its own function when no debugger is attached, and the caller carries on with `null`, which then fails too. So a test with `assert_error` calls the function that holds the `assert`, or the second error fails the test.

An `assert` is compiled out of a release build (the `assert` entry in the GDScript reference). So it is only for mistakes in the code. What comes from outside the code has a check that returns problems, and the code acts on those: content (`ContentFile.problems`), saves (`WorldSave.problems`), client input (`ActionChecks.problems`) and a full session (`GameHost.has_free_slot`).

## Exports

`godot-final-project/export_presets.cfg` has a Linux preset. `include_filter` holds `data/content/*.json`, because an export otherwise leaves out what Godot does not import as a resource and the game would find no content. `--export-pack` needs no export templates, and `godot --main-pack` runs what it wrote.

## Randomness

`GameWorld.rng` is the world's one source of random numbers. Rules take it as an argument and never use the global random functions, so a test can fix the seed. A new `RandomNumberGenerator` starts on an unpredictable seed, so a test that compares two must set both.

## Code Style

- Every variable, argument and return value has a type; the project treats untyped code as an error
- Each function has a comment above it, except tests, whose names say what they check; functions are separated by two blank lines
- A block of code after a blank line inside a function starts with a comment
- `tools/check_comments.py` and `tools/check_blocks.py` check the last two

## Tests

- Tests use gdUnit4; run them with `godot-final-project/run_tests.sh`, which also runs the requirement audit
- Every task runs all tests
- A test that clicks pushes its own `InputEventMouseButton` into the viewport: the gdUnit runner's mouse scales positions by the headless window
- A test of a key read as an event pushes its own `InputEventKey` too: the runner's key press reaches the scene twice. Keys read by polling are not affected
- A test of a real connection opens a port of its own, and closes it in `after_test` so the next test can open it. Both ends run in the test's process
- A test of the real scene calls `start_game(false)` first, as the scene opens on the Title Screen
- Check the test count in the summary: a script that fails to compile gives "no test cases" with exit code 0, not a failure
- A test for a requirement changes only when that requirement changes

## Tracking

Implementation is tracked by requirement heading, not by line, so requirements need no IDs.

- A test file cites each heading it checks, under its top comment: `# Covers: Requirements/Arithmetic#curve`
- A test file that checks no requirement has no citation
- Slice Status in `Documentation/Agent Task List.md` gives each heading the current slice needs a status and says what is missing
- Status is Done, Partial or Not started
- Done means the whole heading can be played in the real game, not only that a test passes
- Code that passes its tests but is not used in play yet is Partial
- Renaming a requirement heading means updating its citations and status row
- `tools/audit_requirements.py` fails on a citation or status row that names a missing heading, a Done without a test, a Partial that does not say what is missing, and a Not started that a test cites; `--headings` lists every heading and its tests
- The audit cannot see whether something is playable or whether a test checks every rule under a heading; the Missing column records that
