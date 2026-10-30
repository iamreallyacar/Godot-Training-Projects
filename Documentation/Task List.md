# Task List

## Agent Task

1. Discuss with the user how to update AGENTS.md (CLAUDE.md). This is the user's unrefined idea; nothing is decided.
	- Context:
		- The current CLAUDE.md puts every workflow in one file.
		- As different kinds of work emerge, the user thinks some instructions are better moved into skills.
		- Example: discussions that need open, abstract input (such as requirement design) need a different workflow from implementation work.
		- The user's current direction (not yet decided):
			- CLAUDE.md becomes general approaches plus a more general default workflow.
			- Specific workflows move into skills. Mainly two skills for now:
				1. Writing requirements: checking requirements for contradictions and lack of clarity, updating requirements from the user's descriptions, and updating Questions.md. Strict and thorough.
				2. High-level thinking and decision making: deciding the architecture, or big-picture design decisions such as how to handle the tag-based object model (Agent Task 2). More freedom to think and make bold suggestions.
	- Decisions confirmed by the user:
		- Hard Rule 1 becomes "never act on or write down gameplay the user has not confirmed". Agents may propose gameplay ideas as long as each is labelled a proposal.
		- The design discussion skill may propose out-of-the-box solutions when they would avoid a less flexible idea that hurts development long term.
		- The design discussion skill must raise criticism of the user's ideas and must not bias towards the user's suggestions.
		- Implementation workflow, Done Checklist, Final Report and Code Style Guide move into an implementation skill. CLAUDE.md keeps always-on rules and reference.
		- The user starts skills; the agent does not pick a skill on its own.
		- `Documentation/Game Design.md` is a trusted source.
		- One-of-a-kind files use full-caps names. For now only CLAUDE.md, GEMINI.md, README.md, IDEAS.md and IGNORE.md are renamed; renaming the other single documents is deferred as cosmetic. CLAUDE.md still refers to `Drafts/Ideas.md` and must be updated in the rewrite.
	- Suggested approach for the agent:
		1. Read CLAUDE.md and list its sections by the kind of work they serve (always-on rules, requirements discussion, design discussion, implementation, verification, reference).
		2. Agree on the skill set: which skills exist, what each one covers, and when each is used (the user invokes it, or the agent picks it from its description).
		3. Propose which parts stay in CLAUDE.md and which move into each skill, with a recommendation.
		4. Resolve the open problems below that change what CLAUDE.md or a skill says; record the rest as their own tasks.
		5. Draft the new CLAUDE.md and the skill files outside CLAUDE.md for the user to review.
		6. Agents must not edit CLAUDE.md beyond the Verification Tools section; the user makes or approves every change.
		7. After approval, update this Task List where it points to CLAUDE.md sections (for example "Follow Requirements Work in CLAUDE.md" in Agent Task 2).
	- Open problems found during the legacy cleanup:
		- Requirement IDs, Priority and Status: moved to Agent Task 5.
		- CLAUDE.md still refers to the old code: fixed in `CLAUDE.draft.md` and the skills.
		- When to rebuild basic infrastructure: moved to Agent Task 6.
	- Status: drafts written (`CLAUDE.draft.md`, `.claude/skills/requirements/`, `.claude/skills/design/`, `.claude/skills/implement/`). The user reviews them and replaces CLAUDE.md themselves.
2. Work with the user to design a tag-based object model ("everything is an object") before the requirements are finished. This is the user's unrefined vision, not a requirement. Nothing here is Confirmed; every gameplay detail must still be asked (Hard Rule 1).
	- Context:
		- The user worries about hard-coded logic and about the many unfilled requirement tables, for example the Base Stats table in `Requirements/Species.md` and the Classes table in `Requirements/Class.md`.
		- The user asks whether they really need to fill in all of these tables in the requirements.
	- Core idea:
		- Characters, items, NPCs and every other thing in the game are the same kind of object.
		- What an object is and does comes from the tags it has, not from a fixed type.
		- A tag can bring its own properties and sub-tags. Example: the Item tag adds a Quality tag and possibly a Weight tag; the Food tag adds a Nutrition tag.
		- Example object "12 in 1 Body Wash": it has the Item tag (with Quality, maybe Weight) and the Food tag (with Nutrition and a WIL level 7 effect that raises the eater's WIL when eaten).
		- Any combination of tags must be possible, even absurd ones: an item that is also an NPC (it moves when put on the ground, can be picked up and thrown into a crafting station), or a character with no sprite that is also a crafting station.
		- The game does not need a way for players to obtain absurd objects; the system only has to allow them to exist.
	- Content authoring:
		- Adding a new thing should mean typing its name and ticking the tags it should have; that could also define a new species or class.
		- Mechanics belong in requirements. Content (species, classes, items, their numbers) belongs somewhere else that is easy to read and edit, and that the game loads directly.
		- This would remove the need to write every species and class into the requirement tables.
	- Dialogue as a tag (vague idea):
		- NPCs such as healers, therapists and merchants all have dialogue, so Dialogue could be a tag.
		- Dialogue could hold options such as Store and Service (charges for an effect).
		- Relates to NPC functions in `Requirements/Class.md` and NPC Roles in `Requirements/Settlement.md`.
	- Expected impact:
		- The user expects this to change the requirements heavily and to be the base the code architecture is built on.
		- It needs substantial requirement work before any architecture or code.
		- The existing code will not be fixed or restructured; the user has decided it will be redone from scratch once the requirements are ready.
	- Suggested approach for the agent:
		1. Follow Requirements Work in CLAUDE.md; search every requirement file for species, class, item, NPC, character and role terms that would become tags.
		2. Help the user define what a tag is, what a tag can contain (properties, sub-tags, effects), and how tags interact or conflict.
		3. Propose which existing requirements become generic tag mechanics and which tables become content data.
		4. Agree with the user on a content data format and location.
		5. Write only what the user confirms into requirements; move undecided parts to `Drafts/IDEAS.md` or `Questions.md`.
	- Input for the new `Documentation/Architecture.md` (now empty, to be written from scratch once the tag model is decided; proposals from the legacy cleanup, not decisions):
		- Folder layout, and where each kind of code goes
		- Host and client rules every feature follows
		- How failures are reported, with no fallbacks. The old code relied on fallbacks (default values on missing save keys, empty results on failed loads, a substitute icon for missing icons); do not repeat that pattern
		- Data layout: content entries (items, species, classes and similar) live as data files outside `Documentation/Requirements/`, are found by id, and are checked when loaded (a missing or repeated id fails loudly)
		- Save format and versioning
		- Regression suite: every Implemented requirement keeps at least one test, every task runs all suites, and a test for an Implemented requirement changes only when the user changes that requirement
		- Test scenario scenes and their shared harness
3. Help the user research how to plan a good game design, so the game design document can be worked on and give a clearer vision of what to focus on during the project.
	- Context:
		- The user wants a clearer overall vision and priorities before and during requirement work.
		- The research should feed into the game design document; it does not decide gameplay (Hard Rule 1).
	- Suggested approach for the agent:
		1. Research established game design planning practices (for example game design documents, design pillars, core loop definition, scope and prioritisation).
		2. Summarise the findings with sources and recommend which practices suit this project.
		3. Ask the user where the game design document should live and how it relates to the requirement files.
4. Guide user to complete answering all the questions
5. Add requirement IDs and Priority, and decide how code and tests cite requirements.
	- Context:
		- Requirements currently have no IDs, Priority or Status. The user decided IDs and Priority are added only once all requirements are decided, so they do not have to be renumbered and reprioritised during requirement work.
		- Until then, the `implement` skill's rule to cite requirement IDs cannot be followed, and `tools/audit_requirements.py` is vacuous: it finds 0 requirements and prints a hardcoded success line.
	- Suggested approach for the agent:
		1. Wait until the user says all requirements are decided.
		2. Agree with the user on the ID format, how Priority and Status are marked, and how code and tests cite IDs.
		3. Add the IDs and Priority to every requirement, then rewrite `tools/audit_requirements.py` to check them.
	- Open: how Status (Draft or Confirmed) is marked before IDs exist.
6. Decide when to rebuild basic infrastructure (networking, save files, title screen, pause menu, test scenario harness).
	- Context:
		- `Requirements/Turn Rules.md` already refers to saving, loading and the title screen, and every gameplay feature must follow host/client rules, so infrastructure may need to come before gameplay systems.
	- Suggested approach for the agent:
		1. Discuss with the user using the `design` skill, after the tag-based object model (Agent Task 2) is decided.

## User Tasks

### Graphics

- This section is managed by the user, ignore this section

1. Figure out art development pipeline
2. Texture for map tiles 48 x 48:
	17. Grass Tile
	18. Dirt Tile
3. Texture for world map tiles 48 x 48:
	19. Field
	20. Forest
	21. Home
4. Draw icons 32 x 32 for:
	22. Sword
5. Draw tree and wood
6. Adjust UI
7. Figure out how cultivation fits into the game
8. Additional local map / biome tiles 48 x 48 (currently using placeholder files in res://assets/tiles/):
	23. Mountain Tile (tile_mountain_placeholder.png)
	24. Cave Tile (tile_cave_placeholder.png)
	25. Beach Tile (tile_beach_placeholder.png)
	26. Ocean / Water Tile (tile_ocean_placeholder.png)
	27. Settlement floor / structure foundation tile (tile_foundation_placeholder.png in home_settlement.tscn)
9. Additional world map tiles 48 x 48:
	28. Mountain
	29. Cave / Dungeon entrance
	30. Beach
	31. Ocean
10. Character & creature sprites (currently all sharing character_test_placeholder.png):
	32. Player character sprite / sprite sheet (directional idle / walk)
	33. Hostile enemy sprites
	34. NPC / Townsfolk sprites
	35. Livestock / Pet sprites (Chicken, Cow, Pets)
11. Draw item & equipment icons 32 x 32 (currently missing icons in res://data/items/ or upcoming):
	36. Weapons & shields: Mace, Spear, Bow, Shield
	37. Tools: Axe (TLS-1), Pickaxe (TLS-2), Shovel (TLS-3)
	38. Armour: Helmet, Chestplate, Leggings, Boots (EQP-2)
	39. Accessories: Necklace, Ring, Cape (EQP-3)
	40. Materials & products: Stone / Ore, Milk (ROL-20), Egg (ROL-20), Land Deed (CLM-2)
12. World object & building part sprites:
	41. Harvestable Rock / Ore deposit (for pickaxe mining)
	42. Walls (blocks movement & vision, front 48x54, side 6x96, BLP-1, BLP-8, BLP-9)
	43. Doors (blocks vision, automatic opening, front 48x54, side 6x96, BLP-2, BLP-8, BLP-9)
	44. Ladders (BLP-3, LAD-1)
	45. Storage Chest (STG-1, SST-1)
	46. Settlement Management Board (SMB-1)

## Development

- This section is managed by the user, ignore this section

1. Review CLAUDE.md
2. Review all requirement documents
3. Answer all questions
