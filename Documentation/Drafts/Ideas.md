# Ideas

Ideas, undecided items and future possibilities. Not requirements yet: once the user decides on one, write it as a requirement in the matching `Requirements/` file and delete it here.

# Characters

## Character Control

- Possession spells or other direct control of NPCs (not a priority)

## Picking Up and Throwing NPCs

- Players can pick up friendly NPCs
- When picked up, a friendly NPC is unable to move
- A picked-up friendly NPC can still attack adjacent enemies
- A picked-up friendly NPC can still use ranged weapons on far enemies
- Players can toss a held friendly NPC in 4 directions
- Tossed NPCs are thrown an additional 1 square for each 10 Atk of the player
- NPCs cannot be thrown off the map and will stop at the border

## NPC Growth

- Every NPC spawns with a trait that buffs the whole team while it is a party member, such as +10% defence
- Team buffs make recruiting NPCs worthwhile and encourage bringing companions in general
- Players can stack team buffs from recruited NPCs or bring strong combat NPCs
- Solo play will also have an advantage in the future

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

## Progression

- Instead of giving 1 trait point per level, give 10 per level
- Consuming a trait fruit will consume trait points to raise various stats and give various effects
- Attribute potential will scale attribute exp gained from eating food (currently inactive until food and cultivation mechanics are implemented)
- Players can sell their Reputation to NPCs in towns for currency to lower their Reputation and reduce world danger

## Element Affinity

- Players can roll a dice on the character screen to get a random birthdate and year
- The game will calculate their Bazi chart and element from the birthdate and year
- Every type of item in the game will have an element based on the resource it is made out of

## Species Ideas

- No species ideas decided yet

# Combat

## Auto Combat

- After a right-click target is defeated, auto combat carries on with the next enemy using the targeting preference (see `ACB-3`), instead of stopping
- Auto combat continuing after target defeat should be off by default in the settings

# NPC AI

## Recall

- Settlement, Pet, Slave and Master NPCs can be called back somehow (not decided yet)

## NPC Types

- Unique NPC, cannot clone by eggs
- Rare NPC, can clone by eggs
- Named Monsters, can clone by eggs

## Advanced AI: Persistent Player Character

- Once an additional player character is made, if the controlling player leaves, the character is left there and is controlled by an AI to continue making progress
- AI-controlled persistent player characters are a very difficult update to implement
- Persistent player character AI is not strictly necessary, but considered very impressive

# Objects

## Inventory

- Storage nesting in inventory for extra slots
- Using production stations in inventory
- Using bed in inventory

## Items

- Jars can be bought from very rare merchants
- Jars have a level stat
- Throwing a jar at a neutral NPC that is lower level than the jar captures the NPC in the jar

## Tools & Harvesting

- Auto-chop and auto-mine: Right-clicking a natural resource with an active tool initiates auto-harvesting (automatically chops/mines the target and follows up with nearby matching resources, similar to auto-combat).
- Hammer dismantling table: Dismantling crafted items using a hammer refunds component materials based on an item-to-material dismantling table (distinguishing tool yields, e.g. pickaxe vs. axe vs. hammer). Material yields could scale with crafting/production skills, and recipes could accept flexible ingredient categories (such as any wood type).

# Quests

## Main Quests

- Story: no premise decided yet

# Relationships

## Player Slave, NPC Master

- Players can allow NPC masters to drain their attribute exp
- NPC masters will occasionally confiscate items they like from the player's inventory
- Confiscating an item gives a bonus affinity multiplier compared to giving them the item alone

# User Interface

## HUD & Screen Layout

- Info Hub located at Top Center
- Info Hub displays Level - Name (Gender, Age)
- Info Hub displays HP/Max HP, SP/Max SP
- Spell + Mystical Arts List located at Top Right
- HUD located at Bottom Center
- Inventory located at Bottom Right
- Equipment Slots located at Bottom Right

## Menus & Windows

- Pause Menu
- Character Sheet:
	- Attributes
	- Skills
	- Spells
	- Mystical Arts
	- Etc...

# World

## Map Simulation & Time

- Things that grow over time, like plants, catch up on the ticks they missed when a player returns to their map

## Danger Levels

- The overall world has a stat that determines the average danger levels of generated maps and dungeons
- Players can easily influence the overall world danger stat in a way that isn't too cumbersome
- Enemies and rewards that spawn on a map are scaled according to the map's danger level
- Every map has a danger level

## World Map & Travel

- Auto-travel to places the player has already visited
- Moving on the world map trains skills based on the biomes traversed (added by an agent, never confirmed)
- A Travel skill that reduces the turns a world map step costs (as in Elin)

## Player Settlement Expansion

- A new currency for home management is used to buy settlement size upgrades
- Each size upgrade grows the settlement by 1 tile in every direction
- Settlements are capped at 100 x 100 tiles

## Settlement Features

- Players can fast travel to their Home Settlement
- Settlements track Prosperity

## Humiliation and Defeat

- A Therapist treatment that removes Memory of Defeat (needs a funny mechanic)

## Karma for NPCs

- NPCs would have Karma
- NPCs cannot yet do quests on their own, so they cannot raise Karma

## Lactation and Egg Laying

- A way for players to learn Lactation and Egg Laying (there is no way yet)

## Named NPCs

- Unique NPCs are the same in every playthrough
- Some NPCs are generated at world creation, differ between playthroughs, and cannot be permanently killed (name not decided)
- Named monsters can despawn with their map

## Static Dungeons

- Some dungeons stay on the map permanently and only reset their contents on the weekly cycle

# Combat

Damage Multiplier = 1 + (atk + weapon skill)/100
Raw Damage = Weapon Damage x Damage Multiplier
Taking Damage (if hit)
Damage Taken = Raw Damage x (100/max(100 + Def, 1))

Attribute Exp = Raw Attribute Exp x (Potential/(100 + Attribute Level x 25))
For now, let potential be 100 across all attributes

---

# Skills

Objectives:
- No two skill should do the same thing

Problem:
- Mace, sword, spear are the same skills but applied to different weapons
- Need to investigate how its done differently in Elin

Idea:
- Make every weapon skill linked to different ratio of multiple stats, maybe:
	- Sword - 1x atk, 1x Max HP
	- Mace - 1x atk, 1x def
	- Spear - 2x atk

items gaining sentience

## NPC goals
- NPCs have equipment goals: buy, find, and equip weapons and armour matching their style
- NPCs have skill training goals
- NPCs have stat development goals

## Exploration teams
- A settlement can have up to 3 exploration teams
- An exploration team can have up to 8 NPCs
- Exploration teams move as a single unit on the world map
- Exploration teams do not generate maps; gathering is calculated abstractly each day
- If a player enters the world map tile with an exploration team, the team spawns at the map center
- The player chooses which collection skill (Foraging, Chopping, Mining, Digging) each NPC trains
- NPCs gain exp in their assigned collection skill each day
- Higher collection skills improve the quality and amount of gathered resources
- Gathered resources are sent to settlement storage when the team returns
- Exploration teams return home at the end of the week
