# Character Basics

Players and NPCs are both characters. The only difference is whether someone controls them.

- [x] Players and NPCs use the same character scene
- [x] Each character has a species and a class
- [x] Stats are the species' base stats plus the class's modifiers
- [ ] Players and NPCs share the same progression system
- [ ] NPCs get some other advantage, so recruiting allies is worthwhile

# Teams

- [x] Teams: Player, Friendly, Neutral, Hostile
- [x] Hostiles are enemies of Players and Friendlies; Neutrals are nobody's enemy
- [x] A character can't share a tile with an enemy, and Hostiles can't share tiles with each other
- [ ] Name colours: allies green, enemies red, neutrals white

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat

- [ ] HP / Max HP / Max HP Potential
- [ ] Qi / Max Qi / Max Qi Potential
- [ ] Atk / Atk Potential: physical damage
- [ ] Def / Def Potential: physical defence
- [ ] Acc: accuracy
- [ ] Eva: evasion
- [ ] Mag: magic damage
- [ ] Mdf: magic defence
- [x] Spd: how fast the character gains energy (see [[World#Turn System]])
- Max HP already exists in the species and class data but isn't used yet.

## Survival

- [ ] Stamina / Max Stamina
- [ ] Hunger / Max Hunger
- [ ] Sleep / Max Sleep

## Progression

- [ ] Cultivation, gained by reading manuals (see [[Cultivation]])
- [ ] Exp
- [ ] Level
- [ ] Trait points

## Element Affinity

- [ ] Fire
- [ ] Water
- [ ] Earth
- [ ] Metal
- [ ] Wood

## Social

Affinity, Humiliation and Karma are described in [[Relationships]].

# Skills

- Skills should have an associated attribute. Raising level of skill should grant attribute some exp

## Production

For players, production skills raise item quality at production stations and unlock recipes.

- [ ] Crafting
- [ ] Carpentry
- [ ] Stonework
- [ ] Blacksmithing
- [ ] Cooking

- Production skills affect the quality of items NPC crafts when player assigns them to production queue in settlement
- NPC in settlements can automatically use any recipe the user already has

## Collection

- [ ] Foraging
- [ ] Chopping
- [ ] Mining
- [ ] Digging

- How NPCs might use these is in [[NPC AI#Work]].
- NPCs part of exploration team can exit the players settlement in a group, enter maps, and collect resource.
- They don't actually walk to the resource and get them but every day they spend doing exploration should feed them skill exp.
- Skill exp should also improve the quality and quantity of items they bring back
- NPC can be assigned which type of collection skill to use

## Combat

- [ ] Two-handed
- [ ] Dual wield
- [ ] Shield

# Traits

- [ ] Traits that give fixed stat bonuses
- [ ] Traits with unique effects

# Status Effects

- Low priority. No effects decided yet.

# Appearance

- [x] Temporary character sprite
- [ ] Humanoid sprites always face forward (no directional sprites)
- [ ] Non-humanoid sprites face left or right
- [ ] Sprite parts map to portrait parts, so the portrait always matches the sprite (long blue hair on the sprite gives long blue hair on the portrait)
- [ ] All portraits share the same base proportions, such as face shape
- [ ] Unique NPCs wear a unique accessory on both their sprite and portrait

# Species

A species decides equipment slots, starting skills, starting stats and appearance options.

- [x] Species set base stats (placeholder species only)
- [x] Species set armour slots: head, body, legs, feet (placeholder species only)
- [ ] Humanoid
	- [ ] Human
	- [ ] Elf
	- [ ] Dwarf
- [ ] Animal
- [ ] Bird
- [ ] Insect
- [ ] Arachnid
- [ ] Each species group has its own equipment slots
- [ ] Species give starting skills
- [ ] Species decide appearance options
- Which equipment slots does each species group get?

# Class

A class decides starting stats, skills and traits.

- [x] Classes modify starting stats (placeholder class only)
- [ ] Farmer
- [ ] Classes give starting skills
- [ ] Classes give starting traits
