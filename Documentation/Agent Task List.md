# Agent Task List

## Current Phase: First Slice (Framework)

The user closed the requirements phase on 2026-10-31. Building comes first now; the working rules are under Current Phase in `CLAUDE.md`.

## Next Session

The tag engine and the minimal enemy are built: a player can hover the enemy, attack it with the real hit and damage rules, and defeat it. Next: continue Agent Task 2 with the next item in its order, content data loading with its checks.

## First Slice

The user reorganized the slices on 2026-10-31: the First Slice is now only what every later feature builds on, so the architecture is settled before content systems exist. Each piece is built with one minimal real user, so no piece is designed in the abstract.

Membership rule: an item belongs here only if it fixes a data shape or a flow of control that every later feature touches and that costs much more to add later. Everything else goes to the Second Slice.

Already built: the map, WASD walking, the turn cycle, the host and client structure for one player, and the first tags (Actor, Attributes with SPD).

- The full tag engine (`Requirements/Objects.md`): properties, merge rules, required tags, lifetime, stacking, location rules and the events tags react to. Its user: the player's attack and the defeat of the enemy
- Several active maps in `TurnCycle`, and a second map with one exit to it (`Requirements/Turn Rules.md`, When Time Moves)
- More than one player in the host. Its user: a second client in the same process
- Content data loading with its checks, with the enemy defined entirely in content data
- Saving and loading with versioning, thin: the players, the enemy and the maps (`Requirements/Save and Load.md`)
- A real network connection carrying the second player (`Requirements/Multiplayer.md`) `[Provisional]`: thin ENet link; moves to the Second Slice if it proves large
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
| 1 · Attacks       | [[Requirements/Teams#Groups]]                                 | Partial     | Only one player's group and Default Hostile are in play                                            |
| 1 · Attacks       | [[Requirements/Teams#Relations]]                              | Partial     | Default relations only; relations do not change yet                                                |
| 1 · Attacks       | [[Requirements/Teams#Tiles]]                                  | Partial     | A player cannot step onto an enemy; the rest needs NPCs that move                                  |
| 1 · Walking       | [[Requirements/Controls#Focus]]                               | Partial     | Hover and click take the first object; no order on a tile, no scroll; the tooltip is a fixed box   |
| 1 · Content data  | [[Requirements/Objects#Content Entries]]                      | Partial | No load checks; no generated Markdown tables |
| 1 · Content data  | [[Requirements/Species#Base Stats]]                           | Partial | Only Human and Slime are content data; no Max Stamina or Max Carry Weight flat values |
| 1 · Maps          | [[Requirements/World#Map Properties]]                         | Partial     | Biome and Danger rating                                                                            |
| 1 · Maps          | [[Requirements/World#Map Sizes]]                              | Partial     | Only wild maps exist; several maps are not in play                                                 |
| 1 · Maps          | [[Requirements/World#Entering and Leaving Maps]]              | Not started | Slice needs one exit to the second map                                                             |
| 1 · Turn system   | [[Requirements/Turn Rules#Next Turn]]                         | Partial     | No saving or changing maps; an NPC only waits, and none is in play yet                             |
| 1 · Turn system   | [[Requirements/Turn Rules#When Time Moves]]                   | Partial     | No clock, Hold, or several maps; cycle stops are not built                                         |
| 1 · Turn system   | [[Requirements/Turn Rules#Pacing]]                            | Partial     | No sleep fast-forward; only one player; animations do not exist                                    |
| 1 · Turn system   | [[Requirements/Turn Rules#Who Acts]]                          | Partial     | Only one player; order among Actors cannot be seen until the enemy exists                          |
| 1 · Turn system   | [[Requirements/Turn Rules#What a Turn Costs]]                 | Partial     | An NPC only waits; no world map, drops or pickups                                                  |
| 1 · Players       | [[Requirements/Turn Rules#Multiplayer and Defeat]]            | Partial     | Host decides turns for one player; only a defeated NPC exists                                      |
| 1 · Players       | [[Requirements/Multiplayer#Joining]]                          | Not started |                                                                                                    |
| 1 · Players       | [[Requirements/Multiplayer#Character Slots]]                  | Not started |                                                                                                    |
| 1 · Players       | [[Requirements/Multiplayer#Shared World]]                     | Not started |                                                                                                    |
| 1 · Save and load | [[Requirements/Save and Load#Saving]]                         | Not started |                                                                                                    |
| 1 · Save and load | [[Requirements/Save and Load#Save Contents]]                  | Not started |                                                                                                    |
| 1 · Save and load | [[Requirements/Save and Load#Loading]]                        | Not started |                                                                                                    |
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
	- Not written yet, needed when their systems are built: content data layout and load checks (JSON under `godot-final-project/data/content/`, ids unique and never reused, every check fails loudly), and save format and versioning.
	- Decided: merged values are calculated, not saved.
2. Build the First Slice, test first, using gdUnit4 (`godot-final-project/run_tests.sh`).
	- Progress is in Slice Status above; rows marked 1 are this slice.
	- Order, because each step builds on the one before: the tag engine with the player's attack and the enemy's defeat as its user; content data with the enemy defined in it; more than one player in the host; several maps in `TurnCycle` and the exit to the second one; saving and loading; the real network connection.
	- Put content the slice uses into content data as it is needed, not the whole catalog at once.
	- Deferred to the step they belong to, so they are not lost:
		- More than one player: `TurnCycle` must check `can_apply` just before paying, or a player whose target another player has just defeated pays for nothing. Snapshots become per viewer, as Focus order and relation colours need.
		- Several maps: ids move from `GameMap` to the world; a location gains a map id; `_actors` sorts by id explicitly.
		- Saving and loading: `GameHost` takes its world as an argument; tags are saved as an ordered array, as add order decides event order; the world's random state is saved; decide how a tag's own properties are stored.
		- Real network connection: client input is checked at the host and never reaches an `assert`; find out whether `assert` survives export builds; `data/content/*.json` must be included in exports.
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
