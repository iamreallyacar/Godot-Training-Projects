# NPC Types

Companion respawn is in [[Requirements/Death#Companion Defeat]].

- Unique NPCs respawn 7 in-game days after death
- Settlement residents, pets, slaves and master NPCs respawn 7 in-game days after death
- Regular NPCs stay dead; their settlement spots refill at the end of the week (see `WKC-1`)

# Hostile Behaviour

Friendly companion fighting rules are in `TEM-10`.

- A hostile character next to an enemy attacks it
- A hostile character with no enemies in range steps between adjacent tiles
- Hostile characters autonomously roam and wander across the map

# Goals

- NPCs have equipment goals: buy, find, and equip weapons and armour matching their style
- NPCs have skill training goals
- NPCs have stat development goals

# Recruitment

- Slaves are settlement residents by default (see `AFL-4`) and can be assigned to resident jobs or the active party (see `ROL-3`)
- Regular NPCs can be recruited when Affinity reaches the recruitment threshold (see [[Requirements/Relationships#Affinity]])
- An NPC master cannot be recruited through Affinity (see [[Requirements/Relationships#Player Slave, NPC Master]])
- A newly made master permanently occupies 1 party slot and does not occupy a resident slot
- Offering tribute to an NPC master (maximum once per day) increases Affinity towards the player (see `INV-8`, `INV-9`)
- Reaching the Devoted (+4) Affinity tier officially makes the master a settlement resident and frees their forced party slot

# Affiliation

- NPCs track a Companion Type attribute: slave, pet, master, or regular (unaffiliated)
- NPCs track a Resident Status attribute: resident, livestock, or none (unaffiliated)
- NPCs track an Assignment attribute: active party, settlement job, exploration team, or none
- Acquired pets and slaves are set to resident status by default, except hatched offspring pets which start as livestock
- An acquired master NPC has resident status none until reaching the Devoted (+4) Affinity tier (see `RCT-6`)
- Removing an NPC from a settlement sets their role and resident status to none
- When a non-unique unaffiliated NPC is removed from a settlement, they become Neutral and disappear from the map

# Assignments and Status

An NPC with resident status can have one assignment: active party, exploration team, or a settlement job. Livestock cannot be assigned to jobs or the party.

## Party Member

- A party can have up to 8 companion NPCs as a maximum hard limit
- Party members follow the player instead of wandering
- Party members act on their own in combat based on combat preferences
- Party members can be recruited from the world or assigned from settlement residents
- A resident assigned to the party keeps their resident slot and counts towards the settlement population limit

## Exploration Team

- A settlement can have up to 3 exploration teams
- An exploration team can have up to 8 NPCs
- Exploration teams move as a single unit on the world map
- Exploration teams do not generate maps; gathering is calculated abstractly each day
- If a player enters the world map tile with an exploration team, the team spawns at the map center
- The player chooses which collection skill (Foraging, Chopping, Mining, Digging) each NPC trains (see `SKL-10`)
- NPCs gain exp in their assigned collection skill each day
- Higher collection skills improve the quality and amount of gathered resources
- Gathered resources are sent to settlement storage when the team returns
- Exploration teams return home at the end of the week (see [[Requirements/World#Weekly Cycle]])

## Resident

- Settlement residents work their assigned job each day
- Each resident gives a passive settlement bonus (see [[Requirements/Settlement]])
- Resident jobs: Farming, Lumber, Mining, Fishing, Training, Crafting, Exploration Team
- Slaves with resident status can be assigned to resident jobs or the active party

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

- Livestock in a settlement produce items with a daily base probability (50% miss, 25% milk, 25% egg), auto-deposited
- NPCs can be freely converted between resident and livestock status
- Masters cannot be demoted to livestock
- When demoted to livestock, an NPC stops contributing to work
- Any NPC regardless of species or class can be demoted to livestock
- An NPC must be removed from the party before converting them to livestock
- Livestock cannot join a party
- Livestock do not count towards the settlement resident cap (see `SAT-3`)
- Producing milk or eggs multiple times grants the livestock NPC the Lactation or Egg Laying skill
- Each successful production trains the associated skill, increasing daily success rates up to 50% milk and 50% egg
- Livestock only attempt daily production when Pasture food is available in the settlement
- NPCs retain their Lactation and Egg Laying skill levels when converted to resident, but skills are inactive at jobs
- Lactation and Egg Laying skills are associated with and train Max Stamina when used (see `SKL-2`)
- Player characters can acquire Lactation and Egg Laying skills

# Work

- Residents do not walk to stations; daily output is calculated abstractly each day
- Exploration teams and residents work while the player is away
- Work output is deposited into settlement storage
- Working trains the NPC's assigned job skill each day
- NPCs eat food daily to gain attribute exp (see `PRG-3`)
- NPCs level up on their own when they have enough exp
