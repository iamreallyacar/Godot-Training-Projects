# Skills

## General Skill Rules

- Skills improve by using them
- Each skill trains one attribute (see [[Requirements/Progression#Attribute Exp]])
- An action trains only the skills it uses
- Player-controlled and computer-controlled characters can both learn and use any skill
- A skill the character does not have counts as level 0
- An object without the Skills tag counts every skill as level 0
- Skill exp, Potential and levelling are in [[Requirements/Progression#Skill Exp]]
- There is no dialogue-based skill (such as Persuasion): grinding dialogue options is boring

## Production Skills

- Production skills are Crafting, Carpentry, Stonework, Blacksmithing, Cooking, Alchemy, Mining, Digging, Farming and Fishing
- Farming covers tilling, planting and harvesting
- Carpentry covers chopping wood and woodworking
- Crafting covers dismantling and crafting
- Production skills raise the quality of items made at production stations
- Production skills unlock recipes
- An NPC's production skills decide the quality of what it makes in a settlement queue
- NPCs in settlements can automatically use any recipe the player already has

## Trading

- Trading trains CHA
- Buying from any NPC shop or merchant gives Trading exp
- [Provisional] A purchase gives `min(1 + Price / 100, 100)` raw skill exp, where Price is the Moni paid

## Livestock Skills

- Livestock skills are Lactation and Egg Laying (deferred with livestock production, see [[Requirements/Settlement Jobs#Livestock]])
- Lactation and Egg Laying train END when used

## Combat Skills

- Each weapon skill is tied to a weapon type
- Melee weapon types are Sword, Mace, Spear and Dagger
- Ranged weapon types are Bow, Crossbow and Gun
- Ranged weapon skills are used with the ranged slot
- Wielding style skills are Two Handed, Dual Wield, Shield, Barehanded and Ranged
- A wielding style skill is trained alongside the weapon skill
- Wielding style is decided in [[Requirements/Combat#Wielding Style]]
- What wielding style skill levels do: [?]
- Weapon skills do not unlock abilities
- Armor skills are Heavy Armor and Light Armor

## Combat Skill Exp

- Landing an attack on an Enemy or Neutral target, or on a target with no group, gives 10 raw skill exp to the weapon skill
- The attack gives this exp whatever damage it deals, even 0
- An attack that misses gives 0 skill exp
- Landing a physical attack while two-handing gives double raw skill exp (20) to the weapon skill
- Landing a physical attack while two-handing gives 10 raw skill exp to the Two Handed skill
- Landing a physical attack while dual wielding gives 10 raw skill exp to each wielded weapon's skill
- Landing a physical attack while dual wielding gives 10 raw skill exp to the Dual Wield skill
- Landing a ranged attack with a bow gives 10 raw skill exp to the Bow skill
- [Provisional] Landing a ranged attack with a crossbow gives 10 raw skill exp to the Crossbow skill
- [Provisional] Landing a ranged attack with a gun gives 10 raw skill exp to the Gun skill
- [Provisional] Landing a ranged attack gives 10 raw skill exp to the Ranged skill
- [Provisional] Landing a physical attack while Barehanded gives 10 raw skill exp to the Barehanded skill
- [Provisional] The target rule and the 0 exp for a miss above apply to these four lines
- [Provisional] An attack that misses the character gives 10 raw skill exp to the Evasion skill, whatever the character's relation to the attacker
- [Provisional] Being hit by an Enemy attack while wearing Heavy armor gives 10 raw skill exp to the Heavy Armor skill
- [Provisional] Evading or taking damage from an Enemy attack while wearing Light armor gives 10 raw skill exp to the Light Armor skill
- Being hit by an Enemy attack while the Shield wielding style is active gives 10 raw skill exp to the Shield skill
- Holding a shield while another wielding style is active gives no Shield skill exp

## Production Skill Exp

- [Provisional] A production action gives 10 raw skill exp per turn it takes, when it finishes (for example 30 for a 3-turn harvest)
- [Provisional] This covers mining, digging, chopping, tilling, planting, harvesting a crop, dismantling and fishing
- [Provisional] Crafting is in [[Requirements/Buildings#Production Stations]]

## Skill Catalog

| Skill | Category | Trains | Trained By | Needs |
| :--- | :--- | :--- | :--- | :--- |
| **Sword** | Combat (Weapon) | [Provisional] STR | Land physical attack | Sword in any hand slot |
| **Mace** | Combat (Weapon) | [Provisional] STR | Land physical attack | Mace in any hand slot |
| **Spear** | Combat (Weapon) | [Provisional] END | Land physical attack | Spear in any hand slot |
| **Dagger** | Combat (Weapon) | [Provisional] DEX | Land physical attack | Dagger in any hand slot |
| **Bow** | Combat (Weapon) | [Provisional] DEX | Land ranged attack | Ranged slot Bow |
| **Crossbow** | Combat (Weapon) | [Provisional] PER | Land ranged attack | Ranged slot Crossbow |
| **Gun** | Combat (Weapon) | [Provisional] PER | Land ranged attack | Ranged slot Gun |
| **Two Handed** | Combat (Style) | STR | Land physical attack | Two Handed style active |
| **Shield** | Combat (Style) | END | Hit by Enemy attack | Shield style active |
| **Dual Wield** | Combat (Style) | DEX | Land physical attack | Dual Wield style active |
| **Ranged** | Combat (Style) | PER | [Provisional] Land ranged attack | Ranged style active |
| **Barehanded** | Combat (Style) | WIL | Land physical attack | Hands empty |
| **Evasion** | Combat (Hit) | PER | An attack against the character misses | [Provisional] None |
| **Heavy Armor** | Combat (Armor) | [Provisional] END | Hit by Enemy attack while equipped | Heavy armor equipped |
| **Light Armor** | Combat (Armor) | [Provisional] DEX | Evade or take damage while equipped | Light armor equipped |
| **Mining** | Production | STR | Mine rock or ore deposit (3 turns) | Requires Pickaxe in hand |
| **Digging** | Production | STR | Dig dirt/ground tile (3 turns) | Requires Shovel in hand |
| **Farming** | Production | END | Till dirt; plant seed; harvest crop | [?] |
| **Carpentry** | Production | END | Chop tree down (3 turns); craft at a Carpentry Station; complete carpentry queue item | Axe in hand to chop; Carpentry Station |
| **Crafting** | Production | DEX | Dismantle; craft at a Crafting Station; complete crafting queue item | Hammer to dismantle (see [[Requirements/Settlement]]); Crafting Station |
| **Stonework** | Production | DEX | Craft at a Stonework Station; complete stonework queue item | Stonework Station |
| **Blacksmithing** | Production | PER | Craft at a Blacksmith Station; complete smithing queue item | Blacksmith Station |
| **Alchemy** | Production | LER | Craft at an Alchemy Table; complete alchemy queue item | Alchemy Table |
| **Cooking** | Production | LER | Prepare meal or food item | Cooking Station |
| **Fishing** | Production | WIL | [Provisional] Fish a water tile (3 turns) | [Provisional] Fishing Rod in hand |
| **Lactation** | Livestock | END | Producing milk | Livestock status |
| **Egg Laying** | Livestock | END | Producing an egg | Livestock status |
| **Trading** | [?] | CHA | Buy from any NPC shop or merchant | [?] |
