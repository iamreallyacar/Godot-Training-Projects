# Task List

## Agent Task

1. Finish the tag-based object model ("everything is an object").
	- Done: the model was designed with the user (`design` skill) and written into the requirements (`requirements` skill). The general model is in `Requirements/Objects.md`; the other requirement files apply it. The requirements are now the record of these decisions; this entry keeps only what is not written there.
	- Remaining steps:
		1. Settle the Still open items below with the user (`design` skill).
		2. Write what the user confirms into the requirements (`requirements` skill).
		3. Move the content to content data: every table or list marked "content, to be moved to content data" in the requirement files goes into the JSON files (see Decided), and is deleted from the requirement file only once it is in its new home. The user decided this stays a task to be done, not started yet.
	- Still open (proposals are not decisions until the user accepts them):
		- The ranked list itself: which interactions exist and their order (the user notes that Dialogue tends to rank high). Agreed approach: the agent lists every interaction while writing the decisions into the requirements, and the order is settled with the user then.
		- Which materials and qualities exist and what they change. The user's intention: a steel sword does a little more than a wooden sword.
		- Formulas the user is still researching: item value (base value modified by material and quality), Max SP (LER and WIL), the STR part of Max Carry Weight, and the barehanded base roll.
		- What Starvation and Fatigue do (removed from the status effect catalog until defined).
		- What raises SPD and LUK, which skills and foods train CHA, and whether the Humiliation debuff lowers CHA.
		- Which species have a ranged slot (`Species.md` has no Ranged column yet; content).
		- Enemy groupings: the user will rethink them, including the Wanders and starting group cells of the NPC presets in `NPC AI.md`.
		- Inventory clicks: `User Interface.md` (Inventory, Right Click) says right-clicking an item triggers its "primary function" (food is eaten, furniture and building parts are grabbed), while `Inventory.md` (Mouse Controls) says right-clicking fast-equips. Decide whether the interaction ranking also decides inventory clicks, and replace the word "primary", which the ranking removes.
		- Every missing formula or rule is marked "not defined yet" in the requirement files; search for that phrase to list them.
	- Decided, to be written into the requirements:
		- Click resolution layer 3 uses one ranked list of interactions, not of tags, and replaces the rule that every content entry declares its primary and secondary interaction. Interactions are added rarely, so the list should stay manageable; watch for problems with this early.
		- Every interaction is either a left-click or a right-click interaction.
		- Left click performs the highest-ranked active left-click interaction of the object; right click works the same way. Interactions that are outranked appear only in the middle-click menu.
		- A content entry may override its own left click or right click with one of its own interactions. While the overriding interaction is not active (for example its tag does not work in the current location), the ranking decides.
		- A click with no valid interaction does nothing and spends no turn.
		- Each tile has one object in focus. The tooltip, the Info Hub, left click, right click and middle click all apply to the object in focus. Scrolling the mouse wheel moves the focus to the next object on the tile.
		- Objects on one tile are ordered: objects with a group first, in the order Enemy, Neutral, Friendly, Player group; then objects with no group. Within each, the object whose highest-ranked interaction ranks highest comes first; ties go to the object that arrived on the tile most recently. The map draws the objects in the same order. The first object is in focus by default.
		- Middle click lists only the outranked interactions of the object in focus. This changes `Objects.md` (middle click lists every interaction) and `Controls.md` (the middle-click menu lists the interactions of every target on the tile).
		- The focus is sticky: once the player scrolls to an object, it stays in focus while that object and the cursor stay on the tile. The default order applies only when the cursor enters the tile or the object in focus leaves.
		- Objects the player cannot see are skipped by the focus.
		- Edge Placed objects (walls, doors) are put in focus by pointing at the edge: an 8-pixel border along each tile edge that has an Edge Placed object focuses that object, so the target is 16 pixels wide across the two tiles. A border with no Edge Placed object counts as the centre of the tile. In a corner where two such borders overlap, the edge nearer the cursor wins. The border size is a tuning number to adjust after playtesting, and scales with the tile. Edge Placed objects are not in the mouse-wheel cycle.
		- The player's own character is not in the focus cycle; clicks on it are handled by layer 1 of click resolution.
		- Species and class are exclusive groups: an object has at most one species tag and at most one class tag, so a character always has exactly one of each. Gaining a species or class during play (transformation, class change) is an error until the user designs it as a rule that swaps the tag. This takes back species and class stacking (`Objects.md`, `Characters.md`, `Species.md`, `Class.md`, `Appearance.md`, `Traits.md` change; the 2 hands and 8 hands example goes).
		- Every property states its merge rule where it is defined (option A). A requirement audit should flag a property without one.
		- Lowest wins is a fifth merge rule (the Actor stack limit of 1 uses it).
		- Starting merge rules: species and class values add to each other (starting attributes, starting skill levels, flat part of the derived maxima); starting traits combine lists, and a trait given by both the species and the class is gained once; stat bonuses from traits, status effects, equipment and cultivation tiers add; interactions and Dialogue options combine lists; raises to the sight range from other mechanics add to the species sight range; stack limit uses lowest wins; name, sprite, weight and base value are exclusive.
		- Each tag states what happens when it is added to an object that already has it: nothing, its duration resets, or it adds a stack (up to a maximum number of stacks). Stacks add their effect (for example, a bleed that deals more damage per turn with each stack). Memory of Defeat is a stacking tag. Each stack of a temporary tag keeps its own duration (a 7-turn bleed applied on turn 0 and again on turn 3 loses one stack on turn 7 and the other on turn 10).
		- Mating is only ever caused by a player, and the offspring gets the species of the NPC the player mated with. An offspring hatched from a livestock egg gets the species of the livestock that laid it. This replaces "Offspring inherit the species of one of their two parents" in `Companions.md`.
		- Content data is written in JSON. A tool generates read-only Markdown tables from it (for example every species with its stats) for reviewing and balancing; the tables are never edited by hand.
		- One content entry per kind of item: a sword is one entry, and its material and quality are tags set when the item is made, not separate entries such as Iron Sword and Steel Sword.
		- Player-facing text is English only; no translation keys.
		- Weekly reset: an object a reset would delete is moved to where it would respawn instead when it has the Consistent tag, the Respawns tag or a companion status (party members and residents go to their settlement, as in `Death.md`); a Consistent NPC with no settlement goes back to where it spawned. Everything else is deleted as before, so a reset never destroys a unique or recruited NPC.
		- Storage filter boxes have three states: empty, ticked and crossed out. An object is accepted when it has at least one ticked category tag and no crossed-out one; when no box is ticked, every object without a crossed-out category tag is accepted. A sub-category tag requires its parent category tag (a Shield item also has Weapon). This replaces "A Storage object accepts an object when any of its category tags is checked" in `Settlement.md`. The filter shows the categories as checkboxes in a tree, with each sub-category list in a dropdown under its parent.
		- The weapon type tags (Sword, Mace, Spear, Dagger, Bow, Crossbow, Gun) are also category tags: Weapon contains Melee Weapon (Sword, Mace, Spear, Dagger), Ranged Weapon (Bow, Crossbow, Gun) and Shield. The user expects this to help later when deciding which weapon categories fit which slots.
		- Any object can be dumped into storage, characters included; the filter has a Character box, so a player who does not want characters in a chest crosses it out.
		- Sprites: every object has a 48 x 48 sprite, used as its inventory icon and as its map sprite when it fits one tile. An object that does not fit one tile (Edge Placed objects such as walls and doors, or objects taller than a tile such as trees) also has a map sprite of its own size. This changes the Sprite section of `Objects.md` and `CLAUDE.md` (Project Information). The four 32 x 32 placeholder icons in `Asset List.md` are to be replaced with 48 x 48 placeholders (asset work).
		- Percentage modifiers add together and apply after flat bonuses: `(base + flat bonuses) × (1 + sum of percentages)`.
		- Behaviour that is not planned is an error: two tags giving the same exclusive property is an error when content loads and when it happens during play. A tag is added to an exclusive group only by a rule that says what happens to the current tag (for example, paying off a master swaps Master for Pet); otherwise it is an error.
		- The Info Hub shows any object in focus, not only characters, with the rows for the tags it has; at least its name (a chest shows "Chest").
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
	- Ideas raised, not decided:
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
		3. Add the IDs and Priority to every requirement, then rewrite `tools/audit_requirements.py` to check them.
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
