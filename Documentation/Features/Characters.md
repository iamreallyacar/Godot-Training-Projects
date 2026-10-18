> How this is built: [[Implementation/Characters]]

# Character Basics

## Player & NPC

- Players are Characters controlled by a player
- NPCs are Characters controlled by an npc
- Each Character has a species and class
- Stats are the species' base stats plus the class's modifiers
- Players and NPCs share the same progression system
- NPCs get some other advantage, so recruiting allies is worthwhile

- Can a player ever take direct control of an NPC (for example a party member), or are NPCs always controlled by AI?
	- Being able to control another character like say with a possession spell seems like a fun mechanic but realistically it's definitely not a priority. However, if a player recruits an npc as a party member, the npc will change their behaviour to follow the player around and not wander off. That doesn't count as take direct control though but more of changing behaviour
- Does a player control only one character, or can they control a whole party?
	- Players only control their own character but they can definitely bring a party along, party members will still act automatically though, but follow the player around
- What does "progression" cover: levels, exp, trait points, cultivation, skills, or all of them?
	- Progression can happen in many ways, cultivation level should improve base stat potential permanently which makes levelling up attributes faster, characters can gain exp by performing actions and levelling up should give some trait points but I haven't decided what trait points should be used for yet, skills improve just by using them, attributes levels up by using skills that has related attribute or by eating food with related attribute
- What advantage do NPCs get over players? Faster growth, higher potential, unique abilities, free labour, something else?
	- Since NPC doesn't have the free will and intelligence like the player to actively move throughout the map, collect resources, and strategize, they aren't very useful on their own. I want NPCs to have some form of advantage to incentize players to recruit them. I want to give the player the freedom to use any skill they want so keeping skills locked behind npcs is a no go. Perhaps every npc can spawn with an attribute that gives the whole team a buff when recruited as a party member, like a +10% defence. NPCs should also not have any penalty for dying because it'll be really annoying for the player since they can't control their NPCs fully
- What happens when a player character is defeated? Permanent death, respawn, losing items, being captured?
	- I want to make death something that's easy to recover from but also not so lenient that the players just don't try to avoid it. Losing an items would be very luck base and unfair, e.g. some player losing a stack of block vs losing their main weapon. I want to make it so death gives a +1 humiliation as a start. Every time the player dies, the penalty increases so slightly. The maximum should be -5 of a random stat point (one of those that are the easier ones to increase). So that dying isn't worth it but not so punishing that the players will drop the game.
- NPC death and respawning is described in [[Features/NPC AI#NPC Types]]. What about the player's slaves, pets and party members when they die?
	- Party members, slaves, and pet are automatically considered as part of one of the player's settlements npc, whichever the user currently sets as their home. So all of them will respawn after a week if they die, or they should be able to immediately respawn in some way like visiting some sort of healer in a town

# Teams

- Teams: Player, Friendly, Neutral, Hostile
- Hostiles are enemies of Players and Friendlies; Neutrals are nobody's enemy
- A character can't share a tile with an enemy, and Hostiles can't share tiles with each other
- Name colours: allies green, enemies red, neutrals white

- Can a character change teams? For example a recruited NPC, a tamed monster, or a slave.
	- Currently, there is no plan to allow players to attack their own team member. However, attacking a neutral enemy should make it hostile. In the future, maybe if the user attacks a friendly npc, maybe they'll get angry and surrounding npcs will temporarily become hostile until the player dies or exits the map and long enough pass (maybe this is something that will reset at the start of the week together with some other mechanics)
- Is a party member on the Player team or the Friendly team? Does it matter?
	- Party members will be on the friendly team. It doesn't matter all that much because they have the same relationship with each other. I categorized them like that for organisation purposes.
- Do Friendly characters fight Hostiles on their own, even when the player isn't involved?
- Do Neutrals fight back when attacked? Do they become Hostile, and what does that do to karma?
- Can the player attack Friendlies and Neutrals? What are the consequences?
- Can Player and Friendly characters always share a tile, even when one is standing still? Why did you want that?
- Can two Players hurt each other (friendly fire, PvP)?

# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat

- HP / Max HP / Max HP Potential
- Qi / Max Qi / Max Qi Potential
- Atk / Atk Potential: physical damage
- Def / Def Potential: physical defence
- Acc: accuracy
- Eva: evasion
- Mag: magic damage
- Mdf: magic defence
- Spd: how often the character acts (see [[Features/World#Turn System|Turn System]])

- What does "Potential" mean? Is it the maximum a stat can reach, and how does the current value grow towards it?
- Why do only some stats have Potential (Max HP, Max Qi, Atk, Def) and others don't?
- What is the damage formula in plain words: attack minus defence, a percentage reduction, something else?
- How does hit chance work: Acc against Eva as a percentage? Is there a guaranteed minimum or maximum chance?
- Are there critical hits? If so, which stat controls them?
- What is Qi spent on: spells, martial techniques, cultivation, all three?
- How do Qi and Mag relate? Is Mag the strength of a spell and Qi the fuel for it?
- Magic and cultivation may share Qi or use a separate mana resource (see [[Features/Cultivation#Magic and Cultivation]]). Which do you lean towards?
- Is there a stat for range or reach, or is range decided by the weapon?
- How does Spd scale: what are typical values for a weak NPC, an average player and a late-game cultivator? Is there a cap?

## Survival

- Stamina / Max Stamina
- Hunger / Max Hunger
- Sleep / Max Sleep

- What is stamina spent on: walking, fighting, working in the settlement, all of them? How does it recover?
- What happens when hunger or sleep reaches the bad end: damage, penalties, death?
- Do NPCs and livestock also need food and sleep? Do residents sleep in beds?
- How do hunger and sleep relate to the world clock? How fast do they drain per hour?
- Can the player skip time by sleeping or waiting? How?
- Do cultivators need less food and sleep as they rise in tier?

## Progression

- Cultivation, gained by reading manuals (see [[Features/Cultivation]])
- Exp
- Level
- Trait points

- Do levels exist alongside cultivation tiers, or does cultivation replace levels? How do the two relate?
- How do stats grow: level-up points, use-based training like Elin, cultivation only, or a mix?
- What do you earn exp from: fighting, skills, quests, all of them?
- How are trait points earned and what are they spent on? Is this the Elin feat system?
- Is there a level cap?

## Element Affinity

- Fire
- Water
- Earth
- Metal
- Wood

- What does element affinity do outside of cultivation? Element damage, resistances, crafting bonuses?
- Does the classic cycle (water feeds wood, wood feeds fire, and so on) matter, or are the five elements independent?
- Is affinity a number that grows, or a fixed talent a character is born with?
- Can a character have more than one affinity? Can it be raised for any element?
- Do enemies and items also have elements?

## Social

Affinity, Humiliation and Karma are described in [[Features/Relationships]].

# Skills

- Skills should have an associated attribute. Raising level of skill should grant attribute some exp

- By "attribute", do you mean the stats above? Which stat belongs to which skill?
- How are skills levelled: use only, books, teachers? Is there a level cap?
- Can a character know every skill, or are they limited by species, class or traits?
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
- What do item quality levels look like: tiers with names, a number, stars?
- How are recipes learned: by skill level, from books, from NPCs, by experimenting?
- "Any recipe the user already has": does this mean the player must personally learn a recipe before NPCs can use it?
- Can an NPC's skill be higher than the player's? What stops the player from just hiring better crafters?
- Is crafting instant, or does it take game time? Is there a minigame for any of them?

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
- Does the player collect by walking to a resource and clicking it? What does that cost in turns?
- Do the resources (trees, ore, bushes) grow back? How quickly?
- Do tools like axes and pickaxes gate these skills, or only speed them up? (see [[Features/Objects#Tools]])
- How long is an exploration trip, and does the player see anything of it, or only the results when the team returns?
- Can exploration teams fail, get hurt or die?
- Which maps can a team explore? Does danger or type of the map change what they bring back?

## Combat

- Two-handed
- Dual wield
- Shield

- Where are the weapon skills such as sword, bow, staff, unarmed? Are two-handed, dual wield and shield the only combat skills?
- How do these skills relate to the attack preference (melee, ranged, spell)? (see [[Features/Controls#Combat]])

# Traits

- Traits that give fixed stat bonuses
- Traits with unique effects

- Where do traits come from: species, class, creation, trait points, events?
- Are there negative traits? Can a trait be lost or swapped?
- How many traits can one character have?
- Can you give three or four example traits for each of the two kinds?

# Status Effects

- Low priority. No effects decided yet.

- Which effects do you imagine: poison, burning, buffs from food, injuries, qi deviation from failed breakthroughs?

# Appearance

- Humanoid sprites always face forward (no directional sprites)
- Non-humanoid sprites face left or right
- Sprite parts map to portrait parts, so the portrait always matches the sprite (long blue hair on the sprite gives long blue hair on the portrait)
- All portraits share the same base proportions, such as face shape
- Unique NPCs wear a unique accessory on both their sprite and portrait

- Which parts are customisable: hair style, hair colour, skin tone, clothes, accessories, anything else?
- Does equipped gear show on the sprite? On the portrait?
- Where are portraits shown: character creation, dialogue, the character sheet, tooltips?
- Does the portrait change with injuries, humiliation or emotion?
- How do non-humanoid species (animals, birds, insects) get portraits? The same rule?
- If gender is chosen at creation, does it change anything besides appearance and dialogue?
- Do characters age visibly?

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

- Which equipment slots does each species group get?
- Which species can the player pick at creation? Only humanoids, or anything?
- If a player plays a bird or an insect, how do they build, craft and carry things?
- Do species have special abilities (flight, climbing, poison) or only stat differences?
- Do species affect lifespan, diet or cultivation?
- Can hybrids exist? The offspring rules say the child is one of the parents' races. Is that final?
- What is the difference between the species groups Animal, Bird, Insect and Arachnid in gameplay terms, besides the sprite?

# Class

A class decides starting stats, skills and traits.

- Classes modify starting stats
- Farmer
- Classes give starting skills
- Classes give starting traits

- Does a class matter after the start, or is it only a starting package?
- Can a character change class later?
- Do NPCs have classes, and do they affect what jobs they are good at?
- What other classes do you imagine besides Farmer?
- Is there overlap between class, traits and skills that should be cleaned up?
