# Agent Task List

## Current Phase: First Slice (Framework)

The user closed the requirements phase on 2026-10-31. Building comes first now; the working rules are under Current Phase in `CLAUDE.md`.

## Next Session

The First Slice's done condition is met. Two real game processes connect over ENet, one ticking Let Others Join and the other pressing Join Game, and on two maps each finds a Slime from content data and defeats it; the host saves and loads, the client returns to the Title Screen, joins again and sees the same state. The save and the load were also proved from an exported pack. The user has not played it yet. Next: the Hardening Slice, in its order: steps 1 to 3, 6 and 8 are built. World systems (step 4) comes next, then the remaining steps in order. On 2026-11-01, after step 8, the first-slice flow ran again in two real processes and held: host and client on two maps, a Slime defeated on each, saved, loaded and rejoined. The user chose on 2026-11-01 to do all of it before the Second Slice.

## First Slice

The user reorganized the slices on 2026-10-31: the First Slice is now only what every later feature builds on, so the architecture is settled before content systems exist. Each piece is built with one minimal real user, so no piece is designed in the abstract.

Membership rule: an item belongs here only if it fixes a data shape or a flow of control that every later feature touches and that costs much more to add later. Everything else goes to the Second Slice.

Already built: everything below. The First Slice is done.

- The full tag engine (`Requirements/Objects.md`): properties, merge rules, required tags, lifetime, stacking, location rules and the events tags react to. Its user: the player's attack and the defeat of the enemy
- Several active maps in `TurnCycle`, and a second map with one exit to it (`Requirements/Turn Rules.md`, When Time Moves)
- More than one player in the host. Its user: a second client in the same process
- Content data loading with its checks, with the enemy defined entirely in content data
- Saving and loading with versioning, thin: the players, the enemy and the maps (`Requirements/Save and Load.md`)
- A real network connection carrying the second player (`Requirements/Multiplayer.md`): thin ENet link
- A minimal enemy: it stands still, can be hit by the player's attack using the real hit and damage formulas (`Requirements/Hit Rules.md`, `Requirements/Arithmetic.md`), and leaves the map when defeated

Done when two clients on two maps can find an enemy loaded from content data, hit it until it is defeated, save, reload, and see the same state, with tests passing.

Not in the slice: pathfinding, enemy movement, sight and attacks, player death, settlements, inventory, equipment, crafting, quests, NPC recruitment, the world map and any UI beyond what the above needs.

## Hardening Slice

From the architecture evaluation of 2026-11-01. It makes the First Slice framework fit the planned game, and adds no player-facing content. It starts now; the Second Slice waits for it. In build order, as each step relies on those before it. Numbers in brackets are the evaluation's impact rank.

1. Built. Object ownership and place (3): `GameWorld` owns every object by id, each has one `Place` (map, floor, tile and edge, inside a container, or nowhere), `world.move` is the only way to change it, and saves hold a flat object list. `Properties` also reads the tags of equipped objects, for Protection and Dodge
2. Built. Spatial index (5): a tile index and an Actor list per map, and a cheaper `TurnCycle` pass. Per frame on 4 maps of 300 objects and 20 waiting NPCs: 18.6 ms before, 4.3 ms after. `objects_at` across a map of 1,500 objects: 282 ms before, 1.4 ms after. 4 maps of 60 waiting NPCs still take about 26 ms: the cost now follows Actors and turns taken, whatever the fixed objects, as each ready Actor is its own pass over all Actors
3. Built. Action lifecycle (1): an `Action` class and `ActionCatalog` with `problems`, `can_apply`, `cost` and `step`, replacing the `match` blocks; `TurnCycle` charges what an action costs and keeps one that continues; 0-turn actions skip the queue; a `Controller` on each `ActorTag`, so NPCs take the same path, and an NPC defeated earlier in a pass does not act. Multi-turn costs and continuing actions have test users only, until the Second Slice. On the same machine the NPC path adds under 1% to the bench: 4.66 and 29.3 ms a frame against 4.62 and 29.2 with the old NPC turn. 4 maps of 60 NPCs stay over the 16.6 ms budget, as each ready Actor is its own pass over all Actors
4. World systems (7): a `WorldSystem` interface with its own save and checks; `Relations` becomes world state
5. Clock and scheduled effects (2): a saved `WorldClock` and schedule, the turn loop stops at the next scheduled event, a context for effects outside actions, and a `turn_started` event
6. Built. Events across objects (6): a `GameEvent` carries its source, an `EventListener` on `GameWorld.subscribe` hears an event by name from any object, `before_event` can cancel it before it takes effect, and `ActionContext.run_last` removes a defeated object after every event. Subscribers and stopping an event have test users only, until step 4 and the Second Slice
7. Tag lifecycle (8): `on_added`, `on_removed`, a per-copy `property_value`, and a tags-changed hook that clamps current values and refreshes `GameMap`'s Actor list, which only `GameWorld.move` updates so far. Lifetime rules still wait for the first status effect
8. Built. Per-player delivery (4): every result names an `Audience`, settled when it is told; one generic `object_changed` built for each viewer from `told_to_clients`; any object can change maps, and an object a rule makes reaches clients through `added`; a request and reply channel, whose first user is the tooltip's interaction list. `Audience.everyone` and objects made by rules have test users only
9. Tag value shapes (9): each tag declares its values once; parsing and checks come from that, and actions share it
10. Open content kinds (10): a registry of content sections in place of the four fixed lists
11. Terrain and map identity (11): a terrain layer in maps and saves, `next_map_id`, and a world seed apart from the gameplay RNG
12. Save safety and size (12): write to a temp file and rename, a save per map with a small header, and a Save List that reads only headers
13. Content entry on objects (13): objects save their entry id, and `build` takes options such as level and RNG
14. Lighter snapshots and a handshake (14): tag names only in snapshots, and a version and content hash check on joining
15. Smaller fixes (15): `MapView` on `TileMapLayer` and sprite nodes, slot rules moved from `GameHost` to `simulation/`, and a stop that works in release builds
16. Tests and remote pacing (16): a fixture content folder for tests, and the client sends its next step early

Done when every step above is built with tests passing, `Documentation/Architecture.md` matches, and the First Slice's done condition still holds in the real game.

## Second Slice

Everything the old First Slice planned that the First Slice does not complete. It starts when the Hardening Slice is done and is built on the framework.

- Mouse pathfinding as an action that continues over the player's turns
- The enemy chasing and attacking: sight, enemy behaviour and the enemy's attacks
- Player death: a defeated player wakes up at a fixed spot with full HP
- The 50 x 50 map with the remaining placeholder content the fight needs
- The remaining gaps in Slice Status rows marked 2

Done when the user can launch the game, walk up to the enemy by mouse or WASD, fight it and win or die, with tests passing.

Give this slice its own check against Slice Status when it starts.

## Slice Status

Update this with every change; the rules are under Tracking in `Documentation/Architecture.md`. Status covers the whole heading, so a heading the slice only needs part of stays Partial.

| Slice and item    | Requirement                                                   | Status      | Missing                                                                                            |
| :---------------- | :------------------------------------------------------------ | :---------- | :------------------------------------------------------------------------------------------------- |
| 1 · Tag engine    | [[Requirements/Objects#Tags]]                                 | Partial | Only Actor, Attributes, Health and Character are mechanic tags; no stat modifiers beyond properties; subscribers, stopping an event and an event's source have test users only |
| 1 · Tag engine    | [[Requirements/Objects#Lifetime]]                             | Partial | Declared only: temporary tags fail until a status effect needs them, and nothing removes a tag |
| 1 · Tag engine    | [[Requirements/Objects#Adding a Tag Again]]                   | Partial | Only "nothing" works; resetting and stacking fail until a status effect needs them |
| 1 · Tag engine    | [[Requirements/Objects#Combining Tags]]                       | Partial | Only name, sprite, interactions, Max HP flat value and attributes are in play; no rule swaps a tag in an exclusive group |
| 1 · Tag engine    | [[Requirements/Objects#Location]]                             | Partial | Only standing can happen in play, as nothing puts an object in a container; generated order lacks Placeable and Item; no location rules beyond Actor |
| 1 · Tag engine    | [[Requirements/Objects#Sprite]]                               | Partial     | The player sprite is 32 x 48, not 48 x 48                                                          |
| 1 · Attacks       | [[Requirements/Objects#Click Resolution]]                     | Partial     | Only Attack and Wait exist; no Walk or right-click interactions, no content overrides, no middle-click menu, though the tooltip lists what it would hold |
| 1 · Attacks       | [[Requirements/Controls#Mouse Buttons]]                       | Partial     | No middle click or context menu; the tooltip for a tile with no object is not built                |
| 1 · Tag engine    | [[Requirements/Characters#Characters]]                        | Partial     | Character requires only Actor, Health and Attributes; no class, tool belt or Karma                 |
| 1 · Tag engine    | [[Requirements/Stats#Stats]]                                  | Partial     | Only HP; no max value clamp                                                                        |
| 1 · Tag engine    | [[Requirements/Stats#Stat Tags]]                              | Partial     | Only Health and Attributes; exp and Potential are not built                                        |
| 1 · Tag engine    | [[Requirements/Stats#Attributes]]                             | Partial     | Only Max HP; no percentage modifiers; Max HP clamp is not built                                    |
| 1 · Attacks       | [[Requirements/Teams#Groups]]                                 | Partial     | Only player groups and Default Hostile are in play; no parties                                     |
| 1 · Players       | [[Requirements/Teams#Display]]                                | Partial     | Only the tooltip's name is coloured; no names in the world or Info Hub                             |
| 1 · Attacks       | [[Requirements/Teams#Relations]]                              | Partial     | Default relations only; relations do not change yet                                                |
| 1 · Attacks       | [[Requirements/Teams#Tiles]]                                  | Partial     | A player cannot step onto an enemy; the rest needs NPCs that move                                  |
| 1 · Walking       | [[Requirements/Controls#Focus]]                               | Partial     | Order on a tile is by relation only; no interaction rank or arrival ties, no scroll; the tooltip is a fixed box |
| 1 · Content data  | [[Requirements/Objects#Content Entries]]                      | Partial | No generated Markdown tables |
| 1 · Content data  | [[Requirements/Species#Base Stats]]                           | Partial | Only Human and Slime are content data; no Max Stamina or Max Carry Weight flat values |
| 1 · Maps          | [[Requirements/World#Map Properties]]                         | Partial     | Danger rating; only the Field and Forest biomes, with no terrain                                   |
| 1 · Maps          | [[Requirements/World#Map Sizes]]                              | Partial     | Only wild maps exist                                                                               |
| 1 · Maps          | [[Requirements/World#Entering and Leaving Maps]]              | Partial     | No world map, so no entering by E or the enter icon, no walking off the edge and no party members; one exit tile between two maps stands in; an NPC can take one, but only a test has one do so |
| 1 · Turn system   | [[Requirements/Turn Rules#Next Turn]]                         | Partial     | Computer control only waits, so an NPC never acts in play                                          |
| 1 · Turn system   | [[Requirements/Turn Rules#When Time Moves]]                   | Partial     | No clock or Hold; of the cycle stops, only loading a save is built                                 |
| 1 · Turn system   | [[Requirements/Turn Rules#Pacing]]                            | Partial     | No sleep fast-forward; animations do not exist                                                     |
| 1 · Turn system   | [[Requirements/Turn Rules#Who Acts]]                          | Done        |                                                                                                    |
| 1 · Turn system   | [[Requirements/Turn Rules#What a Turn Costs]]                 | Partial     | Computer control only waits; no multi-turn or 0-turn action exists in play; no world map, drops or pickups |
| 1 · Players       | [[Requirements/Turn Rules#Multiplayer and Defeat]]            | Partial     | Only a defeated NPC exists                                                                         |
| 1 · Network       | [[Requirements/Multiplayer#Joining]]                          | Done        |                                                                                                    |
| 1 · Players       | [[Requirements/Multiplayer#Character Slots]]                  | Partial     | No slot picking or character creation; a client takes the lowest free slot                         |
| 1 · Players       | [[Requirements/Multiplayer#Shared World]]                     | Partial     | No parties, and no clock to share                                                                  |
| 1 · Network       | [[Requirements/Multiplayer#Host Controls]]                    | Partial     | No gameplay settings; no warning before quitting, returning to the title or loading while clients are connected |
| 1 · Network       | [[Requirements/User Interface#Title Screen]]                  | Partial     | Only New Game, Let Others Join, Address and Join Game; New Game starts at once as no Character Creation exists, and nothing leads back to it from the host's game |
| 1 · Save and load | [[Requirements/Save and Load#Saving]]                         | Partial     | A game takes its number on its first save, as nothing creates a game; no Delete, so "not reused" has nothing to do. Autosave and Leaving are not built |
| 1 · Save and load | [[Requirements/Save and Load#Save Contents]]                  | Partial     | No clock, items or inventories exist to save                                                       |
| 1 · Save and load | [[Requirements/Save and Load#Loading]]                        | Partial     | No Resume or Load Game on the Title Screen, and no slot picking when clients reconnect; no warning before loading |
| 1 · Save and load | [[Requirements/User Interface#Pause Menu]]                    | Partial     | Only Resume, Save Game and Load Game, the last two in the host's window; no Pause Button on the Game Screen |
| 1 · Save and load | [[Requirements/User Interface#Save List]]                     | Partial     | Entries show only the name and date; no details on the side and no Delete                          |
| 1 · Attacks       | [[Requirements/Auto Combat#Single Attacks]]                   | Partial     | No attack preferences, so reach is always 1 tile; out of range does nothing until pathfinding; no middle-click Attack |
| 1 · Attacks       | [[Requirements/Hit Rules#Hit Check]]                          | Partial     | Barehanded melee only; skills and Dodge read 0                                                     |
| 1 · Attacks       | [[Requirements/Hit Rules#Damage Check]]                       | Partial     | Barehanded only                                                                                    |
| 1 · Attacks       | [[Requirements/Hit Rules#Protection Reduction]]               | Partial     | Protection and Armor Skill read 0                                                                  |
| 1 · Attacks       | [[Requirements/Arithmetic#curve]]                             | Partial     | Clamp to the integer range                                                                         |
| 1 · Attacks       | [[Requirements/Arithmetic#rnd]]                               | Done        |                                                                                                    |
| 1 · Attacks       | [[Requirements/Arithmetic#roll]]                              | Done        |                                                                                                    |
| 1 · Attacks       | [[Requirements/Arithmetic#Percentage Modifiers]]              | Not started | Build when the slice first needs a percentage modifier                                             |
| 1 · Death         | [[Requirements/Death#Terminology]]                            | Partial     | No challenge duels                                                                                 |
| 1 · Death         | [[Requirements/Death#Defeat and Drops]]                       | Partial     | Every defeated object is gone for good; no respawns, drops or loot tables; nothing stops a defeat in play |
| 1 · Walking       | [[Requirements/Controls#Controls]]                            | Partial     | No H hold                                                                                          |
| 2 · Walking       | [[Requirements/Controls#Pathfinding]]                         | Not started |                                                                                                    |
| 2 · Turn system   | [[Requirements/Turn Rules#Player Actions Over Several Turns]] | Partial     | The cycle runs actions that continue, but only tests use it: every action in play is one step until pathfinding and auto attacks |
| 2 · Enemy         | [[Requirements/NPC AI#Sight]]                                 | Not started |                                                                                                    |
| 2 · Enemy         | [[Requirements/NPC AI#Enemy Behavior]]                        | Not started |                                                                                                    |
| 2 · Death         | [[Requirements/Death#Player Death]]                           | Not started |                                                                                                    |

## Agent Task

1. Keep `Documentation/Architecture.md` current as the slice grows.
	- Decided: merged values are calculated, not saved.
2. Build the First Slice, test first, using gdUnit4 (`godot-final-project/run_tests.sh`).
	- Progress is in Slice Status above; rows marked 1 are this slice.
	- Order, because each step builds on the one before: the tag engine with the player's attack and the enemy's defeat as its user; content data with the enemy defined in it; more than one player in the host; several maps in `TurnCycle` and the exit to the second one; saving and loading; the real network connection.
	- Put content the slice uses into content data as it is needed, not the whole catalog at once.
	- Deferred to the step they belong to, so they are not lost:
		- Real network connection: client input is checked at the host and never reaches an `assert`, including a fifth client at `GameHost.free_slot`; a disconnect takes the character off the map and frees its slot for picking, and such a character must still be saved, as `WorldSave` holds only what is on a map and stops on a slot's character that is not; only the host's window offers Save Game and Load Game; `GameHost.load_world` keeps clients connected, which a real connection replaces with returning them to the Title Screen; find out whether `assert` survives export builds, as `ContentFile.load_folder` stops bad content with one; `data/content/*.json` must be included in exports.
		- First stat that can drop: the Max HP clamp in `Requirements/Stats.md`.
		- First status effect: Lifetime in `Architecture.md`.
3. Build the Hardening Slice, in its order.
4. After the Hardening Slice works, build the Second Slice.
5. After the Second Slice works, ask the user which system to build next.

## Backlog

None of this blocks building. Pick an item up only when the system it belongs to is being built, or when the user asks.

- Open items in `Questions.md`, and the `[Provisional]` items, which the user confirms or replaces after playing them
- "Not defined yet" markers in the requirements
- Trading: its skill category and Needs column in the Skill Catalog
- Enemy groupings: the user will rethink them, including the Wanders and starting group cells of the NPC presets in `NPC AI.md`
- Replace the four 32 x 32 placeholder icons and the 32 x 48 character sprite in `Asset List.md` with 48 x 48 placeholders
- Move the remaining tables marked "content, to be moved to content data" into JSON when their systems are built; delete them from the requirement file only once they are in their new home
- Rethink the weekly reset: world map steps advance the clock by 3 hours, so a week (56 steps) passes quickly, and the user expects the weekly cycle in `Requirements/Time.md` has to change
- Research game design planning for the user, if they ask
