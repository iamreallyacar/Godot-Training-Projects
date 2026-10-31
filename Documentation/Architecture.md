# Architecture

This covers what the First Slice (the framework) needs. Later systems add to it when they are built.

## Layers

Three layers, in `godot-final-project/scripts/`. Each only talks to the one next to it.

| Layer | Folder | Job | Must not |
| :--- | :--- | :--- | :--- |
| Simulation | `simulation/` | The game's rules and state: maps, objects, turns, combat | Use nodes, draw, read input or play sounds |
| Network | `network/` | Carries player actions to the host and results to clients | Decide rules |
| View | `view/` | Draws what the client was told and turns input into actions | Change simulation state or read it directly |

`scripts/main.gd` starts a game and connects the layers. `scenes/main.tscn` is the main scene.

Inside `simulation/`: `tags/` holds the tag engine and one class per mechanic tag, `rules/` holds rules and formulas with no state of their own, `actions/` holds one class per action type, `interactions/` holds one class per interaction, and `content/` turns content data into objects. `simulation/new_game.gd` builds the world a new game starts in, and `simulation/action_context.gd` carries one action's results and events.

## Host and Client

Every feature follows these rules, including in single-player, which is a host with no remote clients.

- Only `GameHost` owns the simulation, a `GameWorld`; it passes actions in and sends results out, and the rules in `simulation/` decide what happens
- A client sends actions to the host and never changes state itself
- Actions and results are plain Dictionaries with a `type`, so they can go over a real connection later; `GameWorld.apply_action` hands an action to its class in `actions/` with an `ActionContext`, runs the events it raised and returns its results; an action that does nothing returns none
- `view/player_input.gd` turns held keys into actions and `view/click_input.gd` turns clicks into actions; the client's `action_sent` signal carries them, so the client holds no reference to the host
- The host gives an action to `TurnCycle`, which runs it when the player's turn comes; a `ready` result tells a client its player can act again
- `GameClient` holds only what it was told; the view draws from that
- The host's own player is an ordinary client of its own host

The two are connected directly for now. A real network connection replaces that link, not the host or the client.

## Turn Cycle

`simulation/turn_cycle.gd` owns the rules in `Requirements/Turn Rules.md`, and only it adds to Next Turn.

- `scripts/main.gd` calls `GameHost.advance` every frame with the real time that passed
- `GameWorld.can_apply` says whether an action would do anything; the cycle cancels one that would not, then pays the cost before `GameWorld.apply_action` runs
- Next Turn is a float, because `10,000 / SPD` is not always a whole number; a value under `READY_SNAP_TICKS` counts as 0, so rounding errors cannot split Actors ready on the same tick
- A cancelled action leaves a ready player ready, and they are told, so a key held against the map edge resends its step every frame; a real connection will want that limited
- An NPC's turn is a wait until NPC behaviour exists
- The cycle assumes one map; several active maps come with the First Slice

## Tags

`Requirements/Objects.md` holds the rules; this is how the code carries them out.

- `TagDefinition` is what a tag declares, shared by every object that has it. `TagDefinition.from_data` is the only way to make one: every key is required, and tags in code and in content data pass the same checks
- `ObjectTag` is one object's copy of a tag. A mechanic tag is one class in `tags/`, with a `static var DEFINITION` and its own typed state. A content tag, such as a species, is a plain `ObjectTag`, so it needs no code
- Tags are composed and never inherit from each other, so any combination stays possible
- `TagCatalog` knows every tag and belongs to the world. A new mechanic tag is added to its `_init`. `TagCatalog.give` adds required tags; a required tag comes from the same list if that has it, otherwise it is made with no values, and a tag that cannot go without a value fails
- `GameObject.add_tag` is the checked low-level step: requirements present, exclusive group free
- A tag's values have one shape for content data and saves: `from_values` reads what `to_values` writes. JSON gives every number as a float, so `from_values` turns them back. A float comes back from JSON up to about 1e-12 away, far below `READY_SNAP_TICKS`
- `ObjectBuilder` calls `on_created` once every tag is on a new object, so tag order in an entry does not matter. Loading a save must not go through it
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

Every tag declares its lifetime and what happens when it is added again, so the data shape is fixed. The user decided on 2026-10-31 that the rest waits for the first status effect that needs it: temporary tags, resetting and stacking stop at `TagDefinition._check`, and nothing removes a tag yet.

## Where Things Go

| Adding | Goes in |
| :--- | :--- |
| A rule, formula or piece of game state | `simulation/`, with a test first |
| A shared formula from `Requirements/Arithmetic.md` | `simulation/rules/arithmetic.gd` |
| A new mechanic tag | One class in `simulation/tags/`, added to `TagCatalog._init` |
| A new property | `PropertyCatalog`, with its merge rule |
| A new interaction | One class in `simulation/interactions/`, added to `InteractionCatalog`, named in the `interactions` property of the tag that contributes it |
| A new kind of action or result | A class in `simulation/actions/`, `GameWorld`, then `GameClient.receive_result` |
| A new event | A `StringName` constant on the tag that owns it, listed in `reacts_to` by each tag that hears it; raise it on an `ActionContext` |
| Something new players need to be told | The host's results, then `GameClient`, then the view |
| Something drawn on screen | `view/` |
| A named thing such as a species or item | `godot-final-project/data/content/`; `placeholder.json` holds what the slice uses, and load checks come with the content data step |
| A test | `tests/`, as `<name>_test.gd`, mirroring the script's name |

## State

Store each source value and calculate totals when they are needed. A total built from several tags, such as species plus class values or stat bonuses, is never stored, so adding or removing a tag cannot leave it out of date.

## Failures

There are no fallbacks. A missing value, an impossible state or a bad argument stops with `assert` and a message that names the problem. Code never substitutes a default to keep going.

A failed `assert` ends only its own function when no debugger is attached, and the caller carries on with `null`, which then fails too. So a test with `assert_error` calls the function that holds the `assert`, or the second error fails the test.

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
