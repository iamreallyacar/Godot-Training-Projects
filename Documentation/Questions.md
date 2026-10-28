# Questions

- Undecided design questions, grouped by theme.
- Questions already answered by the requirements have been removed. Partial answers are noted with Known: so only the open part remains.
- Once answered, write the confirmed answer into the matching `Requirements/` file and remove the question here.

## Characters and Progression

1. Starting attribute levels: Known: starting attribute and skill levels are decided by species and class (Progression.md); the attributes are STR, END, DEX, PER, LER and WIL. Open: do attributes start at level 1 by default? Are the species Max HP, Max SP and Max Stamina values base values that attribute scaling adds to, or does the scaling replace them?
2. Food attribute exp: Known: food gives raw attribute exp to its one related attribute. Open: how much raw attribute exp does food give, and what prevents infinite eating (hunger cap, cooldown)?
3. Dual-wield attribute exp: dual-wielding grants 10 raw exp each to main hand, off hand and Dual Wield skills (Skills.md), so one attack trains DEX (through Dual Wield) plus the attribute of each weapon skill. Is this intended?
4. Trait fruits: can a character eat a trait fruit without enough trait points? (Assumed no.)
5. Species abilities: do animal/bird/insect/arachnid species have distinct abilities (flight, venom, diet), or only stat and slot differences?
6. Personality: what personalities exist besides Humble and Brat, and do they affect anything besides Humiliation (idle chatter, job output)?

## Stats and Survival

7. HP and SP regeneration: Known: HP is restored by rest, food and items; SP by sleep and meditation (Stats.md catalog). Open: is there natural regeneration per turn or per hour, and how much?
8. Stamina: Known: consumed when performing actions (catalog: movement and harvesting), restored by sleeping. Open: which actions cost how much, and does anything else restore it?
9. Sleeping: how does sleeping work (bed interaction, duration, how much Sleep/Stamina it restores, how turns pass)?
10. Status effects: what are the duration, stacking and penalty of Starvation, Fatigue and breakthrough failure effects? What happens when Hunger or Sleep reaches zero (HP loss, stat penalties, fainting)?

## Combat

11. Damage formulas: `Combat.md` has no damage formula. Known: Melee Damage is scaled by STR and reduced by Def; spell and mystical art damage scales with LER, Spiritual adds to it, and Res reduces it. Open: the exact formulas. Should the code's `max(1, Atk - Def)` become the Melee Damage requirement?
12. Hit Rules terms: what do `curve(a, 50, 25)` and `rnd(n)` do exactly? What are the default Acc and Eva?
13. Skill level benefits: Known: weapon skill feeds ToHitBase; Spiritual adds to spell and mystical art damage. Open: do weapon skills add damage or unlock abilities? What specific combat bonuses do the Two Handed, Dual Wield, Shield, Barehanded, Ranged and Spiritual styles grant?
14. Ranged and reach: Known: the equipment catalog says bow range 5, spear "high reach". Open: confirm bow range; do bows use ammunition; does a spear reach 2 tiles; is "close" in Adaptive/Spellsword strictly adjacent?
15. Hostile leash: Known: sight is a 7-tile circle and hostiles chase enemies they see. Open: does a hostile stop chasing as soon as the enemy leaves sight, or keep pursuing?
16. Auto Combat preferences: Known: the in-game Settings has an Auto Attack Settings section; party members have AI settings. Open: where are companion preferences set, and what are the defaults for new characters and companions?

## Death

19. Day 90 scope: is day 90 counted on the world calendar or by each character's own days?
20. Death stat penalty: Known: the attribute is picked from the attributes (STR, END, DEX, PER, LER, WIL) and its level is reduced. Open: does "up to 5" mean 1–5 levels chosen at random (uniform?), and can a level drop below its starting value or 0?
21. Humiliation growth from deaths: what is the exact increase per death after day 90?

## Magic and Cultivation

22. Spells and mystical arts: where are they learned, what does each cost in SP, and who can cast them?
23. Tier bonuses: is the Potential bonus (+25, +50) cumulative or absolute per tier, and is it +25 points or +25%?
24. Breakthrough thresholds: what are the minimum Feng Shui rating and the element threshold per tier? How much cultivation exp does each tier need, and how much does a manual give?
25. Feng Shui: is it a property of a tile, a room or a settlement, and how is it raised?
26. Manuals: where are cultivation and breakthrough manuals obtained, and can NPCs read them?
27. Breakthrough failure: which stats are permanently reduced, and by how much?

## NPCs, Teams and AI

28. Default groups: Known: fixed-role NPCs start Default Friendly, random NPCs Default Neutral. Open: which default group do Unique NPCs, Persistent generated NPCs, boss, named and ordinary monsters start in?
29. NPC tool belt: does an NPC use its tool belt?
30. NPC therapy: can an NPC be treated by a Therapist?

## Relationships (Affinity, Karma, Humiliation, Companions)

31. Affinity sources and decay: Known: gifts (1 per 100 Moni of value, once per day), quest failure, master rules. Open: do other actions change Affinity (dialogue, quests, fighting alongside)? Does Affinity decay? How much does an expired/abandoned quest lower it?
32. Karma amounts: how much do completing and failing quests, breaking things and picking things up change Karma?
33. Trade price penalties: how large are the Disliked (severe) and Distrustful (minor) penalties?
34. Memory of Defeat removal: can stacks be removed (winning a duel, time, payment, items)?
35. Master Moni confiscation: what happens if the player cannot pay?
36. Eggs: what percentage of eggs are fertilized, and how long does a fertilized egg take to hatch?

## Settlements and Jobs

37. Max Population: what decides a settlement's max Population (beds, houses, food)?
38. Starting settlement: where does it sit on the world map, and is it related to an NPC "starting town"?
39. Relocation Deed: Known: moves a player settlement to another world map tile. Open: which tiles are valid, and what happens to the old tile?
40. Land Deeds and dungeons: can a dungeon be claimed, or only wild maps?
41. Healer cost: Known: based on the level of companions revived. Open: the formula.
42. Settlement storage: Known: settlement storage uses chests in the settlement. Open: does it mean all chests or only shared chests (for crafting, work output, Settlement Management Board)?
43. Chest priority: what range does the priority slider have, and what breaks a tie?
44. Job output: what and how much does each resident job (Farming, Lumber, Mining, Fishing, Training, Crafting) produce per day?
45. Pasture: how much pasture does one livestock consume per day, and how does skill raise the production rate (per level)?
46. Exploration teams: how are they directed, what do they gather per biome, do they face danger, and when is their output calculated?
47. Fertility: does settlement fertility still exist, and if so how does it change?
48. Settlement threats: can NPC factions attack player settlements?

## World, Time and Maps

49. Dungeons: Known: several layers, higher Danger than wild maps, reset weekly. Open: how many layers (fixed or random), does Danger rise per layer, are there bosses or unique chests?
50. NPC settlement size: what size is each hand-designed NPC settlement?
51. Starting time: Known: Sunday, Day 1 of Month 1. Open: what time of day? Are months named, and is there a year count?
52. Roads: do roads also connect dungeons or player settlements, or only NPC settlements?
53. Minimap: what does the minimap show, given the world map has no fog?
54. Map markers: are markers per player or shared?
55. Danger offset: is the -5 to +5 offset (and the -3 to +3 enemy level offset) uniform over whole numbers?
56. Animation pace: Known: 0.2s base, governed by mean player speed (TR). Open: the exact formula.
57. Seasons and weather: do they exist, and do they affect crops or visibility?

## Economy, Items and Quests

58. Item value: Known: calculated from type, material and quality. Open: the formula.
59. Equipment: what do equipment pieces give beyond base stats (affixes, traits, durability)? Do monsters have loot tables?
60. Moni sources: where does Moni come from besides selling items (taxes, chests, bounties)?
61. Recipes and quality: Known: production skills unlock recipes and raise quality. Open: which recipe unlocks at which level, and how is quality calculated?
62. Town quests: what unit is the time limit in, and how is an Item Delivery quest turned in when taken from a board?

## Multiplayer and Saving

63. Multiplayer sleep: when players are on different maps, does time skip only when everyone sleeps, or can each sleep independently?
64. Save file numbering: does "next free number" mean the lowest unused number or highest plus one?

## User Interface and Controls

65. Party list: is there a party list in the UI?
66. Tool Belt hotkeys: can Tool Belt slots be used with keys 1–0?
67. Dialogue presentation: branching dialogue trees, speech bubbles or simple prompts?
68. Accessibility: are colorblind or text-scaling options planned?

## Minigames

69. Taiko Drum: what are the scoring rules, the target score and the number of songs?

---

## Conflicts Found in Requirements

These were found while checking the questions; they need a decision, not an answer.

73. Recruitment: NPC AI.md says any NPC can be recruited when its Affinity is high enough; Humiliation.md says it must first be defeated in a challenge duel.
74. Code vs. Progression.md: `progression.gd` still uses 500 + 300 × level, 1 character exp per skill exp and 10% attribute exp; Progression.md now uses 50 + 30 × level, 10 character exp per skill level-up, and each skill trains one attribute with raw attribute exp equal to the skill exp gained.
131. Skills.md: Lactation and Egg Laying "train Max Stamina", but Max Stamina is no longer levelled; only STR, END, DEX, PER, LER and WIL are.
132. Code vs. requirements: the code, tests, Architecture.md and Test Instructions.md still use Atk, Def, Mys and Res as levelled attributes, the Casting and Mystical Arts skills, the Collection category and per-skill attribute percentages.

## Meta

75. Terminology audit: standardise "turn/tick", "companion/party member" and "enemy/hostile" across older documents.

## Turn Rules, Stats, Skills, Species and Class

77. Turn Rules: what does "governed by the mean player Spd" do to the 0.2 s pacing?
78. Stats: what consumes Stamina (movement, harvesting, all actions), how fast do Hunger and Sleep drain, and what happens at 0?
79. Stats: how is HP restored by rest, and what is meditation for SP?
80. Stats: what value range do the elements have?
81. Stats: does the Humiliation debuff lower Max HP and Spd too ("all stats")?
82. Skills: what recipes do production skills unlock, and at which levels?
83. Skills: what are spells, and where does the player get them?
84. Species: the new attribute columns (STR, END, DEX, PER, LER, WIL) are blank for every species; only Human and Ant have mostly complete rows, and the Elf, Dwarf and animal rows are partly blank.
85. Potential: what does the temporary part drop by per level-up, and how is it replenished?
86. Species: what do the bracket numbers in Base Stats mean? Octopus was put in a new Cephalopod group (assumption).
87. Skills: which skill do the Settlement Jobs (Training, Crafting, Fishing) train?
88. Skills: does the double exp for two-handing go to the weapon skill, the Two-handed skill, or both?
89. Class: Warrior's +5 Def and Cultivator's +5 Mys / +5 Res were removed (Mys no longer exists; Def and Res come only from gear, traits and buffs). Cultivator now has no starting stat modifiers, skills or traits. What replaces them, and should class modifiers be given as attribute levels?
90. Class and Progression: do species and class set starting attribute and skill levels, or only starting stat values?
91. Are NPC roles (Healer, Blacksmith, Adventurer and so on) classes?
92. Which species can players pick in character creation?
93. Objects.md still says main hand and off hand (to fix when Objects is inspected).

## Items, Objects and Auto Combat

95. Items: what are the quality levels, the materials and the item value formula?
96. Items: which category does Pasture belong to? Which attribute does each food train and how much Hunger does it restore?
97. Items: which actions are in the middle-click context menu besides Grab?
98. Items: which slot does right-click fast-equip use when several slots fit?
99. Objects: wall, door and ladder sprite sizes (48x54, 6x96, 48x48) are art specs. Move to Asset List.md?
100. Auto Combat: what are the Attack, Targeting and Chase options when SP is 0, no ranged weapon is equipped, or no target is in sight?
101. Auto Combat: is the Targeting preference used only when Switch Target picks a new target?
102. Auto Combat: should a left-click on a distant Enemy walk in and melee, or attack with the ranged weapon at once? You are undecided; could be a game setting.
103. Auto Combat: do party members use the same attack, targeting and chase preferences as the player?
104. Armor: how many Light or Heavy pieces count as wearing Light or Heavy armor?

## Controls, Combat and Minigames

106. Controls: how does WASD move diagonally (which keys)?
107. Controls: how close to the map edge counts as "near" when left-clicking outside the map to exit to the world map?
108. Controls: Settlement.md says middle-click while carrying furniture rotates it, but Controls.md says middle click always opens the context menu. Is rotation an exception, or a context menu option?
109. Controls: how far can a grabbed item, furniture or character be thrown, and where does a thrown character land? (Ideas.md has "1 extra tile per 10 Atk"; Atk is now Melee Damage, scaled by STR.)
110. Controls: what happens when a thrown item hits a character (damage, gift, nothing)?
111. Controls: the old inventory table let weapons, utilities and resources be grabbed as furniture and had a Drop option in the middle-click menu. Are these confirmed?
112. Controls: does throwing or placing a grabbed item cost a turn?
114. Combat: wielding style and Skills.md: does a shield in a hand slot still train the Shield skill while Dual Wield is active?

## Death, Multiplayer and Save and Load

116. Death: where does a dead party member or resident respawn (its Home Settlement, the settlement it lives in, or where it died)?
117. Death: does a Healer revive a dead NPC that is neither a party member nor a resident?
118. Death: Turn Rules says "a defeated NPC leaves the map at once". Does that apply to an NPC that loses a challenge duel, or does the duel map end first?
119. Death: if the world started less than 90 days ago but the character is new, which count is used? (see question 19)
121. Multiplayer: can a slot character be deleted to free the slot?
122. Save and Load: Save List shows a "Save Name". Is that the sequential file name (save_1) or a name the player gives?

## Magic, Cultivation and Quests

124. Cultivation: what is each map's max SP, and how fast does map SP regenerate?
125. Cultivation: does a breakthrough consume all its SP at the start, or spread over the 100 turns? What happens if the character's SP runs out midway?
126. Cultivation: what stat bonus does each elemental breakthrough manual give, and must it match the character's element?
127. Cultivation: what is element affinity from manuals, and how much does each reading give?
128. Cultivation: does a breakthrough also need a minimum tier gap or level, or only cultivation exp, a breakthrough manual and SP?
129. Quests: what are the quest currencies called, and what do they buy?
130. Quests: how much Karma does completing or failing a quest change? (see question 32)

## Attributes and Wielding Styles

133. Attribute scaling: how much does each attribute level add to the stats it scales (Max HP from END and WIL, Max SP from LER and WIL, Max Stamina from END, Melee Damage and Max Carry Weight from STR, Acc from DEX, Eva from PER, spell and mystical art damage from LER)?
134. Carry weight: what happens when inventory weight exceeds Max Carry Weight, and how much does each item weigh?
135. Ranged damage: Melee Damage is scaled by STR, but no stat covers ranged attack damage. What decides it?
136. Skill links: which attribute do the weapon skills (Sword, Mace, Spear, Dagger, Bow, Crossbow, Gun), armor skills (Heavy Armor, Light Armor) and livestock skills (Lactation, Egg Laying) train?
137. Ranged and Spiritual exp: what gives Ranged and Spiritual skill exp (landing a ranged attack, casting a spell or using a mystical art), and how much?
138. Alchemy: what does it make, does it need a station, and what gives Alchemy exp?
139. Farming: Farming now covers planting and harvesting. Do tilling and tending with a Hoe still exist (Tools.md lists the Hoe for Farming)?
140. CHA, LUK and SPD: none is levelled by skills or food. How is Cha raised now (it used to be levelled), and what raises Luk and Spd besides breakthroughs, traits, gear and cultivation?
141. Crafting: it is listed both as covering dismantling and crafting and in the single-function list. It was written as covering both; is that correct?
142. Spiritual: now that one skill covers spells and mystical arts, do they still differ in SP cost, damage or how they are learned?
143. Hit check curve: should `curve` truncate to an integer in every pass (recommended, keeps ToHit whole), or keep a float and round once at the end?
144. Hit check rnd: ToEva is 0 when Eva is 0, and Eva x 1.25 or x 1.5 can be fractional. What does `rnd(0)` return (recommended: 0, so a 0 Eva target is hit whenever `rnd(ToHit)` is above 0), should ToEva be truncated to an integer before rolling (recommended), and should a negative ToHit or ToEva fail loudly (recommended)?
