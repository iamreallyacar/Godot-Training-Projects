> How this is built: [[Implementation/NPC AI]]

- Should NPCs be visible walking around the settlement doing their jobs, or are jobs abstract numbers?
- Do NPCs follow daily schedules (sleep, eat, work, wander) and have the same needs as players (hunger, sleep, stamina), or only act when given a role?

# NPC Types

- Unique NPC: respawns after a week if killed
- Settlement, Pet, Slave or Master NPC: respawns after a week if killed, and can be called back somehow (not decided yet)
- Regular NPC: dies permanently; if it had a role in an NPC settlement, a new NPC replaces it at the start of the next week (see [[Features/World#Weekly Cycle]])
- Party members, slaves and pets count as NPCs of the player's home settlement (see [[Features/Settlement#Home Settlement]]), so they respawn after a week, or immediately when the player visits a healer in a town
- Recruited NPCs suffer no penalty for dying

- Who or what is the healer: a person, a building, a service? Does it cost money, and does every town have one?
- Where does a respawned NPC appear, and does it keep its stats, affinity and equipment? What happens to its items when it dies?
- Does killing a unique NPC have consequences, such as karma or its friends' affinity?
- Is the replacement for a regular NPC generated at random (species, class, personality), or does it copy the old one?
- Is the Master NPC (who owns a player slave) one of the respawning types?

# Hostile Behaviour

- How do hostiles behave: stand still, patrol, hunt the player when seen? Do they have an aggro range, and do they lose track of the player?
- Do hostiles flee at low HP, call for help, or fight in groups with tactics?
- Do hostile groups exist in the open world, or only in dungeons and quests? Do they ever raid the player's settlement?

# Goals

- Equipment goals
- Skill goals
- Stat goals

- What is a goal: something an NPC wants on their own, or something the player assigns? Where do goals come from: personality, class, random?
- What happens when an NPC reaches a goal, and what happens when a goal stays unmet: ask for help, leave, lose affinity?
- Is there an example of a full goal from start to finish, for example a resident who wants a better sword?

# Roles

A recruited NPC can be given one role.

- Party member: up to 8; going over gives a speed penalty. Party members follow the player and act automatically
- Exploration team member: up to 3 teams of 8
- Resident: does a settlement job automatically and gives the [[Features/Settlement]] a passive bonus
	- Farming
	- Lumber
	- Mining
	- Fishing
	- Training
- Livestock: produces eggs and milk

- How does the player recruit an NPC: affinity threshold, payment, winning a fight, a quest? Can an NPC refuse, leave or rebel later?
- Can an NPC change roles? Does switching cost time or lose progress?
- How do party members move: follow the leader tile by tile, take turns after the leader? Do eight turns in a row feel too slow, and should they be grouped?
- Which buffs can the spawn trait give (defence, speed, loot, healing)? Do buffs from several party members stack, and is a cap needed?
- Since NPCs never penalise death, what stops the player from using them as disposable shields?
- How long are exploration trips, and what can go wrong? Does the map's danger or type change what a team brings back?
- What passive bonus does each resident job give the settlement (food, wood, ore, stamina, and so on)? Can a resident also work a production station?
- Who does Training train: the player, other NPCs, or both? How?
- Are livestock characters with species like Animal, or objects? How do they differ from pets?

# Work

- How does an NPC choose between different jobs, and what happens when it can't do one (materials missing, stamina empty)?
- Do NPCs haul items between storage and stations on their own?
- Can the player set job priorities, schedules or work areas?
