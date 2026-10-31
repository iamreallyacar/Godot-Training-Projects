# Questions

- Open questions for the user, sorted into three categories, then grouped by theme.
- A question only points out a contradiction or a gap: something a planned requirement needs in order to function. Questions that explore possibilities of new content or features do not belong here (see `CLAUDE.md`).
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
5. Stamina: Known: consumed when performing actions (catalog: movement and harvesting), restored by sleeping. Open: which actions cost how much?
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
19. Affinity from quests: Known: expiring or abandoning a town quest lowers Affinity with the quest giver. Open: by how much?
20. Trade price penalties: how large are the Disliked (severe) and Distrustful (minor) penalties?
21. Eggs: what percentage of eggs are fertilized, and how long does a fertilized egg take to hatch?
22. Healer cost: Known: based on the level of the characters revived. Open: the formula.
23. Job output: what and how much does each resident job (Farming, Lumber, Mining, Fishing, Training, Crafting) produce per day?
24. Pasture: Known: each livestock consumes a fixed amount per day; a higher skill raises the success rate up to 50%. Open: how much pasture, and how much does each skill level raise the rate?
25. Item value: Known: calculated from type, material and quality. Open: the formula.
26. Quality: Known: production skills raise quality. Open: how is quality calculated?
27. Shipping chest: Known: it sells its contents every day at 06:00 and splits the Moni among all online player characters (Settlement.md). Open: what price does each object sell for (its item value, or what a General Merchant would pay), and how is Moni split when it does not divide evenly?

## Characters and Progression

28. MAG: Known: MAG is levelled by skills and food like the other core attributes and adds 3 per level to Max SP. Open: its full name (assumed Magic), which skills and foods train it, and the starting MAG and CHA of each species.

## Stats and Survival

29. Sleeping: Known: it restores all HP, SP, Sleep and Stamina and passes 8 in-game hours. Open: how is sleeping started (does it need a bed?), how fast does it fast-forward time, and what happens to the 8 hours when another player needs time and the fast-forward stops?

## Skills

30. Job skills: Known: the Crafting job trains Crafting and the Fishing job trains Fishing. Open: which skill does the Training job train? Assumption to confirm: the Farming and Mining jobs train their namesake skills and the Lumber job trains Carpentry.
31. Skill links: which attribute do the weapon skills (Sword, Mace, Spear, Dagger, Bow, Crossbow, Gun) and armor skills (Heavy Armor, Light Armor) train? Known: Lactation and Egg Laying train END.

## Combat and Hit Rules

32. Wielding style skills: Known: weapon skills feed ToHitBase and Raw Damage and unlock no abilities. Open: what do the levels of the style skills (Two Handed, Dual Wield, Shield, Barehanded, Ranged) do?
33. Wielding style effects on the hit check are to be written later in a different area (your note). Parent Attribute is the weapon skill's attribute and still depends on question 31.

## Magic and Cultivation

34. Manuals: where are cultivation and breakthrough manuals obtained, and can NPCs read them?
35. Cultivation: Known: each breakthrough manual gives a different stat bonus. Open: must the manual match the character's element?

## NPCs and Relationships

36. Master Moni confiscation: what happens if the player cannot pay?

## Settlements and Jobs

37. Max Population: what decides a settlement's max Population (beds, houses, food)?
38. Starting settlement: Known: it is not related to any NPC settlement. Open: where does it sit on the world map?

## World, Time and Maps

39. Dungeons: Known: several layers, higher Danger than wild maps, reset weekly. Open: how many layers (fixed or random), and does Danger rise per layer?
40. Minimap: what does the minimap show, given the world map has no fog?
	- Minimap is unnecessary, remove any trace of a minimap

## Controls and User Interface

41. Controls: how far can a grabbed item, furniture or character be thrown, and where does a thrown character land? (IDEAS.md has an old Atk-based idea; Atk no longer exists.)
	- Throw distance will be affected by str. Formula not ready yet.
42. Controls: what happens when a thrown item hits a character (damage, gift, nothing)?
	- Damage. Item drops on the tile where the characters is hit

## Minigames

43. Taiko Drum: what are the scoring rules and the target score?

# Clarifying Questions

An existing requirement is ambiguous or incomplete, and its intended meaning needs confirming.

## Items, Economy and Quests

44. Items: Known: the middle-click context menu has Grab and Drop. Which other actions does it have?
	- Middle click menu should have all other possible interactions for the object in focus that aren't included in left and right click.
45. Loot tables: Known: monsters have loot tables (Death.md). Open: is a loot table rolled when the monster spawns (into its inventory) or when it is defeated, and does LUK affect the roll (Stats.md says LUK drives loot drops)?

## Multiplayer

46. Relocation Deed: Known: the destination map is claimed as it is and its contents stay; the old tile becomes an unclaimed wild map and resets. Open: do the old settlement's structures, items and residents move to the destination, or are they lost at the reset?
	- Clarification: land claim deed claims a new land and the contents initially on the new land stays, land relocation deed moves a chosen claimed settlement to the world map tiles, the relocation deed moves the whole map across so the new area is fully replaced by the settlement that is moved, the old area will be reset to wild map
# Contradiction Questions

Requirements contradict each other, or code, tests or other documents contradict the requirements. These need a decision, not an answer.

## Items, Economy and Quests

47. Moni from town quests: your answer says town quests are currently the only source of Moni besides selling items and the shipping chest, but Quests.md says town quests reward their own quest currencies, not Moni. Do town quests reward Moni, quest currencies, or both?
	- Town quest will reward a variety of currencies depending on the quest, the base pay will always be moni + an undecided currency.
