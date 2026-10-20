> How this is built: [[Implementation/NPC AI]]

# NPC Types

- `NPT-1` Unique NPC: respawns after a week if killed
- `NPT-2` Settlement, Pet, Slave or Master NPC: respawns after a week if killed, and can be called back somehow (not decided yet)
- `NPT-3` Regular NPC: dies permanently; if it had a role in an NPC settlement, a new NPC replaces it at the start of the next week (see [[Features/World#Weekly Cycle]])

Companion respawns (party members, slaves, pets) are in [[Features/Characters#Companion Defeat]].

# Hostile Behaviour

Friendlies fighting Hostiles automatically is in [[Features/Characters#Hostility]].

# Goals

- `GOL-1` Equipment goals
- `GOL-2` Skill goals
- `GOL-3` Stat goals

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
- `ROL-5` Exploration teams stand and move around on the world map outside the settlement. They never load a map; their work is calculated abstractly. If a player enters the tile a team is on, the team appears in the centre of that map
- `ROL-6` Work is calculated abstractly each day and rewards are deposited upon return
- `ROL-7` Teams automatically return to base at the end of the week (see [[Features/World#Weekly Cycle]])

## Resident

- `ROL-8` Residents do a settlement job automatically and give the [[Features/Settlement]] a passive bonus
- `ROL-9` Resident jobs: Farming, Lumber, Mining, Fishing, Training
- `ROL-10` Slaves can be assigned as residents

## Livestock

- `ROL-11` Livestock produces eggs and milk

# Work

- `WRK-1` Residents do not have physical pathfinding AI to perform work; work is an abstract concept calculated daily, and rewards are automatically deposited into player storage
- `WRK-2` Exploration teams and residents work autonomously and eat food, allowing them to gain skill exp, attribute exp, and level up without the player present (see [[Features/Characters#Progression]])
