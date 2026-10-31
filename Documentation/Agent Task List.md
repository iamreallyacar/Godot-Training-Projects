# Agent Task List

## Current Phase: First Playable Slice

The user closed the requirements phase on 2026-10-31. Building comes first now; the working rules are under Current Phase in `CLAUDE.md`.

## Next Session

Start on Agent Task 1 straight away. Nothing needs to be decided by the user first.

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

## Agent Task

1. Write `Documentation/Architecture.md` for the First Slice.
	- Keep it to what the slice needs; later systems add to it when they are built.
	- Input (proposals from the legacy cleanup, not decisions unless marked):
		- Folder layout, and where each kind of code goes
		- Host and client rules every feature follows
		- Merged values are calculated, not saved: a save stores each tag's own values, and totals (such as species plus class values, or stat bonuses from several tags) are calculated when needed, so a change of merge rule needs no save migration (decided during the tag model discussion)
		- How failures are reported, with no fallbacks. The old code relied on fallbacks (default values on missing save keys, empty results on failed loads, a substitute icon for missing icons); do not repeat that pattern
		- Data layout (decided with the user: JSON plus a generated table view): content entries live in JSON files under `godot-final-project/data/content/`, grouped into files by theme for people (such as `species.json`, `classes.json`, `items/weapons.json`); the folder has no gameplay meaning. Each entry has an id, unique across all content, lowercase (such as `human`, `iron_ore`), never changed or reused because saves refer to it; the display name is a separate value. JSON has no comments, so notes go in requirements or a `notes` field
		- Content checks when loaded, each failing loudly: a missing or repeated id, an unknown tag, a property that does not belong to its tag, a missing required value, a missing sprite, two tags giving the same exclusive property
		- Save format and versioning
		- Regression suite: every Implemented requirement keeps at least one test, every task runs all suites, and a test for an Implemented requirement changes only when the user changes that requirement
		- Test scenario scenes and their shared harness
2. Build the First Slice, test first, using gdUnit4 (`godot-final-project/run_tests.sh`).
	- `project.godot` has no main scene yet; the slice sets one.
	- Put content the slice uses into content data as it is needed, not the whole catalog at once.
	- Give the two uncatalogued values the slice needs placeholder numbers: Human Max HP flat value and the enemy's species entry.
3. After the slice works, ask the user which system to build next.

## Backlog

None of this blocks building. Pick an item up only when the system it belongs to is being built, or when the user asks.

- Open items in `Questions.md`, and the `[Provisional]` items, which the user confirms or replaces after playing them
- "Not defined yet" markers in the requirements
- Trading: its skill category and Needs column in the Skill Catalog
- Enemy groupings: the user will rethink them, including the Wanders and starting group cells of the NPC presets in `NPC AI.md`
- Replace the four 32 x 32 placeholder icons in `Asset List.md` with 48 x 48 placeholders
- Move the remaining tables marked "content, to be moved to content data" into JSON when their systems are built; delete them from the requirement file only once they are in their new home
- Rethink the weekly reset: world map steps advance the clock by 3 hours, so a week (56 steps) passes quickly, and the user expects the weekly cycle in `Requirements/Time.md` has to change
- Add requirement IDs and Priority once the requirements have settled, then rewrite `tools/audit_requirements.py`, which finds 0 requirements and prints a hardcoded success line; `tools/README.md` describes that old audit
- Research game design planning for the user, if they ask

## Decisions Not Written Into the Requirements

- Every statement in a requirement file counts as Confirmed, except `[Provisional]` items.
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
