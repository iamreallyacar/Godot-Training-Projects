> How this is built: [[Implementation/Characters]]

# Character Basics

## Player & NPC

### Character Control

- Players are Characters controlled by a player
- NPCs are Characters controlled by an npc
- Each Character has a species and class
- Stats are the species' base stats plus the class's modifiers
- Players and NPCs share the same progression system (see [[#Progression]])
- A player only controls their own character, never an NPC (possession spells or direct control are not a priority)
- A player can bring a party along. A recruited NPC changes its behaviour to follow the player instead of wandering off, but still acts automatically

### NPC Advantages and Growth

- NPCs on their own aren't very useful: they lack the free will and intelligence to roam the map, collect resources and strategise, so they need an advantage that makes recruiting them worthwhile
- Skills are never locked behind NPCs; the player can use any skill they want
- Idea: every NPC spawns with a trait that buffs the whole team while it is a party member, such as +10% defence
- Players can choose to stack team buffs from recruited NPCs or bring strong combat NPCs; team buffs encourage bringing companions in general, while solo play will also have an advantage in the future
- NPCs not with the player (such as exploration teams and residents) work autonomously, gain skill exp, and eat food, allowing them to gain attribute exp and level up on their own
- NPCs suffer no penalty for dying, because the player can't fully control them

## Death

Death should be easy to recover from, but not so lenient that players stop trying to avoid it.

### Player Defeat

- Defeated players wake up immediately at their home settlement (each playthrough begins with one fixed home settlement, see [[Features/Settlement#Claiming a Settlement]]), ending the fight and returning all party members with them
- Defeat in challenge duels against friendly town adventurers does not count as a true death and carries no death penalties (see [[Features/Relationships#Humiliation]])
- A defeated player never loses items, because that is luck-based and unfair (a stack of blocks versus a main weapon)
- Death in the first 90 days has no penalties, providing an experiment period for players who are just starting out
- Dying gives +1 humiliation to start with, and the penalty grows slightly with every further death (this uses the same humiliation meter from [[Features/Relationships#Humiliation]])
- The penalty is at most -5 on one random stat point, picked from the easier-to-increase stats
- The stat penalty permanently reduces the attribute's current level (stats in general are easy to increase with food)

### Companion Defeat

- Party members, slaves and pets count as NPCs of the settlement the player has set as home (see [[Features/Settlement#Home Settlement]])
- When they die they respawn 7 days after death (on an independent timer from the weekly reset), or immediately when the player visits a healer in a town (see [[Features/NPC AI#NPC Types]])

# Teams

- Teams: Player, Friendly, Neutral, Hostile
- Hostiles are enemies of Players and Friendlies; Neutrals are nobody's enemy
- A character can't share a tile with an enemy, and Hostiles can't share tiles with each other
- Player and Friendly characters can share a tile for quality of life, allowing players to walk through characters within their base without bumping, avoid party members blocking corridors, and support multiplayer smoothly
- Name colours: allies green, enemies red, neutrals white
- Party members are on the Friendly team. This is only for organisation, as they relate to the player the same way as the Player team
- Pets, slaves, and the player's master are all on the Friendly team
- Friendlies automatically fight Hostiles even if the player does not initiate the combat
- There is no plan to let players attack their own team members
- Attacking a Neutral makes it Hostile
- Future idea: attacking a Friendly NPC angers the NPCs around it, who turn Hostile temporarily. It lasts until the player dies, or leaves the map and enough time passes (it may reset at the start of the week together with other mechanics, see [[Features/World#Weekly Cycle]])

- Does attacking a Neutral cost karma? Does it matter whether the Neutral is an animal or a person?

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat

- HP / Max HP / Max HP Potential
- SP (Spirit) / Max SP / Max SP Potential
- Atk / Atk Potential: physical damage
- Def / Def Potential: physical defence
- Acc: accuracy
- Eva: evasion
- Mys: mystic damage (strength for spells and mystical arts)
- Res: resistance (defence against spells and mystical arts)
- Spd: how often the character acts (see [[Features/World#Turn System|Turn System]])

- Potential: cultivation permanently raises it, and acts as a multiplier on levelling speed (usual level up exp × potential / 100, where 100 is normal)
- SP is the fuel resource to cast spells and mystical arts, and is consumed during breakthroughs (cultivation itself does not consume SP)
- Mys is the strength and damage of spells and mystical arts

- Should Mys, Acc, Eva, Res and Spd have Potential too?
- What is the damage formula in plain words: attack minus defence, a percentage reduction, something else?
- How does hit chance work: Acc against Eva as a percentage, with a guaranteed minimum or maximum? Are there critical hits, and which stat controls them?

## Survival

- Stamina / Max Stamina
- Hunger / Max Hunger
- Sleep / Max Sleep

- What is stamina spent on: walking, fighting, working in the settlement, all of them? How does it recover?
- What happens when hunger or sleep reaches the bad end: damage, penalties, death?
- Do you want survival to be a constant chore or a light pressure that mostly matters in the field?

## Progression

Progression happens in several ways across cultivation, skills, attributes and character levels:

### Progression Flow

- Actions that use skills grant skill exp
- Skills improve by using them, and when a skill levels up its related attribute gains exp
- Eating food also grants attribute exp (see [[Features/Objects]])
- When an attribute levels up, the character gains character exp towards their level
- A higher cultivation level permanently raises base stat potential, which makes attributes level up faster (see [[Features/Cultivation]])
- Potential is a multiplier to levelling speed (usual level up exp × potential / 100, where 100 is normal)

### Trait Points

- Levelling up awards +1 trait point
- Characters at level 1 start with 1 trait point
- NPCs who spawn at higher levels start with trait points according to their level
- Trait points are used to empower players to customize their character and NPC characters with less role overlap (inspired by Elin's feat system, but working consistently for both players and NPCs)

- What can trait points buy: traits, stat points, skill slots, or something else?
- What stops a player from walking in circles or hitting a training dummy forever to farm skill exp?
- If stats grow by use and cultivation, what does character Level do beyond handing out trait points? Is there a level cap?
- Does stat levelling slow down as a stat gets higher? Where is the cap, if there is one?

## Element Affinity

- Fire
- Water
- Earth
- Metal
- Wood

- What does element affinity do outside cultivation: element damage, resistances, crafting bonuses?
- Does the classic cycle (water feeds wood, wood feeds fire, and so on) matter, or are the five elements independent?
- Do enemies and items also have elements?

## Social

Affinity, Humiliation and Karma are described in [[Features/Relationships]].

# Skills

- Skills improve by using them
- Skills should have an associated attribute. Raising level of skill should grant attribute some exp
- Players can use any skill

- Which stat does each skill train (for example Mining to Atk)? Does a skill grant attribute exp on every use, or only when the skill levels up?
- Is there a skill level cap, and how fast does levelling slow down?
- Are there skills missing from the lists below, such as farming, fishing, swimming, magic or cultivation techniques?

## Production

For players, production skills raise item quality at production stations and unlock recipes.

- Crafting
- Carpentry
- Stonework
- Blacksmithing
- Cooking

- Production skills affect the quality of items NPC crafts when player assigns them to production queue in settlement
- NPC in settlements can automatically use any recipe the user already has

- What does the generic Crafting skill make that the others don't?
- What do item quality levels look like: tiers with names, a number, stars? What decides quality: skill, station, materials?
- How are recipes learned: by skill level, from books, from NPCs, by experimenting?
- Can an NPC's skill be higher than the player's? What stops the player from just hiring better crafters?

## Collection

- Foraging
- Chopping
- Mining
- Digging

- How NPCs might use these is in [[Features/NPC AI#Work]].
- NPCs part of exploration team can exit the players settlement in a group, enter maps, and collect resource.
- They don't actually walk to the resource and get them but every day they spend doing exploration should feed them skill exp.
- Skill exp should also improve the quality and quantity of items they bring back
- NPC can be assigned which type of collection skill to use

- What is the difference between Mining and Digging? Is digging for dirt, sand and clay?
- Do the resources (trees, ore, bushes) grow back? How quickly?

## Combat

- Two-handed
- Dual wield
- Shield
- Casting (magic spells)
- Mystical Arts (cultivation techniques)

- Where are the weapon skills such as sword, bow, staff, unarmed?
- How do these skills relate to the attack preference (melee, ranged, adaptive, spell, mystical arts)? (see [[Features/Controls#Combat]])

# Traits

- Traits that give fixed stat bonuses
- Traits with unique effects
- NPCs can spawn with a trait that buffs the whole team while they are party members

- Where do traits come from: trait points, species, class, creation, events?
- Can you give three or four example traits for each of the kinds above?
- Are there negative traits? Is there a limit on how many a character can have, and can a trait be lost or swapped?

# Status Effects

- Low priority.
- Breakthrough failure inflicts severe negative status effects lasting several in-game days (see [[Features/Cultivation#Failure Penalties]])

- Which combat effects do you imagine: poison, burning, buffs from food, injuries?

# Appearance

- Humanoid sprites always face forward (no directional sprites)
- Non-humanoid sprites face left or right
- Sprite parts map to portrait parts, so the portrait always matches the sprite (long blue hair on the sprite gives long blue hair on the portrait)
- All portraits share the same base proportions, such as face shape
- Unique NPCs wear a unique accessory on both their sprite and portrait

- Does equipped gear show on the sprite? On the portrait? (This decides how much art every armour piece needs.)
- How do non-humanoid species (animals, birds, insects) get portraits? The same rule?
- Where are portraits shown: character creation, dialogue, the character sheet, tooltips?

# Species

A species decides equipment slots, starting skills, starting stats and appearance options.

## Species Groups

- Humanoid
	- Human
	- Elf
	- Dwarf
- Animal
- Bird
- Insect
- Arachnid

## Species Properties

- Species set base stats
- Species set armour slots: head, body, legs, feet
- Each species group has its own equipment slots
- Species give starting skills
- Species decide appearance options

- Which species can the player pick at creation? Only humanoids, or anything?
- If a player plays a bird or an insect, how do they build, craft and carry things? Since skills are never locked, do they use tools at all?
- Do species have special abilities (flight, climbing, poison, lifespan, diet) or only stat differences?
- Which equipment slots does each species group get, and what is the gameplay difference between Animal, Bird, Insect and Arachnid besides the sprite?
- Can hybrids exist? The offspring rules say the child is one of the parents' races. Is that final?

# Class

A class decides starting stats, skills and traits.

- Classes modify starting stats
- Farmer
- Classes give starting skills
- Classes give starting traits

- Does a class matter after the start, or is it only a starting package? Can a character change class later?
- What other classes do you imagine besides Farmer? Do NPCs have classes, and do they decide which jobs they are good at?
- Is there overlap between class, traits and skills that should be cleaned up?
