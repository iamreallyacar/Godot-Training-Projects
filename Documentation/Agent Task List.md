# Agent Task List

## Current Phase: Hardening and Second Slice, Alternating

The user closed the requirements phase on 2026-10-31. The working rules are under Current Phase in `CLAUDE.md`. On 2026-11-02 the user chose to alternate between the Hardening Slice, which improves the code, and the Second Slice, which adds features.

## Next Session

- It is the Second Slice's turn. The user picks the feature; player death or enemies chasing and attacking are the suggestions so far
- The next from the Hardening Slice after that is Tag lifecycle (step 7). Build its steps in order, except that Terrain and map identity (step 11) goes before sight in the Second Slice, so sight is not built on maps with no terrain
- NPCs walking will need a faster search than `Pathfinding`, which takes 23 ms in its worst case (`Documentation/Architecture.md`, Interactions)
- The user has not played the game yet, walking included

## First Slice

Done. Two real game processes connect over ENet and on two maps each finds a Slime from content data and defeats it; the host saves and loads, and the client returns to the Title Screen, joins again and sees the same state. The save and the load were also proved from an exported pack. The flow held again on 2026-11-01, after Hardening step 8. The pieces are in `Documentation/Architecture.md`.

## Hardening Slice

From the architecture evaluation of 2026-11-01. It makes the First Slice framework fit the planned game, and adds no player-facing content. It alternates with the Second Slice. In build order, as each step relies on those before it. Numbers in brackets are the evaluation's impact rank. How the built steps work is in `Documentation/Architecture.md`; only what they leave open is kept here.

1. Built. Object ownership and place (3)
2. Built. Spatial index (5). 4 maps of 60 waiting NPCs still take about 26 ms, as each ready Actor is its own pass over all Actors, which is over the 16.6 ms frame budget
3. Built. Action lifecycle (1). Multi-turn costs have test users only, until the Second Slice
4. Built. World systems (7). Changing a relation has test users only, until the Second Slice
5. Built. Clock and scheduled effects (2). `WeeklyCycle` only schedules its next round, the calendar is shown nowhere, and `TURN_STARTED` has test users only, until the Second Slice
6. Built. Events across objects (6). Subscribers and stopping an event have test users only, until the Second Slice
7. Tag lifecycle (8): `on_added`, `on_removed`, a per-copy `property_value`, and a tags-changed hook that clamps current values and refreshes `GameMap`'s Actor list, which only `GameWorld.move` updates so far. Lifetime rules still wait for the first status effect
8. Built. Per-player delivery (4). `Audience.everyone` and objects made by rules have test users only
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

Everything the old First Slice planned that the First Slice does not complete. It alternates with the Hardening Slice and is built on the framework.

- Built. Mouse pathfinding as an action that continues over the player's turns
- The enemy chasing and attacking: sight, enemy behaviour and the enemy's attacks
- Player death: a defeated player wakes up at a fixed spot with full HP
- The 50 x 50 map with the remaining placeholder content the fight needs
- The remaining gaps in Slice Status rows marked 2

Done when the user can launch the game, walk up to the enemy by mouse or WASD, fight it and win or die, with tests passing.

Give this slice its own check against Slice Status when it starts.

## Slice Status

Update this with every change; the rules are under Tracking in `Documentation/Architecture.md`. Status covers the whole heading, so a heading the slice only needs part of stays Partial.

| Slice and item    | Requirement                                                   | Status      | Missing                                                                                                                                                                                         |
| :---------------- | :------------------------------------------------------------ | :---------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1 · Tag engine    | [[Requirements/Objects#Tags]]                                 | Partial     | Only Actor, Attributes, Health and Character are mechanic tags; no stat modifiers beyond properties; subscribers, stopping an event and an event's source have test users only                  |
| 1 · Tag engine    | [[Requirements/Objects#Lifetime]]                             | Partial     | Declared only: temporary tags fail until a status effect needs them, and nothing removes a tag                                                                                                  |
| 1 · Tag engine    | [[Requirements/Objects#Adding a Tag Again]]                   | Partial     | Only "nothing" works; resetting and stacking fail until a status effect needs them                                                                                                              |
| 1 · Tag engine    | [[Requirements/Objects#Combining Tags]]                       | Partial     | Only name, sprite, interactions, Max HP flat value and attributes are in play; no rule swaps a tag in an exclusive group                                                                        |
| 1 · Tag engine    | [[Requirements/Objects#Location]]                             | Partial     | Only standing can happen in play, as nothing puts an object in a container; generated order lacks Placeable and Item; no location rules beyond Actor                                            |
| 1 · Tag engine    | [[Requirements/Objects#Sprite]]                               | Partial     | The player sprite is 32 x 48, not 48 x 48                                                                                                                                                       |
| 1 · Attacks       | [[Requirements/Objects#Click Resolution]]                     | Partial     | Only Attack, Wait and Walk exist; no right-click interactions, no content overrides, no middle-click menu, though the tooltip lists what it would hold |
| 1 · Attacks       | [[Requirements/Controls#Mouse Buttons]]                       | Partial     | No middle click or context menu; the tooltip for a tile with no object is not built                                                                                                             |
| 1 · Tag engine    | [[Requirements/Characters#Characters]]                        | Partial     | Character requires only Actor, Health and Attributes; no class, tool belt or Karma                                                                                                              |
| 1 · Tag engine    | [[Requirements/Stats#Stats]]                                  | Partial     | Only HP; no max value clamp                                                                                                                                                                     |
| 1 · Tag engine    | [[Requirements/Stats#Stat Tags]]                              | Partial     | Only Health and Attributes; exp and Potential are not built                                                                                                                                     |
| 1 · Tag engine    | [[Requirements/Stats#Attributes]]                             | Partial     | Only Max HP; no percentage modifiers; Max HP clamp is not built                                                                                                                                 |
| 1 · Attacks       | [[Requirements/Teams#Groups]]                                 | Partial     | Only player groups and Default Hostile are in play; no parties                                                                                                                                  |
| 1 · Players       | [[Requirements/Teams#Display]]                                | Partial     | Only the tooltip's name is coloured; no names in the world or Info Hub                                                                                                                          |
| 1 · Attacks       | [[Requirements/Teams#Relations]]                              | Partial     | Relations can change and are saved, but nothing in play changes one yet; an individual NPC has no relation of its own |
| 1 · Attacks       | [[Requirements/Teams#Tiles]]                                  | Partial     | A player cannot step onto an enemy; the rest needs NPCs that move                                                                                                                               |
| 1 · Walking       | [[Requirements/Controls#Focus]]                               | Partial     | Order on a tile is by relation only; no interaction rank or arrival ties, no scroll; the tooltip is a fixed box                                                                                 |
| 1 · Content data  | [[Requirements/Objects#Content Entries]]                      | Partial     | No generated Markdown tables                                                                                                                                                                    |
| 1 · Content data  | [[Requirements/Species#Base Stats]]                           | Partial     | Only Human and Slime are content data; no Max Stamina or Max Carry Weight flat values                                                                                                           |
| 1 · Maps          | [[Requirements/World#Map Properties]]                         | Partial     | Danger rating; only the Field and Forest biomes, with no terrain                                                                                                                                |
| 1 · Maps          | [[Requirements/World#Map Sizes]]                              | Partial     | Only wild maps exist                                                                                                                                                                            |
| 1 · Maps          | [[Requirements/World#Entering and Leaving Maps]]              | Partial     | No world map, so no entering by E or the enter icon, no walking off the edge and no party members; one exit tile between two maps stands in; an NPC can take one, but only a test has one do so |
| 1 · Turn system   | [[Requirements/Turn Rules#Next Turn]]                         | Partial     | Computer control only waits, so an NPC never acts in play                                                                                                                                       |
| 1 · Turn system   | [[Requirements/Turn Rules#When Time Moves]]                   | Partial     | No Hold or world map step; of the cycle stops, only loading a save is built |
| 1 · Turn system   | [[Requirements/Turn Rules#Pacing]]                            | Partial     | No sleep fast-forward; animations do not exist                                                                                                                                                  |
| 1 · Turn system   | [[Requirements/Time#World Clock]]                             | Partial     | No world map step moves it |
| 1 · Turn system   | [[Requirements/Time#Calendar]]                                | Partial     | The calendar is shown nowhere |
| 1 · Turn system   | [[Requirements/Time#Weekly Cycle]]                            | Partial     | The cycle comes round each week but changes nothing: no map reset or other weekly event |
| 1 · Turn system   | [[Requirements/Turn Rules#Who Acts]]                          | Done        |                                                                                                                                                                                                 |
| 1 · Turn system   | [[Requirements/Turn Rules#What a Turn Costs]]                 | Partial     | Computer control only waits; no multi-turn or 0-turn action exists in play; no world map, drops or pickups                                                                                      |
| 1 · Players       | [[Requirements/Turn Rules#Multiplayer and Defeat]]            | Partial     | Only a defeated NPC exists                                                                                                                                                                      |
| 1 · Network       | [[Requirements/Multiplayer#Joining]]                          | Done        |                                                                                                                                                                                                 |
| 1 · Players       | [[Requirements/Multiplayer#Character Slots]]                  | Partial     | No slot picking or character creation; a client takes the lowest free slot                                                                                                                      |
| 1 · Players       | [[Requirements/Multiplayer#Shared World]]                     | Partial     | No parties, and no clock to share                                                                                                                                                               |
| 1 · Network       | [[Requirements/Multiplayer#Host Controls]]                    | Partial     | No gameplay settings; no warning before quitting, returning to the title or loading while clients are connected                                                                                 |
| 1 · Network       | [[Requirements/User Interface#Title Screen]]                  | Partial     | Only New Game, Let Others Join, Address and Join Game; New Game starts at once as no Character Creation exists, and nothing leads back to it from the host's game                               |
| 1 · Save and load | [[Requirements/Save and Load#Saving]]                         | Partial     | A game takes its number on its first save, as nothing creates a game; no Delete, so "not reused" has nothing to do. Autosave and Leaving are not built                                          |
| 1 · Save and load | [[Requirements/Save and Load#Save Contents]]                  | Partial     | No items or inventories exist to save |
| 1 · Save and load | [[Requirements/Save and Load#Loading]]                        | Partial     | No Resume or Load Game on the Title Screen, and no slot picking when clients reconnect; no warning before loading                                                                               |
| 1 · Save and load | [[Requirements/User Interface#Pause Menu]]                    | Partial     | Only Resume, Save Game and Load Game, the last two in the host's window; no Pause Button on the Game Screen                                                                                     |
| 1 · Save and load | [[Requirements/User Interface#Save List]]                     | Partial     | Entries show only the name and date; no details on the side and no Delete                                                                                                                       |
| 1 · Attacks       | [[Requirements/Auto Combat#Single Attacks]]                   | Partial     | No attack preferences, so reach is always 1 tile; no middle-click Attack |
| 1 · Attacks       | [[Requirements/Hit Rules#Hit Check]]                          | Partial     | Barehanded melee only; skills and Dodge read 0                                                                                                                                                  |
| 1 · Attacks       | [[Requirements/Hit Rules#Damage Check]]                       | Partial     | Barehanded only                                                                                                                                                                                 |
| 1 · Attacks       | [[Requirements/Hit Rules#Protection Reduction]]               | Partial     | Protection and Armor Skill read 0                                                                                                                                                               |
| 1 · Attacks       | [[Requirements/Arithmetic#curve]]                             | Partial     | Clamp to the integer range                                                                                                                                                                      |
| 1 · Attacks       | [[Requirements/Arithmetic#rnd]]                               | Done        |                                                                                                                                                                                                 |
| 1 · Attacks       | [[Requirements/Arithmetic#roll]]                              | Done        |                                                                                                                                                                                                 |
| 1 · Attacks       | [[Requirements/Arithmetic#Percentage Modifiers]]              | Not started | Build when the slice first needs a percentage modifier                                                                                                                                          |
| 1 · Death         | [[Requirements/Death#Terminology]]                            | Partial     | No challenge duels                                                                                                                                                                              |
| 1 · Death         | [[Requirements/Death#Defeat and Drops]]                       | Partial     | Every defeated object is gone for good; no respawns, drops or loot tables; nothing stops a defeat in play                                                                                       |
| 1 · Walking       | [[Requirements/Controls#Controls]]                            | Partial     | No H hold                                                                                                                                                                                       |
| 2 · Walking       | [[Requirements/Controls#Pathfinding]]                         | Partial     | No world map, so a click outside the map from the edge does nothing; no Auto Combat to interrupt |
| 2 · Turn system   | [[Requirements/Turn Rules#Player Actions Over Several Turns]] | Partial     | Walking is built; auto attacks are not |
| 2 · Enemy         | [[Requirements/NPC AI#Sight]]                                 | Not started |                                                                                                                                                                                                 |
| 2 · Enemy         | [[Requirements/NPC AI#Enemy Behavior]]                        | Not started |                                                                                                                                                                                                 |
| 2 · Death         | [[Requirements/Death#Player Death]]                           | Not started |                                                                                                                                                                                                 |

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
