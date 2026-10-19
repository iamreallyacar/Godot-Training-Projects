> How this is built: [[Implementation/NPC AI]]

- Do NPCs follow daily schedules (sleep, eat, work, wander) and have the same needs as players (hunger, sleep, stamina), or only act when given a role?

# NPC Types

- `NPT-1` Unique NPC: respawns after a week if killed
- `NPT-2` Settlement, Pet, Slave or Master NPC: respawns after a week if killed, and can be called back somehow (not decided yet)
- `NPT-3` Regular NPC: dies permanently; if it had a role in an NPC settlement, a new NPC replaces it at the start of the next week (see [[Features/World#Weekly Cycle]])

Companion respawns (party members, slaves, pets) are in [[Features/Characters#Companion Defeat]].

- Who or what is the healer: a person, a building, a service? Does it cost money, and does every town have one?
- Where does a respawned NPC appear, and does it keep its stats, affinity and equipment? What happens to its items when it dies?
- Does killing a unique NPC have consequences, such as karma or its friends' affinity?
- Is the replacement for a regular NPC generated at random (species, class, personality), or does it copy the old one?
- Is the Master NPC (who owns a player slave) one of the respawning types?

# Hostile Behaviour

Friendlies fighting Hostiles automatically is in [[Features/Characters#Hostility]].

- How do hostiles behave: stand still, patrol, hunt the player when seen? Do they have an aggro range, and do they lose track of the player?
- Do hostiles flee at low HP, call for help, or fight in groups with tactics?
- Do hostile groups exist in the open world, or only in dungeons and quests? Do they ever raid the player's settlement?

# Goals

- `GOL-1` Equipment goals
- `GOL-2` Skill goals
- `GOL-3` Stat goals

- What is a goal: something an NPC wants on their own, or something the player assigns? Where do goals come from: personality, class, random?
- What happens when an NPC reaches a goal, and what happens when a goal stays unmet: ask for help, leave, lose affinity?
- Is there an example of a full goal from start to finish, for example a resident who wants a better sword?

# Recruitment

- `RCT-1` Buying slaves: purchased slaves can become residents, and can be drawn from the resident list into the party (see [[Features/Relationships#Slaves, Pets and Party Members]])
- `RCT-2` Affinity recruitment: NPCs can be recruited once sufficient affinity is reached with them (see [[Features/Relationships#Affinity]])
- `RCT-3` Master NPC recruitment: to prevent players from intentionally losing to strong NPCs just to recruit them, an NPC master cannot be recruited normally. Recruiting a master requires raising a separate relationship meter (submission or devotion) to a threshold before they can become a resident or party member (see [[Features/Relationships#Player Slave, NPC Master]])

# Roles

A recruited NPC can be given one role.

## Party Member

- `ROL-1` Up to 8 party members; going over gives a speed penalty
- `ROL-2` Party members follow the player and act automatically
- `ROL-3` Can be recruited directly or drawn from residents (they continue occupying a resident slot)

## Exploration Team

- `ROL-4` Up to 3 exploration teams of 8
- `ROL-5` Exploration teams appear on the world map outside the settlement; entering their tile shows them wandering the map
- `ROL-6` Work is calculated abstractly each day and rewards are deposited upon return
- `ROL-7` Teams automatically return to base at the end of the week (see [[Features/World#Weekly Cycle]])

## Resident

- `ROL-8` Residents do a settlement job automatically and give the [[Features/Settlement]] a passive bonus
- `ROL-9` Resident jobs: Farming, Lumber, Mining, Fishing, Training
- `ROL-10` Slaves can be assigned as residents

## Livestock

- `ROL-11` Livestock produces eggs and milk

- Can an NPC change roles? Does switching cost time or lose progress?
- How do party members move: follow the leader tile by tile, take turns after the leader? Do eight turns in a row feel too slow, and should they be grouped?
- Which buffs can the spawn trait give (defence, speed, loot, healing)? Do buffs from several party members stack, and is a cap needed?
- Since NPCs never penalise death, what stops the player from using them as disposable shields?
- What passive bonus does each resident job give the settlement (food, wood, ore, stamina, and so on)? Can a resident also work a production station?
- Who does Training train: the player, other NPCs, or both? How?
- Are livestock characters with species like Animal, or objects? How do they differ from pets?

# Work

- `WRK-1` Residents do not have physical pathfinding AI to perform work; work is an abstract concept calculated daily, and rewards are automatically deposited into player storage
- `WRK-2` Exploration teams and residents work autonomously and eat food, allowing them to gain skill exp, attribute exp, and level up without the player present (see [[Features/Characters#Progression]])

- How does an NPC choose between different jobs, and what happens when it can't do one (materials missing, stamina empty)?
- Can the player set job priorities, schedules or work areas?
