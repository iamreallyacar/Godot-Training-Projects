# Ignore

Current blockers: no fast way to get information

## List of inspected files:

1. Affinity and Karma - read
2. Appearance
3. Auto Combat
4. Buildings
5. Characters
6. Class
7. Combat
8. Companions
9. Controls
10. Cultivation
11. Death
12. Equipment
13. Hit Rules
14. Humiliation
15. Inventory
16. Items
17. Magic
18. Minigames
19. Multiplayer
20. NPC AI
21. Progression
22. Quests
23. Save and Load
24. Settlement
25. Settlement Jobs
26. Skills
27. Species
28. Stats
29. Status Effects
30. Teams
31. Time
32. Tools
33. Traits
34. Turn Rules
35. User Interface
36. World

---


During the development, due to an agent trying to rush features, it ended up making a lot of assumptions which crashed the project and made newer features all come with bugs. Currently, the requirements have been rewritten in a much more simple and specific manner to avoid another catastrophe. However, the code and tests are still in a mess. This happens to give me a good time to rethink my design, so I did with your help. I am about 50% done answering questions, so the requirements is roughly halfway to completion.

I want your help to suggest me how to deal with the test cases, and old code. What's the procedure?

Currently I am using the atk, def, mys, res type of stats design. I initially chose this because I thought the str, dex, per...etc used in Elin was overcomplicated. However, after a bit of searching i understand why Elin chose that design. In a simplistic design like my one, players can hyper specialize and ignore stats they don't use. That's not exactly what I want, it makes the game too straightforward and boring. I want to consider other design similar to Elin's and the D&D's STR, DEX, CON, INT, WIS, CHA. For reference, Elin uses STR, END, DEX, PER, LER, WIL, MAG, CHA, LUC, SPD. I want you to help me explore my options.

Inspect Questions which has the list of questions the user is about to answer.

Your task is to search requirements in the small chance that any of these questions have actually already been fully answered. If a question is only partially, vaguely, or not answered, leave the question as is.

Items data and specific entity entries should be somehow written outside in a separate area that the agent wouldn't run across to avoid context bloat? Expect hundreds to thousands of entries just for items alone. Due to being mechanically heavy, need to code in a way where old features don't break when new ones are added.

---

# Ideas

Ideas, undecided items and future possibilities. Not requirements yet: once the user decides on one, write it as a requirement in the matching `Requirements/` file and delete it here.

# Characters and Progression

## Character Control

- Possession spells or other direct control of NPCs (not a priority)

## Progression

- Instead of giving 1 trait point per level, give 10 per level
- Consuming a trait fruit will consume trait points to raise various stats and give various effects
- Attribute potential will scale attribute exp gained from eating food (currently inactive until food and cultivation mechanics are implemented)
- Attribute Exp = Raw Attribute Exp x (Potential/(100 + Attribute Level x 25))
- For now, let potential be 100 across all attributes
- Players can sell their Reputation to NPCs in towns for currency to lower their Reputation and reduce world danger

## Element Affinity

- Players can roll a dice on the character screen to get a random birthdate and year
- The game will calculate their Bazi chart and element from the birthdate and year
- Every type of item in the game will have an element based on the resource it is made out of

## Species Ideas

- No species ideas decided yet

## Lactation and Egg Laying

- A way for players to learn Lactation and Egg Laying (there is no way yet)

# Combat and Skills

## Damage

- Critical hits: undecided, skipped from the damage check until designed
- Damage Multiplier = 1 + (Melee Damage + weapon skill)/100
- Raw Damage = Weapon Damage x Damage Multiplier
- Taking Damage (if hit)
- Damage Taken = Raw Damage x (100/max(100 + Def, 1))

## Auto Combat

- After a right-click target is defeated, auto combat carries on with the next enemy using the targeting preference (see `ACB-3`), instead of stopping
- Auto combat continuing after target defeat should be off by default in the settings

## Skills

Objectives:
- No two skill should do the same thing

Problem:
- Mace, sword, spear are the same skills but applied to different weapons
- Need to investigate how its done differently in Elin

# NPCs

## NPC Types

- Unique NPC, cannot clone by eggs
- Rare NPC, can clone by eggs
- Named Monsters, can clone by eggs

## Named NPCs

- Unique NPCs are the same in every playthrough
- Some NPCs are generated at world creation, differ between playthroughs, and cannot be permanently killed (name not decided)
- Named monsters can despawn with their map

## NPC Growth

- Every NPC spawns with a trait that buffs the whole team while it is a party member, such as +10% defence
- Team buffs make recruiting NPCs worthwhile and encourage bringing companions in general
- Players can stack team buffs from recruited NPCs or bring strong combat NPCs
- Solo play will also have an advantage in the future

## NPC Goals

- NPCs have equipment goals: buy, find, and equip weapons and armour matching their style
- NPCs have skill training goals
- NPCs have stat development goals

## Recall

- Settlement, Pet, Slave and Master NPCs can be called back somehow (not decided yet)

## Karma for NPCs

- NPCs would have Karma
- NPCs cannot yet do quests on their own, so they cannot raise Karma

## Advanced AI: Offline Player Characters

- In the future, an AI could play the characters of offline players so they keep up with progress (currently offline players' characters do not appear on the map)

## Advanced AI: Persistent Player Character

- Once an additional player character is made, if the controlling player leaves, the character is left there and is controlled by an AI to continue making progress
- AI-controlled persistent player characters are a very difficult update to implement
- Persistent player character AI is not strictly necessary, but considered very impressive

# Teams and Relationships

## Teams

- Advanced team structure:
	- Player Team 1
	- Player Team 2
	- Player Team 3
	- Player Team 4
	- Default Friendly NPC
	- Default Neutral NPC
	- Default Hostile NPC
- Player teams attacking each other will set each other to hostile
- Attacking a Friendly NPC angers the NPCs around it, who turn Hostile temporarily
- Temporary hostility lasts until the player dies, or leaves the map and enough time passes
- Temporary hostility may reset at the start of the week together with other mechanics

## Picking Up and Throwing NPCs

- Players can pick up friendly NPCs
- When picked up, a friendly NPC is unable to move
- A picked-up friendly NPC can still attack adjacent enemies
- A picked-up friendly NPC can still use ranged weapons on far enemies
- Players can toss a held friendly NPC in 4 directions
- Tossed NPCs are thrown an additional 1 square for each 10 Melee Damage of the player
- NPCs cannot be thrown off the map and will stop at the border

## Player Slave, NPC Master

- Players can allow NPC masters to drain their attribute exp
- NPC masters will occasionally confiscate items they like from the player's inventory
- Confiscating an item gives a bonus affinity multiplier compared to giving them the item alone

## Humiliation and Defeat

- A Therapist treatment that removes Memory of Defeat (needs a funny mechanic)

# Items and Objects

## Inventory

- Storage nesting in inventory for extra slots
- Using production stations in inventory
- Using bed in inventory

## Items

- Jars can be bought from very rare merchants
- Jars have a level stat
- Throwing a jar at a neutral NPC that is lower level than the jar captures the NPC in the jar
- Items gaining sentience

## Tools and Harvesting

- Auto-chop and auto-mine: Right-clicking a natural resource with an active tool initiates auto-harvesting (automatically chops/mines the target and follows up with nearby matching resources, similar to auto-combat).
- Hammer dismantling table: Dismantling crafted items using a hammer refunds component materials based on an item-to-material dismantling table (distinguishing tool yields, e.g. pickaxe vs. axe vs. hammer). Material yields could scale with crafting/production skills, and recipes could accept flexible ingredient categories (such as any wood type).

# Settlements

## Player Settlement Expansion

- A new currency for home management is used to buy settlement size upgrades
- Each size upgrade grows the settlement by 1 tile in every direction
- Settlements are capped at 100 x 100 tiles

## Settlement Features

- Players can fast travel to their Home Settlement
- Settlements track Prosperity

## Exploration Teams

- A settlement can have up to 3 exploration teams
- An exploration team can have up to 8 NPCs
- Exploration teams move as a single unit on the world map
- Exploration teams do not generate maps; gathering is calculated abstractly each day
- If a player enters the world map tile with an exploration team, the team spawns at the map center
- The player chooses which gathering skill each NPC trains (which skills is undecided; Foraging and Chopping no longer exist)
- NPCs gain exp in their assigned gathering skill each day
- Higher gathering skills improve the quality and amount of gathered resources
- Gathered resources are sent to settlement storage when the team returns
- Exploration teams return home at the end of the week

# World

## Map Simulation and Time

- Things that grow over time, like plants, catch up on the ticks they missed when a player returns to their map

## Danger Levels

- The overall world has a stat that determines the average danger levels of generated maps and dungeons
- Players can easily influence the overall world danger stat in a way that isn't too cumbersome
- Enemies and rewards that spawn on a map are scaled according to the map's danger level
- Every map has a danger level

## World Map and Travel

- Auto-travel to places the player has already visited
- Moving on the world map trains skills based on the biomes traversed (added by an agent, never confirmed)
- A Travel skill that reduces the turns a world map step costs (as in Elin)

## Static Dungeons

- Some dungeons stay on the map permanently and only reset their contents on the weekly cycle

# Minigames

## Casino (moved from Minigames.md, not integral to gameplay yet)

- Arcade minigames are optional
- Arcade machines are located in the Casino
- Arcade games reward Casino Chips based on score

## Plumber Minigame

- The Plumber minigame starts with a plumber on the player's head; the goal is to keep it on as long as possible
- Starting the game spawns an opponent
- The game uses standard turn-based rules
- The player takes no HP damage during the minigame
- Magic and mystical arts cannot be used during the minigame
- Evading an attack keeps the plumber on the player's head
- Getting hit knocks the plumber off, landing a few tiles away in a random direction

# Branding (moved from Controls.md)

- Mascot: a smug pink-haired twintail girl
- World map shaped like a right footprint facing left

# Cultivation

## Breakthrough Quality (user proposal, not yet defined)

- The Feng Shui rating of the location could affect breakthrough quality
- The location's element plus the character's element could affect breakthrough quality
- What breakthrough quality does is undecided

## Tiers, Levels and Danger

- How cultivation tiers map to Danger levels, and how they coexist with the level and stat system, is undecided
- NPCs can start above Mortal, so wild monsters are not too easy after a breakthrough

# Quests and Story

## Main Quests

- Story: no premise decided yet

# User Interface

## HUD and Screen Layout

- Info Hub located at Top Center
- Info Hub displays Level - Name (Gender, Age)
- Info Hub displays HP/Max HP, SP/Max SP
- Spell + Mystical Arts List located at Top Right
- HUD located at Bottom Center
- Inventory located at Bottom Right
- Equipment Slots located at Bottom Right

## Menus and Windows

- Pause Menu
- Character Sheet:
	- Attributes
	- Skills
	- Spells
	- Mystical Arts
	- Etc...

## Species group stat profiles (design intent)

| Species Group | Baseline Species | Profile |
| :--- | :--- | :--- |
| Humanoid | Human, Elf, Dwarf | Balanced all-round attributes |
| Animal | Dog, Cat, Bear | High Spd, high Melee Damage |
| Bird | Chicken, Pigeon | High Eva, high Spd, low Def |
| Insect | Ant, Cockroach | High Def, low HP |
| Arachnid | Spider, Scorpion | High Acc, poison affinity |


## Items and equipment

- Items have a weight property
- Light armor focuses on evasion and heavy armor focuses on defence
- Accessories: Necklace (neck), Ring (up to 2, finger) and Cape (back), giving stat bonuses, traits, Eva or Def
- Weapon benefits (draft): Sword balanced damage; Mace high base damage and armor penetration; Spear high reach and critical chance; Bow range 5; Shield Def bonus and incoming attack blocking; Helmet, Chestplate, Leggings Def; Boots Def and movement bonus

## Production station recipes (draft, unconfirmed)

- Crafting Station: general tools, basic survival items, cloth, primitive gear
- Carpentry Station: wooden furniture, walls, doors, chests
- Stonework Station: stone blocks, walls, statues, masonry parts
- Blacksmith Station: metal weapons, metal armor, shields
- Cooking Station: prepared meals, dried rations, brewed tea, medicine

# Magic and Mystical Arts (parked)

- Parked to reduce the problem space; none of this is a requirement. Removed from Magic.md, Skills.md, Combat.md, Hit Rules.md, Equipment.md, Auto Combat.md, Stats.md and Cultivation.md.
- Spells and mystical arts both exist; mystical arts are cultivation techniques (see Cultivation)
- Casting a spell and using a mystical art cost SP
- Spell and mystical art damage scales with LER
- Spells and mystical arts make only a damage check, never miss, ignore the Accuracy and Evasion skills, and are not reduced by Protection
- Equipment gives no bonuses to magic or mystical arts
- Spiritual is the magic skill (Combat style skill, trains LER, consumes SP); it adds to spell and mystical art damage; magic depends only on Spiritual and stats, never on weapons held
- A spell or mystical art uses the Spiritual style, which is independent of the melee wielding styles
- Auto Combat attack options: Spellsword Spell (melee when adjacent, casts spells at a distance), Spellsword Mystical Arts (melee when adjacent, mystical arts at a distance), Spell (prioritizes spellcasting at range and in melee), Mystical Arts (prioritizes cultivation techniques and mystical arts)
- Open questions that were removed:
	- Where are spells and mystical arts learned, what does each cost in SP, who can cast them, and what are spells?
	- Spell and mystical art damage formulas, and what reduces that damage
	- Do spells and mystical arts still differ in SP cost, damage or how they are learned, now that one skill covers both?
	- What gives Spiritual skill exp, and how much?
	- What Spiritual style bonuses exist?

## Definitions

- Design Decisions: choices about what the game should be and why, such as its vision, pillars and player experience. The user should make the final decision on design decisions.
- Technical Decisions: internal structure that does not change observable behaviour.
- Fallback: code that substitutes a value or behaviour when the real one is missing or invalid so that execution continues silently. Fallbacks are strictly not allowed.
- Assumption: a belief the agent acts on without confirmation. Gameplay assumptions are forbidden. Technical assumptions, such as engine or API behaviour, are allowed but must be listed in the final report.
- Proposal: an idea the agent offers for the user to accept or reject.
- Mechanics: a rule of the game. It defines what a kind of thing is, which properties and tags it can have, what those do, and how they interact with the game state. Mechanics are written in requirements and implemented in code.
- Content: a named entry that exists in the game. It’s built only from properties and tags that mechanics define, and it gives them specific values. Content is written in JSON and doesn’t define new behaviour.
