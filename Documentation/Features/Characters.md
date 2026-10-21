# Character Basics

## Character Control

- `CHR-1` Players are Characters controlled by a player - [Implemented]
- `CHR-2` NPCs are Characters controlled by AI - [Implemented]
- `CHR-3` Each Character has a species and a class - [Implemented]
- `CHR-4` Stats are the species' base stats plus the class's modifiers - [Implemented]
- `CHR-5` Players and NPCs share the same progression system (see [[#Progression]])
- `CHR-6` A player controls only their own character, never an NPC (possession spells and direct control are not a priority) - [Implemented]
- `CHR-7` A player can bring a party along. A recruited NPC follows the player instead of wandering off, but still acts automatically, including in fights

## NPC Advantages and Growth

NPCs on their own aren't very useful: they lack the free will and intelligence to roam the map, collect resources and strategise, so they need an advantage that makes recruiting them worthwhile.

- `CHR-8` Idea: every NPC spawns with a trait that buffs the whole team while it is a party member, such as +10% defence
- `CHR-9` Players can stack team buffs from recruited NPCs or bring strong combat NPCs. Team buffs encourage bringing companions in general, while solo play will also have an advantage in the future
- `CHR-10` NPCs not with the player (such as exploration teams and residents) work autonomously, gain skill exp, and eat food, allowing them to gain attribute exp and level up on their own

# Death

Death should be easy to recover from, but not so lenient that players stop trying to avoid it.

## Player Defeat

- `DTH-1` Defeated players wake up immediately at their home settlement (see [[Features/Settlement#Home Settlement]]), ending the fight and returning all party members with them
- `DTH-2` Defeat in challenge duels against friendly town adventurers does not count as a true death and carries no death penalties (see [[Features/Relationships#Humiliation]])
- `DTH-3` A defeated player never loses items, because that is luck-based and unfair (a stack of blocks versus a main weapon)
- `DTH-4` Death in the first 90 days has no penalties, providing an experiment period for players who are just starting out
- `DTH-5` Dying gives +1 humiliation to start with, and the penalty grows slightly with every further death (this uses the same humiliation meter, see [[Features/Relationships#Humiliation]])
- `DTH-6` The death penalty is at most -5 on one random stat point, picked from the easier-to-increase stats
- `DTH-7` The stat penalty permanently reduces the attribute's current level (stats in general are easy to increase with food)

## Companion Defeat

- `DTH-8` Party members, slaves and pets respawn 7 days after death (on a timer independent of the weekly reset), or immediately when the player visits a healer in a town (see [[Features/NPC AI#NPC Types]])
- `DTH-9` NPCs suffer no penalty for dying, because the player can't fully control them

# Teams

## Team Rules

- `TEM-1` Teams: Player, Friendly, Neutral, Hostile - [Implemented]
- `TEM-2` Hostiles are enemies of Players and Friendlies; Neutrals are nobody's enemy - [Implemented]
- `TEM-3` A character can't share a tile with an enemy, and Hostiles can't share tiles with each other - [Implemented]
- `TEM-4` Player and Friendly characters can share a tile for quality of life: players can walk through characters within their base without bumping, party members don't block corridors, and multiplayer runs smoothly - [Implemented]
- `TEM-5` Name colours: allies green, enemies red, neutrals white

## Friendly Team

- `TEM-6` Party members are on the Friendly team. This is only for organisation, as they relate to the player the same way as the Player team
- `TEM-7` Pets, slaves and the player's master are all on the Friendly team

## Hostility

- `TEM-8` Friendlies automatically fight Hostiles even if the player does not initiate the combat
- `TEM-9` There is no plan to let players attack their own team members
- `TEM-10` Attacking a Neutral makes it Hostile
- `TEM-11` Future idea: attacking a Friendly NPC angers the NPCs around it, who turn Hostile temporarily. It lasts until the player dies, or leaves the map and enough time passes (it may reset at the start of the week together with other mechanics, see [[Features/World#Weekly Cycle]])

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat Stats

- `STA-1` HP / Max HP / Max HP Potential
- `STA-2` SP (spirit) / Max SP / Max SP Potential. SP is the fuel to cast spells and mystical arts, and is consumed during breakthroughs (cultivation itself does not consume SP)
- `STA-3` Atk / Atk Potential: physical damage
- `STA-4` Def / Def Potential: physical defence
- `STA-5` Acc: accuracy of physical and ranged attacks (not magic)
- `STA-6` Eva: evasion against physical and ranged attacks (not magic)
- `STA-7` Mys: mystic damage, the strength of both spells and mystical arts
- `STA-8` Res: resistance, defence against spells and mystical arts
- `STA-9` Spd: how often the character acts (see [[Features/World#Turn System|Turn System]]) - [Implemented]
- `STA-10` Potential: cultivation permanently raises it, and it acts as a multiplier on levelling speed (see [[#Progression]])
- `STA-16` Acc and Eva apply to all physical attacks, melee and ranged
- `STA-15` Spells and mystical arts never miss: Acc and Eva do not apply to them, and Res is their only defence. This balances magic users not getting weapon and wielding style bonuses to damage

## Survival Stats

- `STA-11` Stamina / Max Stamina
- `STA-12` Hunger / Max Hunger
- `STA-13` Sleep / Max Sleep

## Element Affinity

- `STA-14` Five elements: Fire, Water, Earth, Metal, Wood

## Social

Affinity, Humiliation and Karma are described in [[Features/Relationships]].

# Progression

Progression happens in several ways across cultivation, skills, attributes and character levels.

## Progression Flow

- `PRG-1` Actions that use skills grant skill exp
- `PRG-2` Skills improve by using them, and when a skill levels up its related attribute gains exp
- `PRG-3` Eating food also grants attribute exp (see [[Features/Objects#Items]])
- `PRG-4` When an attribute levels up, the character gains character exp towards their level
- `PRG-5` A higher cultivation level permanently raises base stat potential, which makes attributes level up faster (see [[Features/Cultivation]])
- `PRG-6` Potential is a multiplier on levelling speed (usual level-up exp × potential / 100, where 100 is normal)

## Trait Points

- `PRG-7` Levelling up awards +1 trait point
- `PRG-8` Characters at level 1 start with 1 trait point
- `PRG-9` NPCs who spawn at higher levels start with trait points according to their level
- `PRG-10` Trait points let players customise their character, and NPCs with less role overlap (inspired by Elin's feat system, but working consistently for both players and NPCs)

# Skills

- `SKL-1` Skills improve by using them
- `SKL-2` Each skill has an associated attribute. Raising the level of a skill grants that attribute some exp
- `SKL-3` Players can use any skill; skills are never locked behind NPCs

## Production

- `SKL-4` Production skills raise item quality at production stations and unlock recipes. They are Crafting, Carpentry, Stonework, Blacksmithing and Cooking
- `SKL-5` Production skills affect the quality of items an NPC crafts when the player assigns them to the production queue in a settlement
- `SKL-6` NPCs in settlements can automatically use any recipe the player already has

## Collection

- `SKL-7` Collection skills are Foraging, Chopping, Mining and Digging (how NPCs might use them is in [[Features/NPC AI#Work]])
- `SKL-8` NPCs in an exploration team can leave the player's settlement as a group, enter maps, and collect resources
- `SKL-9` They don't actually walk to the resources and collect them, but every day spent exploring feeds them skill exp
- `SKL-10` Skill exp also improves the quality and quantity of the items they bring back
- `SKL-11` The player can assign which collection skill an NPC uses

## Combat

- `SKL-12` Wielding style skills are Two-handed, Dual wield and Shield. They apply to whatever weapon is held, so dual wielding two swords uses Dual wield
- `SKL-13` Magic skills are Casting (magic spells) and Mystical Arts (cultivation techniques). They add to the damage of spells and mystical arts. Magic depends only on these skills and the stats, never on the weapons held
- `SKL-14` Weapon skills are tied to a weapon type. For now the only ranged weapon skill is Bow, used with the ranged slot (see [[Features/Objects#Equipment]])
- `SKL-15` Every melee weapon type (Sword, Mace, Spear) has its own weapon skill, which is used together with the wielding style skill
- `SKL-16` An action only trains the skills it actually uses (a melee hit trains the weapon skill and wielding style skill, a spell trains only Casting)

# Traits

- `TRT-1` Traits that give fixed stat bonuses
- `TRT-2` Traits with unique effects

# Status Effects

- `STE-1` Low priority
- `STE-2` Breakthrough failure inflicts severe negative status effects lasting several in-game days (see [[Features/Cultivation#Failure Penalties]])

# Appearance

- `APP-1` Humanoid sprites always face forward (no directional sprites)
- `APP-2` Non-humanoid sprites face left or right
- `APP-3` Sprite parts map to portrait parts, so the portrait always matches the sprite (long blue hair on the sprite gives long blue hair on the portrait)
- `APP-4` All portraits share the same base proportions, such as face shape
- `APP-5` Unique NPCs wear a unique accessory on both their sprite and portrait

# Species

A species decides equipment slots, starting skills, starting stats and appearance options.

## Species Groups

- `SPC-1` Species groups: Humanoid (Human, Elf, Dwarf), Animal, Bird, Insect, Arachnid

## Species Properties

- `SPC-2` Species set base stats - [Implemented]
- `SPC-3` Species set armour slots: head, body, legs, feet - [Implemented]
- `SPC-4` Each species group has its own equipment slots
- `SPC-5` Species give starting skills
- `SPC-6` Species decide appearance options

# Class

A class decides starting stats, skills and traits.

- `CLS-1` Classes modify starting stats - [Implemented]
- `CLS-2` Classes give starting skills
- `CLS-3` Classes give starting traits
- `CLS-4` Available classes: Farmer
