# Questions

- Open questions for the user, sorted into four categories, then grouped by theme.
- Partial answers are noted with Known: so only the open part remains.
- Once answered, write the confirmed answer into the matching `Requirements/` file and remove the question here.
- Question numbers are kept when a question moves between categories, so cross-references stay valid.

# Incomplete Requirements

An existing system or requirement is missing numbers, formulas, catalogs or rules needed to implement it. Answer these first.

## Characters and Progression

1. Food attribute exp: Known: food gives raw attribute exp to its one related attribute. Open: how much raw attribute exp does food give, and what prevents infinite eating (hunger cap, cooldown)?
5. Potential: what does the temporary part drop by per level-up, and how is it replenished?
8. Attribute scaling: Known: Max HP is `3 × END + STR + WIL / 2`; Max Stamina is `curve(END + sum of all skill levels, 30, 10, 60) + 15`. Open: how much does each attribute level add to Max SP (LER, WIL) and Max Carry Weight (STR)?

## Stats and Survival

10. HP and SP regeneration: Known: HP is restored by rest, food and items; SP by sleep and meditation (Stats.md catalog). Open: is there natural regeneration per turn or per hour, and how much? How does rest restore HP, and what is meditation for SP?
11. Stamina: Known: consumed when performing actions (catalog: movement and harvesting), restored by sleeping. Open: which actions cost how much, and does anything else restore it?
12. Sleeping: how does sleeping work (bed interaction, duration, how much Sleep/Stamina it restores, how turns pass)?
13. Breakthrough failure effects: Known: Starvation and Fatigue are defined (Status Effects.md). Open: what are the duration, stacking and penalty of the breakthrough failure effects?
14. Hunger and Sleep: Known: at 0 they give Starvation and Fatigue (Status Effects.md). Open: how fast do Hunger and Sleep drain?
16. Stats: what value range do the elements have?
17. Carry weight: what happens when inventory weight exceeds Max Carry Weight?

## Skills

19. Skills: which skill do the Settlement Jobs (Training, Crafting, Fishing) train?
20. Skill links: which attribute do the weapon skills (Sword, Mace, Spear, Dagger, Bow, Crossbow, Gun) and armor skills (Heavy Armor, Light Armor) train? Known: Lactation and Egg Laying train END.
21. Ranged exp: Known: landing a ranged attack with a bow gives 10 raw exp to the Bow skill. Open: what gives Ranged style, Crossbow and Gun exp, and how much?
22. Alchemy: does it need a station, and what gives Alchemy exp?

## Combat and Hit Rules

23. Skill level benefits: Known: weapon skill feeds ToHitBase and Raw Damage. Open: do weapon skills unlock abilities? What specific combat bonuses do the Two Handed, Dual Wield, Shield, Barehanded and Ranged styles grant?
24. Evasion skill exp: how much raw skill exp does the Evasion skill get each time an attack against the character misses, and does an attack that misses a Neutral or Friendly character count?
26. Wielding style effects on the hit check are to be written later in a different area (your note). Parent Attribute is the weapon skill's attribute and still depends on question 20.
27. Base roll of Barehanded attacks: it is undecided (shields have no dice; every weapon, ranged included, has its own dice). What does it roll?

## Auto Combat

28. Auto Combat: should a left-click on a distant Enemy walk in and melee, or attack with the ranged weapon at once? You are undecided; could be a game setting.

## Death

29. Humiliation growth from deaths: what is the exact increase per death after day 90?

## Magic and Cultivation

30. Breakthrough exp: Known: a breakthrough needs enough cultivation exp from manuals and an elemental breakthrough manual, with no other requirements. Open: how much cultivation exp does each tier need, and how much does a manual give?
32. Manuals: where are cultivation and breakthrough manuals obtained, and can NPCs read them?
33. Breakthrough failure: which stats are permanently reduced, and by how much?
34. Cultivation: what is each map's max SP, and how fast does map SP regenerate?
35. Cultivation: Known: each breakthrough manual gives a different stat bonus. Open: must the manual match the character's element?
36. Cultivation: what is element affinity from manuals, and how much does each reading give?

## NPCs and Relationships

37. Affinity sources and decay: Known: gifts (1 per 100 Moni of value, once per day), quest failure, master rules. Open: do other actions change Affinity (dialogue, quests, fighting alongside)? Does Affinity decay? How much does an expired/abandoned quest lower it?
38. Karma amounts: how much do completing and failing quests, breaking things and picking things up change Karma?
39. Trade price penalties: how large are the Disliked (severe) and Distrustful (minor) penalties?
40. Memory of Defeat removal: can stacks be removed (winning a duel, time, payment, items)?
41. Master Moni confiscation: what happens if the player cannot pay?
42. Eggs: what percentage of eggs are fertilized, and how long does a fertilized egg take to hatch?

## Settlements and Jobs

43. Max Population: what decides a settlement's max Population (beds, houses, food)?
44. Starting settlement: where does it sit on the world map, and is it related to an NPC "starting town"?
45. Healer cost: Known: based on the level of the characters revived. Open: the formula.
46. Chest priority: what range does the priority slider have, and what breaks a tie?
47. Job output: what and how much does each resident job (Farming, Lumber, Mining, Fishing, Training, Crafting) produce per day?
48. Pasture: Known: each livestock consumes a fixed amount per day; a higher skill raises the success rate up to 50%. Open: how much pasture, and how much does each skill level raise the rate?

## World, Time and Maps

51. Dungeons: Known: several layers, higher Danger than wild maps, reset weekly. Open: how many layers (fixed or random), does Danger rise per layer, are there bosses or unique chests?
53. Starting time: Known: Sunday, Day 1 of Month 1. Open: what time of day? Are months named, and is there a year count?
55. Minimap: what does the minimap show, given the world map has no fog?

## Items, Economy and Quests

57. Item value: Known: calculated from type, material and quality. Open: the formula.
60. Quality: Known: production skills raise quality. Open: how is quality calculated?

## Controls and User Interface

66. Controls: how far can a grabbed item, furniture or character be thrown, and where does a thrown character land? (IDEAS.md has an old Atk-based idea; Atk no longer exists.)
67. Controls: what happens when a thrown item hits a character (damage, gift, nothing)?

## Minigames

68. Taiko Drum: what are the scoring rules and the target score?
# Clarifying Questions

An existing requirement is ambiguous or incomplete, and its intended meaning needs confirming.

## Items, Economy and Quests

100. Items: Known: the middle-click context menu has Grab and Drop. Which other actions does it have?

## Multiplayer

104. Multiplayer sleep: when players are on different maps, does time skip only when everyone sleeps, or can each sleep independently?
112. Relocation Deed: Known: the destination map is claimed as it is and its contents stay; the old tile becomes an unclaimed wild map and resets. Open: do the old settlement's structures, items and residents move to the destination, or are they lost at the reset?
113. Animation pace: what is the minimum wait between ticks, in seconds?

# Contradiction Questions

Requirements contradict each other, or code, tests or other documents contradict the requirements. These need a decision, not an answer.

## Code and Documents

None open.

# Feature Exploration

Open-ended questions about systems or content that no requirement describes yet. Deferred to later versions; answering them adds new features rather than completing existing ones.

## Characters and Progression

2. Species abilities: do animal/bird/insect/arachnid species have distinct abilities (flight, venom, diet), or only stat and slot differences?
3. Personality: do personalities beyond Humble and Brat affect anything besides Humiliation (idle chatter, job output)?

## Magic and Cultivation

31. Feng Shui: is it a property of a tile, a room or a settlement, and how is it raised?

## Settlements and Jobs

49. Exploration teams: how are they directed, what do they gather per biome, do they face danger, and when is their output calculated?
50. Settlement threats: can NPC factions attack player settlements?

## World, Time and Maps

54. Roads: do roads also connect dungeons or player settlements, or only NPC settlements?
56. Seasons and weather: do they exist, and do they affect crops or visibility?

## Items, Economy and Quests

58. Equipment: what do equipment pieces give beyond base stats (affixes, traits, durability)? Do monsters have loot tables?
59. Moni sources: where does Moni come from besides selling items (taxes, chests, bounties)?

## Controls and User Interface

64. Dialogue presentation: branching dialogue trees, speech bubbles or simple prompts?
65. Accessibility: are colorblind or text-scaling options planned?
