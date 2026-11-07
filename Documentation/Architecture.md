# Architecture

How the code works now and where new code goes. The rules are in `Requirements/`; this says how the code carries them out.

- Holds: structure, reasons, what must stay true, engine workarounds, and measured limits that still affect decisions; a fresh agent must be able to place new code correctly from it
- Never holds: history, dates, plans, session notes, test results, or detail the code already shows
- Size: past about 30,000 characters, stop and review what no longer earns its place; this prompts a review, it is not a limit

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

- Only `GameHost` owns the simulation, a `GameWorld` it is given, new or loaded; it passes actions in and sends results out, and the rules in `simulation/` decide what happens
- A client sends actions to the host and never changes state itself; an action names no actor, because the host knows which client sent it
- `GameHost.join` gives a client the lowest slot no client plays, making a character if the slot is empty. `leave` moves the character to `Place.nowhere`, holding `returns_to`, and its slot stays. `GameWorld.players()` still lists it, in slot order; `players_on_maps()` is what `TurnCycle` counts
- What a client is told about an object depends on who looks: `GameWorld.object_snapshot` adds `seen_as` and `is_player`. So what depends on the viewer is built when told, as one result per viewer, as `tell_added` and `tell_changed` do; the object may be gone by the time clients hear
- Every result has an `Audience`, so none can reach a client by default. `GameHost._tell_result` sends it to the clients `Audience.includes` and knows nothing else about results
- An `Audience` is `everyone`, or a list of characters; a new group is a new function that makes such a list. `everyone` has test users only
- A list is settled when the result is told, not when it is sent: results go out after the whole batch, so a client hears each result if its character was there when it happened, and what it holds always fits the next result
- `object_changed` is the one result for an object's values. A rule that changes one calls `ActionContext.tell_changed`, which sends all of `GameObject.told_fields`, not a difference: nothing keeps what each client was last told, and a rule cannot miss a value it changed by way of another, as Max HP changes with END
- Client messages and results are plain Dictionaries with a `type`, so they go over a real connection as they are. `ActionChecks` checks a message, then `ActionCatalog.make` turns it into an `Action`, so nothing past `GameHost._on_action_sent` handles a message
- A request is how a client asks the host something apart from actions: it spends no time and changes nothing, so it goes past `TurnCycle`. `GameClient.ask` numbers it and `RequestCatalog` checks and answers it. A bad request gets no reply
- `Action` is one thing an Actor is doing: `can_apply`, `cost` of its next step, and `step`, which returns whether it continues. It is an object, so one that continues can hold where it has got to. It is not saved
- `step` is only ever called after `can_apply`, so only `TurnCycle` runs an action, through `ActionContext.perform`
- `view/player_input.gd` and `view/click_input.gd` turn input into actions; the client's `action_sent` signal carries them, so the client holds no reference to the host
- `TurnCycle` runs the action when the player's turn comes; a `ready` result tells that one client its player can act again
- Any object can change maps. `MapExits.take` tells both maps' players, so `GameHost` has no part in it. A player also gets `changed_map`; its snapshot is taken on arrival, so later results in the batch still fit it
- `GameClient` holds only what it was told; the view draws from that
- The host's own player is an ordinary client of its own host
- `GameClient` works out the Focus order from `seen_as`, so the view never asks the simulation
- Only a window with a `GameHost` can save and load: a window that joined has no host, and `PauseMenu.offer_saving` hides the two buttons there
- `show_client` on a view replaces the client it had, so a window can join again after returning to the Title Screen. The views run only while a client is shown: on the Title Screen `scripts/main.gd` disables them
- The host's own client is connected directly, in one process. The link below replaces that only for clients on other machines, so `GameHost` and `GameClient` are the same either way

### Network Link

- ENet, reading packets directly from `ENetMultiplayerPeer` with `put_var` and `get_var`, not `@rpc`. Actions and results are already Dictionaries, this needs no node paths matching in both windows, and two links can run in one process, which is how the tests use a real connection
- `HostLink` makes a `RemoteClient` for each peer, a `GameClient` whose `receive_` functions send a message, so `GameHost` tells every client alike. `ClientLink` is the joining end. `scripts/main.gd` polls both each frame
- A peer gets a client only after its `hello` message: `JoinCheck.identity` (project `application/config/version` and a hash of the parsed content data) must equal the host's, or `HostLink._admit` sends it away with the reason, which `ClientLink.closed` carries to the Title Screen. A project version bump is what makes older builds refuse each other. `LinkMessage` is a Dictionary with a `kind`. A peer's message holds what it carries under a key of that name, so an action and a request cannot be mistaken for each other
- A peer can send anything. Objects are never decoded, and `LinkMessage.problem`, `ActionChecks` and `RequestCatalog.problems` drop what is bad. Drops log with `push_error` and the client stays connected
- The port's limit is `GameWorld.MAX_PLAYERS`, one above the 3 clients a session can have, so one extra client can be told the session is full. ENet leaves any connection beyond the limit waiting until it times out
- `HostLink._send_away` uses `peer_disconnect_later`, because a disconnect makes `ENetMultiplayerPeer` drop what the client has not read, and the message saying why would go with it
- `GameHost.client_dropped` is how a load reaches `HostLink`, as `GameHost` knows nothing of peers
- A client's connection ends in `ClientLink.closed` with the reason. ENet takes about 30 seconds to give up on an address that does not answer
- `scripts/main.gd` holds the link in a local variable while polling it, because its `closed` handler clears the field in the middle of that call

## Turn Cycle

`simulation/turn_cycle.gd` owns the turn rules, and only it adds to Next Turn.

- `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed
- Every Actor has a `Controller` in `ActorTag.controller`, so it goes when the Actor does. A new Actor has `ComputerControl`; `GameWorld.assign_slot` gives a character `PlayerControl`
- `Controller.action` is the action waiting or under way. `PlayerControl` is a queue of one, and `ComputerControl` asks `choose` when it holds none
- Players and NPCs both go through `_take_turn`: ask the controller, check `can_apply`, pay `action.cost`, then `ActionContext.perform`. The action stays while `step` returns true, so it runs again next turn
- A player's action that cannot happen is cancelled and costs nothing; `ComputerControl.next_action` turns an NPC's into a `WaitAction`, so the cycle has no check for players. `FEWEST_TURNS` keeps an NPC's turn at one or more, so Next Turn always rises
- `set_action` reads `cost` first. An action that costs 0 runs there, whatever the player owes, and leaves `Controller.action` alone. A ready player with nothing waiting also gets `ready`, as `send_action` cleared it on their client
- The cycle checks twice: before any time passes, and again just before paying, because an Actor that acted first on this tick may have defeated the target. Both end in `_cancel_action`
- `ComputerControl.choose` is the NPC's whole decision. `EnemyBehavior.action_for` answers it for a character with an Enemy to fight or chase, else it waits. Each choice walks the map's Actors, distance first, as that rules out most of them for the least
- A chase is one `MoveAction` chosen afresh each turn, so it goes through the same rules as a player's step. `ComputerControl.last_seen` is the only chase state: a `Place`, so it says which map, and null when not chasing. It is not saved, as controllers are not
- An NPC's turn cost, debug build, 4 generated maps with 20 enemies on each: about 11 ms a turn when spread out, about 32 ms and at worst 46 ms when all 80 crowd round the players. One map's worth is about a quarter of that. 60 on each map in a crowd takes about 200 ms, and only a crowd pays this: `Pathfinding.step_towards` runs for each chaser, and one boxed in searches to its limit
- An `AttackAction` holds its target, so `can_apply` must still answer for a target that moved, changed maps or left the world
- `PlayerDeath.wake` clears `Controller.action` from outside the cycle. So `_take_turn`, which holds the action in a local, compares it with `Controller.action` before running it, and `wake` tells `ready` itself, as a death on a pass that moved no time reaches no `_tell_ready`
- The lists of a pass are made before it, so `_take_turn` starts by asking `works(ActorTag.NAME)`: an Actor defeated earlier in the pass is nowhere, and does not act
- Next Turn is a float, because `10,000 / SPD` is not always a whole number; a value under `READY_SNAP_TICKS` counts as 0, so rounding errors cannot split Actors ready on the same tick
- A cancelled action leaves a ready player ready, and they are told, so a key held against the map edge resends its step every frame; for a remote client the round trip limits that to one step each way
- A map is active while a player on it needs time; `_active_maps` is worked out afresh each pass. Only Actors on active maps count down or act
- NPCs act on the maps where time just moved as well as those active now, so one ready when its map stops, or when the player leaves, still takes its turn
- `advance` keeps what is left in seconds, not ticks, because the rate is the mean SPD of players on active maps and can change between passes
- `WorldClock` counts `ticks`, so the calendar is arithmetic on one number. Only `advance` moves it, once for each pass, however many maps are active
- `advance` stops each pass at the next scheduled effect, so one runs on its exact tick. `_run_due_effects` runs before `_act_ready`, so an effect sees Actors before they act
- A scheduled effect is plain data (`at`, `kind`, `data`), so it can be saved; `kind` names a Callable in `WorldClock._effects`. `WeeklyCycle` schedules the next week, so the schedule is never empty and `next_due_tick` needs no check
- `_take_turn` raises `ActorTag.TURN_STARTED` after paying and before `perform`, and checks again afterwards, as the turn's start can defeat the Actor or take away what its action needs. An event on any Actor costs about 10 microseconds

## Maps

- `GameWorld` owns every object by id, wherever it is, and every map. `place` adds a new object, `add` one that starts nowhere, `add_loaded` one from a save
- An object has one `Place`, which never changes: on a map, in a container, or nowhere (holding `returns_to`). Its `location` is the `Location.Kind` that decides which tags work
- `GameWorld.move` is the only way to change a place. A place that cannot be stops at `move`'s one `assert`, before anything has changed, so its checks return a text instead of asserting
- `GameObject.map_id`, `tile` and `location` read `place` and fail on writing. `tile` also fails on an object on no map, so a rule cannot read a stale tile
- Only `move` keeps the indexes, by calling `GameMap.arrive`, `depart` and `shift`, and `GameObject.contents`. A test checks that no other script writes a `place`; a test of one rule may set it on an object in no world
- `GameMap.objects` is in arrival order and `objects_at` returns a copy, so a caller can move what it walks; a search asks `has_objects_at` first, to skip that copy. `GameMap.actors` is in id order, read only: `move` and `GameWorld.gain_tag` and `lose_tag` refresh it through `GameMap.refresh_actor`
- Floors, edges and slots are data only so far. An object on an edge is listed on its tile. Nothing yet decides what a slot number means or stops two objects sharing one
- `GameWorld.remove` takes an object out of the world and fails if it still holds objects, as nothing says where they go
- A defeated object is gone, except a player: `DefeatRules.defeat` hands them to `PlayerDeath.wake`, which keeps them in the world and sends them to their start tile. A dead NPC waiting to respawn will be nowhere, not removed
- `MapExits.send_to` is the one way a rule sends an object to a tile, on its map or another, and it tells clients. `world.move` alone tells no one
- `NewGame.MAP_BIOMES` lists a new game's maps, so map ids in content data can be checked
- `GameWorld.next_map_id` gives out map ids, and a save keeps it, so ids can have gaps and none is used again
- `GameMap.terrain` is one `Terrain.Ground` byte per tile, row by row. Those numbers are in saves, as hexadecimal text, and in snapshots, so a number never changes meaning. Nothing changes a ground in play yet, so no result tells clients of one
- `WildMapGeneration.fill` runs once per map, after content has placed its objects, so it can keep them reachable: no tile within `OPEN_RADIUS` of the center is touched, nor a straight line from the center to each object. That needs no check of the finished map. Trees and rocks are ordinary objects from content data, and water is ground
- `NewGame.from_content` gives open ground, so a test that walks does not depend on a seed. Tests build worlds and content from the fixture folder `tests/fixtures/content/` through `TestContent` (`TestContent.use_in` gives it to a real scene's `content`), never from `data/content/`, except the tests that check the shipped files. A change to the content format must be copied to the fixture `NewGame.generated` is what `scripts/main.gd` plays, so a test of the real scene is on generated maps: it must stay within `OPEN_RADIUS` of the center, on what content placed, or set up its own tiles
- A generated world costs about 50 ms to make. With about 900 objects on two maps, a Forest snapshot is about 88 KB and a save about 210 KB, which is what Hardening steps 12 and 14 are for
- An exit is an object with the `MapExitTag` mechanic tag, whose values name a map and a tile. `MoveAction` asks `MapExits.exit_at` about the tile it steps to

## Tags

- `TagDefinition` is what a tag declares, shared by every object that has it. `TagDefinition.from_data` is the only way to make one: every key is required, and tags in code and in content data pass the same checks
- `ObjectTag` is one object's copy of a tag. A mechanic tag is one class in `tags/`, with a `static var DEFINITION` and its own typed state. A content tag, such as a species, is a plain `ObjectTag`, so it needs no code
- Tags are composed and never inherit from each other, so any combination stays possible
- `TagCatalog` knows every tag and belongs to the world. `give` adds required tags: from the same list if it has them, otherwise with no values, and a tag that cannot go without a value fails
- `GameObject.add_tag` and `remove_tag` are the checked low-level steps, with no hooks, for creating and loading: requirements present, exclusive group free, and nothing else requires the tag going. A rule in play calls `GameWorld.gain_tag` or `lose_tag`: they run `on_added` or `on_removed`, then `on_tags_changed` on every tag left (`HealthTag` clamps HP to Max HP), then refresh the map's Actor list. They tell no one, so the rule calls `ActionContext.tell_changed` after. Adding a tag the object has does nothing
- A mechanic tag declares its values once, as a static `VALUES` `ValueShape` (`rules/value_shape.gd`): each key's kind and limits (a problem reads "<owner>'s <key> must be ..."), and whether it is in content data, in saves only, or optional in content. `TagCatalog` checks content entries and saves from it, and `from_values` reads with it, so checking and parsing cannot disagree. Client messages and requests declare a `SHAPE` the same way. A check that needs the game (a group or map exists) is an `accepting` Callable on the field. A tag's values have one shape for content data and saves: `from_values` reads what `to_values` writes. JSON gives every number as a float, so `from_values` turns them back. Godot writes a float exactly but parses it up to a few 1e-12 away, far below `READY_SNAP_TICKS`
- `ObjectBuilder` calls `on_created` once every tag is on a new object, so tag order in an entry does not matter. Loading a save does not go through it: `TagCatalog.restore` adds saved tags in saved order and brings nothing along
- A property is anything a tag gives its object: name, sprite, interactions, attribute levels. `PropertyCatalog` states each one's merge rule, and `Properties` works out the result from the working tags, reading each through `ObjectTag.gives` and `property_value`, which a tag overrides when its value depends on its own state
- [Provisional] `PropertyCatalog.WORN_PROPERTIES`, Protection and Dodge, also read the working tags of `GameObject.equipped`; others do not, or a worn object's name would clash with its wearer's
- `GameObject.works` is whether a tag works where the object is now. Rules ask this; `has_tag` is only for what an object owns
- `told_to_clients` is how a tag adds to the object's snapshot, so `GameObject` knows no tag by name

### Interactions

- A click action names its button, tile and the object the client had in focus. The client says what the player clicked; `ClickAction` decides what that does. An object no longer on the tile means the click does nothing and costs nothing
- A tag lists what it offers in its `interactions` property, so it merges like any other property and stops when the tag stops working. What "The player" contributes is in `InteractionCatalog.PLAYER_INTERACTIONS`
- `InteractionCatalog.listed` says what each button has for a client to show. `in_menu` is `is_active` unless an interaction says otherwise, as Attack does for an object with Health that is no Enemy
- `is_active` is the ranking row's condition and decides which interaction a click chooses
- An interaction that continues over turns returns an `Action` from `continuing_action`, and `ClickAction` hands over to it for good. `WalkInteraction` always does; `AttackInteraction` does for a target out of reach, so the tooltip still says Attack there
- `WalkAction` keeps its path and only calls `Pathfinding.path_towards` when it has none or the next tile is blocked, as `TurnCycle` calls `can_apply` every frame. An empty path means it cannot get nearer, so the action is cancelled and costs nothing
- `Pathfinding.path_towards` is a breadth-first search, as every step costs one turn, and a player's walk uses it. An NPC uses `step_towards`, an A* search with a limit, which never takes an exit. `MoveAction.can_enter` is the one rule for who may stand on a tile: map edge, ground, `ObstacleTag` and enemy characters. Its worst case is a click that searches the whole map: about 30 ms on a generated Forest in a debug build, once per click or block
- `AttackRules.strike` is the one attack: `AttackInteraction`, `AttackAction` and `AutoCombatAction` all end there, and `in_reach` and `is_opponent` are the conditions they share
- `AutoCombatAction` decides in `can_apply`, keeping the step it found for `step`, and `step` always continues. So every way of being over ends in `TurnCycle`'s cancel, which costs nothing, as the requirements want. It searches with `step_towards`, and `can_apply` runs every frame while the player pays for a turn
- `Sight.covers` is the one test of a sight range. `EnemyBehavior` calls it directly, reading the range once, as it asks about every Actor
- `Stats.skill`, `dodge`, `protection` and `armor_skill` read 0 until their systems exist; each is the one function that system changes

### Events

- `ActionContext` lives for one action. Rules tell clients with `tell` and raise events with `raise`. `GameHost.join` and `leave` make one too
- `raise` must be given a `source`, null when nothing caused the event, so it cannot be forgotten. A tag passes the source on
- `run` takes events first in, first out, until none are left, then one last step, and goes back to events if that step raised any. So an event raised during another waits its turn
- An event's hearers are the object's working tags that list it in `reacts_to`, in the order the tags were added, then the listeners subscribed to it on the world, in the order they subscribed
- An event has two stages. Every hearer first gets `before_event`, and may call `GameEvent.cancel`: that ends it there, and no one reacts. Then `GameEvent.take_effect` closes that stage, so a late `cancel` fails, and every hearer gets `react`
- `ObjectTag` and a subscriber are both an `EventListener`, so `_dispatch` has one list of hearers. Every hearer overrides `react`: one that does not fails, so a tag that lists an event only to stop it has a `react` that does nothing
- `GameWorld.subscribe` is done by code, so it is not saved; a `WorldSystem` lists its events in `heard_events` and `add_system` subscribes it, so a loaded world's systems hear them too
- `run_last` holds a step until no event is left, and that is how removal runs: `HealthTag` reacts to `defeated` by asking for `DefeatRules.defeat`, so every tag and subscriber hears `defeated`, and anything raised while they do runs, with the object on its tile. What it tells clients comes before `removed`
- `raise_once` queues an event unless this context raised it on that object and no one stopped it. `HealthTag` raises `defeated` with it each time a blow leaves HP at 0, so two blows in one action defeat once, and after a stopped defeat the next blow tries again. A hit for 0 raises nothing
- Nothing here needs an action: `raise` and `run` work on any `ActionContext`, and only `perform` knows of an `Action`

### Lifetime

Every tag declares its lifetime and what happens when it is added again, so the data shape is fixed. The user decided the rest waits for the first status effect that needs it: temporary tags, resetting and stacking stop at `TagDefinition.data_problems`, and no rule removes a tag yet, though `GameWorld.lose_tag` can.

## Content Data

- `godot-final-project/data/content/` holds it. Every file there must be JSON, and all of them are read as one, in file name order. A file holds what belongs together: `slime.json` is everything the enemy is, so a new enemy is a new file and no code
- A file holds any of the sections in `ContentSections`, and none else; a section a file leaves out is empty. Each `ContentSection` names its key, how its items read in problems, its shape check (`ContentShapeChecks`) and whether the merged content holds it by id. The four so far:

| Key | Holds |
| --- | --- |
| `tags` | Tag declarations, in the shape `TagDefinition.DATA_TYPES` states |
| `objects` | Content entries: an `id` and `tags`, each with `tag`, `properties` and `values` |
| `new_game` | What a new game places: an `entry`, a `map` id and an `offset` from that map's center, as `[x, y]` |
| `retired_ids` | Ids that are gone. Removing a tag or object means adding its id here, and it is never used again |

- Ids are a field and not a JSON key, because the parser keeps only the last of two equal keys and a repeated id would vanish
- `ContentFile.load_folder` runs `ContentChecks` and returns one Dictionary with `objects` by id, so a test can hand `ObjectBuilder` and `NewGame.from_content` changed content
- A check returns problems and does not stop, so whoever edits content sees all of them at once. `scripts/main.gd` asks `ContentFile.problems` first; bad content shows a dialog, logs the list and closes the game with exit code 1. `load_folder` also asserts on it
- The checks run in stages, each relying on the one before, and any problem ends the load: `ContentShapeChecks`, `ContentIdChecks`, `ContentTagChecks`, `ContentEntryChecks`
- An entry is checked as `TagCatalog.give` will make it, so required tags count
- A content tag takes no values. A mechanic tag takes the keys of its `VALUES` that are not saved-only; Health's HP is saved-only because creating an object fills it, and a value there would be silently lost
- `TagDefinition.data_problems` and `Location.problems` are what `from_data` and `parse` assert on, so code and content share one set of rules
- Off-map placements stop at `GameWorld.move`, as checks do not know the map size. `NewGame.PLAYER_ENTRY` stops at `ObjectBuilder.build`
- `GameWorld.builder` keeps the content's `ObjectBuilder`, because a player can join after the world is made; a loaded world gets it from content data too

## Saving

- `WorldSave.to_data` turns a world into plain data and `from_data` turns it back. `SaveFolder` is the only thing that touches files: JSON at `user://saves/save_<number>.json`, written to a `.tmp` file and renamed over the old save, so a crash while writing keeps the old one. `scripts/main.gd` connects them to the Pause Menu
- A save holds source values only. Merged properties and totals such as Max HP are calculated again after loading
- `objects` is one flat list, each object with its place, so an object in a container or nowhere saves like any other. Each map's objects come in arrival order and those on no map follow. A load makes every object first and then moves each to its place, as a place can name a container later in the list
- Queued actions are not saved, and nothing of `TurnCycle` is: Next Turn lives on `ActorTag`, and `to_values` leaves out `controller`

- `WorldSave.to_data` shows the shape. `rng` and `world_seed` are text, as they are 64-bit and a JSON number is not exact that high; the seed is set first, as setting it resets the state. `next_object_id` is saved so a defeated object's id is never used again. `saved_at` is `YYYY-MM-DD HH:MM:SS`, so dates sort as text
- `systems` holds each `WorldSystem`'s `to_data` under its `save_key`
- An object's `tags` is an array, because add order decides event order
- `properties` is only what this copy has on top of the declaration, `ObjectTag.own_properties`. What a tag declares always comes from content data, so a balance change reaches existing saves. A save names tags, so a tag gone from content data makes the save fail its checks
- `values` is `to_values`, checked against the tag's `VALUES` with saved-only keys required

### Versioning

- `WorldSave.VERSION` goes up by one whenever the shape above changes, or a tag's `to_values` does
- Only that exact number loads, and nothing upgrades an old save yet
- The version is checked first, as the rest of another version's save can have any shape

### Loading

- `WorldSave.problems` returns everything wrong with a save, as content checks do. A slot's character must be on a map or nowhere and coming back to one, as `join` puts it there. An object must pass the same listing and working checks as a content entry
- A bad save is a problem with a file, not with the code, so `scripts/main.gd` asks `problems` first, logs it with `push_error`, and shows it in the Save List. The running game is left alone. `from_data` asserts on the same checks, so nothing skips them
- `GameHost.load_world` swaps the world and makes a new `TurnCycle`, which is what stops the old cycle. Every client but the host's own is forgotten and goes out through `client_dropped`, and every character but slot 1's goes off the map until someone joins
- `GameHost._init` takes the same characters off the maps, so a host can start from a loaded world. A character saved nowhere stays so, except the host's, which comes back

## Where Things Go

| Adding | Goes in |
| --- | --- |
| A rule, formula or piece of game state | `simulation/`, with a test first |
| A new map in a new game | `NewGame.MAP_BIOMES`; a new biome also needs a `WildMapGeneration.BIOMES` row |
| A new ground | `Terrain.Ground`, with the next unused number, and a `MapView.GROUND_TILES` row |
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
| A named thing such as a species or item | A file in `godot-final-project/data/content/` (see Content Data) |
| A new kind of content | A `ContentSection` row in `ContentSections`, its item shape check in `ContentShapeChecks`, and a stage in `ContentChecks` for what its items mean |
| A test | `tests/`, as `<name>_test.gd`, mirroring the script's name |

## State

Store each source value and calculate totals when they are needed. A total built from several tags, such as species plus class values or stat bonuses, is never stored, so adding or removing a tag cannot leave it out of date.

## Failures

There are no fallbacks. A missing value, an impossible state or a bad argument stops with `assert` and a message that names the problem. Code never substitutes a default to keep going.

A failed `assert` ends only its own function when no debugger is attached, and the caller carries on with `null`, which then fails too. So a test with `assert_error` calls the function that holds the `assert`, or the second error fails the test.

An `assert` is compiled out of a release build (the `assert` entry in the GDScript reference). So it is only for mistakes in the code. What comes from outside the code has a check that returns problems, and the code acts on those: content (`ContentFile.problems`), saves (`WorldSave.problems`), client input (`ActionChecks.problems`) and a full session (`GameHost.has_free_slot`).

## Exports

`godot-final-project/export_presets.cfg` has a Linux preset. `include_filter` holds `data/content/*.json`, because an export otherwise leaves out what Godot does not import as a resource and the game would find no content. `--export-pack` needs no export templates, and `godot --main-pack` runs what it wrote. A release build needs export templates, which the development machine does not have, so release-only behaviour cannot be checked there.

## Randomness

`GameWorld.world_seed` is what map generation starts from, and it is apart from the random numbers of play, so play cannot change what is generated. `GameWorld.rng` is the one source of random numbers for play. Rules take it as an argument and never use the global random functions, so a test can fix the seed. A new `RandomNumberGenerator` starts on an unpredictable seed, so a test that compares two must set both.

## Code Style

- Functions are separated by two blank lines; `tools/check_spacing.py` checks this

## Tests

- Tests use gdUnit4; run them with `godot-final-project/run_tests.sh`, which also runs the requirement audit
- `./run_tests.sh -c` keeps going after a failure; without it, gdUnit stops at the first failing test in a suite, so the summary hides the rest
- Never run two test runs at once: they overlap and fail the real-scene click tests
- After adding a new `class_name`, run `godot --headless --editor --quit --path godot-final-project` so tests can find it
- Tests build worlds and content from `tests/fixtures/content/` through `TestContent`, so the real content files do not matter to them. Tests take `world.start_map().objects[1]` as the enemy because `slime.json` sorts ahead of `trail.json` in that fixture, and they count what is on map 1, so a placement there changes those counts
- `NewGame.from_content` gives open ground, but the game plays a `generated` map, so a test of the real scene runs on a random map. Enemies chase, so a test that lets time pass near one uses `TestActions.remove_npcs` or a controller of its own
- Bad content opens a real dialog through zenity and the game waits on it, even with `--headless`, so a script testing bad content has to close the dialog or it hangs
- A test that clicks pushes its own `InputEventMouseButton` into the viewport: the gdUnit runner's mouse scales positions by the headless window
- `tests/test_events.gd` has `Hearing`, a tag, and `Subscriber`, which write down what they hear and can stop events
- `tests/test_actions.gd` has `hears`, and `Scripted` and `Trying`, which set up what no game action does yet: a higher cost, more steps, or an NPC that acts
- A test of the tooltip calls `TagHover.show_tile`: only the real mouse moves `hovered_tile`
- A test of a key read as an event pushes its own `InputEventKey` too: the runner's key press reaches the scene twice. Keys read by polling are not affected
- A test of a real connection opens a port of its own, and closes it in `after_test` so the next test can open it. Both ends run in the test's process
- gdUnit reads every property of an object it prints, and `tile` fails on an object on no map. So a test of such an object checks with `assert_bool(list.has(object))`, not `not_contains`
- A test of the real scene calls `start_game(false)` first, as the scene opens on the Title Screen
- A test for a requirement changes only when that requirement changes

## Tracking

Implementation is tracked by requirement heading, not by line, so requirements need no IDs: tracking about 2,000 lines one by one is not worth it.

- A test file cites each heading it checks, under its top comment: `# Covers: Requirements/Arithmetic#curve`
- A test file that checks no requirement has no citation
- Slice Status in `Documentation/Agent Task List.md` gives each heading the current slice needs a status and says what is missing
- Status is Done, Partial or Not started
- Done means the whole heading can be played in the real game, not only that a test passes
- Code that passes its tests but is not used in play yet is Partial
- Renaming a requirement heading means updating its citations and status row
- `tools/audit_requirements.py` fails on a citation or status row that names a missing heading, a Done without a test, a Partial that does not say what is missing, and a Not started that a test cites; `--headings` lists every heading and its tests, `--open` lists every open item
- The audit cannot see whether something is playable or whether a test checks every rule under a heading; the Missing column records that
