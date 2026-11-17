# ARCHITECTURE

Holds: how the code is divided, the rules it must follow, how data moves while it runs, and where new code goes. Never holds: setup, configuration, API reference, test details, history or plans.

## Structure

Three layers in `godot-final-project/scripts/`, each talking only to the one next to it. In single-player the host and the client run in one process, joined directly; a client on another machine joins over ENet.

```mermaid
flowchart LR
    subgraph HostProcess[Host window]
        Main[main.gd]
        Host[GameHost]
        Turns[TurnCycle]
        World[GameWorld]
        Rules[simulation rules, tags, actions]
        Saves[(Save files)]
        Content[(data/content JSON)]
        HLink[HostLink]
        OwnClient[GameClient]
        OwnView[view]
    end
    subgraph ClientProcess[Joining window]
        CLink[ClientLink]
        RClient[GameClient]
        RView[view]
    end
    OwnView --> OwnClient
    OwnClient <--> Host
    Host --> Turns --> Rules --> World
    Host <--> HLink
    HLink <-->|ENet| CLink
    CLink <--> RClient
    RView --> RClient
    World --> Saves
    Content --> World
    Main --> Host
```

| Part | Owns | Must not | May depend on |
| --- | --- | --- | --- |
| `simulation/` | The game's rules and state: maps, objects, turns, combat, content reading, saving | Use nodes, draw, read input or play sounds | Nothing outside `simulation/` |
| `network/` | `GameHost` and `GameClient`, and `HostLink`, `ClientLink`, `RemoteClient` for a real connection: carries player actions to the host and results to clients | Decide rules | `simulation/` |
| `view/` | Drawing what the client was told, and turning input into actions | Change simulation state or read it directly | `GameClient` only |
| `scripts/main.gd` | Opening the Title Screen, starting or joining a game and connecting the layers; `scenes/main.tscn` is the main scene | Hold rules | All three layers |
| `godot-final-project/data/content/` | Named things such as species and items, as JSON | Hold code | Read by `simulation/content/` |

Inside `simulation/`: `tags/` holds the tag engine and one class per mechanic tag, `rules/` holds rules and formulas with no state of their own, `actions/` one class per action type, `controllers/` what supplies an Actor's actions, `interactions/` one class per interaction, `requests/` what a client can ask the host, `content/` reads and checks content data and turns it into objects, and `save/` turns a world into a save and back.

## Design

Rules every part must follow.

- One owner per system: each system has one owner for its rules and state, and one place to change them. Systems meet through objects, tags, stats and events, never through each other's internals, so removing or breaking one affects only what uses it, a rule can be tested on its own, and a wrong result traces back to one tag, formula or system
- Host owns the simulation: only `GameHost` owns a `GameWorld`, new or loaded, and the rules in `simulation/` decide what happens. This holds in single-player too, which is a host with no remote clients
- Clients are not trusted: a client sends actions and never changes state itself, an action names no actor because the host knows which client sent it, and a message is checked before it becomes an `Action`
- Clients hold only what they were told: `GameClient` holds what the host told it and the view draws from that. The host's own player is an ordinary client of its own host, so single-player and multiplayer take one path
- Every result has an `Audience`: none reaches a client by default, so nothing leaks to a client that should not know it
- One result type for object values: a value clients know about an object reaches them through `ActionContext.tell_changed`, never a new result type, so a new value needs no new message
- A request spends no time: it asks the host something and changes nothing, so it goes past `TurnCycle`. Anything that changes state is an action
- Same messages either way: the host's own client is connected directly, in one process; `HostLink` and `ClientLink` carry the same messages over ENet, so `GameHost` and `GameClient` work the same either way
- State: store each source value and calculate totals when they are needed. A total built from several tags, such as species plus class values or stat bonuses, is never stored, so adding or removing a tag cannot leave it out of date
- Failures: there are no fallbacks. A missing value, an impossible state or a bad argument stops with `assert` and a message that names the problem. Code never substitutes a default to keep going
- Asserts are for code mistakes: an `assert` is compiled out of a release build. What comes from outside the code has a check that returns problems, and the code acts on those: content (`ContentFile.problems`), saves (`WorldSave.problems`), client input (`ActionChecks.problems`) and a full session (`GameHost.has_free_slot`)
- Randomness: `GameWorld.world_seed` is what map generation starts from, so play cannot change what is generated. `GameWorld.rng` is the one source of random numbers for play: rules take it as an argument and never use the global random functions, so a test can fix the seed
- Maps and saves keep numbers stable: `Terrain.Ground` numbers are in saves and snapshots, so a number never changes meaning
- Every Actor has a `Controller`: players and NPCs take one path through the turn cycle

### Design principles

Requirements say what the game does; these principles say what shape a new system takes so it fits the game. When two conflict, the one listed first wins.

#### Everything Is an Object with Tags

The rules are in [[Requirements/Objects]]; this is how to design with them.

- What an object is and does comes from its tags: check for the tag that gives a behaviour, never what kind of thing an object is (`if object is Merchant`)
- A feature is a property or condition any object can meet (Affinity thresholds), never a kind of thing that lacks it (bosses can't be recruited)
- Kinds such as merchant or boss are only examples of tag combinations: no table of feature flags per kind, no new base class or new sort of thing
- Any combination of tags must be possible, even one no gameplay produces, such as an NPC that is an armor piece when worn; the flexibility is for gameplay, not only for development
- A player is a controller, not a kind of thing: players and NPCs follow the same rules, and any exception is stated in the requirements (NPCs suffer no penalty for dying)
- A new feature is a new tag, or a sub-tag that requires an existing tag and plugs into it (General Merchant requires Dialogue and adds a Store option)
- Maps are not objects: they keep their own mechanics

#### Integrated Systems

- A new system connects to what already exists; a system that connects to nothing is a design problem
- Systems act on the same objects, tags, stats, tiles and turns, never on a private version of their own
- Shared rules stay shared: Humiliation, Starvation and Fatigue are separate systems, but all lower attributes through [[Requirements/Arithmetic#Percentage Modifiers]]
- Connection is what the player feels, not a reason to couple the code; how the code stays modular is under Structure

## Data flow

A player action, from input to the screen:

```mermaid
sequenceDiagram
    participant M as main.gd
    participant V as view
    participant C as GameClient
    participant L as HostLink and ClientLink
    participant H as GameHost
    participant T as TurnCycle
    participant X as ActionContext
    V->>C: send_action(Dictionary)
    C->>L: action (a remote client only)
    L->>H: action_sent
    H->>H: ActionChecks.problems
    H->>T: set_action(ActionCatalog.make)
    loop every frame
        M->>H: advance(seconds)
        H->>T: advance
        T->>X: Controller action runs, events raised
        X-->>H: results, each with an Audience
    end
    H-->>C: receive_result
    C-->>V: signals such as object_moved
```

1. The view turns input into a plain Dictionary and gives it to `GameClient.send_action`
2. For a client on another machine, `ClientLink` sends it and `HostLink` hands it to `GameHost` as that client's `RemoteClient`
3. `GameHost` checks it with `ActionChecks.problems`, builds an `Action` with `ActionCatalog.make` and gives it to the client's player through `TurnCycle.set_action`
4. `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed; `TurnCycle` runs each ready Actor's `Controller`, and the action runs on an `ActionContext`, which raises events and collects results
5. `GameHost` tells each result to the clients in its `Audience`
6. `GameClient.receive_result` updates what it holds and emits a signal, and the view redraws

A request, from a client to the host:

1. The view calls `GameClient.ask` or `send_request` with a Dictionary
2. `GameHost` checks it with `RequestCatalog.problems` and answers with `RequestCatalog.answer`, past `TurnCycle`
3. `GameClient.receive_reply` gives the answer to the caller

Joining and loading:

1. A new game builds a `GameWorld` from content data through `NewGame`; a loaded game builds it with `WorldSave` from a save found by `SaveFolder`
2. `GameHost.join` gives a client its player and its map snapshot; the view then shows the client

## Systems

### Host and client

- Owner: `GameHost`, `GameClient`, `HostLink`, `ClientLink`, `RemoteClient`
- Rules: the host and client rules under Design
- Detail: message and request shapes in [[API]]

### Turn Cycle

- Owner: `simulation/turn_cycle.gd`; only it adds to Next Turn
- Rules: `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed. Every Actor has a `Controller` on `ActorTag.controller`: `PlayerControl` for a player, `ComputerControl` for an NPC
- Frame budget: debug build, 4 maps of 60 waiting NPCs take about 26 ms a turn, over the 16.6 ms frame budget, as each ready Actor is its own pass over all Actors
- Crowding limit: with 20 enemies on each of 4 generated maps, about 11 ms a turn spread out, about 32 ms and at worst 46 ms when all 80 crowd round the players. 60 on each map in a crowd takes about 200 ms, as `Pathfinding.step_towards` runs for each chaser and one boxed in searches to its limit
- Detail: [[Requirements/Turn Rules]], [[Requirements/Time]] and the top comment of `TurnCycle`

### Maps

- Owner: `GameWorld`, which owns every object by id, wherever it is, and every map
- Rules: an object has one `Place`, which never changes: on a map, in a container, or nowhere. `GameWorld.move` is the only way to change a place, so the maps' indexes always agree with it. `MapExits.send_to` is the one way a rule sends an object to a tile and tells clients; `GameWorld.move` alone tells no one
- Detail: [[Requirements/World]], [[Requirements/Objects#Location]]

### Tags

- Owner: `simulation/tags/` and `TagCatalog`
- Rules: a mechanic tag is one class; a content tag, such as a species, is a plain `ObjectTag` and needs no code. Tags are composed and never inherit from each other, so any combination stays possible. `GameObject.add_tag` and `remove_tag` are for creating and loading, with no hooks; a rule in play calls `GameWorld.gain_tag` or `lose_tag`, then tells clients. Rules ask `GameObject.works`, whether a tag works where the object is now; `has_tag` is only for what an object owns. A tag's values are declared once as a `ValueShape`, which both checks and reads them, for content, saves and client messages alike
- Detail: [[Requirements/Objects]]

### Events

- Owner: `ActionContext`
- Rules: events run first in, first out, and every `raise` names its source. An event has two stages: every hearer gets `before_event` and may call `GameEvent.cancel`, then every hearer gets `react`. Hearers are the object's working tags that list the event in `reacts_to`, then the world's subscribers. A step that must wait until no event is left, such as removing a defeated object, goes in `ActionContext.run_last`
- Detail: top comments of `GameEvent` and `EventListener`

### Content Data

- Owner: `simulation/content/`
- Rules: `godot-final-project/data/content/` holds it as JSON, all files read as one in file name order. A file holds what belongs together: `slime.json` is everything that enemy is, so a new enemy is a new file and no code. The sections a file can hold are in `ContentSections`. An id that is gone goes in `retired_ids` and is never used again. Content checks return every problem at once instead of stopping at the first, and bad content stops the game with a dialog
- Detail: [[Requirements/Objects#Content Entries]]

### Saving

- Owner: `SaveFolder` is the only thing that touches save files; `WorldSave` turns a world into plain data and back
- Rules: a save holds source values only; totals such as Max HP are calculated again after loading. A change to the save's shape, or to a tag's `to_values`, raises `WorldSave.VERSION`
- Detail: [[Requirements/Save and Load]]

## Extending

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

Checklist for a new system:

1. Which tags does it add or extend, and what does each tag declare?
2. Does it work on any object with those tags, whatever else that object is?
3. Which existing systems does it connect to, and through what?
4. Does it still work with up to 4 players on different maps?
5. Can it be tested and debugged on its own?
