# Questions

- Open questions for the user, sorted into five categories, then grouped by theme.
- Nothing here blocks building. A question is answered when the system it belongs to is built, or after playing it.
- A question only points out a contradiction or a gap: something a planned requirement needs in order to function. Questions that explore possibilities of new content or features do not belong here (see `CLAUDE.md`).
- Partial answers are noted with Known: so only the open part remains.
- Once answered, write the confirmed answer into the matching `Requirements/` file and remove the question here.
- A question keeps its number for good. A new question takes the next unused number, and the number of a removed question is not reused.

# Incomplete Requirements

An existing system or requirement is missing numbers, formulas, catalogs or rules needed to implement it.

## Characters and Progression

1. MAG: Known: MAG is levelled by skills and food like the other core attributes and adds 3 per level to Max SP. Open: its full name (assumed Magic), which skills and foods train it, and the starting MAG and CHA of each species.

## Stats and Survival

2. Sleeping: Known: it restores all HP, SP, Sleep and Stamina and passes 8 in-game hours. Open: how is sleeping started (does it need a bed?)

## Skills

3. Job skills: Known: the Crafting job trains Crafting and the Fishing job trains Fishing. Open: which skill does the Training job train?

## Combat and Hit Rules

4. Wielding style skills: Known: weapon skills feed ToHitBase and Raw Damage and unlock no abilities. Open: what do the levels of the style skills (Two Handed, Dual Wield, Shield, Barehanded, Ranged) do?
5. Wielding style effects on the hit check are to be written later in a different area (your note).
6. Dual Wield: the hit and damage checks use the Weapon Skill, dice and hit bonus of "the weapon", and a character can wield several. Which weapon does an attack use, and does one attack action swing once or once per weapon?

## Settlements and Jobs

7. Starting settlement: Known: it is not related to any NPC settlement. Open: where does it sit on the world map?
8. Settlement expansion: Known: player settlements start at 50 x 50 tiles and can expand up to 100 x 100 tiles. Open: how does a settlement expand, in what steps, and at what cost?

# Clarifying Questions

An existing requirement is ambiguous or incomplete, and its intended meaning needs confirming.

None open.

# Contradiction Questions

Requirements contradict each other, or code, tests or other documents contradict the requirements. These need a decision, not an answer.

9. Disliked trading: a Disliked NPC refuses dialogue, but it also applies a severe trade price penalty, and Store is a dialogue option. Does refusing dialogue leave the Store open, or does the penalty never apply?
84. Save numbers: "Each new game gets the highest existing save number plus one" reuses a deleted number when the deleted save was the highest, but "Deleted save numbers are not reused". Which rule wins? Nothing deletes a save yet, so the highest-plus-one rule is what is built (Save and Load.md, Saving).

# Provisional Equations

Equations an agent constructed so the first version can be built. Each is marked `[Provisional]` in the file named here (see [[README#Provisional Equations]]). Confirm or replace each one after playing it; once confirmed, remove its `[Provisional]` markers and its entry here. These were not chosen by the user.

## Characters and Progression

10. Food exp: raw attribute exp equals the Hunger restored, and food cannot be eaten at full Hunger (Items.md, Edible).
11. Potential: a level-up lowers the temporary part by a tenth of Potential; sleeping restores half of the loss (Progression.md).
12. Flat values: added on top of the formula constants; weight is in grams (Stats.md, Attributes).
13. Healing: `Heal + Max HP × Heal Percent / 100` from food and items (Items.md, Edible).
14. Stamina costs: a 1 in 100 chance per local step, 1 per world map step, 1 per turn of harvesting-type work; no work at 0 Stamina (Stats.md, Stamina Costs).
15. Hunger and Sleep: 10 per clock hour; hungry below a quarter of Max Hunger. The rates assume Max Hunger and Max Sleep of 240, and those species cells are still empty content (Stats.md, Hunger and Sleep Drain).
16. Overweight: damage grows with the excess weight; it cannot defeat the character (Status Effects.md).
17. Sleep fast-forward: 40 times the normal rate; if another player needs time, the rest passes at the normal rate (Turn Rules.md, Pacing).
18. NPC spawn scaling: nothing else makes a higher-level NPC stronger, because a level gives only a trait point. A level L NPC adds `L - 1` to attributes and `2 × (L - 1)` to its starting skills (NPC AI.md, Levelling).

## Skills and Combat

19. Skill links: Sword and Mace train STR, Spear and Heavy Armor train END, Dagger, Bow and Light Armor train DEX, Crossbow and Gun train PER. These decide Parent Attribute in the hit and damage checks (Skills.md, Skill Catalog).
20. Combat exp: Crossbow, Gun, Ranged, Barehanded, Evasion and armor skills all give 10 raw exp per event; Evasion counts a miss whatever the relation (Skills.md, Combat Skill Exp).
21. Production exp: 10 raw exp per turn of the action (Skills.md, Production Skill Exp).
22. Barehanded base roll: the Armor Dice pattern applied to the Barehanded skill, from 1d5 at skill 0 to 2d8 at skill 40, with WIL as Parent Attribute (Hit Rules.md, Damage Check).
23. Throwing: range is `2 + STR / 4`; a thrown item makes a ranged hit check and its damage comes from its weight (Controls.md, Throwing).

## Items and Economy

24. Item value and weight: Quality changes value by 25% per Bonus point; materials give a value and a weight percentage (Items.md).
25. Quality rolls: uncrafted odds are 20/60/15/4/1%; crafted items add Production Power to the roll (Items.md, Rolling Quality).
26. Loot tables: rolled on defeat; the killer's LUK multiplies each Drop Chance (Death.md, Defeat and Drops).
27. Trade prices: CHA Discount tends towards 50, so Buy Price stays above Sell Price at any CHA. Disliked is +50 and Distrustful is +15 (Settlement.md, Trade Prices).
28. Trading exp: `min(1 + Price / 100, 100)` raw exp per purchase (Skills.md, Trading).
29. Shipping: each object sells at 25% of Item Value; the remainder of the split goes out in slot order (Settlement.md, Shipping).
30. Healer cost: 10 times the character exp formula, so 800 Moni at level 1 and 3,500 at level 10 (Settlement.md, NPC Classes).
31. Unpaid master: a player who cannot pay gives what they have, and the rest is forgiven (Companions.md, Moni Confiscation).
32. Master comparisons: weapon and armor stat scores, and food by Nutrition (Companions.md, Confiscation).

## World and Settlements

33. Karma: quests are +2 and -2; breaking or picking up in an NPC settlement is -1. Karma below 0 is evil and Karma starts at 0, so a new player's first pick-up in an NPC settlement makes them evil (Affinity and Karma.md, Karma).
34. Quest Affinity: expiring or abandoning a town quest costs 25 (Quests.md).
35. Town quests: Quest Level, time limit of 12 to 48 hours, monster count and base pay (Quests.md).
36. Job output: Work Output is `1 + curve(Job Skill, 20, 10) / 5`, 100 raw exp per day, and the Farming, Mining and Lumber job skills (Settlement Jobs.md, Work).
37. Personal crafting: 3 turns and 30 raw exp (Buildings.md, Production Stations).
38. Max Population: `Map Width / 5`; it blocks buying and recruiting only (Settlement.md, Settlement Attributes).
39. Enemy count: `min(20, 5 + Danger Rating / 2 + rnd(6))` per wild map (World.md, Enemy Spawning).
40. Crop growth: 3 days on the world clock (Tools.md, Farming).
41. Fishing: 3 turns, and Catch Chance from 50% up to 95% (Tools.md, Fishing).
42. First Slice start: two wild maps, Field and Forest, with no terrain; the player starts on the center tile of the Field map (World.md, Wild Map Generation).
62. Placeholder ground: about 1 tile in 12 is drawn with a second placeholder tile so steps can be seen, with no effect on play, until maps have terrain (World.md, Wild Map Generation).
76. Map exit: until the world map exists, a Trail on each map joins the two; stepping on it arrives on the other Trail for the step's one turn, and an enemy on the far side blocks it (World.md, Entering and Leaving Maps).
77. Second map contents: a second Slime stands 3 tiles right and 2 up from the Forest map's center, as on the Field map (`data/content/slime.json`).
78. Biome ground: Field draws grass and Forest draws forest ground, each scattered with the other's tile (World.md, Map Properties).

94. 0-turn actions: one runs at once even while its player pays off a turn, skips the queue, does not replace the action waiting or under way, and never continues. An action taken on a turn costs at least one turn, and a cost is read when it is paid (Turn Rules.md, What a Turn Costs).

## Objects

63. Attribute levels: the Attributes tag stores only levels gained or lost in play; a level is what tags give plus that (Stats.md, Stat Tags).
64. Placeholder numbers: Human Max HP flat value 10, CHA 0 and MAG 0; the Slime's whole entry, which gives 6 HP and about 11 Barehanded attacks to defeat (Species.md, Base Stats).
65. No class yet: characters have no class tag until classes exist (Characters.md).
66. Slime's group and place: it starts in Default Hostile, 3 tiles right and 2 up from the player (Teams.md, Groups; `data/content/slime.json`).
67. Attack reach: an attack reaches the 8 tiles around the attacker until attack preferences exist (Auto Combat.md, Single Attacks).
68. Combat text: each attack shows its damage, 0 included, or "miss" above the target for 0.8 seconds (Auto Combat.md, Single Attacks).
69. Content files: every JSON file in one folder is read as one; ids stay unique across files, and a removed id goes on a retired list so it is never reused; a new game's placements are content data, by offset from the map center (Objects.md, Content Entries).
70. Content load checks: any problem stops the load and closes the game after a dialog listing them all, a content entry cannot set HP, and a content tag cannot react to events (Objects.md, Content Entries).
71. Exclusive properties at load: only tags working in the same location clash, and an object needs a name and a sprite in every location it can be (Objects.md, Combining Tags and Sprite).
57. Unbuilt tags: the Character tag leaves out the tags of systems not built yet, and they are added when those systems are built (Characters.md).
58. Unplanned tag combinations: any combination is possible, and one that reaches behaviour no requirement plans fails with an error until a rule is added (Game Design.md, Everything Is an Object with Tags).
91. Nowhere: an object can exist in no location, such as a character whose player left or an NPC waiting to respawn, and it holds where it comes back to (Save and Load.md, Save Contents).
92. Worn properties: of an equipped object's working tags, only Protection and Dodge reach the wearer (Equipment.md, Weapons).
93. Tile edges: each tile owns the edge along its top and the edge along its left (Buildings.md).
95. Events: an event names who caused it, or none; each tag and subscribed system can stop it before it takes effect (Objects.md, Tags).
96. Stopped defeat: the object stays on its tile at 0 HP and the next blow that lands tries again; a defeated object leaves its tile last in the action (Death.md, Defeat and Drops).

## Players

72. Joining stand-ins: a joining client takes the lowest free slot, and an empty slot gets a new `player_character` beside the map center, one tile right per slot, until slot picking and character creation exist (Multiplayer.md, Character Slots).
74. Player character group: the content entry is in Default Friendly and a slot moves it to that player's group (Teams.md, Groups).
75. Name colours: deep sky blue, lime green, tomato red and white (Teams.md, Display).
85. Game port: a session uses UDP port 7777, with no way to change it in the game (Multiplayer.md, Joining).
86. Full session: a client beyond the fourth player is told the session is full and stays on the Title Screen (Multiplayer.md, Joining).
87. Coming back: a character returns to the map and tile it left, and still owes its Next Turn; a save stores it there, as a load takes it off the map again (Multiplayer.md, Character Slots; Save and Load.md, Save Contents).
88. Bad client input: anything of the wrong shape is logged and ignored, and the client stays connected (Multiplayer.md, Host Controls).
89. Title Screen New Game: it starts the game at once until Character Creation exists. While connecting, New Game and Join Game wait, and an unanswered address ends after about 30 seconds, which is the connection's own timeout (User Interface.md, Title Screen).
90. Message after a load: clients see "The host loaded a save." (Save and Load.md, Loading).
79. Save number: a game takes its number on its first save, until Character Creation exists (Save and Load.md, Saving).
80. Save version: a save carries a number and only that exact number loads; there is no upgrading of old saves (Save and Load.md, Loading).
81. Refused saves: the current game goes on, and the Save List shows the reasons (Save and Load.md, Loading).
83. Tag properties in a save: only what a copy has on top of its declaration, so changed content data reaches existing saves (Save and Load.md, Save Contents). The Pause Menu shows a save's result as one line (User Interface.md, Pause Menu).

## Controls

59. Held movement keys: the step repeats each time the player's turn comes; a press before then queues the step, and a release never does (Controls.md, Controls).
60. Diagonal into a map edge: the step is blocked and does not slide along the edge (Controls.md, Controls).
61. Paying off a one-turn action: time moves until the player's Next Turn reaches 0, as for a multi-turn action (Turn Rules.md, When Time Moves).
100. Group relations: a group's relation with itself cannot change (Teams.md, Relations), and a save stores only the relations that differ from their defaults (Save and Load.md, Save Contents).
101. Scheduled effects: one happens on exactly its tick, before Actors ready on that tick, and several on one tick happen in the order they were scheduled (Time.md, World Clock). A save stores what is not yet due (Save and Load.md, Save Contents).
102. Start of a turn: it comes after paying and before the action; if it defeats the Actor or makes the action impossible, the action is dropped and the turn stays spent (Turn Rules.md, What a Turn Costs).
98. Nearest reachable tile: measured in steps as if the map were open, with ties going to the tile reached in the fewest turns (Controls.md, Pathfinding).
99. Exits on a walk: a walk steps onto a map exit only when that tile is its destination, so it never leaves the map by passing through (Controls.md, Pathfinding).
97. Tooltip's interaction lines: they come last, one line for each button that has something to do, in the order left, right, middle (Controls.md, Mouse Buttons).

# Deferred Questions

Questions for systems deferred from the first version (see [[README#First-Version Scope]]). They wait until their system is brought into scope.

## Cultivation

43. Elements: what value range do the elements have? Only cultivation tiers and breakthroughs raise them.
44. Meditation: Stats.md lists meditation as a way to restore SP. How does meditation work, and how much SP does it restore?
45. Breakthrough failure effects: Known: Starvation and Fatigue are defined (Status Effects.md). Open: what are the duration, stacking and penalty of the breakthrough failure effects?
46. Breakthrough exp: Known: a breakthrough needs enough cultivation exp from manuals and an elemental breakthrough manual, with no other requirements. Open: how much cultivation exp does each tier need, and how much does a manual give?
47. Breakthrough failure: which stats are permanently reduced, and by how much?
48. Cultivation: what is each map's max SP, and how fast does map SP regenerate?
49. Cultivation: what is element affinity from manuals, and how much does each reading give?
50. Manuals: where are cultivation and breakthrough manuals obtained, and can NPCs read them?
51. Cultivation: Known: each breakthrough manual gives a different stat bonus. Open: must the manual match the character's element?

## Offspring and Livestock Production

52. Eggs: what percentage of eggs are fertilized, and how long does a fertilized egg take to hatch?
53. Pasture: Known: each livestock consumes a fixed amount per day; a higher skill raises the success rate up to 50%. Open: how much pasture, and how much does each skill level raise the rate?

## Dungeons

54. Dungeons: Known: several layers, higher Danger than wild maps, reset weekly. Open: how many layers (fixed or random), and does Danger rise per layer?

## Humiliation

55. Humiliation growth from deaths: what is the exact increase per death after day 90?

## Minigames

56. Taiko Drum: what are the scoring rules and the target score?
