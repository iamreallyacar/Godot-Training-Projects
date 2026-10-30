# Task List

## Roadmap

### Requirements Phase Exit Criteria

Proposal: these criteria are not decisions until the user accepts them.

The requirements phase closes when all of these are true:

- [ ] The first-version scope is written down: every system is marked as in the first version or deferred.
- [ ] Turn order is settled (Agent Task 6).
- [ ] The Still open items of Agent Task 1 are decided or marked deferred.
- [ ] Every Incomplete Requirements and Clarifying question for an in-scope system is answered and written into the requirements. Questions for deferred systems are marked deferred.
- [ ] No in-scope requirement says "not defined yet". Each marker is replaced with a value or marked deferred.
- [ ] No Contradiction Questions are open.
- [ ] The user has reviewed every requirement file, and a consistency pass found no conflicts between files, no retired terms and no in-scope feature without defined multiplayer behaviour.
- [ ] Requirement IDs and Priority are added, and `tools/audit_requirements.py` checks them (Agent Task 4).
- [ ] `CLAUDE.md` is finished, and its references to skills and drafts match the files that exist.

Only then is the "no implementation" rule in `CLAUDE.md` removed.

These do not block closing the phase, but must be done before gameplay code: rewriting `Architecture.md`, moving content to content data, deciding when to rebuild infrastructure (Agent Task 5) and replacing the 32 x 32 placeholder icons.

## Agent Task

1. Finish the tag-based object model ("everything is an object").
	- Done: the model was designed with the user (`design` skill) and written into the requirements (`requirements` skill). The general model is in `Requirements/Objects.md`; the other requirement files apply it. The requirements are now the record of these decisions; this entry keeps only what is not written there.
	- Remaining steps:
		1. Settle the Still open items below with the user (`design` skill), which writes what the user confirms straight into the requirements.
		2. Replace the four 32 x 32 placeholder icons in `Asset List.md` with 48 x 48 placeholders (every object now has a 48 x 48 sprite; asset work).
		3. Move the content to content data: every table or list marked "content, to be moved to content data" in the requirement files goes into the JSON files (see the data layout under Input for the new `Documentation/Architecture.md`), and is deleted from the requirement file only once it is in its new home. The user decided this stays a task to be done, not started yet.
	- Still open (proposals are not decisions until the user accepts them):
		- Materials and qualities, details (the user decides these later): whether spawned loot and other uncrafted items have a material and a quality; which materials and quality tiers exist and their numbers (proposal: Poor, Normal, Good, Excellent, Masterwork). The user's intention: a steel sword does a little more than a wooden sword.
		- Personal crafting at a production station: how many turns it takes, and how much skill exp it gives (formula not written yet).
		- Trading, details: its skill category and Needs column in the Skill Catalog, whether selling also gives exp, and the formula for how much exp a purchase gives. Which foods train CHA is content, not now.
		- Materials and qualities: the user would like spawned loot to have them too (intention, not yet a decision).
		- Settlement Management Board tabs (very low priority): the board has several tabs for different functions; one tab is the production queue that assigns crafting jobs to residents. The other tabs are not listed yet.
		- Formulas the user is still researching: item value (base value modified by material and quality), Max SP (LER and WIL), the STR part of Max Carry Weight, and the barehanded base roll.
		- Enemy groupings: the user will rethink them, including the Wanders and starting group cells of the NPC presets in `NPC AI.md`.
		- Every missing formula or rule is marked "not defined yet" in the requirement files; search for that phrase to list them.
	- Decisions and intentions not written into the requirements:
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
	- Ideas raised, not decided:
		- Dropping Quality later and letting the production skill add its bonus directly (materials and qualities option c).
		- Placed objects could contribute to their map's properties (for example a spirit stone raising map max SP). This could become the base for feng shui, which `Game Design.md` says affects more than cultivation.
	- Input for the new `Documentation/Architecture.md` (now empty, to be written from scratch once the tag model is decided; proposals from the legacy cleanup, not decisions):
		- Folder layout, and where each kind of code goes
		- Host and client rules every feature follows
		- Merged values are calculated, not saved: a save stores each tag's own values, and totals (such as species plus class values, or stat bonuses from several tags) are calculated when needed, so a change of merge rule needs no save migration (decided during the tag model discussion)
		- How failures are reported, with no fallbacks. The old code relied on fallbacks (default values on missing save keys, empty results on failed loads, a substitute icon for missing icons); do not repeat that pattern
		- Data layout (decided with the user: JSON plus a generated table view): content entries live in JSON files under `godot-final-project/data/content/`, grouped into files by theme for people (such as `species.json`, `classes.json`, `items/weapons.json`); the folder has no gameplay meaning. Each entry has an id, unique across all content, lowercase (such as `human`, `iron_ore`), never changed or reused because saves refer to it; the display name is a separate value. JSON has no comments, so notes go in requirements or a `notes` field
		- Content checks when loaded, each failing loudly: a missing or repeated id, an unknown tag, a property that does not belong to its tag, a missing required value, a missing sprite, two tags giving the same exclusive property
		- Save format and versioning
		- Regression suite: every Implemented requirement keeps at least one test, every task runs all suites, and a test for an Implemented requirement changes only when the user changes that requirement
		- Test scenario scenes and their shared harness
2. Help the user research how to plan a good game design, so the game design document can be worked on and give a clearer vision of what to focus on during the project.
	- Context:
		- The user wants a clearer overall vision and priorities before and during requirement work.
		- The research should feed into the game design document; it does not decide gameplay (Hard Rule 1).
	- Suggested approach for the agent:
		1. Research established game design planning practices (for example game design documents, design pillars, core loop definition, scope and prioritisation).
		2. Summarise the findings with sources and recommend which practices suit this project.
		3. Ask the user where the game design document should live and how it relates to the requirement files.
3. Guide user to complete answering all the questions
4. Add requirement IDs and Priority, and decide how code and tests cite requirements.
	- Context:
		- Requirements currently have no IDs, Priority or Status. The user decided IDs and Priority are added only once all requirements are decided, so they do not have to be renumbered and reprioritised during requirement work.
		- Until then, the `implement` skill's rule to cite requirement IDs cannot be followed, and `tools/audit_requirements.py` is vacuous: it finds 0 requirements and prints a hardcoded success line.
	- Suggested approach for the agent:
		1. Wait until the user says all requirements are decided.
		2. Agree with the user on the ID format, how Priority and Status are marked, and how code and tests cite IDs.
		3. Add the IDs and Priority to every requirement, then rewrite `tools/audit_requirements.py` to check them. The audit should also flag a property whose definition states no merge rule (see `Requirements/Objects.md`, Combining Tags).
	- Decided: until this task is done, every statement in a requirement file counts as Confirmed (confirmed by the user; see the Current Phase Notes in the `design` skill).
5. Decide when to rebuild basic infrastructure (networking, save files, title screen, pause menu, test scenario harness).
	- Context:
		- `Requirements/Turn Rules.md` already refers to saving, loading and the title screen, and every gameplay feature must follow host/client rules, so infrastructure may need to come before gameplay systems.
	- Suggested approach for the agent:
		1. Discuss with the user using the `design` skill, after the tag-based object model (Agent Task 1) is decided.
6. Rethink the turn order (`design` skill).
	- Done: Next Turn, per-map time, Hold, constant-rate pacing, sleep fast-forward and the 3-hour world map step are written into the requirements.
	- Still open (proposals are not decisions until the user accepts them):
		- How fast sleeping fast-forwards. Sleeping itself is still undefined (question 12).
		- A world map step's cost in turns. Proposal: 1 turn.
		- Whether roads stay in the game. The user said they are not needed for movement; `World.md` still generates them, and question 54 is about them.
		- The Hold key and the Hold display on the Clock are written, but `Controls.md` does not list H yet.
7. Rethink the weekly reset.
	- Context:
		- World map steps now advance the clock by 3 hours, so a week (56 steps) passes quickly and players on other maps also feel it. The user expects the weekly cycle in `Requirements/Time.md` has to change.
	- Suggested approach for the agent:
		1. Discuss with the user how often maps should reset and what triggers it.
8. Decide the shared multiplayer model.
	- Context:
		- The user is considering: all players start in one settlement and share main quest progress, the settlement and its storage; inventory, currency, town quests, Karma and reputation are personal; a newly claimed settlement belongs to its claimer; each player sets their own Home Settlement. Not written into the requirements: the user chose to stick with the current requirements first. The competitive mode is dropped for now.
	- Open, if the model is adopted:
		- Can other players enter a personal settlement, use its storage or order its residents?
		- Who pays for shared settlement upgrades, and can any owner order residents or change settings?
		- Does a character joining mid-game inherit main quest progress?

## User Tasks

### Graphics

- This section is managed by the user, ignore this section

1. Figure out art development pipeline
2. Adjust UI
3. Figure out how cultivation fits into the game

## Development

- This section is managed by the user, ignore this section

1. Review CLAUDE.md
2. Review all requirement documents
3. Answer all questions
