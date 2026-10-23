# Character Basics

## Character Control

- `CHR-1` Players are Characters controlled by a player - [Implemented]
- `CHR-2` NPCs are Characters controlled by AI - [Implemented]
- `CHR-3` Each Character has a species and a class - [Implemented]
- `CHR-4` Stats are the species' base stats plus the class's modifiers - [Implemented]
- `CHR-5` Players and NPCs share the same progression system (see [[#Progression]]) - [High]
- `CHR-6` A player controls only their own character, never an NPC - [Implemented]
- `CHR-7` A player can bring a party along (how party members behave is in [[Features/NPC AI#Party Member]]) - [Medium]

## NPC Growth

NPCs on their own aren't very useful: they lack the free will and intelligence to roam the map, collect resources and strategise, so they need an advantage that makes recruiting them worthwhile (see [[Ideas]]).

NPCs away from the player grow on their own, see `WRK-2` to `WRK-5` in [[Features/NPC AI#Work]].

# Teams

## Team Rules

- `TEM-1` Teams: Player, Friendly, Neutral, Hostile - [Implemented]
- `TEM-2` Hostiles are enemies of Players and Friendlies; Neutrals are nobody's enemy - [Implemented]
- `TEM-3` A character can't share a tile with an enemy, and Hostiles can't share tiles with each other - [Implemented]
- `TEM-4` Player and Friendly characters can share a tile, so players walk through characters in their base without bumping, party members don't block corridors, and multiplayer runs smoothly - [Implemented]
- `TEM-5` Name colours: allies green, enemies red, neutrals white - [Implemented]

## Friendly Team

- `TEM-6` Party members are on the Friendly team. This is only for organisation: they relate to the player the same way the Player team does - [Medium]
- `TEM-7` Pets, slaves and the player's master are all on the Friendly team - [Medium]

## Hostility

- `TEM-8` Friendlies automatically fight Hostiles even if the player does not start the fight - [High]
- `TEM-9` Players can't attack their own team members - [Implemented]
- `TEM-10` Attacking a Neutral makes it Hostile - [Implemented]

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat Stats

- `STA-1` HP / Max HP / Max HP Potential - [Implemented]
- `STA-2` SP (spirit) / Max SP / Max SP Potential (what SP is spent on is in [[Features/Cultivation#Magic and Cultivation]]) - [Medium]
- `STA-3` Atk / Atk Potential: physical damage - [Implemented]
- `STA-4` Def / Def Potential: physical defence - [Implemented]
- `STA-5` Acc: accuracy of all physical attacks, melee and ranged (not magic) - [Implemented]
- `STA-6` Eva: evasion against all physical attacks, melee and ranged (not magic) - [Implemented]
- `STA-7` Mys: mystic damage, the strength of both spells and mystical arts - [Medium]
- `STA-8` Res: resistance, defence against spells and mystical arts - [Medium]
- `STA-9` Spd: how often the character acts (see [[Features/World#Turn System|Turn System]]) - [Implemented]
- `STA-10` Potential: a stat's levelling speed multiplier (see `PRG-6`, raised by cultivation, see `TIR-2`) - [Medium]

How Acc, Eva and Res apply to attacks is in [[Features/Combat#Hit Rules]].

## Survival Stats

- `STA-11` Stamina / Max Stamina - [Medium]
- `STA-12` Hunger / Max Hunger - [Medium]
- `STA-13` Sleep / Max Sleep - [Medium]

## Element Affinity

- `STA-14` Five elements: Fire, Water, Earth, Metal, Wood - [Medium]

## Social

Affinity, Humiliation and Karma are described in [[Features/Relationships]].

# Progression

Progression happens in several ways across cultivation, skills, attributes and character levels:

skill use → skill exp (`SKL-1`) → attribute exp on skill level up (`SKL-2`) → character exp (`PRG-4`). Food (`PRG-3`) and cultivation (`TIR-2`) feed into attributes too.

## Progression Flow

- `PRG-3` Eating food grants exp to the food's related attribute (see `ITM-1`) - [Medium]
- `PRG-4` When an attribute levels up, the character gains character exp towards their level - [High]
- `PRG-6` Potential is a multiplier on levelling speed (usual level-up exp × potential / 100, where 100 is normal) - [Medium]

## Trait Points

Trait points let players customise their character and give NPCs less role overlap (inspired by Elin's feat system, but working the same way for players and NPCs).

- `PRG-7` Levelling up awards +1 trait point - [Medium]
- `PRG-8` Characters at level 1 start with 1 trait point - [Medium]
- `PRG-9` NPCs who spawn at higher levels start with trait points according to their level - [Medium]
- `PRG-10` Players and NPCs spend trait points the same way - [Medium]

# Skills

- `SKL-1` Skills improve by using them - [High]
- `SKL-2` Each skill has an associated attribute. Raising the level of a skill grants that attribute some exp - [High]
- `SKL-3` Players can use any skill; skills are never locked behind NPCs - [Medium]
- `SKL-16` An action only trains the skills it actually uses (a melee hit trains the weapon skill and wielding style skill, a spell trains only Casting) - [Medium]

## Production

- `SKL-4` Production skills are Crafting, Carpentry, Stonework, Blacksmithing and Cooking - [Medium]
- `SKL-17` Production skills raise the quality of items made at production stations - [Medium]
- `SKL-18` Production skills unlock recipes - [Medium]
- `SKL-5` An NPC's production skills decide the quality of what it makes in a settlement's production queue - [Medium]
- `SKL-6` NPCs in settlements can automatically use any recipe the player already has - [Medium]

## Collection

- `SKL-7` Collection skills are Foraging, Chopping, Mining and Digging (how exploration teams use them is in [[Features/NPC AI#Exploration Team]]) - [Medium]

## Combat

- `SKL-12` Wielding style skills are Two-handed, Dual wield and Shield. They apply to whatever weapon is held, so dual wielding two swords uses Dual wield - [Medium]
- `SKL-13` Magic skills are Casting (magic spells) and Mystical Arts (cultivation techniques) - [Medium]
- `SKL-19` Magic skills add to the damage of spells and mystical arts - [Medium]
- `SKL-20` Magic depends only on magic skills and stats, never on the weapons held (see `EQP-8`) - [Medium]
- `SKL-14` Each weapon skill is tied to a weapon type - [Medium]
- `SKL-21` For now the only ranged weapon skill is Bow, used with the ranged slot (see `EQP-5`) - [Medium]
- `SKL-15` Every melee weapon type (Sword, Mace, Spear) has its own weapon skill, trained alongside the wielding style skill (see `SKL-16`) - [Medium]

# Traits

- `TRT-1` Traits that give fixed stat bonuses - [Medium]
- `TRT-2` Traits with unique effects - [Medium]

# Status Effects

Low priority. Breakthrough failure effects are in `BRK-11`.

# Appearance

- `APP-1` Humanoid sprites always face forward (no directional sprites) - [Low]
- `APP-2` Non-humanoid sprites face left or right - [Low]
- `APP-3` Sprite parts map to portrait parts, so the portrait always matches the sprite (long blue hair on the sprite gives long blue hair on the portrait) - [Low]
- `APP-4` All portraits share the same base proportions, such as face shape - [Low]
- `APP-5` Unique NPCs wear a unique accessory on both their sprite and portrait - [Low]

# Species

A species decides equipment slots, starting skills, starting stats and appearance options.

## Species Groups

- `SPC-1` Species groups: Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect, Arachnid - [Medium]

## Species Properties

- `SPC-2` Species set base stats - [Implemented]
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
