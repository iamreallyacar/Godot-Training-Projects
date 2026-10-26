# Characters

- Player Characters (PCs) are controlled by players
- Non Player Characters (NPCs) are controlled by AI

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| CHR-1 | PCs are Characters controlled by a player                                                                             | Implemented |
| CHR-2 | NPCs are Characters controlled by AI                                                                                  | Implemented |
| CHR-3 | Each Character has a species and a class                                                                              | Implemented |
| CHR-4 | Stats are the species' base stats plus the class's modifiers                                                          | Implemented |
| CHR-5 | Players and NPCs share the same progression system (see [[#Progression]])                                             | Implemented |
| CHR-6 | A player controls only their own character, never an NPC                                                              | Implemented |
| CHR-7 | A player can lead a party of up to 8 friendly NPCs as a maximum hard limit (see [[Requirements/NPC AI#Party Member]]) | Medium      |

## Species

- Species group determines starting equipment slots
- Species determines starting skills, stats, appearance options, and traits

| ID    | Requirements                                                                             | Priority |
| ----- | ---------------------------------------------------------------------------------------- | -------- |
| SPC-1 | Species groups: Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect, and Arachnid         | Medium   |
| SPC-2 | Species sets base combat stats                                                           | Medium   |
| SPC-3 | Species sets base survival stats (stamina, hunger, sleep)                                | Medium   |
| SPC-4 | Species groups sets equipment slots: main hand, off hand, ranged, head, body, legs, feet | Medium   |
| SPC-5 | Species sets starting skills                                                             | Medium   |
| SPC-6 | Species decide appearance options                                                        | Medium   |
| SPC-7 | Species sets starting traits                                                             | Medium   |

### Species Group Catalog

| Species Group | Baseline Species  | Base Stat Profile             | Status |
| :------------ | :---------------- | :---------------------------- | :----- |
| **Humanoid**  | Human, Elf, Dwarf | Balanced all-round attributes | Medium |
| **Animal**    | Dog, Cat, Bear    | High Spd, high Atk, low Mys   | Medium |
| **Bird**      | Chicken, Pigeon   | High Eva, high Spd, low Def   | Medium |
| **Insect**    | Ant, Cockroach    | High Def, low HP              | Medium |
| **Arachnid**  | Spider, Scorpion  | High Acc, poison affinity     | Medium |

### Species Catalog

| Species Group | Members           | Hand | Ranged | Head | Body | Legs | Feet | Status |
| ------------- | ----------------- | ---- | ------ | ---- | ---- | ---- | ---- | ------ |
| Humanoid      | Human, Elf, Dwarf | 2    | 1      | 1    | 1    | 1    | 1    | Medium |
| Animal        | Dog, Cat, Bear    | 2    | 1      | 1    | 1    | 0    | 1    | Medium |
| Bird          | Chicken, Pigeon   | 2    | 1      | 1    | 0    | 0    | 1    | Medium |
| Insect        | Ant, Cockroach    | 2    | 1      | 0    | 0    | 0    | 0    | Medium |
| Arachnid      | Spider, Scorpion  | 6    | 1      | 0    | 0    | 0    | 0    | Medium |
| Octopus       | Octopus           | 8    | 1      | 1    | 0    | 0    | 0    | Medium |

| Species   | MAX HP     | MAX SP     | MAX STA | MAX HGR | MAX SLP | ATK     | DEF     | CHA     | MYS     | RES     | ACC | EVA | LUK | SPD |
| --------- | ---------- | ---------- | ------- | ------- | ------- | ------- | ------- | ------- | ------- | ------- | --- | --- | --- | --- |
| Human     | 100(80+20) | 100(80+20) | 100     | 100     | 100     | (80+20) | (80+20) | (80+20) | (80+20) | (80+20) |     |     |     | 100 |
| Elf       | 80(80+20)  | 120(100)   |         |         |         |         |         |         |         |         |     |     |     | 100 |
| Dwarf     | 120(100)   | 80(80+20)  |         |         |         |         |         |         |         |         |     |     |     | 100 |
| Dog       | 40         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Cat       | 40         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Bear      | 200        |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Chicken   | 20         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Pigeon    | 20         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Ant       | 1          | 1          | 100     | 100     | 100     | 1       | 1       | 1       | 1       | 1       | 1   | 1   | 1   | 10  |
| Cockroach | 500        |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Spider    | 50         |            |         |         |         |         |         |         |         |         |     |     |     |     |
| Scorpion  | 150        |            |         |         |         |         |         |         |         |         |     |     |     |     |

## Class

- Class modifies starting skills, stats, and traits

| ID    | Requirements                                                             | Priority    |
| ----- | ------------------------------------------------------------------------ | ----------- |
| CLS-1 | Classes modify starting stats                                            | Implemented |
| CLS-2 | Classes modify starting skills                                           | Medium      |
| CLS-3 | Classes modify starting traits                                           | Medium      |

### Starting Class Catalog

| Class       | Starting Stat Modifiers | Starting Skills           | Starting Traits | Status |
| :---------- | :---------------------- | :------------------------ | :-------------- | :----- |
| **Farmer**  | +Stamina, +Def          | Chopping, Mining, Cooking | Hardworking     | Medium |
| **Warrior** | +HP, +Atk               | Sword, Two-handed, Shield | Brave           | Medium |
| **Archer**  | +Acc, +Spd              | Bow, Foraging             | Keen Eye        | Medium |
| **Scholar** | +SP, +Mys               | Casting, Mystical Arts    | Focused         | Medium |
|             |                         |                           |                 |        |

| Class      | MAX HP | MAX SP | MAX STA | MAX HGR | MAX SLP | ATK | DEF | CHA | MYS | RES | ACC | EVA |
| ---------- | ------ | ------ | ------- | ------- | ------- | --- | --- | --- | --- | --- | --- | --- |
| Farmer     | 0      | 0      | 20      | 0       | 0       | 0   | 0   | 0   | 0   | 0   | 0   | 0   |
| Warrior    | 50     | 0      | 0       | 0       | 0       | 5   | 5   | 0   | 0   | 0   | 0   | 0   |
| Archer     | 0      | 0      | 0       | 0       | 0       | 0   | 0   | 0   | 0   | 0   | 10  | 0   |
| Cultivator | 0      | 0      | 0       | 0       | 0       | 0   | 0   | 0   | 5   | 5   | 0   | 0   |

## Appearance

| ID    | Requirements                                                                    | Priority |
| ----- | ------------------------------------------------------------------------------- | -------- |
| APP-1 | Humanoid sprites always face forward (no directional sprites)                   | Low      |
| APP-2 | Non-humanoid sprites face left or right                                         | Low      |
| APP-3 | Sprite components map to portrait components 1-to-1, so portrait matches sprite | Low      |
| APP-4 | All portraits share the same base proportions, such as face shape               | Low      |
| APP-5 | Unique NPCs wear a unique accessory on both their sprite and portrait           | Low      |
| APP-6 | Appearance editor on the character creation screen                              | Low      |

## Skills

### General Skill Rules

| ID    | Requirements                                                                                | Priority    |
| ----- | ------------------------------------------------------------------------------------------- | ----------- |
| SKL-1 | Skills improve by using them                                                                | Implemented |
| SKL-2 | Each skill has between 1 and 5 associated attributes with defined percentage weights (see [[#Skill Catalog]]) | Implemented |
| SKL-3 | Actions only trains skills it uses                                                          | Medium      |
| SKL-4 | PCs and NPCs can both learn and use any skills                                              | Medium      |

### Production Skills

| ID    | Requirements                                                                          | Priority |
| ----- | ------------------------------------------------------------------------------------- | -------- |
| SKL-5 | Production skills are Crafting, Carpentry, Stonework, Blacksmithing and Cooking       | Medium   |
| SKL-6 | Production skills raise the quality of items made at production stations              | Medium   |
| SKL-7 | Production skills unlock recipes                                                      | Medium   |
| SKL-8 | An NPC's production skills decide the quality of what it makes in a settlement queue | Medium   |
| SKL-9 | NPCs in settlements can automatically use any recipe the player already has           | Medium   |

### Collection Skills

| ID     | Requirements                                                                                             | Priority |
| ------ | -------------------------------------------------------------------------------------------------------- | -------- |
| SKL-10 | Collection skills are Foraging, Chopping, Mining and Digging (see [[Requirements/NPC AI#Exploration Team]]) | Medium   |

### Combat Skills

| ID     | Requirements                                                                                                                     | Priority |
| ------ | -------------------------------------------------------------------------------------------------------------------------------- | -------- |
| SKL-11 | Each weapon skill is tied to a weapon type                                                                                       | Medium   |
| SKL-12 | Every melee weapon type (Sword, Mace, Spear) has its own weapon skill, trained alongside the wielding style skill (see `SKL-3`) | Medium   |
| SKL-13 | Bow is the ranged weapon skill, used with the ranged slot (see `EQP-5`)                                                          | Medium   |
| SKL-14 | Wielding style skills are Two-handed, Dual wield and Shield, applied based on weapons held                                       | Medium   |
| SKL-15 | Magic skills are Casting (spells) and Mystical Arts (cultivation techniques)                                                      | Medium   |
| SKL-16 | Magic skills add to the damage of spells and mystical arts                                                                       | Medium   |
| SKL-17 | Magic depends only on magic skills and stats, never on weapons held (see `EQP-4`)                                                | Medium   |

### Skill Experience and Progression

| ID     | Requirements                                                                                                                                                              | Priority    |
| ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| SKL-18 | Landing an attack on an enemy or neutral target, as long as it doesn't miss, regardless of the damage dealt, grants 10 raw skill exp to the associated weapon skill | Implemented |
| SKL-19 | Gain in skill exp equals raw skill exp multiplied by potential divided by 100 plus 25 times current skill level: `Raw Skill Exp × (Potential / (100 + 25 × Skill Level))` | Implemented |
| SKL-20 | Skills require 1,000 skill exp to level up                                                                                                                                | Implemented |
| SKL-21 | When a skill reaches 1,000 skill exp or more, it levels up, 1,000 skill exp is deducted, and excess exp carries over                                                      | Implemented |
| SKL-22 | Sword, Mace, Spear, Bow, Two-handed, and Dual wield skills have associated attributes with defined percentage weights (see [[#Skill Catalog]])                           | Implemented |
| SKL-23 | Shield skill has Def and Max HP as associated attributes with defined percentage weights (see [[#Skill Catalog]])                                                         | Implemented |
| SKL-24 | Landing a physical attack while dual wielding grants 10 raw skill exp to main hand weapon, 10 raw skill exp to off hand weapon, and 10 raw skill exp to Dual wield skill | Implemented |
| SKL-25 | Landing a physical attack while two-handing grants double skill exp (20 raw skill exp)                                                                                    | Implemented |
| SKL-26 | Landing a ranged attack with a bow grants 10 raw skill exp to Bow skill                                                                                                   | Implemented |
| SKL-27 | When a character equipped with a shield is hit by an enemy attack, they gain 10 raw skill exp in Shield skill                                                             | Implemented |
| SKL-28 | Attacks that miss grant 0 skill exp; attacks that land grant skill exp even if damage dealt is 0                                                                          | Implemented |
| SKL-29 | Experience values are tracked as floating-point numbers                                                                                                                   | Implemented |

### Skill Catalog

| Skill | Category | Associated Stat | Training Action | Equipment / Condition | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Sword** | Combat (Weapon) | Atk (70%), Def (30%) | Land physical attack | Main hand or off hand Sword | Implemented |
| **Mace** | Combat (Weapon) | Atk (70%), Max HP (30%) | Land physical attack | Main hand or off hand Mace | Implemented |
| **Spear** | Combat (Weapon) | Atk (70%), Stamina (30%) | Land physical attack | Main hand or off hand Spear | Implemented |
| **Dagger** | Combat (Weapon) | Atk (70%), SP (30%) | Land physical attack | Main hand or off hand Dagger | Medium |
| **Barehanded** | Combat (Weapon) | Max HP (70%), Atk (30%) | Land physical attack | Hands empty | Medium |
| **Bow** | Combat (Weapon) | Stamina (70%), Atk (30%) | Land ranged attack | Ranged slot Bow | Implemented |
| **Crossbow** | Combat (Weapon) | Atk (70%), Def (30%) | Land ranged attack | Ranged slot Crossbow | Medium |
| **Gun** | Combat (Weapon) | Atk (70%), SP (30%) | Land ranged attack | Ranged slot Gun | Medium |
| **Two-handed** | Combat (Style) | Atk (70%), Stamina (30%) | Land physical attack | Melee weapon in one hand, other hand empty | Implemented |
| **Dual wield** | Combat (Style) | Stamina (70%), Atk (30%) | Land physical attack | Melee weapons in both hands | Implemented |
| **Shield** | Combat (Style) | Def (70%), Max HP (30%) | Hit by enemy attack while equipped | Shield equipped in off hand | Implemented |
| **Heavy Armor** | Combat (Style) | Def (70%), Max HP (30%) | Hit by enemy attack while equipped | Heavy armor equipped | Medium |
| **Light Armor** | Combat (Style) | Stamina (70%), Res (30%) | Evade or take damage while equipped | Light armor equipped | Medium |
| **Casting** | Magic | Mys (70%), SP (30%) | Cast a spell | Consumes SP | Medium |
| **Mystical Arts** | Magic | Mys (70%), Res (30%) | Activate cultivation technique | Consumes SP | Medium |
| **Crafting** | Production | Cha (60%), SP (40%) | Complete crafting queue item | Crafting Station | Medium |
| **Carpentry** | Production | Def (60%), Stamina (40%) | Complete carpentry queue item | Carpentry Station | Medium |
| **Stonework** | Production | Def (60%), Max HP (40%) | Complete stonework queue item | Stonework Station | Medium |
| **Blacksmithing**| Production | Atk (60%), Stamina (40%) | Complete smithing queue item | Blacksmith Station | Medium |
| **Cooking** | Production | Max HP (60%), Stamina (40%) | Prepare meal or food item | Cooking Station | Medium |
| **Chopping** | Collection | Stamina (60%), Max HP (40%) | Chop tree down (3 turns) | Requires Axe in hand | Implemented |
| **Mining** | Collection | Max HP (60%), Def (40%) | Mine rock or ore deposit (3 turns) | Requires Pickaxe in hand | Implemented |
| **Digging** | Collection | Stamina (60%), Def (40%) | Dig dirt/ground tile (3 turns) | Requires Shovel in hand | Medium |
| **Foraging** | Collection | Cha (60%), Res (40%) | Harvest plants/herbs on ground | Wild herb/plant tile | Medium |
| **Farming** | Collection | Stamina (60%), Max HP (40%) | Till or tend crop tile (3 turns) | Requires Hoe in hand | Medium |

## Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

### Combat Stats

How Acc, Eva and Res apply to attacks is in [[Requirements/Combat#Hit Rules]].

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| STA-1  | HP / Max HP: reaching 0 HP defeats the character                                                                      | Implemented |
| STA-2  | SP (spirit) / Max SP: spent to cast spells and mystical arts (see [[Requirements/Cultivation#Magic and Cultivation]]) | Medium      |
| STA-3  | Atk: physical damage                                                                                                  | Implemented |
| STA-4  | Def: physical defence                                                                                                 | Implemented |
| STA-5  | Acc: accuracy of physical attacks, melee and ranged (not magic)                                                       | Implemented |
| STA-6  | Eva: evasion against physical attacks, melee and ranged (not magic)                                                   | Implemented |
| STA-7  | Mys: mystic damage, the strength of spells and mystical arts                                                          | Medium      |
| STA-8  | Res: resistance, defence against spells and mystical arts                                                             | Medium      |
| STA-9  | Spd: how fast the character gains energy to act (see [[Requirements/World#Turn System]])                              | Implemented |
| STA-10 | Potential: an individual stat or skill's levelling speed multiplier (see `PRG-4`, raised by cultivation, see `TIR-2`) | Medium      |

### Survival Stats

| ID     | Requirements                                                                 | Priority |
| ------ | ---------------------------------------------------------------------------- | -------- |
| STA-11 | Stamina / Max Stamina: consumed when performing action, restored by sleeping | Medium   |
| STA-12 | Hunger / Max Hunger: drains over time, restored by eating food               | Medium   |
| STA-13 | Sleep / Max Sleep: drains over time, restored by sleeping                    | Medium   |

### Element Affinity

| ID     | Requirements                                   | Priority |
| ------ | ---------------------------------------------- | -------- |
| STA-14 | Five elements: Fire, Water, Earth, Metal, Wood | Medium   |

### General Stats

| ID     | Requirements                                                                     | Priority    |
| ------ | -------------------------------------------------------------------------------- | ----------- |
| STA-15 | Luk: luck                                                                        | Medium      |
| STA-16 | Cha: charisma                                                                    | Medium      |
| STA-17 | Luk, Spd, Acc, Eva, and Element affinities cannot be leveled up by skills or food | Implemented |

### Stat & Attribute Catalog

| Stat | Key | Category | Primary Function | Source / Depletion / Levelling | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Health** | HP / Max HP | Combat (Vital) | Life pool; reaching 0 defeats character | Restored by rest, food, items; leveled via associated skills/food; +10 per attribute level | Implemented |
| **Spirit** | SP / Max SP | Combat (Vital) | Consumed to cast spells and mystical arts | Restored by sleep, meditation; leveled via associated skills/food; +1 per attribute level | Medium |
| **Stamina** | STM / Max Stamina | Survival | Consumed by movement and harvesting | Restored by sleeping; leveled via associated skills/food; +1 per attribute level | Medium |
| **Hunger** | HNG / Max Hunger | Survival | Drains over time; causes starvation penalties | Restored by eating food | Medium |
| **Sleep** | SLP / Max Sleep | Survival | Drains over time; causes fatigue penalties | Restored by sleeping | Medium |
| **Attack** | Atk | Combat | Scales physical damage | Leveled via associated skills/food; +1 per attribute level | Implemented |
| **Defense**| Def | Combat | Reduces incoming physical damage | Leveled via associated skills/food; +1 per attribute level | Implemented |
| **Accuracy**| Acc | Combat | Determines physical hit chance against evasion | Breakthrough, traits, gear only (cannot level via skills or food) | Implemented |
| **Evasion** | Eva | Combat | Determines chance to dodge physical attacks | Breakthrough, traits, gear only (cannot level via skills or food) | Implemented |
| **Mystic** | Mys | Combat | Scales damage and strength of spells & mystical arts | Leveled via associated skills/food; +1 per attribute level | Medium |
| **Resistance**| Res | Combat | Defence against spells and mystical arts | Leveled via associated skills/food; +1 per attribute level | Medium |
| **Speed**  | Spd | Combat | Dictates energy accumulation per simulation tick | Breakthrough and cultivation only (cannot level via skills or food) | Implemented |
| **Potential**| Potential | Progression | Levelling speed multiplier for individual stats/skills | Default 100; raised by food and cultivation | Implemented |
| **Fire** | Fire | Element | Fire element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Water**| Water | Element | Water element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Earth**| Earth | Element | Earth element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Metal**| Metal | Element | Metal element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Wood** | Wood | Element | Wood element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Luck** | Luk | General | Influences RNG rolls, rare drops, and critical chance | Breakthrough, traits, gear only (cannot level via skills or food) | Medium |
| **Charisma**| Cha | General | Influences NPC interactions, trade prices, and recruitment | Leveled via associated skills/food; +1 per attribute level | Medium |

## Traits

| ID    | Requirements                        | Priority |
| ----- | ----------------------------------- | -------- |
| TRT-1 | Traits that give fixed stat bonuses | Medium   |
| TRT-2 | Traits with unique effects          | Medium   |

### Trait Points

Trait points let players customise their character and give NPCs less role overlap (working the same way for players and NPCs).

| ID    | Requirements                                                            | Priority |
| ----- | ----------------------------------------------------------------------- | -------- |
| TRT-3 | Levelling up awards +1 trait point                                      | Medium   |
| TRT-4 | Characters at level 1 start with 1 trait point                          | Medium   |
| TRT-5 | NPCs who spawn at higher levels start with trait points for their level | Medium   |
| TRT-6 | Players and NPCs spend trait points the same way                        | Medium   |

## Status Effects

Low priority. Breakthrough failure effects are in `BRK-10`.

## Social

Affinity, Humiliation and Karma are described in [[Requirements/Relationships]].

## Progression

Progression happens in several ways across cultivation, skills, attributes and character levels:

skill use → skill exp (`SKL-1`) + level exp (`PRG-2`). Raw skill exp feeds raw attribute exp (`PRG-7`). Attribute level-up raises base stat (`PRG-11`). Food (`PRG-3`) and cultivation (`TIR-2`) feed into attributes too. Potential applies to both skill exp gains (`SKL-19`) and attribute exp gains (`PRG-10`). Attribute potential is primarily gained by eating food (`PRG-3`); skill potential defaults to 100.

| ID     | Requirements                                                                                                                                                                                          | Priority    |
| ------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| PRG-1  | Gaining enough character exp levels up the character                                                                                                                                                  | Implemented |
| PRG-2  | Each point of skill exp gained also grants 1 character level exp                                                                                                                                      | Implemented |
| PRG-3  | Eating food grants exp to the food's related attribute (see `ITM-1`)                                                                                                                                  | Medium      |
| PRG-4  | Each stat and skill has its own individual Potential value, starting and defaulting to 100                                                                                                            | Implemented |
| PRG-5  | Attributes require 1,000 attribute exp to level up                                                                                                                                                    | Implemented |
| PRG-6  | When an attribute levels up, 1,000 attribute exp is deducted and excess exp carries over                                                                                                              | Implemented |
| PRG-7  | Gaining raw skill exp grants 10% of that raw amount distributed to the skill's associated attributes according to their defined percentage weights                    | Implemented |
| PRG-8  | Character exp required to reach the next character level is `500 + 300 × Character Level`                                                                                                             | Implemented |
| PRG-9  | When a character reaches the required character exp, they level up, the required exp is deducted, and excess exp carries over                                                                        | Implemented |
| PRG-10 | Gain in attribute exp equals raw attribute exp multiplied by potential divided by 100 plus 25 times current attribute level: `Raw Attribute Exp × (Potential / (100 + 25 × Attribute Level))`          | Implemented |
| PRG-11 | Levelling up an attribute increases the character's base stat by 1, except Max HP which increases by 10                                                                                              | Implemented |
| PRG-12 | Starting attribute and skill levels are determined by the character's species and class                                                                                                               | High        |

### PC Progression

### NPC Progression

## Teams

### Team Rules

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| TEM-1 | Teams: Player, Friendly, Neutral, Hostile                                                                             | Implemented |
| TEM-2 | Hostiles are enemies of Players and Friendlies                                                                        | Implemented |
| TEM-3 | Neutrals are nobody's enemy                                                                                           | Implemented |
| TEM-4 | A character cannot share a tile with an enemy                                                                         | Implemented |
| TEM-5 | Hostiles cannot share tiles with each other                                                                           | Implemented |
| TEM-6 | Player and Friendly characters can share a tile                                                                       | Implemented |
| TEM-7 | UI labels display character names colored by team: green for Player and Friendly, red for Hostile, white for Neutral  | Implemented |

### Friendly Team

| ID    | Requirements                                                   | Priority |
| ----- | -------------------------------------------------------------- | -------- |
| TEM-8 | Party members are on the Friendly team                         | Medium   |
| TEM-9 | Pets, slaves and the player's master are on the Friendly team | Medium   |

### Hostility

| ID     | Requirements                                                                                               | Priority    |
| ------ | ---------------------------------------------------------------------------------------------------------- | ----------- |
| TEM-10 | Friendlies automatically fight Hostiles without waiting for the player                                     | High        |
| TEM-11 | Players and Friendlies cannot attack members of their own or allied team (see [[Requirements/Relationships#Challenge Duels]]) | Implemented |
| TEM-12 | Attacking a Neutral makes it Hostile, even on a miss                                                       | Implemented |
| TEM-13 | Character overhead names in the world are colored by team: green for Player and Friendly, red for Hostile, white for Neutral | Medium      |
