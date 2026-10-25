# Characters

- Player Characters (PCs) are controlled by players
- Non Player Characters (NPCs) are controlled by AI

## Character Control

| ID    | Requirements                                                                                  | Priority    |
| ----- | --------------------------------------------------------------------------------------------- | ----------- |
| CHR-1 | Players are Characters controlled by a player                                                 | Implemented |
| CHR-2 | NPCs are Characters controlled by AI                                                          | Implemented |
| CHR-3 | Each Character has a species and a class                                                      | Implemented |
| CHR-4 | Stats are the species' base stats plus the class's modifiers                                  | Implemented |
| CHR-5 | Players and NPCs share the same progression system (see [[#Progression]])                     | Implemented |
| CHR-6 | A player controls only their own character, never an NPC                                      | Implemented |
| CHR-7 | A player can lead a party of up to 8 friendly NPCs as a maximum hard limit (see [[Requirements/NPC AI#Party Member]]) | Medium      |

## Species

- Species group determines starting equipment slots
- Species determines starting skills, stats, appearance options, and traits

| ID    | Requirements                                                                             | Priority |
| ----- | ---------------------------------------------------------------------------------------- | -------- |
| SPC-1 | Species groups: Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect, and Arachnid         | Medium   |
| SPC-2 | Species sets base combat stats (...)                                                     | Medium   |
| SPC-7 | Species sets base survival stats (stamina, hunger, sleep)                                | Medium   |
| SPC-3 | Species groups sets equipment slots: main hand, off hand, ranged, head, body, legs, feet | Medium   |
| SPC-5 | Species sets starting skills                                                             | Medium   |
| SPC-6 | Species decide appearance options                                                        | Medium   |
| SPC-8 | Species sets starting traits                                                             |          |

Removed:
- `SPC-4` Each species group has its own equipment slots - [Medium] (Repeated)

## Class

- Class modifies starting skills, stats, and traits

| ID    | Requirements                   | Priority    |
| ----- | ------------------------------ | ----------- |
| CLS-1 | Classes modify starting stats  | Implemented |
| CLS-2 | Classes modify starting skills | Medium      |
| CLS-3 | Classes modify starting traits | Medium      |
| CLS-4 | Classes: Farmer                | Medium      |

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

| ID     | Requirements                                                                                                                                                              | Priority    |
| ------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| SKL-1  | Skills improve by using them                                                                                                                                              | Implemented |
| SKL-2  | Each skill has an associated attribute                                                                                                                                    | Implemented |
| SKL-3  | Actions only trains skills it uses                                                                                                                                        | Medium      |
| SKL-4  | PCs and NPCs can both learn and use any skills                                                                                                                            | Medium      |
| SKL-18 | Landing an attack on an enemy or neutral target, as long as it doesn't miss, regardless of the damage dealt, grants 10 raw skill exp to the associated weapon skill | Implemented |
| SKL-19 | Gain in skill exp equals raw skill exp multiplied by potential divided by 100 plus 25 times current skill level: `Raw Skill Exp × (Potential / (100 + 25 × Skill Level))` | Implemented |
| SKL-20 | Skills require 1,000 skill exp to level up                                                                                                                                | Implemented |
| SKL-21 | When a skill reaches 1,000 skill exp or more, it levels up, 1,000 skill exp is deducted, and excess exp carries over                                                      | Implemented |
| SKL-22 | Sword, Mace, Spear, Bow, Two-handed, and Dual wield skills are associated with Atk                                                                                        | Implemented |
| SKL-23 | Shield skill is associated with Def                                                                                                                                       | Implemented |
| SKL-24 | Landing a physical attack while dual wielding grants 10 raw skill exp to main hand weapon, 10 raw skill exp to off hand weapon, and 10 raw skill exp to Dual wield skill | Implemented |
| SKL-25 | Landing a physical attack while two-handing grants double skill exp (20 raw skill exp)                                                                                    | Implemented |
| SKL-26 | Landing a ranged attack with a bow grants 10 raw skill exp to Bow skill                                                                                                   | Implemented |
| SKL-27 | When a character equipped with a shield is hit by an enemy attack, they gain 10 raw skill exp in Shield skill                                                             | Implemented |
| SKL-28 | Attacks that miss grant 0 skill exp; attacks that land grant skill exp even if damage dealt is 0                                                                          | Implemented |
| SKL-29 | Experience values are tracked as floating-point numbers                                                                                                                   | Implemented |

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

## Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

### Combat Stats

How Acc, Eva and Res apply to attacks is in [[Requirements/Combat#Hit Rules]].

| ID     | Requirements                                                                                                          | Priority    |     |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- | --- |
| STA-1  | HP / Max HP: reaching 0 HP defeats the character                                                                      | Implemented |     |
| STA-2  | SP (spirit) / Max SP: spent to cast spells and mystical arts (see [[Requirements/Cultivation#Magic and Cultivation]]) | Medium      |     |
| STA-3  | Atk: physical damage                                                                                                  | Implemented |     |
| STA-4  | Def: physical defence                                                                                                 | Implemented |     |
| STA-5  | Acc: accuracy of physical attacks, melee and ranged (not magic)                                                       | Implemented |     |
| STA-6  | Eva: evasion against physical attacks, melee and ranged (not magic)                                                   | Implemented |     |
| STA-7  | Mys: mystic damage, the strength of spells and mystical arts                                                          | Medium      |     |
| STA-8  | Res: resistance, defence against spells and mystical arts                                                             | Medium      |     |
| STA-9  | Spd: how fast the character gains energy to act (see [[Requirements/World#Turn System]])                              | Implemented |     |
| STA-10 | Potential: an individual stat or skill's levelling speed multiplier (see `PRG-4`, raised by cultivation, see `TIR-2`) | Medium      |     |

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

| ID     | Requirements  | Priority |
| ------ | ------------- | -------- |
| STA-15 | Luk: luck     | Medium   |
| STA-16 | Cha: charisma | Medium   |

## Traits

| ID    | Requirements                        | Priority |
| ----- | ----------------------------------- | -------- |
| TRT-1 | Traits that give fixed stat bonuses | Medium   |
| TRT-2 | Traits with unique effects          | Medium   |

### Trait Points

Trait points let players customise their character and give NPCs less role overlap (working the same way for players and NPCs).

| ID    | Requirements                                                            | Priority |
| ----- | ----------------------------------------------------------------------- | -------- |
| PRG-5 | Levelling up awards +1 trait point                                      | Medium   |
| PRG-6 | Characters at level 1 start with 1 trait point                          | Medium   |
| PRG-7 | NPCs who spawn at higher levels start with trait points for their level | Medium   |
| PRG-8 | Players and NPCs spend trait points the same way                        | Medium   |

## Status Effects

Low priority. Breakthrough failure effects are in `BRK-10`.

## Social

Affinity, Humiliation and Karma are described in [[Requirements/Relationships]].

## Progression

Progression happens in several ways across cultivation, skills, attributes and character levels:

skill use → skill exp (`SKL-1`) + level exp (`PRG-2`). Raw skill exp feeds raw attribute exp (`PRG-11`). Attribute level-up raises base stat (`PRG-15`). Food (`PRG-3`) and cultivation (`TIR-2`) feed into attributes too. Potential applies to both skill exp gains (`SKL-19`) and attribute exp gains (`PRG-14`). Attribute potential is primarily gained by eating food (`PRG-3`); skill potential defaults to 100.

| ID     | Requirements                                                                                                                                                                                          | Priority    |
| ------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| PRG-1  | Gaining enough character exp levels up the character                                                                                                                                                  | Implemented |
| PRG-2  | Each point of skill exp gained also grants 1 character level exp                                                                                                                                      | Implemented |
| PRG-3  | Eating food grants exp to the food's related attribute (see `ITM-1`)                                                                                                                                  | Medium      |
| PRG-4  | Each stat and skill has its own individual Potential value, starting and defaulting to 100                                                                                                            | Implemented |
| PRG-9  | Attributes require 1,000 attribute exp to level up                                                                                                                                                    | Implemented |
| PRG-10 | When an attribute levels up, 1,000 attribute exp is deducted and excess exp carries over                                                                                                              | Implemented |
| PRG-11 | Gaining raw skill exp grants 10% of that raw amount as raw attribute exp to the skill's associated attribute                                                                                           | Implemented |
| PRG-12 | Character exp required to reach the next character level is `500 + 300 × Character Level`                                                                                                             | Implemented |
| PRG-13 | When a character reaches the required character exp, they level up, the required exp is deducted, and excess exp carries over                                                                        | Implemented |
| PRG-14 | Gain in attribute exp equals raw attribute exp multiplied by potential divided by 100 plus 25 times current attribute level: `Raw Attribute Exp × (Potential / (100 + 25 × Attribute Level))`          | Implemented |
| PRG-15 | Levelling up an attribute increases the character's base stat by 1, except Max HP which increases by 10                                                              | Implemented |
| PRG-16 | Starting attribute and skill levels are determined by the character's species and class                                                                                                               | High        |

### PC Progression

### NPC Progression

## Teams

### Team Rules

| ID     | Requirements                                                                                                                 | Priority    |
| ------ | ---------------------------------------------------------------------------------------------------------------------------- | ----------- |
| TEM-1  | Teams: Player, Friendly, Neutral, Hostile                                                                                    | Implemented |
| TEM-2  | Hostiles are enemies of Players and Friendlies                                                                               | Implemented |
| TEM-3  | Neutrals are nobody's enemy                                                                                                  | Implemented |
| TEM-4  | A character cannot share a tile with an enemy                                                                                | Implemented |
| TEM-5  | Hostiles cannot share tiles with each other                                                                                  | Implemented |
| TEM-6  | Player and Friendly characters can share a tile                                                                              | Implemented |
| TEM-7  | UI labels display character names colored by team: green for Player and Friendly, red for Hostile, white for Neutral         | Implemented |
| TEM-13 | Character overhead names in the world are colored by team: green for Player and Friendly, red for Hostile, white for Neutral | Medium      |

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
