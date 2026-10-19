> Player-facing requirements: [[Features/NPC AI]]

Files: `scripts/characters/controllers/npc_controller.gd`, `scripts/game/game_scene.gd` (`_set_up_character`, `_take_step`)

# NPC Types

- [ ] `NPT-1` Unique NPCs respawn a week after being killed
- [ ] `NPT-2` Settlement, Pet, Slave and Master NPCs respawn a week after being killed, and a way to call them back
- [ ] `NPT-3` Regular NPCs die permanently, and a role in an NPC settlement is filled by a new NPC at the start of next week (see [[Implementation/World#Weekly Cycle]])

### Current behaviour

Placeholder AI: the NPC walks one tile left, then right, and turns around when blocked.

- [x] `NPCController` is a child node of an NPC character. It is only added on the host, because only the host runs NPCs
- [x] `choose_action()` returns an action (currently `Actions.move`), alternating left and right
- [x] On an NPC's turn, `_take_step` clears its path and runs the chosen action through `_perform_action`, the same function player actions use
- [x] NPC actions skip `submit_action` and its validation, since they never come from the network
- [x] An NPC's turn always ends, even if it couldn't move or has no controller
- [x] NPCs take their turns through the turn system (see [[Implementation/World#Turn System]])

# Hostile Behaviour

- [ ] Hostile NPC controller (see [[Implementation/Characters#Hostility]])

# Goals

- [ ] `GOL-1` Equipment goals
- [ ] `GOL-2` Skill goals
- [ ] `GOL-3` Stat goals

# Recruitment

- [ ] `RCT-1` Purchased slaves can become residents, and can be drawn from the resident list into the party
- [ ] `RCT-2` NPCs can be recruited once their affinity passes a threshold
- [ ] `RCT-3` A Master NPC can only be recruited after a separate relationship meter (submission or devotion) passes a threshold

# Roles

## Party Member

- [ ] `ROL-1` Party size limit of 8, with a speed penalty beyond it
- [ ] `ROL-2` Party members follow the player and act automatically
- [ ] `ROL-3` Recruit directly or draw from residents, keeping the resident slot

## Exploration Team

- [ ] `ROL-4` Up to 3 exploration teams of 8
- [ ] `ROL-5` Teams appear on the world map outside the settlement, and entering their tile shows them wandering the map
- [ ] `ROL-6` Daily abstract work calculation, with rewards deposited when the team returns
- [ ] `ROL-7` Teams return to base at the end of the week

## Resident

- [ ] `ROL-8` Residents do a settlement job automatically and give a passive bonus
- [ ] `ROL-9` Farming, Lumber, Mining, Fishing and Training jobs
- [ ] `ROL-10` Slaves can be assigned as residents

## Livestock

- [ ] `ROL-11` Livestock produces eggs and milk

# Work

- [ ] `WRK-1` Abstract daily work for residents with no pathfinding, depositing rewards in player storage
- [ ] `WRK-2` Exploration teams and residents eat food and gain skill exp, attribute exp and levels while the player is away
