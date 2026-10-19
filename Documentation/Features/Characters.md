> How this is built: [[Implementation/Characters]]

# Character Basics

## Player & NPC

- Players are Characters controlled by a player
- NPCs are Characters controlled by an npc
- Each Character has a species and class
- Stats are the species' base stats plus the class's modifiers
- Players and NPCs share the same progression system (see [[#Progression]])
- A player only controls their own character, never an NPC
	- Taking over another character, for example with a possession spell, would be fun but is not a priority
- A player can bring a party along. A recruited NPC changes its behaviour to follow the player instead of wandering off, but still acts automatically
- NPCs on their own aren't very useful: they lack the free will and intelligence to roam the map, collect resources and strategise, so they need an advantage that makes recruiting them worthwhile
- Skills are never locked behind NPCs; the player can use any skill they want
- Idea: every NPC spawns with a trait that buffs the whole team while it is a party member, such as +10% defence
- NPCs suffer no penalty for dying, because the player can't fully control them

- Do NPCs gain exp and levels while the player isn't with them (residents working, exploration teams), or only while in the party?
	- Since the process of levelling up has to be the same for NPC and player, levelling up only happens when characters gain attribute exp (which can also happen when getting skill exp). Generally the chances of player levelling up is much higher because they actively do more things. Exploration teams and residents work autonomously and allow them to get skill exp which gives trait exp and let's them level up autonomously. NPC not with the player may also eat food and gain attribute exp, which will help them level up. I am tempted to make it so Npc's growth rate (base skill potential and base attribute potential) is just higher but that feels very artificial. Another reason why I want to make npc grow faster is also because I feel like in a lot of games players are encouraged to abandoned NPC they recruited for a long time for better new ones and I think there should be some merits to keeping NPCs you already had (although I don't want to make it so getting new npcs are pointless)
- If the team-buff trait is the NPC's advantage, what happens to an NPC who is also strong in combat? Is the buff reason enough to bring a weak NPC along?
	- I don't want to force the player into playing one way or another, I guess it's up to them to either stack a bunch of team buffs or bring outright hard hitting npcs. Team buffs are a way to encourage bringing NPCs in general. I intend to make some form of advantage for going solo too but I want to encourage bringing NPCs in general. I already discussed about adjusting NPC growth rate otherwise bringing NPCs along when you are strong will feel like carrying bagagges you have to protect just for the team buff

## Death

Death should be easy to recover from, but not so lenient that players stop trying to avoid it.

- A defeated player never loses items, because that is luck-based and unfair (a stack of blocks versus a main weapon)
- Dying gives +1 humiliation to start with, and the penalty grows slightly with every further death
- The penalty is at most -5 on one random stat point, picked from the easier-to-increase stats
- Party members, slaves and pets count as NPCs of the settlement the player has set as home (see [[Features/Settlement#Home Settlement]]). When they die they respawn after a week, or immediately when the player visits a healer in a town (see [[Features/NPC AI#NPC Types]])

- Is this the same humiliation as in [[Features/Relationships#Humiliation]] (0 to 100, drops 1 per week), or a separate death counter? Does the stat penalty fade over time or last for good?
	- Stats in general should be easy to increase with food so the stat decrease can be permanent.
	- Also make it so that death in the first 90 days has no penalties as an experiment period for players who are just starting out so they don't feel too scared to go outside.
	- Yes it's the same humiliation
- Where does a defeated player wake up: the home settlement, the nearest healer, where they fell? Does the fight carry on without them?
	- Defeated players wake up immediately at the settlement they set as their home. When a player is defeated the fight ends and all the party members they bring with them gets sent to them as well.
- Does the penalty hit the stat's current level, its potential, or a temporary modifier?
	- The attribute's current level

# Teams

- Teams: Player, Friendly, Neutral, Hostile
- Hostiles are enemies of Players and Friendlies; Neutrals are nobody's enemy
- A character can't share a tile with an enemy, and Hostiles can't share tiles with each other
- Name colours: allies green, enemies red, neutrals white
- Party members are on the Friendly team. This is only for organisation, as they relate to the player the same way as the Player team
- There is no plan to let players attack their own team members
- Attacking a Neutral makes it Hostile
- Future idea: attacking a Friendly NPC angers the NPCs around it, who turn Hostile temporarily. It lasts until the player dies, or leaves the map and enough time passes (it may reset at the start of the week together with other mechanics, see [[Features/World#Weekly Cycle]])

- Does attacking a Neutral cost karma? Does it matter whether the Neutral is an animal or a person?
- Do Friendlies fight Hostiles on their own when the player isn't involved? Would you want to watch NPC-versus-monster fights in the world?
	- Friendlies should automatically fight hostile even if the player doesn't initiate the fight
- Which team are pets and slaves on, and which team is the player on while enslaved?
	- Pets, slave, and the player's master will all be on the friendly team
- Player and Friendly characters can share a tile. Is that so a party of 8 can't block the player in a corridor?
	- It's qol so players don't have to keep bumping into everyone within their base and can walk through everyone, also to handle multiplayer.

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat

- HP / Max HP / Max HP Potential
- SP (Spirit) / Max SP / Max SP Potential
- Atk / Atk Potential: physical damage
- Def / Def Potential: physical defence
- Acc: accuracy
- Eva: evasion
- Mys: mystic damage (spells and mystical arts)
- Res: resistance (defence against spells and mystical arts)
- Spd: how often the character acts (see [[Features/World#Turn System|Turn System]])

- Potential: cultivation permanently raises it, and a higher potential makes that attribute level up faster

- Is Potential a ceiling the stat grows towards, or a speed multiplier on levelling? Should Mys, Acc, Eva, Res and Spd have one too?
	- Potential should be a multiplier to levelling speed. Something like the usual level up exp × potential/100. So 100 potential is the normal.
- What is the damage formula in plain words: attack minus defence, a percentage reduction, something else?
- How does hit chance work: Acc against Eva as a percentage, with a guaranteed minimum or maximum? Are there critical hits, and which stat controls them?
- What is SP (Spirit) spent on: spells, martial techniques, cultivation, all three?
	- SP should be spent on spells and mystical arts. Cultivation shouldn't consume SP for now, I don't have an idea for that. However, breakthrough should consume SP.
- How do SP (Spirit) and Mys relate: is Mys the strength of a spell or mystical art and SP the fuel for it?
	- SP is the resource to cast spells and mystical arts, Mys is the strength for spells and mystical arts
## Survival

- Stamina / Max Stamina
- Hunger / Max Hunger
- Sleep / Max Sleep

- What is stamina spent on: walking, fighting, working in the settlement, all of them? How does it recover?
- What happens when hunger or sleep reaches the bad end: damage, penalties, death?
- Do you want survival to be a constant chore or a light pressure that mostly matters in the field?

## Progression

- Cultivation, gained by reading manuals (see [[Features/Cultivation]])
- Exp
- Level
- Trait points

Progression happens in several ways at once:

- A higher cultivation level permanently raises base stat potential, which makes attributes level up faster
- Characters gain exp by performing actions
- Levelling up gives trait points; what they are used for is not decided yet
- Skills improve by using them
- Attributes level up by using skills that have a related attribute, or by eating food that has a related attribute

- What could trait points buy: traits, stat points, skill slots, something else? Is this the Elin feat system?
	- It is inspired by Elin's feat system but I think Elin feat system making it work different for player and npc is a bit of a flaw I want to solve. I am thinking of a few different approaches. Firstly, maybe throwing the stat away outright, and then making so levels give a permanent stat increase across the board and for npc also gives a multiplier to their team bonus. However, this approach makes it very generic, every npc would be built the same way, and I want to use trait points to empower players to customize their character and their npc character so that characters have less role overlaps. Second option, ... I have decided, levelling up should give +1 trait points, npcs who spawn at high levels would already have trait points according to their level. Characters at level 1 start with 1 trait point. 
- Which actions give exp, and do all of them give the same? What stops a player from walking in circles or hitting a dummy forever?
	- Actions that uses skills give skill exp. When skill levels up, related attributes also gain exp. When player eat food, attributes exp increases too. When attribute levels up, players get exp.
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

- Where are the weapon skills such as sword, bow, staff, unarmed? Are two-handed, dual wield and shield the only combat skills?
- How do these skills relate to the attack preference (melee, ranged, spell)? (see [[Features/Controls#Combat]])

# Traits

- Traits that give fixed stat bonuses
- Traits with unique effects
- NPCs can spawn with a trait that buffs the whole team while they are party members

- Where do traits come from: trait points, species, class, creation, events?
- Can you give three or four example traits for each of the kinds above?
- Are there negative traits? Is there a limit on how many a character can have, and can a trait be lost or swapped?

# Status Effects

- Low priority. No effects decided yet.

- Which effects do you imagine: poison, burning, buffs from food, injuries, SP (spirit) deviation from failed breakthroughs?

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

- Species set base stats
- Species set armour slots: head, body, legs, feet
- Humanoid
	- Human
	- Elf
	- Dwarf
- Animal
- Bird
- Insect
- Arachnid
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
