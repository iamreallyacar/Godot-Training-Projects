> How this is built: [[Implementation/NPC AI]]

- Do NPCs follow daily schedules (sleep, eat, work, wander) or only act when given a role?
- Do NPCs have the same needs as players (hunger, sleep, stamina)?
- Should NPCs be visible walking around the settlement doing their jobs, or are jobs abstract numbers?

# NPC Types

- Unique NPC: respawns after a week if killed
- Settlement, Pet, Slave or Master NPC: respawns after a week if killed, and can be called back somehow (not decided yet)
- Regular NPC: dies permanently; if it had a role in an NPC settlement, a new NPC replaces it at the start of the next week (see [[Features/World#Weekly Cycle]])

- How does the player call a companion back: an item, a skill, a quest? Does it cost something?
- Where does a respawned NPC appear: at home, where it died, at the settlement?
- Does a respawned NPC keep its stats, affinity and equipment? What happens to its items when it dies?
- Is the Master NPC (who owns a player slave) one of the respawning types?
- Does killing a unique NPC have consequences, such as karma or its friends' affinity?
- Is the replacement for a regular NPC generated at random (species, class, personality), or does it copy the old one?
- Can a regular NPC become unique, for example by being recruited or by growing strong?

# Hostile Behaviour

- How do hostiles behave: stand still, patrol, hunt the player when seen?
- Do hostiles have a sight or aggro range? Do they lose track of the player?
- Do hostiles flee at low HP, call for help, or fight in groups with tactics?
- Do hostile groups exist in the open world, or only in dungeons and quests?
- Do hostiles ever raid the player's settlement?

# Goals

- Equipment goals
- Skill goals
- Stat goals

- What is a goal: something an NPC wants on their own, or something the player assigns?
- Where do goals come from: personality, class, random?
- What happens when an NPC reaches a goal? Do they get happier, grow, set a new goal?
- Does an NPC with an unmet goal ask the player for help, leave the settlement, or lose affinity?
- Is there an example of a full goal from start to finish, for example a resident who wants a better sword?

# Roles

A recruited NPC can be given one role.

- Party member: up to 8; going over gives a speed penalty
- Exploration team member: up to 3 teams of 8
- Resident: does a settlement job automatically and gives the [[Features/Settlement]] a passive bonus
	- Farming
	- Lumber
	- Mining
	- Fishing
	- Training
- Livestock: produces eggs and milk

- How does the player recruit an NPC: affinity threshold, payment, winning a fight, a quest? Can an NPC refuse?
- Can a recruited NPC leave, rebel or be taken away by others? What makes them do that?
- Can an NPC change roles? Does switching cost time or lose progress?
- Why is the party limit 8, and what does the speed penalty look like when it is exceeded?
- In multiplayer, does each player have their own party or is the party shared?
- How do party members move and act: follow the leader tile by tile, take turns after the leader, act on their own?
- Do eight party members taking a turn each feel too slow? Should they be grouped?
- How long are exploration trips, and what can go wrong?
- What passive bonus does each resident job give the settlement (food, wood, ore, stamina, and so on)?
- What is the difference between a resident job like Farming and being assigned to a production station? Can an NPC do both?
- Who does Training train: the player, other NPCs, or both? How?
- Are livestock characters with species like Animal, or objects? Can they be fed, bred, killed or ridden?
- What is the difference between livestock and pets?

# Work

- How does an NPC choose between different jobs?
- Should NPCs ask for better equipment on their own?
- Do NPCs haul items between storage and stations on their own?
- Can the player set job priorities, schedules or work areas?
- What happens when an NPC cannot do a job, such as when materials are missing or stamina is empty?
