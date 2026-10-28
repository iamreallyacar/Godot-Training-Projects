# Skills

## General Skill Rules

- Skills improve by using them
- Each skill has between 1 and 5 associated attributes with defined percentage weights (see [[#Skill Catalog]])
- Actions only trains skills it uses
- PCs and NPCs can both learn and use any skills

## Production Skills

- Production skills are Crafting, Carpentry, Stonework, Blacksmithing and Cooking
- Production skills raise the quality of items made at production stations
- Production skills unlock recipes
- An NPC's production skills decide the quality of what it makes in a settlement queue
- NPCs in settlements can automatically use any recipe the player already has

## Collection Skills

- Collection skills are Foraging, Chopping, Mining and Digging (see [[Requirements/NPC AI#Exploration Team]])

## Combat Skills

- Each weapon skill is tied to a weapon type
- Every melee weapon type (Sword, Mace, Spear) has its own weapon skill, trained alongside the wielding style skill (see `SKL-3`)
- Bow is the ranged weapon skill, used with the ranged slot (see `EQP-5`)
- Wielding style skills are Two-handed, Dual wield and Shield, applied based on weapons held
- Magic skills are Casting (spells) and Mystical Arts (cultivation techniques)
- Magic skills add to the damage of spells and mystical arts
- Magic depends only on magic skills and stats, never on weapons held (see `EQP-4`)

## Skill Experience and Progression

- Landing an attack on an enemy or neutral target, as long as it doesn't miss, regardless of the damage dealt, grants 10 raw skill exp to the associated weapon skill
- Gain in skill exp equals raw skill exp multiplied by potential divided by 100 plus 25 times current skill level: `Raw Skill Exp × (Potential / (100 + 25 × Skill Level))`
- Skills require 1,000 skill exp to level up
- When a skill reaches 1,000 skill exp or more, it levels up, 1,000 skill exp is deducted, and excess exp carries over
- Sword, Mace, Spear, Bow, Two-handed, and Dual wield skills have associated attributes with defined percentage weights (see [[#Skill Catalog]])
- Shield skill has Def and Max HP as associated attributes with defined percentage weights (see [[#Skill Catalog]])
- Landing a physical attack while dual wielding grants 10 raw skill exp to main hand weapon, 10 raw skill exp to off hand weapon, and 10 raw skill exp to Dual wield skill
- Landing a physical attack while two-handing grants double skill exp (20 raw skill exp)
- Landing a ranged attack with a bow grants 10 raw skill exp to Bow skill
- When a character equipped with a shield is hit by an enemy attack, they gain 10 raw skill exp in Shield skill
- Attacks that miss grant 0 skill exp; attacks that land grant skill exp even if damage dealt is 0
- Experience values are tracked as floating-point numbers

### Skill Catalog

- Weapon Skill: Sword, Mace, Spear, Dagger
- Wielding Style: Two-Handed, Dual Wield, Shield
- What if more than two hands?
	- 2 Weapons and 1 Shield?
		- Dual Wield and Shield both activates?

| Skill             | Category        | Associated Stat             | Training Action                     | Equipment / Condition                      | Status      |
| :---------------- | :-------------- | :-------------------------- | :---------------------------------- | :----------------------------------------- | :---------- |
| **Sword**         | Combat (Weapon) | Atk (70%), Def (30%)        | Land physical attack                | Main hand or off hand Sword                | Implemented |
| **Mace**          | Combat (Weapon) | Atk (70%), Max HP (30%)     | Land physical attack                | Main hand or off hand Mace                 | Implemented |
| **Spear**         | Combat (Weapon) | Atk (70%), Stamina (30%)    | Land physical attack                | Main hand or off hand Spear                | Implemented |
| **Dagger**        | Combat (Weapon) | Atk (70%), SP (30%)         | Land physical attack                | Main hand or off hand Dagger               | Medium      |
| **Barehanded**    | Combat (Weapon) | Max HP (70%), Atk (30%)     | Land physical attack                | Hands empty                                | Medium      |
| **Bow**           | Combat (Weapon) | Stamina (70%), Atk (30%)    | Land ranged attack                  | Ranged slot Bow                            | Implemented |
| **Crossbow**      | Combat (Weapon) | Atk (70%), Def (30%)        | Land ranged attack                  | Ranged slot Crossbow                       | Medium      |
| **Gun**           | Combat (Weapon) | Atk (70%), SP (30%)         | Land ranged attack                  | Ranged slot Gun                            | Medium      |
| **Two-handed**    | Combat (Style)  | Atk (70%), Stamina (30%)    | Land physical attack                | Melee weapon in one hand, other hand empty | Implemented |
| **Dual wield**    | Combat (Style)  | Stamina (70%), Atk (30%)    | Land physical attack                | Melee weapons in both hands                | Implemented |
| **Shield**        | Combat (Style)  | Def (70%), Max HP (30%)     | Hit by enemy attack while equipped  | Shield equipped in off hand                | Implemented |
| **Heavy Armor**   | Combat (Style)  | Def (70%), Max HP (30%)     | Hit by enemy attack while equipped  | Heavy armor equipped                       | Medium      |
| **Light Armor**   | Combat (Style)  | Stamina (70%), Res (30%)    | Evade or take damage while equipped | Light armor equipped                       | Medium      |
| **Casting**       | Magic           | Mys (70%), SP (30%)         | Cast a spell                        | Consumes SP                                | Medium      |
| **Mystical Arts** | Magic           | Mys (70%), Res (30%)        | Activate cultivation technique      | Consumes SP                                | Medium      |
| **Crafting**      | Production      | Cha (60%), SP (40%)         | Complete crafting queue item        | Crafting Station                           | Medium      |
| **Carpentry**     | Production      | Def (60%), Stamina (40%)    | Complete carpentry queue item       | Carpentry Station                          | Medium      |
| **Stonework**     | Production      | Def (60%), Max HP (40%)     | Complete stonework queue item       | Stonework Station                          | Medium      |
| **Blacksmithing** | Production      | Atk (60%), Stamina (40%)    | Complete smithing queue item        | Blacksmith Station                         | Medium      |
| **Cooking**       | Production      | Max HP (60%), Stamina (40%) | Prepare meal or food item           | Cooking Station                            | Medium      |
| **Chopping**      | Collection      | Stamina (60%), Max HP (40%) | Chop tree down (3 turns)            | Requires Axe in hand                       | Implemented |
| **Mining**        | Collection      | Max HP (60%), Def (40%)     | Mine rock or ore deposit (3 turns)  | Requires Pickaxe in hand                   | Implemented |
| **Digging**       | Collection      | Stamina (60%), Def (40%)    | Dig dirt/ground tile (3 turns)      | Requires Shovel in hand                    | Medium      |
| **Foraging**      | Collection      | Cha (60%), Res (40%)        | Harvest plants/herbs on ground      | Wild herb/plant tile                       | Medium      |
| **Farming**       | Collection      | Stamina (60%), Max HP (40%) | Till or tend crop tile (3 turns)    | Requires Hoe in hand                       | Medium      |
