# Task List

## Agent Task

1. Work with the user to design a tag-based object model ("everything is an object") before the requirements are finished. This is the user's unrefined vision, not a requirement. Nothing here is Confirmed; every gameplay detail must still be asked (Hard Rule 1).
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
	- Decisions confirmed by the user (from the `design` discussion; not yet written into requirements):
		- Goal: the flexibility is for gameplay, not only for development. Ridiculous objects, such as one that is an NPC when put down and an armor piece when worn, must be possible to implement from the start, even if gameplay does not use them yet.
		- Model (design Option B): mechanic tags (such as Item, Edible, Actor, Placeable, Container, Station, Dialogue) are defined in requirements and code. Each mechanic tag declares its properties, the tags it requires, the interactions it contributes, the stat modifiers it contributes and the events it reacts to. Content entries (such as "12 in 1 Body Wash", Human, Warrior) are named bundles of tags with values.
		- Composition rules decided once make combinations work without a rule per combination.
		- Traits, status effects, species and classes are all tags (design Option D). An NPC's class is what was called its role; the term "role" is no longer used. They differ in lifetime: permanent, temporary or removable.
		- A sub-tag is a tag that requires another tag and plugs into it. Example: a Merchant tag requires Dialogue and adds a Store option to it; a Therapist tag adds a Humiliation Treatment option.
		- Some tags are exclusive (at most one per object).
		- Classes are not hard-coded to be exclusive, but in the current version no non-exploit way to stack classes exists.
		- There are no separate PC and NPC tags. Each object is either controlled by a player or controlled by the computer, and a tag can make what it contributes depend on that. Example: Store appears only when the holder is controlled by the computer.
		- Players see tags and their descriptions in game, so they have the information they need without a wiki.
		- A character that has the Food tag can be eaten.
		- Location is a state every object has (such as on a tile, in an inventory, equipped, held, in a container); it informs other tags how to behave.
		- First version: only the tags that apply to the object's current location work. Example: a merchant worn as armor works only as armor; it cannot attack, act or sell. Restrictions may be lifted later (for example, opening the Store from the equipment slot by middle-clicking it).
		- Click resolution, in order:
			1. The player's own state (carrying, grabbing, holding a tool)
			2. The relation (for example, Enemy: left click attacks, right click starts Auto Combat)
			3. The object's primary interaction (left click) and secondary interaction (right click), declared by each content entry; each must be an interaction one of the object's tags provides
			- Middle click lists every interaction of every tag.
		- When two tags give the same property, the property declares how they combine (such as add, highest wins, combine lists, exclusive).
		- Eating an object applies only its Food tag and related food tags (such as Nutrition or food stat bonuses). The eaten object disappears, as food does; this includes an eaten character. Nothing else happens: no death, respawn or Karma rules apply. Those are new content and not the focus of the current version.
		- An object with turns that is inside an inventory or container stops taking turns. Everything else about it stays the same.
		- Mechanic tags belong in requirements; content entries with their numbers belong in content data files the user writes or approves (recorded in CLAUDE.md).
	- Still open:
		- Which rule each property uses when two tags give it.
		- Content data format and location.
		- Weekly reset of an object a player dropped on a wild map. Proposal awaiting the user's answer: it is deleted like any player-dropped item, unless it is Consistent, Respawns or has a companion status; those are moved to where they would respawn instead, so a reset never destroys a unique or recruited NPC (Game Design: one wrong decision never ruins a save).
		- One ranked list of tags. Proposal awaiting the user's answer: a single ordered list of tags decides layer 3 of click resolution (the highest-ranked tag offering a left-click or right-click interaction wins), the inventory right-click action, the order of objects sharing a tile, and the Info Hub order. A content entry may override its own left-click and right-click. This would replace the decision that every content entry declares its primary and secondary interaction.
		- Info Hub. Proposal awaiting the user's answer: it shows any object with the Attributes tag, and only the rows for the tags the object has (a crate shows its name and HP).
		- Offspring of a parent with several species: does it inherit all species of one parent, or one species tag picked from either parent?
		- The STR part of the Max Carry Weight formula and the Max SP formula (the user is looking for references).
		- What Starvation and Fatigue do (removed from the status effect catalog until defined).
		- Chest filter with three states per category box (empty, ticked, crossed out). Proposal awaiting the user's answer: an object is accepted when it has at least one ticked category tag and no crossed-out category tag; if no box is ticked, the chest accepts every object without a crossed-out tag.
	- Step 3, chunk 1 (Characters) decisions:
		- `Characters.md` maps to tags as proposed: its list of what a character has becomes the tags a Character tag requires; parts that non-characters also use (such as Inventory, and Body for equipment slots) become independent tags.
		- An Actor tag gives energy and turns. A Character tag is a bundle of Actor with the stat tags (see chunk 2), Body, Appearance and Humiliation.
		- Only objects with HP can be attacked.
		- Species, class and appearance options, base stats, starting skills, starting traits and equipment slots per species group are content data. The user will define which species have a ranged slot.
		- Order: the species sets a starting value, then the class adds its modifier. A class modifier always adds.
		- Species, Class and Gender are not exclusive.
		- Gender has no mechanic; it is a roleplay choice. Gender tags (for example "it is a boy" and "it is a girl") can be on the same object.
		- A class added mid-game adds its flat stat bonus.
		- Species combine like classes: each Species tag adds its values, including equipment slot counts (for example, 2 hands plus 8 hands is 10 hands). A Species tag added mid-game also adds. This may change later if it proves too strong.
		- An object has one sprite. It is used both on the map and as the inventory icon. Every sprite, of characters and items alike, is 48 x 48.
		- Every sprite and portrait is a placeholder until the art is made. A missing sprite or portrait fails loudly; it is never substituted.
		- Any object can have status effects, not only characters.
		- Every character has a tool belt; it is only used while the character is controlled by a player.
		- `Questions.md` is outdated and is left alone until the requirement work is done.
		- When an object gets a tag, it also gets every tag that tag requires.
		- Every character requires Inventory, at least one species tag and at least one class tag. Gender is optional: Girl, Boy, both or neither.
		- Tag lifetimes: permanent (never removed, never expires), temporary (expires after some time), removable (does not expire; something in the game can remove it).
		- Starvation and Fatigue are removed from the status effect catalog until what they do is defined.
	- Step 3, chunk 2 (Stats, Progression, Skills, Cultivation) decisions:
		- Stats live in small tags (design Option B): Health (HP), Spirit (SP), Stamina, Hunger, Sleep, Attributes, Skills, Progression and Cultivation. The Character tag bundles them.
		- Skills requires Attributes. Tags with stats derived from attributes (such as Max HP, Max Stamina, Max Carry Weight) require Attributes too.
		- CHA becomes the seventh attribute, levelled like STR, END, DEX, PER, LER and WIL.
		- SPD and LUK are also attributes, with Potential and everything else other attributes have, but they are rarer and are not raised by skills or food.
		- Max Carry Weight is a flat value plus the STR-based amount. An inventory with 0 Max Carry Weight is limited only by its slots.
		- Code allows a character without the Evasion skill. There is no special Evasion rule; Evasion level 1 goes into the species' starting skills as content, so a species can also have none.
		- Attacking an object that has HP but no group (like a training dummy) gives combat skill exp.
		- Maps keep their own mechanics for now; they are not objects. This may change during development.
		- Derived maxima (such as Max HP and Max Carry Weight) are a flat value from content plus the attribute formula. An object with a derived stat has the Attributes tag, even if every attribute is 0.
		- Actor requires Attributes, because energy comes from SPD.
		- What raises SPD and LUK, and which skills and foods train CHA, are decided later.
		- What is requirements and what is content: anything a rule refers to by name (stats, skills, slot kinds, tiers, status effects and traits with their own rules) stays in requirements; anything no rule names (a specific species, item, class, flat-bonus trait) is content. Tuning numbers of mechanics stay in requirements for now.
		- Manuals have a Readable tag that works like Edible, with effects when read.
		- A breakthrough gives the character a temporary Breaking Through status effect that stops it moving or acting.
		- Defeat and drops: an object that comes back after defeat (players, recruited NPCs, NPCs that respawn) keeps its inventory and equipment. An object that is gone for good (ordinary enemies, named monsters, random NPCs, crates) disappears and drops its inventory and equipment on its tile.
		- Lactation and Egg Laying train END. A cultivation manual is used up when read.
		- Stat tag contents: Attributes holds every attribute's level, exp and Potential; Skills holds skill levels, exp and Potential; Progression holds character level, character exp and trait points; Cultivation holds the tier and cultivation exp.
		- For chunk 4: the death penalty can pick CHA. Whether the Humiliation debuff lowers CHA is decided later.
	- Step 3, chunk 3 (Items, Inventory, Equipment, Tools, Buildings) decisions:
		- Item requires Material and Quality. The stack limit (1 to 999) is a property of the Item tag; each content entry sets its value.
		- Item value is a base value from the content entry, modified by material and quality. The formula is still open.
		- Item categories become tags (such as Melee Weapon, Head Gear, Ingredient, Production Station); "Other" disappears. Some tags are marked as category tags; these appear in chest filters and as the item's type in tooltips.
		- A chest accepts an object when any of its category tags is accepted (see Still open for the three-state filter).
		- Drink is a category tag that requires Edible; it adds no new mechanic.
		- Moni is an item with a Currency tag.
		- Inventory is exclusive: an object has at most one. Its slot count is a content value (characters and chests have 100 today).
		- Objects stack only when every tag value is identical. Objects with Actor never stack (stack limit 1).
		- Walking onto a tile picks up only objects without Actor. Picking up an object with Actor needs an explicit Pick or Grab.
		- Fast-equip tries slot kinds in the order hands, ranged, head, body, legs, feet (the order `Species.md` lists them).
		- A weapon has exactly one weapon type (Sword, Mace, Spear, Dagger, Bow, Crossbow, Gun); weapon-type tags are exclusive. This keeps the hit check to one Weapon Skill. A weapon can still have any non-weapon tags (character, tool, food and so on).
		- The weapon type decides the trained skill. The dice (Dice Count, Dice Sides, Bonus) belong to the weapon.
		- Each equip tag declares the slot kinds it fits. Armor is a tag with a slot kind, Light or Heavy, Protection and Dodge.
		- The Equipment Catalog (specific weapons and armor with their numbers) is content.
		- Trees, rocks and ore are objects with a Harvestable tag (naming the tool kind and the output) and an Obstacle tag. Tiles (grass, dirt, tilled ground) stay map mechanics.
		- Tool kinds and the skill each trains stay in requirements; specific tools and outputs are content. An item with several tool-kind tags works as each of them.
		- Walls, doors and ladders become mechanic tags (such as Edge Placed, Blocks Movement, Blocks Vision, Door); specific walls and doors are content.
		- A Station tag names its production skill; the five stations are content. Any object can have the Station tag, including a character. The Settlement Management Board is its own tag.
		- Edible is the mechanic tag; Food and Drink are category tags that require Edible. Helmet, Chestplate, Leggings and Boots are content. The Weapon category covers hand and ranged slots, and Shield stays listed under it as a filter category.
		- The storage filter's "any category" rule is in `Settlement.md` for now; when chunk 6 is written, say if it fits better elsewhere.
	- Step 3, chunk 4 (Combat, Hit Rules, Auto Combat, Arithmetic, Death, Humiliation) decisions:
		- Shield stays in hand slots. It is its own tag (Protection and Dodge, fits hand slots), not a weapon type, and it is exclusive with weapon types: a hand item is either a weapon or a shield. Wielding styles stay as they are. (A separate shield slot was rejected: it would make shields free and break the hand-based wielding styles.)
		- An object without the Skills tag counts every skill as level 0. An object without equipment has 0 Protection and 0 Dodge.
		- Every object with Health offers Attack in its middle-click menu, so objects with no relation (like a dummy or crate) can be attacked.
		- The death penalty can pick STR, END, DEX, PER, LER, WIL and CHA. It cannot pick SPD or LUK; that penalty would be too great.
		- Player control requires the Character tag.
		- Only objects with the Character tag offer challenge duels.
		- Auto Combat Preferences belong to the Actor tag.
		- Humble and Brat are trait tags with their own rules; they stay in requirements.
		- `Combat.md`, `Hit Rules.md`, `Auto Combat.md` and `Arithmetic.md` otherwise stay as they are.
		- Talking to an NPC opens its dialogue; which click does this waits for click resolution (see the ranked tag list proposal under Still open). NPC means a computer-controlled character and player character a player-controlled one (Terminology in `Objects.md`).
		- Therapy cost becomes `Humiliation × a random whole number from 100 to 500` Moni (every whole number equally likely), replacing `round(100 × Humiliation × Random(1.0 to 5.0))`, so it uses only integers as `Arithmetic.md` requires.
	- Step 3, chunk 5 (NPC AI, Teams, Affinity and Karma, Companions) decisions:
		- The NPC Design Principle is folded into the tag model, which applies it to every object.
		- Group membership comes with Actor: every Actor is in exactly one group; objects without Actor (a dummy, a crate) have none.
		- Affinity is its own tag, included in Character. Only objects with Affinity can be gifted and have Affinity tiers. Each tracks a separate Affinity towards each player character, up to 4 (one per character slot). Player-controlled characters do not track Affinity.
		- The NPC kinds (Unique, Persistent generated, Fixed-role, Random, Boss monster, Named monster, Ordinary enemy) dissolve into tags: Consistent, Respawns, Replaced, Wanders and a starting group. The kind names survive only as content presets.
		- AI behaviours are tags on computer-controlled Actors (such as Wanders, Party Follower, Selfish). A Master that is not yet a resident has Selfish.
		- Player control and computer control sit above Auto Combat: both can act through Auto Combat, and the computer controller will also have its own actions that Auto Combat does not cover.
		- Companion statuses are tags in three groups, at most one tag per group, each recording who it belongs to: ownership (Pet, Slave, Master; a player), settlement status (Resident, Livestock; a settlement), assignment (Job, Party Member; a settlement job or a player's party). Conversion, banishing and paying off a master swap or remove these tags.
		- Sight range is a value set per species as content, and future mechanics may raise it.
		- A fertilized egg has a Hatches tag. Hatching removes the egg and creates a new object; the egg does not become the creature.
		- Objects with no group show their names in white, like Neutral characters.
		- Karma sits on Character and changes only while the character is controlled by a player.
		- Wanders and starting group of the other NPC presets stay "not defined yet"; the user will rethink enemy groupings later. Boss monsters drop their loot and never respawn. A paid-off master becomes a Pet; "Pet" means companion and may be renamed later.
	- Step 3, chunks 6 and 7 (Settlement, Settlement Jobs, World, Time, Quests, Controls, User Interface, Multiplayer, Save and Load, Turn Rules, Minigames) decisions:
		- Storage is a tag that requires Inventory and holds the shared toggle, the filter and the priority slider. Any object can have it. The private/shared toggle is kept only in `Settlement.md`; `Settlement Jobs.md` refers to it.
		- Livestock requires Character.
		- Biomes and spawn lists (which content entries spawn where) are content. When biome behaviour is decided later, it can be broken into map tags the same way.
		- Land Deed and Relocation Deed are use-effect tags on items, like Edible and Readable.
		- Character creation picks one species, one class and one gender. Whether a species or class can be picked in character creation is a flag on its content entry.
		- The Blacksmith no longer repairs gear (no durability rule exists); it keeps selling equipment (weapons and armor).
		- Age is removed from the Info Hub until it is needed.
		- Character creation picks exactly one gender (Girl or Boy); both or none is possible only later in the game.
		- Roles are classes. NPCs and player characters can have every class, with the same stat, skill and trait bonuses. Some classes add Dialogue options (General Merchant adds Store, Therapist adds Humiliation Treatment); they appear only while the character is controlled by the computer. The term "role" is dropped ("NPC Roles" became "NPC Classes", "Fixed-role NPC" became "Fixed-class NPC").
		- The storage filter stays in `Settlement.md` with the rest of the Storage tag.
		- Every class works for player characters; not every class can be picked in character creation yet, and more become pickable during development.
		- Field Interactions: the object rows are replaced by click resolution; a smaller table keeps the player-state, Tile and Outside-the-map rows (accepted for now).
		- Mappings below were confirmed by the user while writing the requirements:
			- Claiming, deed prices, Home Settlement, Population, ladders, the production queue, work at 12:00, livestock production, map sizes, Danger, fog of war, the world map, roads, dungeons, the clock, calendar, weekly cycle, quests, mouse buttons, pathfinding, throwing, gifts, title screen, pause menu, save list, settings, HUD, logs, `Multiplayer.md`, `Minigames.md` and the saving and loading rules stay as they are.
			- Carrying, placing and retrieving furniture, walls and doors are mechanics of a Placeable tag; what hammer dismantling returns is content.
			- Quest currencies are content: items with the Currency tag, one per quest type.
			- Pick, Grab as Item, Grab as Furniture, Grab as Character and Hold as Tool are interactions contributed by tags (Item, Placeable, Character, Tool). Item contributes Grab as Furniture, since any item that fits in the inventory can be grabbed as furniture.
			- The Field Interactions table is replaced by the click resolution rule; only the order between several objects on one tile is still needed.
			- The inventory tooltip shows the category tags as the item's type and lists the object's tags.
			- The Inventory Window shows the slot count of the player character's Inventory (a content value) instead of a fixed 100.
			- A save stores every object with its tags and their own values; totals (such as stacked species values) are calculated, not saved.
			- Turn Rules wording: every Actor (not every character) has energy; player-controlled characters act before computer-controlled ones.
	- Ideas raised, not decided:
		- Placed objects could contribute to their map's properties (for example a spirit stone raising map max SP). This could become the base for feng shui, which `Game Design.md` says affects more than cultivation. Discuss in chunk 6 or later.
	- Conflicts found in the requirements, not yet resolved:
		- `Species.md` lists a ranged slot but its slot table has no Ranged column; the user will define ranged slots per species as content.
	- Progress and next steps:
		- Steps 1 and 2 are done. Step 3 chunks 1 to 7 have been discussed; the proposals under Still open still need the user's answer. Chunk 4 found that barehanded and ranged base rolls are still undecided, so an object without a weapon cannot deal damage yet.
		- Requirements writing: chunks 1 to 7 and the general model (`Requirements/Objects.md`) are written. Missing formulas and rules are written as "not defined yet" in the requirement files, so searching for that phrase lists them.
		- Next: the `design` discussion continues with the Still open items and step 4 (content data format and location). Missing formulas and rules in the requirement files are marked "not defined yet".
		- Later chunks may change earlier decisions; when they do, update the decision here and the requirement it was written into.
	- Suggested approach for the agent:
		1. Use the `design` skill; search every requirement file for species, class, item, NPC, character and role terms that would become tags.
		2. Help the user define what a tag is, what a tag can contain (properties, sub-tags, effects), and how tags interact or conflict.
		3. Propose which existing requirements become generic tag mechanics and which tables become content data. Work in these chunks, one per discussion round:
			1. Characters: Characters, Species, Class, Appearance, Traits, Status Effects
			2. Stats and progression: Stats, Progression, Skills, Cultivation
			3. Items and building: Items, Inventory, Equipment, Tools, Buildings
			4. Combat and defeat: Combat, Hit Rules, Auto Combat, Arithmetic, Death, Humiliation
			5. NPCs and relationships: NPC AI, Teams, Affinity and Karma, Companions
			6. Settlements and world: Settlement, Settlement Jobs, World, Time, Quests
			7. Interface and sessions: Controls, User Interface, Multiplayer, Save and Load, Turn Rules, Minigames
		4. Agree with the user on a content data format and location.
		5. Write only what the user confirms into requirements; move undecided parts to `Drafts/IDEAS.md` or `Questions.md`.
	- Input for the new `Documentation/Architecture.md` (now empty, to be written from scratch once the tag model is decided; proposals from the legacy cleanup, not decisions):
		- Folder layout, and where each kind of code goes
		- Host and client rules every feature follows
		- Merged values are calculated, not saved: a save stores each tag's own values, and totals (such as stacked species or class values) are calculated when needed, so a change of merge rule needs no save migration (decided during the tag model discussion)
		- How failures are reported, with no fallbacks. The old code relied on fallbacks (default values on missing save keys, empty results on failed loads, a substitute icon for missing icons); do not repeat that pattern
		- Data layout: content entries (items, species, classes and similar) live as data files outside `Documentation/Requirements/`, are found by id, and are checked when loaded (a missing or repeated id fails loudly)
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
4. Draw icons 48 x 48 for:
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
11. Draw item & equipment icons 48 x 48 (currently missing icons in res://data/items/ or upcoming):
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
