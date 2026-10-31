# Agent Task List

## Current Phase: First Slice (Framework)

The user closed the requirements phase on 2026-10-31. Building comes first now; the working rules are under Current Phase in `CLAUDE.md`.

## Next Session

The First Slice's done condition is met. Two real game processes connect over ENet, one ticking Let Others Join and the other pressing Join Game, and on two maps each finds a Slime from content data and defeats it; the host saves and loads, the client returns to the Title Screen, joins again and sees the same state. The save and the load were also proved from an exported pack. The user has not played it yet. Next: the user plays it, then Agent Task 3, the Second Slice, which has no work started. Give it its own check against Slice Status first.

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

## Second Slice

Everything the old First Slice planned that the First Slice does not complete. It starts when the First Slice is done and is built on the framework.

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
| 1 · Tag engine    | [[Requirements/Objects#Tags]]                                 | Partial | Only Actor, Attributes, Health and Character are mechanic tags; no stat modifiers beyond properties |
| 1 · Tag engine    | [[Requirements/Objects#Lifetime]]                             | Partial | Declared only: temporary tags fail until a status effect needs them, and nothing removes a tag |
| 1 · Tag engine    | [[Requirements/Objects#Adding a Tag Again]]                   | Partial | Only "nothing" works; resetting and stacking fail until a status effect needs them |
| 1 · Tag engine    | [[Requirements/Objects#Combining Tags]]                       | Partial | Only name, sprite, interactions, Max HP flat value and attributes are in play; no rule swaps a tag in an exclusive group |
| 1 · Tag engine    | [[Requirements/Objects#Location]]                             | Partial | Only standing can happen in play; generated order lacks Placeable and Item; no location rules beyond Actor |
| 1 · Tag engine    | [[Requirements/Objects#Sprite]]                               | Partial     | The player sprite is 32 x 48, not 48 x 48                                                          |
| 1 · Attacks       | [[Requirements/Objects#Click Resolution]]                     | Partial     | Only Attack and Wait exist; no Walk or right-click interactions, no content overrides, no middle-click menu |
| 1 · Attacks       | [[Requirements/Controls#Mouse Buttons]]                       | Partial     | No middle click or context menu; the tooltip does not list interactions                            |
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
| 1 · Maps          | [[Requirements/World#Entering and Leaving Maps]]              | Partial     | No world map, so no entering by E or the enter icon, no walking off the edge and no party members; one exit tile between two maps stands in |
| 1 · Turn system   | [[Requirements/Turn Rules#Next Turn]]                         | Partial     | An NPC only waits                                                                                  |
| 1 · Turn system   | [[Requirements/Turn Rules#When Time Moves]]                   | Partial     | No clock or Hold; of the cycle stops, only loading a save is built                                 |
| 1 · Turn system   | [[Requirements/Turn Rules#Pacing]]                            | Partial     | No sleep fast-forward; animations do not exist                                                     |
| 1 · Turn system   | [[Requirements/Turn Rules#Who Acts]]                          | Done        |                                                                                                    |
| 1 · Turn system   | [[Requirements/Turn Rules#What a Turn Costs]]                 | Partial     | An NPC only waits; no world map, drops or pickups                                                  |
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
| 1 · Death         | [[Requirements/Death#Defeat and Drops]]                       | Partial     | Every defeated object is gone for good; no respawns, drops or loot tables                          |
| 1 · Walking       | [[Requirements/Controls#Controls]]                            | Partial     | No H hold                                                                                          |
| 2 · Walking       | [[Requirements/Controls#Pathfinding]]                         | Not started |                                                                                                    |
| 2 · Turn system   | [[Requirements/Turn Rules#Player Actions Over Several Turns]] | Partial     | A new action replaces the old one, but every action is one step so far                             |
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
3. After the First Slice works, build the Second Slice.
4. After the Second Slice works, ask the user which system to build next.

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

## Decisions Not Written Into the Requirements

- Every statement in a requirement file counts as Confirmed, except `[Provisional]` items.
- Requirements have no IDs or Priority; implementation is tracked by heading (Tracking in `Documentation/Architecture.md`). The user chose this on 2026-10-31 because tracking about 2,000 lines one by one is not worth it.
- The tag-based object model is decided; `Requirements/Objects.md` holds it and the other requirement files apply it.
	- Goal: the flexibility is for gameplay, not only for development. Ridiculous objects (such as an NPC when put down that is armor when worn) must be possible to implement from the start, even if gameplay does not use them yet.
	- What is requirements and what is content: anything a rule refers to by name (stats, skills, slot kinds, tiers, status effects and traits with their own rules) stays in requirements; anything no rule names (a specific species, item, class, flat-bonus trait) is content. Tuning numbers of mechanics stay in requirements for now.
	- Maps keep their own mechanics for now; they are not objects. This may change. Biome behaviour may later be broken into map tags the same way.
	- The first-version rule that only tags for the current location work may be relaxed later (for example, opening the Store of a merchant worn as armor by middle-clicking its equipment slot).
	- Eating a character applies only its food tags; death, respawn or Karma effects of eating are possible future content, not part of the current version.
	- A separate shield slot was rejected: it would make shields free and break the hand-based wielding styles.
	- "Pet" means companion and may be renamed later.
	- The term "role" is dropped: an NPC's class is what was called its role.
	- Later decisions may change earlier ones; when they do, update the requirement that holds the earlier decision.
	- No dialogue-based skill (such as Persuasion): grinding dialogue options is boring, and in Elin players install mods to skip it.
	- Right-click actions are not paired with left-click ones: right click depends on the player's state (holding a tool, grabbing) and on how the object is on its tile, so pairs would need exceptions.
	- The click rankings in `Objects.md` replace the old three click layers and the per-entry primary and secondary interaction. Interactions are added rarely, so the lists should stay manageable; watch for problems with this early. The user based the order on Elin.
	- The weapon type tags were made category tags because the user expects them to help later when deciding which weapon categories fit which slots.
