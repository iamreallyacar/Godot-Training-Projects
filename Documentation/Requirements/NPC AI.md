# NPC Types

- `NPT-1` Unique NPCs respawn 7 in-game days after death - [Low]
- `NPT-2` Settlement residents, pets, slaves and master NPCs respawn 7 in-game days after death - [Medium]
- `NPT-3` Regular NPCs stay dead; their settlement spots refill at the end of the week (see `WKC-1`) - [Medium]

Companion respawn is in [[Requirements/Combat#Companion Defeat]].

# Hostile Behaviour

Friendly companion fighting rules are in `TEM-10`.

- `HOS-1` A hostile character next to an enemy attacks it - [Implemented]
- `HOS-2` A hostile character with no enemies in range steps between adjacent tiles - [Implemented]
- `HOS-3` Hostile characters autonomously roam and wander across the map - [Low]

# Goals

- `GOL-1` NPCs have equipment goals: buy, find, and equip weapons and armour matching their style - [Low]
- `GOL-2` NPCs have skill training goals - [Low]
- `GOL-3` NPCs have stat development goals - [Low]

# Recruitment

- `RCT-1` Slaves (see `COM-3`) can be recruited as settlement residents (see `ROL-20`) or party members (see `ROL-5`) - [Medium]
- `RCT-2` Regular NPCs can be recruited when Affinity reaches the recruitment threshold (see [[Requirements/Relationships#Affinity]]) - [Medium]
- `RCT-3` An NPC master cannot be recruited through Affinity (see [[Requirements/Relationships#Player Slave, NPC Master]]) - [Medium]
- `RCT-4` Recruiting an NPC master requires maxing the Submission/Devotion meter - [Medium]

# Roles

Recruited NPCs can be assigned to one role.

## Party Member

- `ROL-1` A party can have up to 8 companion NPCs without penalty - [Medium]
- `ROL-2` Having more than 8 companions slows party movement speed - [Medium]
- `ROL-3` Party members follow the player instead of wandering - [Medium]
- `ROL-4` Party members act on their own in combat based on combat preferences - [Medium]
- `ROL-5` Party members can be recruited from the world or assigned from settlement residents - [Medium]
- `ROL-6` A resident assigned to the party keeps their resident slot and counts towards the settlement population limit - [Medium]

## Exploration Team

- `ROL-7` A settlement can have up to 3 exploration teams - [Medium]
- `ROL-8` An exploration team can have up to 8 NPCs - [Medium]
- `ROL-9` Exploration teams move as a single unit on the world map - [Medium]
- `ROL-10` Exploration teams do not generate maps; gathering is calculated abstractly each day - [Medium]
- `ROL-11` If a player enters the world map tile with an exploration team, the team spawns at the map center - [Medium]
- `ROL-12` The player chooses which collection skill (Foraging, Chopping, Mining, Digging) each NPC trains (see `SKL-10`) - [Medium]
- `ROL-13` NPCs gain exp in their assigned collection skill each day - [Medium]
- `ROL-14` Higher collection skills improve the quality and amount of gathered resources - [Medium]
- `ROL-15` Gathered resources are sent to settlement storage when the team returns - [Medium]
- `ROL-16` Exploration teams return home at the end of the week (see [[Requirements/World#Weekly Cycle]]) - [Medium]

## Resident

- `ROL-17` Settlement residents work their assigned job each day - [Medium]
- `ROL-18` Each resident gives a passive settlement bonus (see [[Requirements/Settlement]]) - [Medium]
- `ROL-19` Resident jobs: Farming, Lumber, Mining, Fishing, Training - [Medium]
- `ROL-20` Slaves can be assigned as settlement residents - [Medium]

## Livestock

- `ROL-21` Livestock in a settlement produce items (e.g. eggs, milk) periodically - [Medium]

# Work

- `WRK-1` Residents do not walk to stations; daily output is calculated abstractly each day - [Medium]
- `WRK-2` Exploration teams and residents work while the player is away - [Medium]
- `WRK-3` Work output is deposited into settlement storage - [Medium]
- `WRK-4` Working trains the NPC's assigned job skill each day - [Medium]
- `WRK-5` NPCs eat food daily to gain attribute exp (see `PRG-3`) - [Medium]
- `WRK-6` NPCs level up on their own when they have enough exp - [Medium]
