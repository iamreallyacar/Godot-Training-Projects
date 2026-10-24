# NPC Types

Companion respawn is in [[Requirements/Combat#Companion Defeat]].

| ID    | Requirements                                                                                           | Priority |
| ----- | ------------------------------------------------------------------------------------------------------ | -------- |
| NPT-1 | Unique NPCs respawn 7 in-game days after death                                                         | Low      |
| NPT-2 | Settlement residents, pets, slaves and master NPCs respawn 7 in-game days after death                  | Medium   |
| NPT-3 | Regular NPCs stay dead; their settlement spots refill at the end of the week (see `WKC-1`)             | Medium   |

# Hostile Behaviour

Friendly companion fighting rules are in `TEM-10`.

| ID    | Requirements                                                               | Priority    |
| ----- | -------------------------------------------------------------------------- | ----------- |
| HOS-1 | A hostile character next to an enemy attacks it                            | Implemented |
| HOS-2 | A hostile character with no enemies in range steps between adjacent tiles  | Implemented |
| HOS-3 | Hostile characters autonomously roam and wander across the map             | Low         |

# Goals

| ID    | Requirements                                                                       | Priority |
| ----- | ---------------------------------------------------------------------------------- | -------- |
| GOL-1 | NPCs have equipment goals: buy, find, and equip weapons and armour matching their style | Low      |
| GOL-2 | NPCs have skill training goals                                                     | Low      |
| GOL-3 | NPCs have stat development goals                                                   | Low      |

# Recruitment

| ID    | Requirements                                                                                                                 | Priority |
| ----- | ---------------------------------------------------------------------------------------------------------------------------- | -------- |
| RCT-1 | Slaves are settlement residents by default (see `AFL-4`) and can be assigned to resident jobs or the active party (see `ROL-5`) | Medium   |
| RCT-2 | Regular NPCs can be recruited when Affinity reaches the recruitment threshold (see [[Requirements/Relationships#Affinity]])        | Medium   |
| RCT-3 | An NPC master cannot be recruited through Affinity (see [[Requirements/Relationships#Player Slave, NPC Master]])              | Medium   |
| RCT-4 | A newly made master permanently occupies 1 party slot and does not occupy a resident slot                                    | Medium   |
| RCT-5 | Offering tribute to an NPC master (maximum once per day) increases the Submission meter                                      | Medium   |
| RCT-6 | Reaching Tier 5 Submission (401–500 points) officially makes the master a settlement resident and frees their forced party slot | Medium   |
| RCT-7 | The Submission meter ranges from 0 to 500 across 5 tiers: Tier 1 (0–100, Equal), Tier 2 (101–200), Tier 3 (201–300), Tier 4 (301–400), and Tier 5 (401–500) | Medium |

# Affiliation

| ID    | Requirements                                                                                                          | Priority |
| ----- | --------------------------------------------------------------------------------------------------------------------- | -------- |
| AFL-1 | NPCs track a Companion Type attribute: slave, pet, master, or regular (unaffiliated)                | Medium   |
| AFL-2 | NPCs track a Resident Status attribute: resident, livestock, or none (unaffiliated)                                    | Implemented |
| AFL-3 | NPCs track an Assignment attribute: active party, settlement job, exploration team, or none                           | Medium   |
| AFL-4 | Acquired pets and slaves are set to resident status by default, except hatched offspring pets which start as livestock | Medium   |
| AFL-5 | An acquired master NPC has resident status none until the Submission/Devotion meter is filled (see `RCT-6`)           | Medium   |
| AFL-6 | Removing an NPC from a settlement sets their role and resident status to none                                         | Medium   |
| AFL-7 | When a non-unique unaffiliated NPC is removed from a settlement, they become Neutral and disappear from the map        | Medium   |

# Assignments and Status

An NPC with resident status can have one assignment: active party, exploration team, or a settlement job. Livestock cannot be assigned to jobs or the party.

## Party Member

| ID    | Requirements                                                                                                          | Priority |
| ----- | --------------------------------------------------------------------------------------------------------------------- | -------- |
| ROL-1 | A party can have up to 8 companion NPCs as a maximum hard limit                                                       | Medium   |
| ROL-3 | Party members follow the player instead of wandering                                                                  | Medium   |
| ROL-4 | Party members act on their own in combat based on combat preferences                                                  | Medium   |
| ROL-5 | Party members can be recruited from the world or assigned from settlement residents                                   | Medium   |
| ROL-6 | A resident assigned to the party keeps their resident slot and counts towards the settlement population limit         | Medium   |

Removed:
- `ROL-2` Having more than 8 companions slows party movement speed - [Medium] (8 is hard cap)

## Exploration Team

| ID     | Requirements                                                                                                          | Priority |
| ------ | --------------------------------------------------------------------------------------------------------------------- | -------- |
| ROL-7  | A settlement can have up to 3 exploration teams                                                                       | Medium   |
| ROL-8  | An exploration team can have up to 8 NPCs                                                                             | Medium   |
| ROL-9  | Exploration teams move as a single unit on the world map                                                              | Medium   |
| ROL-10 | Exploration teams do not generate maps; gathering is calculated abstractly each day                                   | Medium   |
| ROL-11 | If a player enters the world map tile with an exploration team, the team spawns at the map center                     | Medium   |
| ROL-12 | The player chooses which collection skill (Foraging, Chopping, Mining, Digging) each NPC trains (see `SKL-10`)        | Medium   |
| ROL-13 | NPCs gain exp in their assigned collection skill each day                                                             | Medium   |
| ROL-14 | Higher collection skills improve the quality and amount of gathered resources                                         | Medium   |
| ROL-15 | Gathered resources are sent to settlement storage when the team returns                                               | Medium   |
| ROL-16 | Exploration teams return home at the end of the week (see [[Requirements/World#Weekly Cycle]])                        | Medium   |

## Resident

| ID     | Requirements                                                                                         | Priority |
| ------ | ---------------------------------------------------------------------------------------------------- | -------- |
| ROL-17 | Settlement residents work their assigned job each day                                                | Medium   |
| ROL-18 | Each resident gives a passive settlement bonus (see [[Requirements/Settlement]])                     | Medium   |
| ROL-19 | Resident jobs: Farming, Lumber, Mining, Fishing, Training, Crafting, Exploration Team                | Medium   |
| ROL-20 | Slaves with resident status can be assigned to resident jobs or the active party                     | Medium   |

## Livestock

| ID     | Requirements                                                                                                          | Priority |
| ------ | --------------------------------------------------------------------------------------------------------------------- | -------- |
| ROL-21 | Livestock in a settlement produce items with a daily base probability (50% miss, 25% milk, 25% egg), auto-deposited  | Medium   |
| ROL-22 | NPCs can be freely converted between resident and livestock status                                                    | Medium   |
| ROL-23 | Masters cannot be demoted to livestock                                                                                | Medium   |
| ROL-24 | When demoted to livestock, an NPC stops contributing to work                                                          | Medium   |
| ROL-25 | Any NPC regardless of species or class can be demoted to livestock                                                    | Medium   |
| ROL-26 | An NPC must be removed from the party before converting them to livestock                                             | Medium   |
| ROL-27 | Livestock cannot join a party                                                                                         | Medium   |
| ROL-28 | Livestock do not count towards the settlement resident cap (see `SAT-3`)                                              | Implemented |
| ROL-29 | Producing milk or eggs multiple times grants the livestock NPC the Lactation or Egg Laying skill                      | Medium   |
| ROL-30 | Each successful production trains the associated skill, increasing daily success rates up to 50% milk and 50% egg    | Medium   |
| ROL-31 | Livestock only attempt daily production when Pasture food is available in the settlement                              | Medium   |
| ROL-32 | NPCs retain their Lactation and Egg Laying skill levels when converted to resident, but skills are inactive at jobs  | Medium   |
| ROL-33 | Lactation and Egg Laying skills are associated with and train Max Stamina when used (see `SKL-2`)                     | Medium   |
| ROL-34 | Player characters can acquire Lactation and Egg Laying skills                                                         | Low      |

# Work

| ID    | Requirements                                                                      | Priority |
| ----- | --------------------------------------------------------------------------------- | -------- |
| WRK-1 | Residents do not walk to stations; daily output is calculated abstractly each day | Medium   |
| WRK-2 | Exploration teams and residents work while the player is away                     | Medium   |
| WRK-3 | Work output is deposited into settlement storage                                  | Medium   |
| WRK-4 | Working trains the NPC's assigned job skill each day                              | Medium   |
| WRK-5 | NPCs eat food daily to gain attribute exp (see `PRG-3`)                            | Medium   |
| WRK-6 | NPCs level up on their own when they have enough exp                              | Medium   |
