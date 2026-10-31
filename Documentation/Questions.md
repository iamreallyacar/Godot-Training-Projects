# Questions

- Open questions for the user, sorted into four categories, then grouped by theme.
- Partial answers are noted with Known: so only the open part remains.
- Once answered, write the confirmed answer into the matching `Requirements/` file and remove the question here.
- Questions are numbered in order with no gaps. When a question is removed, renumber the rest and update every reference to them.

# Incomplete Requirements

An existing system or requirement is missing numbers, formulas, catalogs or rules needed to implement it. Answer these first.

## Missing Formulas and Numbers

Questions whose open part is a formula, an amount, a rate or a range. Each was moved here from its theme.

1. Food attribute exp: Known: food gives raw attribute exp to its one related attribute. Open: how much raw attribute exp does food give, and what prevents infinite eating (hunger cap, cooldown)?
2. Potential: what does the temporary part drop by per level-up, and how is it replenished?
3. Flat values: Known: Max SP is `flat value + 3 × MAG + WIL + LER / 2 + 10` and Max Carry Weight is `flat value + 500 × STR + 250 × END + 50000`. Open: is the species' flat value added on top of the formula's own constants (+10, +50000), or do the constants replace it? What unit is weight in (the 50000 suggests grams)?
4. HP and SP restoration: Known: natural regeneration per turn and full restoration by sleeping are defined (Stats.md). Open: how much do food and items restore HP, and what is meditation for SP?
5. Stamina: Known: consumed when performing actions (catalog: movement and harvesting), restored by sleeping. Open: which actions cost how much, and does anything else restore it?
6. Breakthrough failure effects: Known: Starvation and Fatigue are defined (Status Effects.md). Open: what are the duration, stacking and penalty of the breakthrough failure effects?
7. Hunger and Sleep: Known: at 0 they give Starvation and Fatigue (Status Effects.md). Open: how fast do Hunger and Sleep drain?
8. Stats: what value range do the elements have?
9. Overweight: how much damage does Overweight deal per turn, and can it defeat the character?
10. Ranged exp: Known: landing a ranged attack with a bow gives 10 raw exp to the Bow skill. Open: what gives Ranged style, Crossbow and Gun exp, and how much?
11. Evasion skill exp: how much raw skill exp does the Evasion skill get each time an attack against the character misses, and does an attack that misses a Neutral or Friendly character count?
12. Base roll of Barehanded attacks: it is undecided (shields have no dice; every weapon, ranged included, has its own dice). What does it roll?
13. Humiliation growth from deaths: what is the exact increase per death after day 90?
14. Breakthrough exp: Known: a breakthrough needs enough cultivation exp from manuals and an elemental breakthrough manual, with no other requirements. Open: how much cultivation exp does each tier need, and how much does a manual give?
15. Breakthrough failure: which stats are permanently reduced, and by how much?
16. Cultivation: what is each map's max SP, and how fast does map SP regenerate?
17. Cultivation: what is element affinity from manuals, and how much does each reading give?
18. Karma amounts: how much do completing and failing quests, breaking things and picking things up change Karma?
19. Trade price penalties: how large are the Disliked (severe) and Distrustful (minor) penalties?
20. Eggs: what percentage of eggs are fertilized, and how long does a fertilized egg take to hatch?
21. Healer cost: Known: based on the level of the characters revived. Open: the formula.
22. Job output: what and how much does each resident job (Farming, Lumber, Mining, Fishing, Training, Crafting) produce per day?
23. Pasture: Known: each livestock consumes a fixed amount per day; a higher skill raises the success rate up to 50%. Open: how much pasture, and how much does each skill level raise the rate?
24. Item value: Known: calculated from type, material and quality. Open: the formula.
25. Quality: Known: production skills raise quality. Open: how is quality calculated?

## Characters and Progression

26. MAG: Known: MAG is levelled by skills and food like the other core attributes and adds 3 per level to Max SP. Open: its full name (assumed Magic), which skills and foods train it, whether it scales anything else, and the starting MAG and CHA of each species.

## Stats and Survival

27. Sleeping: Known: it restores all HP and SP. Open: how does sleeping work (bed interaction, duration, how much Sleep/Stamina it restores, how turns pass, and how fast does sleeping fast-forward time)?
	- Sleep pass 8 hours
	- Sleep restores all sleep and stamina

## Skills

28. Skills: which skill do the Settlement Jobs (Training, Crafting, Fishing) train?
	- Crafting trains the crafting skill
	- Fishing trains the fishing skill
29. Skill links: which attribute do the weapon skills (Sword, Mace, Spear, Dagger, Bow, Crossbow, Gun) and armor skills (Heavy Armor, Light Armor) train? Known: Lactation and Egg Laying train END.
30. Alchemy: does it need a station, and what gives Alchemy exp?
	- Alchemy table is the station. Successful production at the alchemy station will give alchemy exp.

## Combat and Hit Rules

31. Skill level benefits: Known: weapon skill feeds ToHitBase and Raw Damage. Open: do weapon skills unlock abilities? What specific combat bonuses do the Two Handed, Dual Wield, Shield, Barehanded and Ranged styles grant?
	- No, weapon skill does not unlock abilities
32. Wielding style effects on the hit check are to be written later in a different area (your note). Parent Attribute is the weapon skill's attribute and still depends on question 29.

## Magic and Cultivation

33. Manuals: where are cultivation and breakthrough manuals obtained, and can NPCs read them?
34. Cultivation: Known: each breakthrough manual gives a different stat bonus. Open: must the manual match the character's element?

## NPCs and Relationships

35. Affinity sources and decay: Known: gifts (1 per 100 Moni of value, once per day), quest failure, master rules. Open: do other actions change Affinity (dialogue, quests, fighting alongside)? Does Affinity decay? How much does an expired/abandoned quest lower it?
36. Memory of Defeat removal: can stacks be removed (winning a duel, time, payment, items)?
37. Master Moni confiscation: what happens if the player cannot pay?

## Settlements and Jobs

38. Max Population: what decides a settlement's max Population (beds, houses, food)?
39. Starting settlement: Known: it is not related to any NPC settlement. Open: where does it sit on the world map?

## World, Time and Maps

40. Dungeons: Known: several layers, higher Danger than wild maps, reset weekly. Open: how many layers (fixed or random), does Danger rise per layer, are there bosses or unique chests?
41. Minimap: what does the minimap show, given the world map has no fog?

## Controls and User Interface

42. Controls: how far can a grabbed item, furniture or character be thrown, and where does a thrown character land? (IDEAS.md has an old Atk-based idea; Atk no longer exists.)
43. Controls: what happens when a thrown item hits a character (damage, gift, nothing)?

## Minigames

44. Taiko Drum: what are the scoring rules and the target score?
# Clarifying Questions

An existing requirement is ambiguous or incomplete, and its intended meaning needs confirming.

## Items, Economy and Quests

45. Items: Known: the middle-click context menu has Grab and Drop. Which other actions does it have?

## Multiplayer

46. Relocation Deed: Known: the destination map is claimed as it is and its contents stay; the old tile becomes an unclaimed wild map and resets. Open: do the old settlement's structures, items and residents move to the destination, or are they lost at the reset?

# Contradiction Questions

Requirements contradict each other, or code, tests or other documents contradict the requirements. These need a decision, not an answer.

## Code and Documents

None open.

# Feature Exploration

Open-ended questions about systems or content that no requirement describes yet. Deferred to later versions; answering them adds new features rather than completing existing ones.

## Characters and Progression

47. Species abilities: do animal/bird/insect/arachnid species have distinct abilities (flight, venom, diet), or only stat and slot differences?
48. Personality: do personalities beyond Humble and Brat affect anything besides Humiliation (idle chatter, job output)?

## Magic and Cultivation

49. Feng Shui: is it a property of a tile, a room or a settlement, and how is it raised?

## Settlements and Jobs

50. Exploration teams: how are they directed, what do they gather per biome, do they face danger, and when is their output calculated?
51. Settlement threats: can NPC factions attack player settlements?
	- No

## World, Time and Maps

52. Seasons and weather: do they exist, and do they affect crops or visibility?
	- Currently no plans for season or weather, so no effect

## Items, Economy and Quests

53. Equipment: what do equipment pieces give beyond base stats (affixes, traits, durability)? Do monsters have loot tables?
	- Currently weapon has those dice rolls numbers, armor and shield has protection and dodge values
	- Monsters have loot table
54. Moni sources: where does Moni come from besides selling items (taxes, chests, bounties)?
	- I don't remember using the word "bounty" but I guess that's town quests, currently the only source of moni
	- Also add a new shipping chest that auto sells all the items in it, same filter as storage container, every day at 6:00 (or if something skips past 6:00 for the first time that day), shipping chest empties and moni is split among all online player characters

## Controls and User Interface

55. Dialogue presentation: branching dialogue trees, speech bubbles or simple prompts?
	- Just an open window with all the dialogue options, e.g. "shop", "treatment"
56. Accessibility: are colorblind or text-scaling options planned?
	- Not on the plan