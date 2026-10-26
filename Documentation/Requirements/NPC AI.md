# NPC Types

Companion respawn is in [[Requirements/Combat#Companion Defeat]].

| ID    | Requirements                                                                                           | Priority |
| ----- | ------------------------------------------------------------------------------------------------------ | -------- |
| NPT-1 | Unique NPCs respawn 7 in-game days after death                                                         | Low      |
| NPT-2 | Settlement residents, pets, slaves and master NPCs respawn 7 in-game days after death                  | Medium   |
| NPT-3 | Regular NPCs stay dead; their settlement spots refill at the end of the week (see `WKC-1`)             | Medium   |

# Hostile Behaviour

Friendly companion fighting rules are in `TEM-10`.

| ID    | Requirements                                                              | Priority    |
| ----- | ------------------------------------------------------------------------- | ----------- |
| HOS-1 | A hostile character next to an enemy attacks it                           | Implemented |
| HOS-2 | A hostile character with no enemies in range steps between adjacent tiles | Implemented |
| HOS-3 | Hostile characters autonomously roam and wander across the map            | Low         |

# Goals

| ID    | Requirements                                                                            | Priority |
| ----- | --------------------------------------------------------------------------------------- | -------- |
| GOL-1 | NPCs have equipment goals: buy, find, and equip weapons and armour matching their style | Low      |
| GOL-2 | NPCs have skill training goals                                                          | Low      |
| GOL-3 | NPCs have stat development goals                                                        | Low      |

# Recruitment

| ID    | Requirements                                                                                                                 | Priority |
| ----- | ---------------------------------------------------------------------------------------------------------------------------- | -------- |
| RCT-1 | Slaves are settlement residents by default (see `AFL-4`) and can be assigned to resident jobs or the active party (see `ROL-3`) | Medium   |
| RCT-2 | Regular NPCs can be recruited when Affinity reaches the recruitment threshold (see [[Requirements/Relationships#Affinity]]) | Medium   |
| RCT-3 | An NPC master cannot be recruited through Affinity (see [[Requirements/Relationships#Player Slave, NPC Master]])             | Medium   |
| RCT-4 | A newly made master permanently occupies 1 party slot and does not occupy a resident slot                                    | Medium   |
| RCT-5 | Offering tribute to an NPC master (maximum once per day) increases Affinity towards the player (see `INV-8`, `INV-9`)       | Medium   |
| RCT-6 | Reaching the Devoted (+4) Affinity tier officially makes the master a settlement resident and frees their forced party slot  | Medium   |

# Affiliation

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| AFL-1 | NPCs track a Companion Type attribute: slave, pet, master, or regular (unaffiliated)                                  | Medium      |
| AFL-2 | NPCs track a Resident Status attribute: resident, livestock, or none (unaffiliated)                                   | Implemented |
| AFL-3 | NPCs track an Assignment attribute: active party, settlement job, exploration team, or none                          | Medium      |
| AFL-4 | Acquired pets and slaves are set to resident status by default, except hatched offspring pets which start as livestock | Medium      |
| AFL-5 | An acquired master NPC has resident status none until reaching the Devoted (+4) Affinity tier (see `RCT-6`)          | Medium      |
| AFL-6 | Removing an NPC from a settlement sets their role and resident status to none                                         | Medium      |
| AFL-7 | When a non-unique unaffiliated NPC is removed from a settlement, they become Neutral and disappear from the map       | Medium      |

# Assignments and Status

An NPC with resident status can have one assignment: active party, exploration team, or a settlement job. Livestock cannot be assigned to jobs or the party.

## Party Member

| ID    | Requirements                                                                                                  | Priority |
| ----- | ------------------------------------------------------------------------------------------------------------- | -------- |
| ROL-1 | A party can have up to 8 companion NPCs as a maximum hard limit                                               | Medium   |
| ROL-2 | Party members follow the player instead of wandering                                                          | Medium   |
| ROL-3 | Party members act on their own in combat based on combat preferences                                          | Medium   |
| ROL-4 | Party members can be recruited from the world or assigned from settlement residents                           | Medium   |
| ROL-5 | A resident assigned to the party keeps their resident slot and counts towards the settlement population limit | Medium   |

## Exploration Team

| ID     | Requirements                                                                                                  | Priority |
| ------ | ------------------------------------------------------------------------------------------------------------- | -------- |
| ROL-6  | A settlement can have up to 3 exploration teams                                                               | Medium   |
| ROL-7  | An exploration team can have up to 8 NPCs                                                                     | Medium   |
| ROL-8  | Exploration teams move as a single unit on the world map                                                      | Medium   |
| ROL-9  | Exploration teams do not generate maps; gathering is calculated abstractly each day                           | Medium   |
| ROL-10 | If a player enters the world map tile with an exploration team, the team spawns at the map center             | Medium   |
| ROL-11 | The player chooses which collection skill (Foraging, Chopping, Mining, Digging) each NPC trains (see `SKL-10`) | Medium   |
| ROL-12 | NPCs gain exp in their assigned collection skill each day                                                     | Medium   |
| ROL-13 | Higher collection skills improve the quality and amount of gathered resources                                 | Medium   |
| ROL-14 | Gathered resources are sent to settlement storage when the team returns                                       | Medium   |
| ROL-15 | Exploration teams return home at the end of the week (see [[Requirements/World#Weekly Cycle]])                | Medium   |

## Resident

| ID     | Requirements                                                                          | Priority |
| ------ | ------------------------------------------------------------------------------------- | -------- |
| ROL-16 | Settlement residents work their assigned job each day                                 | Medium   |
| ROL-17 | Each resident gives a passive settlement bonus (see [[Requirements/Settlement]])      | Medium   |
| ROL-18 | Resident jobs: Farming, Lumber, Mining, Fishing, Training, Crafting, Exploration Team | Medium   |
| ROL-19 | Slaves with resident status can be assigned to resident jobs or the active party      | Medium   |

### NPC Roles & Settlement Jobs Catalog

| Role / Job | Assignment Type | Primary Task / Workplace | Primary Benefit / Output | Relevant Skill | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Companion** | Active Party | Follow player, assist in combat | Combat support and party power | Weapon skills (`SKL-11`) | Medium |
| **Exploration Team**| Expedition | World map biomes (`ROL-8`) | Daily biomic gathering yield | Collection skills (`SKL-10`)| Medium |
| **Farming** | Resident Job | Farm plots / soil | Crops, food ingredients, pasture | Cooking / Farming | Medium |
| **Lumber** | Resident Job | Forest / tree groves | Raw logs, lumber materials | Chopping (`SKL-10`) | Medium |
| **Mining** | Resident Job | Mine nodes / rock quarry | Stone blocks, raw ores | Mining (`SKL-10`) | Medium |
| **Fishing** | Resident Job | Water tiles | Fish, marine resources | Survival / Food | Medium |
| **Training** | Resident Job | Training yard / dummy | Passive combat exp growth | Combat skills | Medium |
| **Crafting** | Resident Job | Production stations (`PQU-2`) | Manufactured items and gear | Crafting / Smithing | Medium |
| **Livestock** | Resident Livestock | Settlement pasture (`ROL-30`) | Daily milk (25%) and egg (25%) | Lactation / Egg Laying | Medium |

## Livestock

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| ROL-20 | Livestock in a settlement produce items with a daily base probability (50% miss, 25% milk, 25% egg), auto-deposited  | Medium      |
| ROL-21 | NPCs can be freely converted between resident and livestock status                                                    | Medium      |
| ROL-22 | Masters cannot be demoted to livestock                                                                                | Medium      |
| ROL-23 | When demoted to livestock, an NPC stops contributing to work                                                          | Medium      |
| ROL-24 | Any NPC regardless of species or class can be demoted to livestock                                                    | Medium      |
| ROL-25 | An NPC must be removed from the party before converting them to livestock                                             | Medium      |
| ROL-26 | Livestock cannot join a party                                                                                         | Medium      |
| ROL-27 | Livestock do not count towards the settlement resident cap (see `SAT-3`)                                              | Implemented |
| ROL-28 | Producing milk or eggs multiple times grants the livestock NPC the Lactation or Egg Laying skill                      | Medium      |
| ROL-29 | Each successful production trains the associated skill, increasing daily success rates up to 50% milk and 50% egg    | Medium      |
| ROL-30 | Livestock only attempt daily production when Pasture food is available in the settlement                              | Medium      |
| ROL-31 | NPCs retain their Lactation and Egg Laying skill levels when converted to resident, but skills are inactive at jobs  | Medium      |
| ROL-32 | Lactation and Egg Laying skills are associated with and train Max Stamina when used (see `SKL-2`)                     | Medium      |
| ROL-33 | Player characters can acquire Lactation and Egg Laying skills                                                         | Low         |

# Work

| ID    | Requirements                                                                      | Priority |
| ----- | --------------------------------------------------------------------------------- | -------- |
| WRK-1 | Residents do not walk to stations; daily output is calculated abstractly each day | Medium   |
| WRK-2 | Exploration teams and residents work while the player is away                     | Medium   |
| WRK-3 | Work output is deposited into settlement storage                                  | Medium   |
| WRK-4 | Working trains the NPC's assigned job skill each day                              | Medium   |
| WRK-5 | NPCs eat food daily to gain attribute exp (see `PRG-3`)                            | Medium   |
| WRK-6 | NPCs level up on their own when they have enough exp                              | Medium   |
