# Open Questions

Undecided design questions, grouped by category and heading like the `Features/` files. Once answered, write the answer as a tagged statement in the matching `Features/` file and delete the question here. Anything with a sensible default is not asked: it is built with the default, which is noted in the Implementation file.

# Characters

## Teams > Hostility

- Does attacking a Neutral cost karma? Does it matter whether the Neutral is an animal or a person?

## Stats > Combat Stats

- Should Mys, Acc, Eva, Res and Spd have Potential too?
- What is the damage formula in plain words: attack minus defence, a percentage reduction, something else?
- How does hit chance work for physical attacks: Acc against Eva as a percentage, with a guaranteed minimum or maximum? Are there critical hits, and which stat controls them?

## Stats > Survival Stats

- What is stamina spent on: walking, fighting, working in the settlement, all of them? How does it recover?
- What happens when hunger or sleep reaches the bad end: damage, penalties, death?
- Do you want survival to be a constant chore or a light pressure that mostly matters in the field?

## Stats > Element Affinity

- What does element affinity do outside cultivation: element damage, resistances, crafting bonuses?
- Does the classic cycle (water feeds wood, wood feeds fire, and so on) matter, or are the five elements independent?
- Do enemies and items also have elements?

## Progression > Trait Points

- What can trait points buy: traits, stat points, skill slots, or something else?
- What stops a player from walking in circles or hitting a training dummy forever to farm skill exp?
- If stats grow by use and cultivation, what does character Level do beyond handing out trait points? Is there a level cap?
- Does stat levelling slow down as a stat gets higher? Where is the cap, if there is one?

## Skills

- How do these skills relate to the attack preference (melee, ranged, adaptive, spell, mystical arts)? (see [[Features/Controls#Combat]])
- Which stat does each skill train (for example Mining to Atk)? Does a skill grant attribute exp on every use, or only when the skill levels up?
- Is there a skill level cap, and how fast does levelling slow down?
- Are there skills missing from the lists below, such as farming, fishing, swimming, magic or cultivation techniques?

## Skills > Production

- What does the generic Crafting skill make that the others don't?
- What do item quality levels look like: tiers with names, a number, stars? What decides quality: skill, station, materials?
- How are recipes learned: by skill level, from books, from NPCs, by experimenting?
- Can an NPC's skill be higher than the player's? What stops the player from just hiring better crafters?

## Skills > Collection

- What is the difference between Mining and Digging? Is digging for dirt, sand and clay?
- Do the resources (trees, ore, bushes) grow back? How quickly?

## Traits

- Where do traits come from: trait points, species, class, creation, events?
- Can you give three or four example traits for each of the kinds above?
- Are there negative traits? Is there a limit on how many a character can have, and can a trait be lost or swapped?

## Status Effects

- Which combat effects do you imagine: poison, burning, buffs from food, injuries?

## Appearance

- Does equipped gear show on the sprite? On the portrait? (This decides how much art every armour piece needs.)
- How do non-humanoid species (animals, birds, insects) get portraits? The same rule?
- Where are portraits shown: character creation, dialogue, the character sheet, tooltips?

## Species > Species Properties

- Which species can the player pick at creation? Only humanoids, or anything?
- If a player plays a bird or an insect, how do they build, craft and carry things? Since skills are never locked, do they use tools at all?
- Do species have special abilities (flight, climbing, poison, lifespan, diet) or only stat differences?
- Which equipment slots does each species group get, and what is the gameplay difference between Animal, Bird, Insect and Arachnid besides the sprite?
- Can hybrids exist? The offspring rules say the child is one of the parents' races. Is that final?

## Class

- Does a class matter after the start, or is it only a starting package? Can a character change class later?
- What other classes do you imagine besides Farmer? Do NPCs have classes, and do they decide which jobs they are good at?
- Is there overlap between class, traits and skills that should be cleaned up?

# Controls

## Movement > Pathfinding and Movement

- Does the character stop walking automatically when a hostile comes into view?
- Which keyboard shortcuts do you want: WASD, arrow keys, both? Is one key press one tile?
- With only the left mouse button, how are context actions (talk, inspect, use, trade) reached: a default action per target, or a menu after clicking?
- What does clicking an NPC, an enemy, an item or an object do: walk next to it, interact, attack?
- Is the game keyboard and mouse only, or do you want controller or touch support one day?

## Combat

- Does the fight stop when the target dies, or does the character keep going until no enemy is left?
- Can the player take over at any moment for a single manual attack or move? What interrupts auto combat: low HP, a new enemy appearing, the player clicking elsewhere?
- Does auto combat have safety options, such as flee below X% HP or drink a potion automatically?
- Where are the preferences set: one global setting, per character, per fight? Do party members use their own, and can the player give them orders such as focus fire or hold position?
- For the Spell preference, which spell is cast: is there a spell list or a priority order the player sets?

# Cultivation

- How central is cultivation compared to base building and combat? Is it the main progression path or one of several?

## Magic and Cultivation

- How do spells and cultivation techniques differ for the player: where are they learned and how are they used? Can a character use both, or do species, classes or tiers limit that?

## Tiers > Tier List

- How many tiers are there in the full game, what are they called after Foundation, and which one is the end of a normal playthrough?
- Is each tier split into smaller stages, such as early, middle and late?
- Do NPCs and enemies have tiers too? Are most NPCs Mortal?

## Tiers > Tier Bonuses

- Is a tier a small step or a big jump, for example roughly doubling potential? Is there a Speed cap?
- Does a tier unlock anything else: Max SP (spirit), lower hunger and sleep needs, abilities, a higher level cap, new equipment or new areas?

## Breakthrough > Failure Penalties

- Is Feng Shui a property of a tile, a room, a whole map, or a building? Can the player improve it with objects or layout, so it becomes a base-building goal?
- Where does a location's SP (spirit) and element density come from: fixed per map type, random per map, built by the player? Does a breakthrough use it up, and does it recover?
- Is "cultivation" a single number per tier that resets, or does it keep accumulating?

## Manuals

- Where do manuals come from: shops, dungeons, crafting, teachers, written by the player? Do they have rarity?
- Does reading take game time? Can a manual be read more than once?
- If every manual gives the same cultivation, what makes the choice interesting besides affinity? Should manuals also teach techniques?
- What do the stat boosts of a breakthrough manual look like for one example element at one tier?
- Can NPCs, pets and livestock cultivate? Can residents train and read manuals on their own?

# Minigames

- Are minigames optional side content, or required for progress somewhere?
  - Minigames are strictly optional side content restricted to the casino.
  - Playing minigames allows players to earn casino chips.
- Are minigames real-time? How does that fit a turn-based game, and what do other players do while someone plays?
  - Minigames have different types:
    - Plumber matches are turn-based and synchronized with the rest of the world.
    - The copulation Taiko drum game is real-time: in multiplayer, the rest of the world continues moving in real time; in single-player, it does not consume a turn.
- Are there minigames for production skills (crafting, cooking, fishing), or is production instant?

## Arcade

- What hits the plumber (projectiles, enemies, other players), and does the player's Eva directly decide the outcome or is it a pure skill game?
  - The plumber match spawns an enemy; the player takes no damage.
  - Evasion stat is king: only evasion prevents the plumber from being knocked off the player's head.
  - Spells and mystical arts are disabled during plumber matches.
- What is the goal: survive as long as possible, reach a score, beat another player or NPC?
- Where do arcade machines exist (the player's settlement, towns, both), and what do they reward: money, items, affinity, nothing?
  - Arcade machines and the like are all located in the casino and award casino chips.
- Is blackjack still included? Should there be any gambling at all, and what other minigames do you imagine?
- Should NPCs play arcade games with the player, and does it raise affinity?

## Taiko Drum

- What are the controls: mouse clicks, keys, both?
- Where do the songs come from, and how many are needed? Original music?
- Does difficulty depend on stats, the partner, or the species?
- Is the taiko drum used for anything besides offspring?
  - The Taiko drum minigame is used specifically for copulation / offspring.

# Multiplayer

## Joining

- Who is the intended audience: friends over the internet, a local network, or both? Is typing an address enough, or do you want invite codes or a friends list so nobody needs port forwarding?
- Can players join in the middle of anything, such as a fight, a dungeon or a minigame?

## Shared World

- How does sleeping work in multiplayer: does time skip only when everyone sleeps, and what do players who are awake see? (The host sleeping autosaves, see `SAV-5`)
- Do players share a settlement, inventory, money and storage, or does each have their own?
- Main quest progress is shared by all players (see [[Features/Quests#Main Quests]]). Is side quest progress shared too?
- Can players trade items with each other? Is there chat, pings or emotes?
- Is there no PvP at all, or could duels be allowed by choice?
- When a player is defeated, they wake up at their home settlement (see [[Features/Characters#Death]]). What do other players do meanwhile if they were fighting together?
- Does difficulty or enemy strength scale with the number of players?

## Host Controls

- Does opening the pause menu pause the game for everyone, or only for that player?
- If the host leaves, should the world be lost, or should another player be able to take over?
- Can the host kick players or lock the game?

# NPC AI

- Do NPCs follow daily schedules (sleep, eat, work, wander) and have the same needs as players (hunger, sleep, stamina), or only act when given a role?

## NPC Types

- Who or what is the healer: a person, a building, a service? Does it cost money, and does every town have one?
- Where does a respawned NPC appear, and does it keep its stats, affinity and equipment? What happens to its items when it dies?
- Does killing a unique NPC have consequences, such as karma or its friends' affinity?
- Is the replacement for a regular NPC generated at random (species, class, personality), or does it copy the old one?
- Is the Master NPC (who owns a player slave) one of the respawning types?

## Hostile Behaviour

- How do hostiles behave: stand still, patrol, hunt the player when seen? Do they have an aggro range, and do they lose track of the player?
- Do hostiles flee at low HP, call for help, or fight in groups with tactics?
- Do hostile groups exist in the open world, or only in dungeons and quests? Do they ever raid the player's settlement?

## Goals

- What is a goal: something an NPC wants on their own, or something the player assigns? Where do goals come from: personality, class, random?
- What happens when an NPC reaches a goal, and what happens when a goal stays unmet: ask for help, leave, lose affinity?
- Is there an example of a full goal from start to finish, for example a resident who wants a better sword?

## Roles > Livestock

- Can an NPC change roles? Does switching cost time or lose progress?
- How do party members move: follow the leader tile by tile, take turns after the leader? Do eight turns in a row feel too slow, and should they be grouped?
- Which buffs can the spawn trait give (defence, speed, loot, healing)? Do buffs from several party members stack, and is a cap needed?
- Since NPCs never penalise death, what stops the player from using them as disposable shields?
- What passive bonus does each resident job give the settlement (food, wood, ore, stamina, and so on)? Can a resident also work a production station?
- Who does Training train: the player, other NPCs, or both? How?
- Are livestock characters with species like Animal, or objects? How do they differ from pets?

## Work

- How does an NPC choose between different jobs, and what happens when it can't do one (materials missing, stamina empty)?
- Can the player set job priorities, schedules or work areas?

# Objects

## Items

- Which item categories exist besides those below: food, potions, materials, seeds, manuals, quest items?
- Do items have durability or quality? Are there extra containers like bags?
- How is food tied to attributes: one attribute per food? What stops a player from eating non-stop to level a stat (hunger limit, diminishing returns)?
- What do world objects like trees, rocks, ore veins and bushes look like, and where do farm plots, crops, seeds and animal pens fit in?
- Are beds and furniture planned? Sleep is a survival stat, so what do beds do?

## Production Stations

- What does each station make? Could you list a few example recipes per station?
- Do stations have tiers or quality that limit what can be made?
- How big is a station on the grid, and can more than one NPC use it?

## Storage

- How many slots does a chest have? Are there other containers like shelves, barrels or a fridge for food?

## Settlement Management

- What can the board do: assign residents, show statistics, set policies, set the production queue?
- Can there be more than one, and can every player in multiplayer use it?

## Building Parts

- Are there floors, roofs and windows as separate parts? What are the materials?
- Do walls and doors have HP? Can enemies break them, and can doors be locked?

## Tools

- Are tools required for Chopping, Mining and Digging, or do they just make them faster? Do they wear out or have quality?
- Is there a fishing rod, hoe or hammer, and are those in the plan?

## Equipment

- What other ranged weapons are planned?
- How do the species slots (head, body, legs, feet) match necklace, ring, cape and the ranged slot?
- What do equipment pieces give: stats, traits, skills, set bonuses? Do items have rarity, enchantments or random affixes, and do monsters drop loot?
- Do items wear out or break?

## Currency

- Where does money come from: selling, quests, loot, settlement income? Who buys and sells, and what are shops like (merchants, slave traders)?

# Quests

## Main Quests

- What is the story: the premise, the goal, an ending? Is there an ending at all, or is it a sandbox the player can ignore the main quest in forever?
  - The game is an open-ended sandbox; players are free to pursue their own goals and can ignore the main quest and story entirely.
  - The overarching story premise and ending remain undecided and open for future design.
- When progress is shared, what happens to a player who joins later or is far weaker than the others?
  - Shared progression does not enforce artificial catch-up mechanics for late or weaker players.
  - In co-op (similar to joining an existing Minecraft server), players coordinate organically and choose their own roles and pace.
- Is there a prologue or tutorial at the start of a new game?
  - An in-game help menu provides reference documentation explaining basic mechanics.
  - Story quest NPCs introduce core mechanics organically by incorporating them into early quest objectives.
  - Story quests remain optional; there is no mandatory tutorial prologue.
- Does the main quest tie into cultivation tiers, factions or settlement growth?
  - Main quests do not hard-lock or gate cultivation tiers, factions, or settlement progression.
  - Main quests award useful items to incentivize engagement without making them mandatory.

## Side Quests

- Where do side quests come from: a quest board, NPCs, randomly generated? Can they be repeated?
  - Quests are divided into two distinct categories:
    - Story Quests: The main narrative line accompanied by branching side-story quests.
    - Town Quests: Repeatable, randomly generated quests accepted from any settlement (planned for future implementation).
- What are the rewards: money, items, affinity, manuals?
  - Town quest rewards are strictly currency-based.
  - Quests award multiple distinct currencies tied to specific quest types rather than a single centralized currency, preventing economy imbalances and encouraging players to engage with diverse gameplay systems.
  - Specific currency types and denominations remain open for future balance passes.
- Can side quests expire or be failed? What happens when they do?
  - Town quests operate on a countdown timer.
  - Failing or letting a quest expire results in a Karma loss.
  - Quest failure may also penalize Affinity with the posting NPC.
- What other quest types are planned besides extermination: fetch, escort, delivery, crafting orders, hunting a unique NPC?
  - Town quests are initially constrained to two core types:
    - Monster Extermination: Clearing hostile monsters in a generated field.
    - Item Turn-in: Delivering specified item types/materials requested by the quest.
- Is the extermination area its own temporary map? Can the player leave before finishing, and does its danger scale with the player or the quest giver?
  - Exterminations spawn players into a randomly generated field map filled with monsters.
  - Quest difficulty levels are randomly generated and clearly advertised on the settlement board prior to acceptance.
  - Players are permitted to flee by reaching the map boundary and stepping off, but fleeing immediately flags the quest as failed.
- In multiplayer, can only some players take a quest? Do all of them enter the area?
  - Accepted quests are independent from other players and bound to the accepting player's party.
  - Party members follow the player into quest areas.

# Relationships

- Do NPCs have relationships with each other, or only with the player?
- In multiplayer, does each player have their own affinity, karma and humiliation with an NPC, or is it shared?
- How much of this is shown to the player: exact numbers, a descriptive stage, hidden?

## Affinity

- What raises and lowers affinity: gifts, talking, fighting together, quests, time? Does it fade?
- Are there named stages (stranger, friend, close friend, lover), and what does each unlock: recruitment, discounts, mating, managing a pet's items?
- With no limit, what stops a player from farming affinity (diminishing returns)?

## Karma

- What changes karma: killing, stealing, helping, slavery, attacking a Neutral (see [[Features/Characters#Hostility]]), quests?
- What does karma affect: prices, quests, how NPCs treat you, cultivation, hostile spawns? Does it return to zero over time?

## Humiliation

- Whose humiliation is this: the player's, NPCs', or both?
- What happens at high humiliation: lower affinity, submission, becoming a slave? What else adds humiliation?
- A drop of 1 a week means 20 humiliation takes 20 weeks to fade. Is that intended?

## Personality

- What other personalities are planned, and do they also affect job preferences, recruitment or combat behaviour?
- Are they assigned randomly, fixed for unique NPCs, or chosen by the player at creation?
- How is dialogue presented: menus of choices, text lines? Is it unique for unique NPCs or shared by personality?

## Memory of Defeat

- At 5 memories the player deals 100% less damage (zero). Is that intended?
- How are memories removed: revenge, time, items, never?

## Slaves, Pets and Party Members

- How are these three defined: what makes an NPC a pet, a slave or a party member? How does the player get a pet: taming, buying, born as offspring?
- Can slaves rebel, escape, be freed, killed or sold?
- Is there content that should be optional or toggled off in settings?

## Slaves, Pets and Party Members > Player Slave, NPC Master

- What can the player do while enslaved? Do they still control their character, and does the master give orders with a penalty for refusing?
- How long does it last, and what if the player can't afford their freedom?
- Does the master keep following the player? What happens to the player's settlement meanwhile?

## Slaves, Pets and Party Members > NPC Slave, Player Master

- Are slaves only bought, or also gained by defeating NPCs?
- Can slaves refuse orders, and does their affinity matter?

## Offspring

- How are the child's stats, traits and class combined?
- What does the NPC need before mating: affinity, a bed, a compatible species? Can NPCs mate with each other?
- How long does an egg take to hatch and the child to grow up? What does the child become: a pet, an NPC resident, a playable heir after the player dies?
- Is the mating shown, or does the game cut away?

# Save and Load

## Loading

- After release, should old saves always keep working? (Not needed until release; old saves may break freely before then)

# Settlement

## Terminology

- Which factions exist, and how do they relate to each other: allies, enemies, trade? Do other settlements trade, hire, or send visitors?
- Can the player take over an NPC settlement, or can NPCs take over the player's? Can a settlement be attacked (raids, monster waves), and how does the player defend it?
- In multiplayer, is the settlement shared by all players or does each player have one?

## Home Settlement

- How many settlements can the player have? Can the home be changed freely, or does it cost something or need a bed or building?
- What else does the home settlement do: where mail or merchants find the player, special facilities?
- What happens to the NPCs of a settlement that is no longer home?

## Settlement Attributes

- How does fertility change: farming, fertiliser, seasons?
- What decides Max Population: beds, buildings, food?
- Where do new residents come from: recruiting only, immigration, births?

## Building

- Does "everywhere" include other factions' settlements? What are the exceptions to "most land"?
- How does the player build: place a blueprint and builders do the work, or place it instantly using materials? Are materials spent when placing and refunded when breaking, and does it take game time?
- Can the player change the ground (dig, pave, flatten)?

## Ladders

- Who sells ladders and why can't the player craft them?
- What does "identical floor" mean: the upper floor copies the layout of the one below, or just has the same footprint? Can the player change it freely afterwards?
- How many floors can a building have, and how does the player see a floor: one floor at a time, a roof that hides, a floor switch?
- What does "mined" mean here (is mining how the player removes walls and objects?) and what does "empty" mean: no objects, no characters, or both?

## Storage

- Are these settings per container or can they be set for all?
- Can food rot? Is there any reason to separate food from other items?

# User Interface

## Title Screen

- Should New Game ask for settings first, such as difficulty or permadeath?
- Should hosting and joining be part of one Multiplayer screen with a name box and an address?

## Save List

- Can saves be deleted or renamed in the save list?

## Settings

- What goes in the Game tab: difficulty, permadeath, multiplayer rules, anything else? Can the host change it mid-game?
- Is there a Controls tab for rebinding keys?
- Are there language and accessibility options (text size, colourblind mode) planned?

## Character Creation

- Do gender and age change anything beyond looks and dialogue, such as stats, skills or lifespan?
- Can the player pick traits, spend points or choose a background at creation?

## Game Screen > HUD Elements

- What goes on the hotbar: items, skills, spells, techniques? Is it triggered by keys 1 to 0 or clicks?
- Is there a clock or date display, a minimap or a quest tracker?
- How are a party of up to 8 and other players shown: a party panel, HP bars over heads? Is there a hotkey for the settlement board?

# World

## Turn System

- Do all actions cost one turn (attacking, crafting, using an item, picking something up), or do some cost more?
- How fast is too fast? Is there a Speed cap, so a very fast cultivator doesn't leave other players waiting (see [[Features/Cultivation#Tier Bonuses]])?

## World Clock

- Is there a day and night cycle? What does night change: visibility, enemies, NPC sleep?
- How are the other calendar units defined: month, season, year? Do seasons and weather exist, and what do they change?
- Do characters age and die of old age?
- Can the player wait or sleep to skip time? What are the limits?

## Weekly Cycle

- What else happens at the start of a week: shop restocks, events, rent, quest refreshes? Does the player see the week change?

## Maps

- Does danger scale with the player or is it fixed per place?
- What does each type change: resources, enemies, buildable area, cultivation (SP (spirit) and element)? Which types can be settled, can oceans?
- Do enemies respawn, and how often? Are they visible before the player gets close, or is there line of sight or fog of war?
- Are there underground or multi-level areas as separate maps (caves) or as floors?

## Dungeons

- What makes a dungeon different from a cave map: levels, a boss, loot, a reason to enter? How many floors does it have?
- How and when do dungeons reset? Does time pass differently inside?
- Is there permadeath or special rules inside (the roguelike element), given the mild death penalty in [[Features/Characters#Death]]?
- Are the temporary monster extermination areas from [[Features/Quests#Side Quests]] a dungeon type?
