# Agent Task List

## Current Phase: First Playable Slice

The user closed the requirements phase on 2026-10-31. Building comes first now; the working rules are under Current Phase in `CLAUDE.md`.

## Next Session

Continue Agent Task 2 from its Next step. Nothing needs to be decided by the user first.

## First Slice

The smallest game that can be shown to someone. Only this gets built until it works.

- One 50 x 50 map with placeholder tiles
- One player character, walking by mouse and WASD
- The real turn system: Next Turn, ticks and player-before-NPC order (`Requirements/Turn Rules.md`)
- One enemy that chases and attacks
- Attacks using the real hit and damage formulas (`Requirements/Hit Rules.md`, `Requirements/Arithmetic.md`)
- Death: a defeated enemy leaves the map; a defeated player wakes up at a fixed spot with full HP
- Objects built on the tag model (`Requirements/Objects.md`), with only the tags the slice uses
- The host and client structure underneath from the first line of code, running with one player: the host decides turns and clients send actions (`Requirements/Turn Rules.md`, Multiplayer and Defeat)

Done when the user can launch the game, walk up to the enemy, fight it and win or die, with tests passing.

Not in the slice: settlements, inventory, equipment, crafting, quests, NPC recruitment, saving, the world map, a second player and any UI beyond what the fight needs.

## Framework Slice

Starts when the First Slice is done, before any content system such as inventory or settlements. The user chose this order on 2026-10-31. It completes the bare minimum framework the rest of the game builds on, including the parts that cost the most to add late.

- The full tag engine (`Requirements/Objects.md`): properties, merge rules, required tags, lifetime, stacking, location rules and the events tags react to
- Saving and loading with versioning (`Requirements/Save and Load.md`)
- A real network connection with a second player (`Requirements/Multiplayer.md`), which also removes the host's assumption of one player
- A second map, with several maps active at once (`Requirements/Turn Rules.md`, When Time Moves)
- Content data loading with its checks, enough to define the enemy entirely in content data

Done when two players can play together, save and reload, with the enemy defined entirely in content data.

Give this slice its own status table, as Slice Status does for the First Slice, when it starts.

## Slice Status

Update this with every change; the rules are under Tracking in `Documentation/Architecture.md`. Status covers the whole heading, so a heading the slice only needs part of stays Partial.

| Slice item      | Requirement                                                   | Status      | Missing                                                                                  |
| :-------------- | :------------------------------------------------------------ | :---------- | :--------------------------------------------------------------------------------------- |
| Map             | [[Requirements/World#Map Properties]]                         | Partial     | Biome and Danger rating                                                                  |
| Map             | [[Requirements/World#Map Sizes]]                              | Partial     | Only wild maps exist; the slice needs nothing more                                       |
| Walking         | [[Requirements/Controls#Controls]]                            | Partial     | No H hold                                                                                |
| Walking         | [[Requirements/Controls#Pathfinding]]                         | Not started |                                                                                          |
| Turn system     | [[Requirements/Turn Rules#Next Turn]]                         | Partial     | No saving or changing maps; an NPC only waits, and none is in play yet                   |
| Turn system     | [[Requirements/Turn Rules#When Time Moves]]                   | Partial     | No clock, Hold, or several maps; cycle stops are not built                               |
| Turn system     | [[Requirements/Turn Rules#Pacing]]                            | Partial     | No sleep fast-forward; only one player; animations do not exist                          |
| Turn system     | [[Requirements/Turn Rules#Who Acts]]                          | Partial     | Only one player; order among Actors cannot be seen until the enemy exists                |
| Turn system     | [[Requirements/Turn Rules#What a Turn Costs]]                 | Partial     | No waiting action; an NPC only waits; no world map, drops or pickups                     |
| Turn system     | [[Requirements/Turn Rules#Player Actions Over Several Turns]] | Partial     | A new action replaces the old one, but every action is one step so far                   |
| Enemy           | [[Requirements/NPC AI#Sight]]                                 | Not started |                                                                                          |
| Enemy           | [[Requirements/NPC AI#Enemy Behavior]]                        | Not started |                                                                                          |
| Enemy           | [[Requirements/Species#Base Stats]]                           | Not started |                                                                                          |
| Attacks         | [[Requirements/Auto Combat#Single Attacks]]                   | Not started |                                                                                          |
| Attacks         | [[Requirements/Hit Rules#Hit Check]]                          | Not started |                                                                                          |
| Attacks         | [[Requirements/Hit Rules#Damage Check]]                       | Not started |                                                                                          |
| Attacks         | [[Requirements/Hit Rules#Protection Reduction]]               | Not started |                                                                                          |
| Attacks         | [[Requirements/Arithmetic#curve]]                             | Partial     | Clamp to the integer range; not used in play yet                                         |
| Attacks         | [[Requirements/Arithmetic#rnd]]                               | Partial     | Not used in play yet                                                                     |
| Attacks         | [[Requirements/Arithmetic#roll]]                              | Partial     | Not used in play yet                                                                     |
| Attacks         | [[Requirements/Arithmetic#Percentage Modifiers]]              | Not started | Build when the slice first needs a percentage modifier                                   |
| Death           | [[Requirements/Death#Defeat and Drops]]                       | Not started |                                                                                          |
| Death           | [[Requirements/Death#Player Death]]                           | Not started |                                                                                          |
| Objects         | [[Requirements/Objects#Tags]]                                 | Partial     | Only Actor and Attributes with SPD; required tags are checked, not added; no tag display |
| Objects         | [[Requirements/Objects#Location]]                             | Partial     | Only on a tile, and no location rules                                                    |
| Objects         | [[Requirements/Objects#Sprite]]                               | Partial     | The player sprite is 32 x 48, not 48 x 48                                                |
| Host and client | [[Requirements/Turn Rules#Multiplayer and Defeat]]            | Partial     | Host decides turns for one player; no defeat yet                                         |

## Agent Task

1. Keep `Documentation/Architecture.md` current as the slice grows.
	- Not written yet, needed when their systems are built: content data layout and load checks (JSON under `godot-final-project/data/content/`, ids unique and never reused, every check fails loudly), and save format and versioning.
	- Decided: merged values are calculated, not saved.
2. Build the First Slice, test first, using gdUnit4 (`godot-final-project/run_tests.sh`).
	- Progress is in Slice Status above.
	- Next step: mouse pathfinding, as an action that continues over the player's turns in `TurnCycle`.
	- After that: the enemy, whose step replaces the NPC wait in `TurnCycle`.
	- Put content the slice uses into content data as it is needed, not the whole catalog at once.
	- Give the two uncatalogued values the slice needs placeholder numbers: Human Max HP flat value and the enemy's species entry.
3. After the First Slice works, build the Framework Slice.
4. After the Framework Slice works, ask the user which system to build next.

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
