# NPC Types

- `NPT-1` Unique NPC: respawns after a week if killed
- `NPT-2` Settlement, Pet, Slave or Master NPC: respawns after a week if killed
- `NPT-3` Regular NPC: dies permanently (a role it had in an NPC settlement is refilled, see `WKC-1`)

Companion respawns (party members, slaves, pets) are in [[Features/Combat#Companion Defeat]].

# Hostile Behaviour

Friendlies fighting Hostiles automatically is in `TEM-8`.

# Goals

- `GOL-1` Equipment goals
- `GOL-2` Skill goals
- `GOL-3` Stat goals

# Recruitment

To stop players from losing to strong NPCs on purpose just to recruit them, an NPC master is recruited differently.

- `RCT-1` Bought slaves (see `COM-7`) can become residents (see `ROL-10`) and party members (see `ROL-3`)
- `RCT-2` NPCs can be recruited once the player's affinity with them is high enough (see [[Features/Relationships#Affinity]])
- `RCT-3` An NPC master can't be recruited through normal recruitment (see [[Features/Relationships#Player Slave, NPC Master]])
- `RCT-4` Recruiting a master into the settlement or party requires raising a separate relationship meter (submission or devotion) to a threshold

# Roles

A recruited NPC can be given one role.

## Party Member

- `ROL-1` Up to 8 party members
- `ROL-14` Going over 8 party members gives a speed penalty
- `ROL-2` Party members follow the player instead of wandering off
- `ROL-12` Party members act automatically, including in fights
- `ROL-3` Party members can be recruited directly or drawn from residents
- `ROL-15` A party member drawn from residents keeps its resident slot and still counts towards the population

## Exploration Team

- `ROL-4` Up to 3 exploration teams
- `ROL-16` Up to 8 NPCs per exploration team
- `ROL-5` Exploration teams leave the settlement as a group and move around on the world map
- `ROL-6` Teams never load a map; their work is calculated abstractly each day
- `ROL-13` If a player enters the tile a team is on, the team appears in the centre of that map
- `ROL-18` The player assigns which collection skill each NPC in a team uses (see `SKL-7`)
- `ROL-19` Every day spent exploring gives skill exp in the assigned collection skill
- `ROL-20` Higher skill improves the quality and quantity of what a team brings back
- `ROL-21` A team's rewards are deposited when it returns
- `ROL-7` Teams automatically return to base at the end of the week (see [[Features/World#Weekly Cycle]])

## Resident

- `ROL-8` Residents do a settlement job automatically
- `ROL-17` Each resident gives the [[Features/Settlement]] a passive bonus
- `ROL-9` Resident jobs: Farming, Lumber, Mining, Fishing, Training
- `ROL-10` Slaves can be assigned as residents

## Livestock

- `ROL-11` Livestock produces eggs and milk

# Work

- `WRK-1` Residents don't walk around to work; their work is calculated abstractly each day
- `WRK-3` Work rewards are automatically deposited into the player's storage
- `WRK-2` Exploration teams and residents work without the player present
- `WRK-4` NPCs gain skill exp from their work
- `WRK-5` NPCs away from the player eat food, which gives them attribute exp (see `PRG-3`)
- `WRK-6` NPCs away from the player level up on their own
