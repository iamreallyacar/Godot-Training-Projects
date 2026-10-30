# Task List

## Agent Task

1. Finish the tag-based object model ("everything is an object").
	- Done: the model was designed with the user (`design` skill) and written into the requirements (`requirements` skill). The general model is in `Requirements/Objects.md`; the other requirement files apply it. The requirements are now the record of these decisions; this entry keeps only what is not written there.
	- Remaining steps:
		1. Settle the Still open items below with the user (`design` skill), and write what the user confirms into the requirements (`requirements` skill).
		2. Replace the four 32 x 32 placeholder icons in `Asset List.md` with 48 x 48 placeholders (every object now has a 48 x 48 sprite; asset work).
		3. Move the content to content data: every table or list marked "content, to be moved to content data" in the requirement files goes into the JSON files (see the data layout under Input for the new `Documentation/Architecture.md`), and is deleted from the requirement file only once it is in its new home. The user decided this stays a task to be done, not started yet.
	- Decided, to be written into the requirements (`requirements` skill):
		- Use:
			- Doors do not contribute Use; a door is walked through with its open animation, and a left click on a door falls through to Walk
			- Using a production station opens a recipe list for the station's production skill, where the player crafts personally
			- Using the Settlement Management Board opens its window
			- Using a Storage object opens its inventory window; any player can open any Storage object, private ones included; a private Storage object differs only in not being settlement storage, so dumping and crafting orders do not use it
			- Talk and Use are active only within 1 tile; from farther away a left click falls through to Walk
		- How objects are on their tile:
			- A fourth way of being on a tile is added: fixed, for objects that are part of the map and cannot simply be picked up or grabbed (such as trees, rocks and resources)
			- An object generated with the map is on its tile by its tags, in this order: a Character is standing; otherwise a Placeable is furniture; otherwise an Item is an item; otherwise it is fixed. A map generator may override this
			- A content entry can make its object fixed, even if it has the Item tag; which resources are fixed is content
			- Only harvesting actions work on a fixed object: Harvest, and the tool actions that harvest it (for example an axe on a tree). It cannot be grabbed, picked or placed. This fits `Tools.md`, where natural resources cannot be picked up by hand
		- Storage filter checkboxes (hybrid): left click cycles empty, ticked, crossed out, empty; right click crosses out an empty or ticked checkbox and empties a crossed-out one. Ticking or crossing a parent does not change its children, because a sub-category requires its parent and the accept rule already covers the tree. Changing the filter spends no turn
		- Inventory clicks: a separate Inventory Right-Click Ranking in `Objects.md`, using the same machinery as the map rankings (active conditions, content overrides, outranked interactions in the middle-click menu). Starting order: Equip (the fast-equip rules in `Inventory.md`), Hold Tool, Eat (Edible), Carry as furniture (Placeable). Left click stays the cursor pickup, a UI action outside any ranking; Grab as an item and Drop stay in the middle-click menu. This replaces the "primary function" wording in `User Interface.md` (Inventory, Right Click) and resolves its conflict with `Inventory.md` (Mouse Controls)
		- Materials and qualities (option a): the Item tag no longer requires Material and Quality. Material is required only by the item kinds that need one (proposal: equipment, tools and crafted furniture) and gives a small flat change (proposal: a bonus to a weapon's Bonus and to Protection, plus its own weight and value). Quality is required only by things made at a production station, cooked food included, and is a short tier list where each tier gives a small flat bonus. This avoids made-up materials on apples, seeds or grabbed characters
		- Starvation and Fatigue (option a): at 0 Hunger a character gets the Starvation status effect, and at 0 Sleep the Fatigue status effect. Each gives an attribute penalty and neither kills
		- SPD and LUK: `Stats.md` (Attributes) stays as it is: SPD is raised by breakthrough and cultivation, LUK by breakthrough, traits and gear
		- CHA: a new Trading skill trains CHA; buying from any NPC shop or merchant gives Trading exp
		- Crafted items have a material and a quality. The user would like spawned loot to have them too (intention, not yet a decision)
		- The Starvation and Fatigue penalty is a percentage debuff on attributes, the same kind as the Humiliation debuff
		- The Humiliation debuff lowers all 7 attributes that skills and food raise: STR, END, DEX, PER, LER, WIL and CHA
		- Ranged slots: every species has 1 ranged slot for now (content); the user decides per species later
	- Still open (proposals are not decisions until the user accepts them):
		- Materials and qualities, details (the user decides these later): whether spawned loot and other uncrafted items have a material and a quality; which materials and quality tiers exist and their numbers (proposal: Poor, Normal, Good, Excellent, Masterwork). The user's intention: a steel sword does a little more than a wooden sword.
		- Starvation and Fatigue, details: the percentage, which attributes it lowers, and whether they also apply to NPCs.
		- Trading, details: whether selling also gives exp, and how much exp a purchase gives. Which foods train CHA is content, not now.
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
	- Decided: until this task is done, every statement in a requirement file counts as Confirmed (confirmed by the user; see the Current Phase Notes in the `requirements` skill).
5. Decide when to rebuild basic infrastructure (networking, save files, title screen, pause menu, test scenario harness).
	- Context:
		- `Requirements/Turn Rules.md` already refers to saving, loading and the title screen, and every gameplay feature must follow host/client rules, so infrastructure may need to come before gameplay systems.
	- Suggested approach for the agent:
		1. Discuss with the user using the `design` skill, after the tag-based object model (Agent Task 1) is decided.
6. Rethink the turn order (`design` skill).
	- Context:
		- The user believes the turn rules in `Requirements/Turn Rules.md` may need changing and can be written better. This is the next discussion the user plans.
	- Suggested approach for the agent:
		1. Read `Requirements/Turn Rules.md`, `Requirements/Time.md` and every requirement that mentions turns, energy or speed (SPD), and list what they say and where they conflict or are unclear.
		2. Discuss the options with the user, keeping the tag model in mind (the Actor tag holds energy and turns; objects in an inventory or container do not take turns).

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
