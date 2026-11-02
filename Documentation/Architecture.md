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

Inside `simulation/`: `tags/` holds the tag engine and one class per mechanic tag, `rules/` holds rules and formulas with no state of their own, `actions/` holds one class per action type, `controllers/` holds what supplies an Actor's actions, `interactions/` holds one class per interaction, `requests/` holds what a client can ask the host, `content/` reads and checks content data and turns it into objects, and `save/` turns a world into a save and back. `simulation/game_map.gd` is one map, `simulation/place.gd` is where one object is, `simulation/audience.gd` is who hears a result, `simulation/new_game.gd` builds the world a new game starts in, `simulation/action_context.gd` carries one action's results and events, `simulation/game_event.gd` is one event and `simulation/event_listener.gd` is what hears one.

## Host and Client

Every feature follows these rules, including in single-player, which is a host with no remote clients.

- Only `GameHost` owns the simulation, a `GameWorld` it is given, new or loaded; it passes actions in and sends results out, and the rules in `simulation/` decide what happens
- A client sends actions to the host and never changes state itself; an action names no actor, because the host knows which client sent it
- `GameHost.join` gives a client the character in the lowest slot no client plays, making one if the slot is empty, and tells clients on its map with `ActionContext.tell_added`
- `GameHost.leave` moves a character to `Place.nowhere`, holding the place it left as `returns_to`, and its slot stays. `join` moves it back there. `GameWorld.players()` still lists it, and `players_on_maps()` is what `TurnCycle` counts
- `GameWorld` holds the character slots. `NewGame.add_player` makes a character and `GameWorld.assign_slot` moves it to that player's group. `GameWorld.players()` is in slot order, and `is_player` and `slot_of` answer without walking them
- What a client is told about an object depends on who looks: `GameWorld.object_snapshot` adds `seen_as`, a `Relations.Seen`, and `is_player` to `GameObject.snapshot`
- `ActionContext.tell` takes a result and its `Audience`, which the result holds as `audience`. Every result has one, so none can reach a client by default. `GameHost._tell_result` sends it to the clients whose character `Audience.includes`, without the `audience` key, and knows nothing else about results
- An `Audience` is `everyone`, or a list of characters: `on_map`, `player` or `players`. Those who can see an object and a party will be new functions that make such a list. `everyone` has test users only
- A list is settled when the result is told. Results go out after the whole batch has run, so asking at that moment would be wrong: a client hears each result if its character was there when it happened, and in order, so what it holds always fits the next result
- What depends on the viewer is built when told, as one result for each viewer: `tell_added` and `tell_changed` loop over `GameWorld.players_on`, each with `Audience.player`. The object may be gone by the time clients hear
- `object_changed` is the one result for an object's values. A rule that changes one calls `ActionContext.tell_changed`, and the result's `fields` are all of `GameObject.told_fields`, which is every working tag's `told_to_clients`, with `seen_as` and `is_player` for that viewer. It sends the whole set, not a difference, as nothing keeps what each client was last told, and a rule cannot miss a value it changed by way of another, as Max HP changes with END. `GameClient` merges `fields` and emits `object_changed`, which is all the view needs. `TagHover` reads the entry each frame
- Client messages and results are plain Dictionaries with a `type`, so they go over a real connection as they are. A message is checked by `ActionChecks`, then `ActionCatalog.make` turns it into an `Action`, so nothing past `GameHost._on_action_sent` handles a message
- A request is how a client asks the host something, apart from actions: it spends no time and changes nothing, so it goes past `TurnCycle`. `GameClient.ask` numbers it and keeps what runs on the reply, `GameHost._on_request_sent` drops what fails `RequestCatalog.problems`, and `RequestCatalog.answer` gives the reply, with the same number, to `GameClient.receive_reply`. A bad request gets no reply. Its first user is `TagHover`, which asks `InteractionsRequest` what each mouse button would do, once for each tile, focus and player tile
- `Action` is the base class of one thing an Actor is doing. `can_apply` says whether it would do anything, `cost` what its next step costs, and `step` does that step and returns whether it continues. A kind a client can send adds a static `problems` and `from_message`, and is named in `ActionCatalog`. An action is an object, so one that continues can hold where it has got to. An action is not saved
- `ActionContext.perform` does one step, runs the events it raised and stamps the results. `step` is only ever called after `can_apply`, so only `TurnCycle` runs an action
- `view/player_input.gd` turns held keys into actions and `view/click_input.gd` turns clicks into actions; the client's `action_sent` signal carries them, so the client holds no reference to the host
- The host gives an action to `TurnCycle`, which runs it when the player's turn comes; a `ready` result tells a client its player can act again
- `ready` has one player as its audience
- Any object can change maps. `MapExits.take` tells players left on the old map `removed` and those on the new one `added`, so `GameHost` has no part in it. A player also gets `changed_map`, which `GameClient` reads as a new map: its snapshot is taken when they arrive, so later results in the batch still fit it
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
- Messages are in `LinkMessage`: a Dictionary with a `kind`. The host says player, map, result, reply or closed. A peer says action or request, holding what it carries under a key of that name, so the two cannot be mistaken for each other
- A peer can send anything. Objects are never decoded, `HostLink` drops what fails `LinkMessage.problem`, `GameHost._on_action_sent` drops what fails `ActionChecks`, which asks each action class for its `problems`, and `_on_request_sent` drops what fails `RequestCatalog.problems`. Those drops log with `push_error` and the client stays connected
- The port's limit is `GameWorld.MAX_PLAYERS`, one above the 3 clients a session can have, so one extra client can be told the session is full. ENet leaves any connection beyond the limit waiting until it times out
- `HostLink._send_away` uses `peer_disconnect_later`, because a disconnect makes `ENetMultiplayerPeer` drop what the client has not read, and the message saying why would go with it
- `GameHost.client_dropped` is how a load reaches `HostLink`, as `GameHost` knows nothing of peers
- A client's connection ends in `ClientLink.closed` with the reason, for a message from the host, the host going away or no answer. ENet takes about 30 seconds to give up on an address that does not answer
- `scripts/main.gd` holds the link in a local variable while polling it, because its `closed` handler clears the field in the middle of that call

## Turn Cycle

`simulation/turn_cycle.gd` owns the rules in `Requirements/Turn Rules.md`, and only it adds to Next Turn.

- `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed
- Every Actor has a `Controller` in `ActorTag.controller`, which supplies its next action. It lives with the Actor, so it goes when the Actor does. A new Actor has `ComputerControl`, and `GameWorld.assign_slot` gives a character `PlayerControl`
- `Controller.action` is the action waiting or under way. Both kinds keep it there: `PlayerControl` is the queue of one, and `ComputerControl` asks `choose` when it holds none. `choose` is the one function NPC behaviour changes
- Players and NPCs both go through `_take_turn`: ask the controller, check `can_apply`, pay `action.cost`, then `ActionContext.perform`. The action stays in the controller while `step` returns true, so it runs again on the next turn. `set_action` replacing it is the only other way it changes, apart from a cancel or `drop_action`
- A player's action that cannot happen is cancelled and costs nothing. `ComputerControl.next_action` turns an NPC's into a `WaitAction` instead, so that difference is in the controller and the cycle has no check for players. `FEWEST_TURNS` keeps an NPC's turn at one turn or more, so Next Turn always rises
- `set_action` reads `cost` first. An action that costs 0 runs there, whatever the player owes, and leaves `Controller.action` alone, so `set_action` returns what clients are told. A ready player with nothing waiting also gets `ready`, as `send_action` cleared it on their client
- The cycle checks twice: before any time passes, and again just before paying, because an Actor that acted first on this tick may have defeated the target. Both end in `_cancel_action`
- The lists of a pass are made before it, so `_take_turn` starts by asking `works(ActorTag.NAME)`: an Actor defeated earlier in the pass is nowhere, and does not act
- Next Turn is a float, because `10,000 / SPD` is not always a whole number; a value under `READY_SNAP_TICKS` counts as 0, so rounding errors cannot split Actors ready on the same tick
- A cancelled action leaves a ready player ready, and they are told, so a key held against the map edge resends its step every frame; for a remote client the round trip limits that to one step each way
- `ComputerControl.choose` returns a wait until NPC behaviour exists
- A map is active while a player on it needs time; `_active_maps` is worked out afresh each pass. Only Actors on active maps count down or act
- NPCs act on the maps where time just moved as well as those active now, so one ready when its map stops, or when the player leaves, still takes its turn
- `advance` keeps what is left in seconds, not ticks, because the rate is the mean SPD of players on active maps and can change between passes
- `WorldClock` counts `ticks` from the start of the first year, so the calendar is arithmetic on one number. Only `advance` moves it, one `WorldClock.advance` for each pass, so it moves once however many maps are active
- `advance` also stops each pass at the next scheduled effect, so one runs on its exact tick. `WorldClock.advance` lands exactly on that tick, past any rounding. `_run_due_effects` runs before `_act_ready`, each effect with its own `ActionContext`, which is what an effect outside an action uses. Only `_act_ready` runs Actors, so an effect sees them before they act
- A scheduled effect is an entry of `at`, `kind` and `data`, so it can be saved; `kind` names a Callable in `WorldClock._effects`. `WeeklyCycle` is the first, and it schedules the next week, so the schedule is never empty and `next_due_tick` needs no check
- `_take_turn` raises `ActorTag.TURN_STARTED` on the Actor after paying and before `perform`, and checks again afterwards, as the turn's start can defeat the Actor or take away what its action needs. An event on any Actor costs about 10 microseconds
- `actors_on` joins each map's `actors()`, which `GameMap` keeps in id order, so it needs no sort and never looks at an object with no turns

## Maps

- `GameWorld` owns every object by id, wherever it is, and every map. `object_with_id` is a direct lookup. `GameWorld.place` adds a new object in the location generation gives it; `add` adds one that starts nowhere, and `add_loaded` is for a save
- An object has one `Place`, in `GameObject.place`, and a `Place` never changes. It is one of three kinds, and its `location` is the `Location.Kind` that decides which tags work:

| Kind | Made with | Holds |
| :--- | :--- | :--- |
| On a map | `Place.on_map` | `map_id`, `tile`, `floor_number`, `edge`; `location` is one of `Location.ON_A_TILE` |
| In a container | `Place.in_container` | `container_id`, the object it is in, and `slot`; `location` is one of `Location.IN_A_CONTAINER` |
| Nowhere | `Place.nowhere` | `returns_to`, the place it comes back to, or null if nothing says; `location` is `UNPLACED` |

- `GameWorld.move` is the only way to change a place. `Place.at_tile` makes the place of a step and `Place.on_map(map, tile, object.location)` that of a change of map. A place that cannot be stops at `move`'s one `assert`, before anything has changed, so its checks return a text instead of asserting
- `GameObject.map_id`, `tile` and `location` read `place` and fail on writing. `tile` also fails on an object on no map, so a rule cannot read a stale tile. `map_id` is `GameObject.NO_MAP` for such an object
- Only `move` keeps the indexes, by calling `GameMap.arrive`, `depart` and `shift`, and `GameObject.contents`. A test checks that no other script writes a `place`; a test of one rule may set it on an object in no world
- `GameMap.objects` is in arrival order, and a step keeps that. `GameMap.objects_at` reads a tile index, by tile and floor, and returns a copy, so a caller can move what it walks. `GameMap.actors` is the objects whose Actor tag works there, in id order. It is read only: `location` can change it through `move`, but a tag added to an object already on a map would not, so whatever first adds one must refresh the list
- Floors, edges and slots are data only so far. An object on an edge is listed on its tile. Nothing yet decides what a slot number means or stops two objects sharing one
- `GameWorld.remove` takes an object out of the world and fails if it still holds objects, as nothing says where they go
- A defeated object is gone. A dead NPC waiting to respawn will be nowhere, not removed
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
- [Provisional] The properties in `PropertyCatalog.WORN_PROPERTIES`, Protection and Dodge, also read the working tags of `GameObject.equipped`. All others do not, or a worn object's name would clash with its wearer's. `Stats.protection` and `dodge` do not read them yet
- An entry can give a tag its own property values, on top of what the tag declares
- `GameObject.works` is whether a tag works where the object is now. Rules ask this; `has_tag` is only for what an object owns
- `told_to_clients` is how a tag adds to the object's snapshot, so `GameObject` knows no tag by name

### Interactions

`Requirements/Objects.md`, Click Resolution holds the rules; this is how the code carries them out.

- A click action names its button, its tile and the object the client had in focus, 0 for none. The client says what the player clicked; `ClickAction` decides what that does. An object no longer on the tile means the click does nothing and costs nothing
- A tag lists what it offers in its `interactions` property, so it merges like any other property and stops when the tag stops working. What "The player" contributes is in `InteractionCatalog.PLAYER_INTERACTIONS`
- `Interaction` is the base class, and each one is a class in `interactions/` with its button and its rank from the ranking tables. A new one is added to `InteractionCatalog`
- `InteractionCatalog.listed` says what each button has for a client to show: what left and right click perform, and for middle click everything offered that neither performs and whose `in_menu` holds. `in_menu` is `is_active` unless an interaction says otherwise, as Attack does for an object with Health that is no Enemy
- `Click.read` turns what a client named into a `Click`, for a click and for a question about one, with `Click.NO_BUTTON` for the latter. It is null if the object has left the tile
- `is_active` is the ranking row's condition and decides which interaction a click chooses
- An interaction that continues over turns returns an `Action` from `continuing_action`, and `ClickAction` hands over to it for good. `WalkInteraction` always does; `AttackInteraction` does for a target out of reach, so the tooltip still says Attack there
- `WalkAction` keeps its path and only calls `Pathfinding.path_towards` when it has none or the next tile is blocked, as `TurnCycle` calls `can_apply` every frame. An empty path means it cannot get nearer, so the action is cancelled and costs nothing
- `Pathfinding` is a breadth-first search, as every step costs one turn. `MoveAction.can_enter` is the one rule for who may stand on a tile. Its worst case is a click that searches the whole map: 23 ms on a 50 x 50 map with 300 objects in a debug build, once per click or block
- `Stats.skill`, `dodge`, `protection` and `armor_skill` read 0 until their systems exist; each is the one function that system changes

### Events

- `ActionContext` lives for one action. Rules add what clients are told with `tell`, naming who hears it, and raise events on an object with `raise`. `GameHost.join` and `leave` make one too, so they tell clients the same way
- A `GameEvent` holds its `object`, `name`, `data` and `source`, who caused it. `raise` must be given a source, null when nothing caused the event, so it cannot be forgotten. A tag passes the source on: `AttackInteraction` gives its attacker to `damaged`, and `HealthTag` gives that to `defeated`
- `run` takes events first in, first out, until none are left, then one last step, and goes back to events if that step raised any. So an event raised during another waits its turn
- An event's hearers are the object's working tags that list it in `reacts_to`, in the order the tags were added, then the listeners subscribed to it on the world, in the order they subscribed
- An event has two stages. Every hearer first gets `before_event`, and may call `GameEvent.cancel`: that ends it there, and no one reacts. Then `GameEvent.take_effect` closes that stage, so a late `cancel` fails, and every hearer gets `react`
- `ObjectTag` and a subscriber are both an `EventListener`, so `_dispatch` has one list of hearers. Every hearer overrides `react`: one that does not fails, so a tag that lists an event only to stop it has a `react` that does nothing
- `GameWorld.subscribe` takes an event name and an `EventListener`, which then hears that event from every object. Subscribing is done by code, so it is not saved; a `WorldSystem` lists its events in `heard_events`, and `GameWorld.add_system` subscribes it, so a loaded world's systems hear them too
- `run_last` holds a step until no event is left, and that is how removal runs: `HealthTag` reacts to `defeated` by asking for `DefeatRules.defeat`, so every tag and subscriber hears `defeated`, and anything raised while they do runs, with the object on its tile. What it tells clients comes before `removed`
- `raise_once` queues an event unless this context raised it on that object and no one stopped it. `HealthTag` raises `defeated` with it each time a blow leaves HP at 0, so two blows in one action defeat once, and after a stopped defeat the next blow tries again. A hit for 0 raises nothing
- Nothing here needs an action: `raise` and `run` work on any `ActionContext`, and only `perform` knows of an `Action`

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
- Off-map placements stop at `GameWorld.move`, as checks do not know the map size. `NewGame.PLAYER_ENTRY` stops at `ObjectBuilder.build`
- `GameWorld.builder` keeps the content's `ObjectBuilder`, because a player can join after the world is made

## Saving

`Requirements/Save and Load.md` holds the rules; this is how the code carries them out.

- `WorldSave.to_data` turns a world into plain data and `from_data` turns it back. `SaveFolder` is the only thing that touches files: JSON at `user://saves/save_<number>.json`. `scripts/main.gd` connects them to the Pause Menu
- A save holds source values only. Merged properties and totals such as Max HP are calculated again after loading
- `objects` is one flat list, each object with its place, so an object in a container or nowhere saves like any other. Each map's objects come in arrival order and those on no map follow. A load makes every object first and then moves each to its place, as a place can name a container later in the list
- Queued actions are not saved, and nothing of `TurnCycle` is: Next Turn lives on `ActorTag`, and `to_values` leaves out `controller`

| Key | Holds |
| :--- | :--- |
| `version` | `WorldSave.VERSION` |
| `saved_at` | Local time as `YYYY-MM-DD HH:MM:SS`, so dates sort as text |
| `rng` | `seed` and `state` of `GameWorld.rng`, as text: both are 64-bit, and a JSON number is not exact that high. The seed is set first, as setting it resets the state |
| `next_object_id` | The id the next object gets, so a defeated object's id is never used again |
| `maps` | In id order: `id`, `size` and `biome` |
| `objects` | Every object, as below |
| `slots` | `slot` and `object`, an object id |
| `systems` | Each `WorldSystem`'s `to_data`, under its `save_key`. `relations` holds `changed`, a list of `first`, `second` and `relation`. `clock` holds `ticks` and `schedule`, a list of `at`, `kind` and `data` in the order they are due |

Each object has `id`, `place` and `tags`. `place` is `Place.to_data`, with a `kind` that decides its other keys:

| `kind` | Other keys |
| :--- | :--- |
| `map` | `map`, `floor`, `tile` as `[x, y]`, `edge` as a `Place.EDGE_NAMES` key, `location` as a `Location.NAMES` key |
| `container` | `container`, an object id, `slot` and `location` |
| `nowhere` | `returns_to`, a place or null |

`tags` is an array, because add order decides event order, and an entry has the shape of a content entry's tag: `tag`, `properties` and `values`.

- `properties` is only what this copy has on top of the declaration, `ObjectTag.own_properties`. What a tag declares always comes from content data, so a balance change reaches existing saves. A save names tags, so a tag gone from content data makes the save fail its checks
- `values` is `to_values`. A mechanic tag whose saved values differ from its content values has a `saved_value_problems`, named in `TagCatalog._init`

### Versioning

- `WorldSave.VERSION` goes up by one whenever the shape above changes, or a tag's `to_values` does
- Only that exact number loads, and nothing upgrades an old save. Upgrading can be added ahead of the checks once there are saves worth keeping
- The version is checked first, as the rest of another version's save can have any shape

### Loading

- `WorldSave.problems` returns everything wrong with a save, as content checks do, in `SaveChecks`, `SaveObjectChecks` and `SavePlaceChecks`. A container must be in the save and containers cannot go round in a loop. A slot's character must be on a map or nowhere and coming back to one, as `join` puts it there. An object must also pass `ContentEntryChecks.listing_problems` and `working_problems`, so it has a name and a sprite and no clashing tags
- A bad save is a problem with a file, not with the code, so `scripts/main.gd` asks `problems` first, logs it with `push_error`, and shows it in the Save List. The running game is left alone. `from_data` asserts on the same checks, so nothing skips them
- `GameHost.load_world` swaps the world and makes a new `TurnCycle`, which is what stops the old cycle. Queued actions go with the old world's Actors, as loaded ones start with empty controllers. Every client but the host's own is forgotten and goes out through `client_dropped`, and every character but slot 1's goes off the map until someone joins. The host's client gets its character and map, and `ready` if its Next Turn is 0; a player still paying hears it when they finish
- `GameHost._init` takes the same characters off the maps, so a host can start from a loaded world. A character saved nowhere stays so, except the host's, which comes back
- A loaded world gets its `builder` from content data, as a player can join it later

## Where Things Go

| Adding | Goes in |
| :--- | :--- |
| A rule, formula or piece of game state | `simulation/`, with a test first |
| A new map in a new game | `NewGame.MAP_BIOMES`; the view needs a `BIOME_TILES` row for a new biome |
| A shared formula from `Requirements/Arithmetic.md` | `simulation/rules/arithmetic.gd` |
| A new mechanic tag | One class in `simulation/tags/`, added to `TagCatalog._init`, with `value_problems` if content gives it values |
| A new property | `PropertyCatalog`, with its merge rule |
| New saved state | On an object: a tag's `to_values`, `from_values` and `saved_value_problems`. Belonging to no object: a `WorldSystem`. Either raises `WorldSave.VERSION` |
| A new world system | A class extending `WorldSystem` with `save_key`, `to_data`, `data_problems`, `load_data` and any `heard_events`, a typed variable on `GameWorld`, and `add_system` in `GameWorld._init`. `WorldSave` and `SaveChecks` need no change |
| Something that happens at a time | A static function taking an `ActionContext` and a Dictionary, added to `WorldClock._effects` under a kind, then `clock.schedule_at`. Its data must be plain, as it is saved |
| Something that happens on each of an Actor's turns | A tag that lists `ActorTag.TURN_STARTED` in `reacts_to` |
| A rule that changes a relation | `ActionContext.change_relation`, which tells clients. `Relations.change` alone is for loading |
| A new way to change where an object is | A `Place` passed to `GameWorld.move`, never a new write to `place` |
| A new kind of place data | `Place`, with its `to_data` and `from_data`, and `SavePlaceChecks`; this raises `WorldSave.VERSION` |
| A property equipped objects give their wearer | `PropertyCatalog.WORN_PROPERTIES` |
| A new interaction | One class in `simulation/interactions/`, added to `InteractionCatalog`, named in the `interactions` property of the tag that contributes it |
| A new kind of action | A class in `simulation/actions/` extending `Action`. If a client can send it, a static `problems` and `from_message` and its row in `ActionCatalog`. It says what it costs in `cost` and whether it continues in `step` |
| A new kind of result | The rule that tells it, naming its `Audience`, then `GameClient.receive_result`. A new value on an object is not one: see the next row |
| A value clients know about an object | The tag's `told_to_clients`. The rule that changes it calls `ActionContext.tell_changed`, with no new result type |
| A new group of players to tell | A function in `Audience` that makes the list when the result is told |
| What depends on who is looking | `GameWorld._viewer_fields`, or a result for each viewer as `ActionContext.tell_added` does |
| An object a rule makes in play | `GameWorld.place`, then `ActionContext.tell_added` |
| A question a client asks the host | A class in `simulation/requests/` with `TYPE`, `problems` and `answer`, and its rows in `RequestCatalog`. It spends no time and changes nothing; anything that does is an action |
| Something an NPC decides to do | `ComputerControl.choose` returns its `Action` |
| A new way to supply an Actor's actions | A class in `simulation/controllers/` extending `Controller`, set on `ActorTag.controller` |
| Something the host says that is not a result | `LinkMessage`, `RemoteClient`, then `ClientLink._read` |
| A new event | A `StringName` constant on the tag that owns it, listed in `reacts_to` by each tag that hears it; raise it on an `ActionContext`, with its source |
| A rule that stops an event | `before_event` on a tag that lists it, or on a subscriber, calling `GameEvent.cancel` |
| Something that hears an event from every object | An `EventListener` passed to `GameWorld.subscribe` |
| Something that must wait until every event has run | `ActionContext.run_last` |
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
- Functions are separated by two blank lines; `tools/check_spacing.py` checks this
- Function size, naming and comments follow Coding Standards in `CLAUDE.md`

## Tests

- Tests use gdUnit4; run them with `godot-final-project/run_tests.sh`, which also runs the requirement audit
- Every task runs all tests
- A test that clicks pushes its own `InputEventMouseButton` into the viewport: the gdUnit runner's mouse scales positions by the headless window
- `tests/test_events.gd` has `Hearing`, a tag, and `Subscriber`, each writing down what it hears, set to stop events if a test wants, with `on_event` for a check made while an event happens
- `tests/test_actions.gd` runs a message outside the cycle, `hears` asks whether a character is in a result's audience, and its `Scripted` action and `Trying` control let a test set up what no game action does yet: a higher cost, more steps, or an NPC that acts
- A test of the tooltip calls `TagHover.show_tile`: only the real mouse moves `hovered_tile`
- A test of a key read as an event pushes its own `InputEventKey` too: the runner's key press reaches the scene twice. Keys read by polling are not affected
- A test of a real connection opens a port of its own, and closes it in `after_test` so the next test can open it. Both ends run in the test's process
- gdUnit reads every property of an object it prints, and `tile` fails on an object on no map. So a test of such an object checks with `assert_bool(list.has(object))`, not `not_contains`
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
