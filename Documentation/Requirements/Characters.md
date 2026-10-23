# Character Basics

## Character Control

- `CHR-1` Players are Characters controlled by a player - [Implemented]
- `CHR-2` NPCs are Characters controlled by AI - [Implemented]
- `CHR-3` Each Character has a species and a class - [Implemented]
- `CHR-4` Stats are the species' base stats plus the class's modifiers - [Implemented]
- `CHR-5` Players and NPCs share the same progression system (see [[#Progression]]) - [Implemented]
- `CHR-6` A player controls only their own character, never an NPC - [Implemented]
- `CHR-7` A player can lead a party of up to 8 friendly NPCs (see [[Requirements/NPC AI#Party Member]]) - [Medium]

## NPC Growth

NPCs away from the player grow on their own, see `WRK-2` to `WRK-5` in [[Requirements/NPC AI#Work]].

# Teams

## Team Rules

- `TEM-1` Teams: Player, Friendly, Neutral, Hostile - [Implemented]
- `TEM-2` Hostiles are enemies of Players and Friendlies - [Implemented]
- `TEM-3` Neutrals are nobody's enemy - [Implemented]
- `TEM-4` A character cannot share a tile with an enemy - [Implemented]
- `TEM-5` Hostiles cannot share tiles with each other - [Implemented]
- `TEM-6` Player and Friendly characters can share a tile - [Implemented]
- `TEM-7` UI labels display character names colored by team: green for Player and Friendly, red for Hostile, white for Neutral - [Implemented]
- `TEM-13` Character overhead names in the world are colored by team: green for Player and Friendly, red for Hostile, white for Neutral - [Medium]

## Friendly Team

- `TEM-8` Party members are on the Friendly team - [Medium]
- `TEM-9` Pets, slaves and the player's master are on the Friendly team - [Medium]

## Hostility

- `TEM-10` Friendlies automatically fight Hostiles without waiting for the player - [High]
- `TEM-11` Players and Friendlies cannot attack members of their own or allied team - [Implemented] (EDIT: CANNOT ATTACK UNLESS IN DUEL)
- `TEM-12` Attacking a Neutral makes it Hostile, even on a miss - [Implemented]

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat Stats

- `STA-1` HP / Max HP: reaching 0 HP defeats the character - [Implemented]
- `STA-2` SP (spirit) / Max SP: spent to cast spells and mystical arts (see [[Requirements/Cultivation#Magic and Cultivation]]) - [Medium]
- `STA-3` Atk: physical damage - [Implemented]
- `STA-4` Def: physical defence - [Implemented]
- `STA-5` Acc: accuracy of physical attacks, melee and ranged (not magic) - [Implemented]
- `STA-6` Eva: evasion against physical attacks, melee and ranged (not magic) - [Implemented]
- `STA-7` Mys: mystic damage, the strength of spells and mystical arts - [Medium]
- `STA-8` Res: resistance, defence against spells and mystical arts - [Medium]
- `STA-9` Spd: how fast the character gains energy to act (see [[Requirements/World#Turn System|Turn System]]) - [Implemented]
- `STA-10` Potential: a stat's levelling speed multiplier (see `PRG-4`, raised by cultivation, see `TIR-2`) - [Medium]

How Acc, Eva and Res apply to attacks is in [[Requirements/Combat#Hit Rules]].

## Survival Stats

- `STA-11` Stamina / Max Stamina - [Medium]
- `STA-12` Hunger / Max Hunger: drains over time, restored by eating food - [Medium]
- `STA-13` Sleep / Max Sleep: drains over time, restored by sleeping - [Medium]

## Element Affinity

- `STA-14` Five elements: Fire, Water, Earth, Metal, Wood - [Medium]

## Social

Affinity, Humiliation and Karma are described in [[Requirements/Relationships]].

# Progression

Progression happens in several ways across cultivation, skills, attributes and character levels:

skill use → skill exp (`SKL-1`) + level exp (`PRG-2`). Raw skill exp feeds raw attribute exp (`PRG-11`). Attribute level-up raises base stat (`PRG-15`). Food (`PRG-3`) and cultivation (`TIR-2`) feed into attributes too. Attribute potential is currently reserved for future food-based attribute progression and is not applied to skill exp gains.

## Progression Flow

- `PRG-1` Gaining enough character exp levels up the character - [Implemented]
- `PRG-2` Each point of skill exp gained also grants 1 character level exp - [Implemented]
- `PRG-3` Eating food grants exp to the food's related attribute (see `ITM-1`) - [Medium]
- `PRG-4` Potential defaults to 100 for all characters - [Implemented]
- `PRG-9` Attributes require 1,000 attribute exp to level up - [Implemented]
- `PRG-10` When an attribute levels up, 1,000 attribute exp is deducted and excess exp carries over - [Implemented]
- `PRG-11` Gaining raw skill exp grants 10% of that raw amount as raw attribute exp to the skill's associated attribute - [Implemented]
- `PRG-12` Character exp required to reach the next character level is `500 + 300 × Character Level` - [Implemented]
- `PRG-13` When a character reaches the required character exp, they level up, the required exp is deducted, and excess exp carries over - [Implemented]
- `PRG-14` Gain in attribute exp equals raw attribute exp multiplied by potential divided by 100 plus 25 times current attribute level: `Raw Attribute Exp × (Potential / (100 + 25 × Attribute Level))` - [Implemented]
- `PRG-15` Levelling up an attribute increases the character's base stat by 1 - [Implemented]
- `PRG-16` Starting attribute and skill levels are determined by the character's species and class - [High]

## Trait Points

Trait points let players customise their character and give NPCs less role overlap (working the same way for players and NPCs).

- `PRG-5` Levelling up awards +1 trait point - [Medium]
- `PRG-6` Characters at level 1 start with 1 trait point - [Medium]
- `PRG-7` NPCs who spawn at higher levels start with trait points for their level - [Medium]
- `PRG-8` Players and NPCs spend trait points the same way - [Medium]

# Skills

## Skill Basics

- `SKL-1` Skills improve by using them - [Implemented]
- `SKL-2` Each skill has an associated attribute - [Implemented]
- `SKL-3` An action only trains the skills it actually uses (a melee hit trains weapon and wielding style; a spell trains only Casting) - [Medium]
- `SKL-4` Players can use any skill; skills are never locked behind NPCs - [Medium]
- `SKL-18` Landing a physical attack on an enemy grants 10 raw skill exp to that weapon's skill - [Implemented]
- `SKL-19` Gain in skill exp equals raw skill exp multiplied by potential divided by 100 plus 25 times current skill level: `Raw Skill Exp × (Potential / (100 + 25 × Skill Level))` - [Implemented]
- `SKL-20` Skills require 1,000 skill exp to level up - [Implemented]
- `SKL-21` When a skill reaches 1,000 skill exp or more, it levels up, 1,000 skill exp is deducted, and excess exp carries over - [Implemented]
- `SKL-22` Sword, Mace, Spear, Bow, Two-handed, and Dual wield skills are associated with Atk - [Implemented]
- `SKL-23` Shield skill is associated with Def - [Implemented]
- `SKL-24` Landing a physical attack while dual wielding grants 10 raw skill exp to main hand weapon, 10 raw skill exp to off hand weapon, and 10 raw skill exp to Dual wield skill - [Implemented]
- `SKL-25` Landing a physical attack while two-handing grants double skill exp (20 raw skill exp) - [Implemented]
- `SKL-26` Landing a ranged attack with a bow grants 10 raw skill exp to Bow skill - [Implemented]
- `SKL-27` When a character equipped with a shield is hit by an enemy attack, they gain 10 raw skill exp in Shield skill - [Implemented]
- `SKL-28` Attacks that miss grant 0 skill exp; attacks that land grant skill exp even if damage dealt is 0 - [Implemented]
- `SKL-29` Experience values are tracked as floating-point numbers - [Implemented]

## Production

- `SKL-5` Production skills are Crafting, Carpentry, Stonework, Blacksmithing and Cooking - [Medium]
- `SKL-6` Production skills raise the quality of items made at production stations - [Medium]
- `SKL-7` Production skills unlock recipes - [Medium]
- `SKL-8` An NPC's production skills decide the quality of what it makes in a settlement queue - [Medium]
- `SKL-9` NPCs in settlements can automatically use any recipe the player already has - [Medium]

## Collection

- `SKL-10` Collection skills are Foraging, Chopping, Mining and Digging (see [[Requirements/NPC AI#Exploration Team]]) - [Medium]

## Combat

- `SKL-11` Each weapon skill is tied to a weapon type - [Medium]
- `SKL-12` Every melee weapon type (Sword, Mace, Spear) has its own weapon skill, trained alongside the wielding style skill (see `SKL-3`) - [Medium]
- `SKL-13` Bow is the ranged weapon skill, used with the ranged slot (see `EQP-5`) - [Medium]
- `SKL-14` Wielding style skills are Two-handed, Dual wield and Shield, applied based on weapons held - [Medium]
- `SKL-15` Magic skills are Casting (spells) and Mystical Arts (cultivation techniques) - [Medium]
- `SKL-16` Magic skills add to the damage of spells and mystical arts - [Medium]
- `SKL-17` Magic depends only on magic skills and stats, never on weapons held (see `EQP-4`) - [Medium]

# Traits

- `TRT-1` Traits that give fixed stat bonuses - [Medium]
- `TRT-2` Traits with unique effects - [Medium]

# Status Effects

Low priority. Breakthrough failure effects are in `BRK-10`.

# Appearance

- `APP-1` Humanoid sprites always face forward (no directional sprites) - [Low]
- `APP-2` Non-humanoid sprites face left or right - [Low]
- `APP-3` Sprite parts map to portrait parts 1-to-1, so portrait matches sprite - [Low]
- `APP-4` All portraits share the same base proportions, such as face shape - [Low]
- `APP-5` Unique NPCs wear a unique accessory on both their sprite and portrait - [Low]

# Species

A species decides equipment slots, starting skills, starting stats and appearance options.

## Species Groups

- `SPC-1` Species groups: Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect, Arachnid - [Medium]

## Species Properties

- `SPC-2` Species set base combat stats - [Implemented]
- `SPC-7` Species set base survival stats (stamina, hunger, sleep) - [Medium]
- `SPC-3` Species set armour slots: head, body, legs, feet - [Medium]
- `SPC-4` Each species group has its own equipment slots - [Medium]
- `SPC-5` Species give starting skills - [Medium]
- `SPC-6` Species decide appearance options - [Medium]

# Class

A class decides starting stats, skills and traits.

- `CLS-1` Classes modify starting stats - [Implemented]
- `CLS-2` Classes give starting skills - [Medium]
- `CLS-3` Classes give starting traits - [Medium]
- `CLS-4` Available classes: Farmer - [Medium]
