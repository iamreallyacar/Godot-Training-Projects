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

## Host and Client

Every feature follows these rules, including in single-player, which is a host with no remote clients.

- Only `GameHost` owns the simulation, a `GameWorld`; it passes actions in and sends results out, and the rules in `simulation/` decide what happens
- A client sends actions to the host and never changes state itself
- Actions and results are plain Dictionaries with a `type`, so they can go over a real connection later; `GameWorld.apply_action` takes an action and returns its results, and an action that does nothing returns none
- `view/player_input.gd` turns held keys into actions; the client's `action_sent` signal carries them, so the client holds no reference to the host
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

## Where Things Go

| Adding | Goes in |
| :--- | :--- |
| A rule, formula or piece of game state | `simulation/`, with a test first |
| A shared formula from `Requirements/Arithmetic.md` | `simulation/arithmetic.gd` |
| A new kind of action or result | `GameWorld.apply_action`, then `GameClient.receive_result` |
| Something new players need to be told | The host's results, then `GameClient`, then the view |
| Something drawn on screen | `view/` |
| A named thing such as a species or item | `godot-final-project/data/content/`, once content data exists |
| A test | `tests/`, as `<name>_test.gd`, mirroring the script's name |

## State

Store each source value and calculate totals when they are needed. A total built from several tags, such as species plus class values or stat bonuses, is never stored, so adding or removing a tag cannot leave it out of date.

## Failures

There are no fallbacks. A missing value, an impossible state or a bad argument stops with `assert` and a message that names the problem. Code never substitutes a default to keep going.

## Randomness

Rules take a `RandomNumberGenerator` as an argument and never use the global random functions. Tests can then fix the seed.

## Code Style

- Every variable, argument and return value has a type; the project treats untyped code as an error
- Each function has a comment above it, except tests, whose names say what they check; functions are separated by two blank lines
- A block of code after a blank line inside a function starts with a comment
- `tools/check_comments.py` and `tools/check_blocks.py` check the last two

## Tests

- Tests use gdUnit4; run them with `godot-final-project/run_tests.sh`, which also runs the requirement audit
- Every task runs all tests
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
