# Terminology

| ID    | Requirements                                                                | Priority |
| ----- | --------------------------------------------------------------------------- | -------- |
| TRM-1 | A Map is any explorable area (see [[Requirements/World#Maps]])              | Medium   |
| TRM-2 | A Settlement is any map claimed by a faction or player                      | Medium   |
| TRM-3 | Base Building is building and modifying structures in a settlement          | Medium   |

# Claiming a Settlement

| ID    | Requirements                                                                                | Priority    |
| ----- | ------------------------------------------------------------------------------------------- | ----------- |
| CLM-1 | Every playthrough starts with one fixed starting settlement owned by the player             | Implemented |
| CLM-2 | Claiming a map requires a Land Deed item                                                    | Medium      |
| CLM-3 | A map is claimed by going to its tile on the world map, entering the map, and claiming it   | Medium      |
| CLM-4 | Players can own multiple settlements                                                        | Medium      |
| CLM-5 | Claiming a settlement lets the player assign residents to jobs and housing                 | Medium      |
| CLM-6 | Claiming a settlement enables automated production at crafting stations                    | Medium      |
| CLM-7 | Claimed settlements do not reset weekly (see `WKC-2`)                                        | Implemented |
| CLM-8 | The player can designate one settlement as their Home Settlement                            | Implemented |
| CLM-9 | Settlements claimed or acquired by any player are owned jointly by all players              | Medium      |

# Home Settlement

Defeated players wake up at their Home Settlement (see `DTH-1`).

| ID    | Requirements                                                                  | Priority    |
| ----- | ----------------------------------------------------------------------------- | ----------- |
| HOM-1 | The starting settlement is the default Home Settlement                        | Implemented |
| HOM-2 | NPCs with resident status count towards Home Settlement population (see `AFL-2`); livestock do not | Implemented |
| HOM-3 | New games spawn the player at the center of their Home Settlement                                  | Implemented |
| HOM-4 | In multiplayer, all players start bound to the initial starting settlement                         | Medium      |
| HOM-5 | Players can change their individual Home Settlement to any player-owned settlement                | Medium      |

# Settlement Attributes

| ID    | Requirements                                                                                                   | Priority    |
| ----- | -------------------------------------------------------------------------------------------------------------- | ----------- |
| SAT-1 | Settlements track owning Faction                                                                               | Implemented |
| SAT-2 | Settlements track current and max Fertility, deciding crop growth capacity                                    | Implemented |
| SAT-3 | Settlements track current and max Population (NPCs with resident status: `AFL-2`; livestock excluded: `ROL-28`) | Implemented |

# Building

Building parts are in [[Requirements/Objects#Building Parts]].

| ID    | Requirements                                                                                  | Priority |
| ----- | --------------------------------------------------------------------------------------------- | -------- |
| BLD-1 | Building can be done on any map (maps that are not settlements reset weekly, see `WKC-2`)     | High     |
| BLD-2 | Permanent facilities, stations, and houses require claimed land to avoid being reset (see `WKC-6`) | High     |
| BLD-3 | Construction permissions apply everywhere on player-owned land                               | Medium   |
| BLD-4 | All players have permission to construct on player-owned settlements                          | Medium   |

# Ladders

| ID    | Requirements                                                                  | Priority |
| ----- | ----------------------------------------------------------------------------- | -------- |
| LAD-1 | Ladders can be bought or crafted                                              | Low      |
| LAD-2 | Placing a ladder against an inside wall creates an upper floor                | Low      |
| LAD-3 | Walls of a room with a ladder cannot be mined or dismantled                   | Low      |
| LAD-4 | A ladder cannot be removed until the upper floor is completely empty          | Low      |

# Production Queue

| ID    | Requirements                                                                                 | Priority |
| ----- | -------------------------------------------------------------------------------------------- | -------- |
| PQU-1 | Crafting orders can be queued at production stations in a claimed settlement                 | Medium   |
| PQU-2 | Residents assigned to Crafting jobs are assigned to production stations through the Settlement Management Board (see `ROL-19`) | Medium   |
| PQU-3 | Queued production progresses at the end of each day (see `WRK-1`)                             | Medium   |
| PQU-4 | Finished items are sent to settlement storage                                                | Medium   |

# Storage

| ID    | Requirements                                                                          | Priority |
| ----- | ------------------------------------------------------------------------------------- | -------- |
| SST-1 | Storage containers have a Share toggle allowing residents to deposit or take items   | Low      |
| SST-2 | Storage containers can filter allowed item types                                      | Low      |
| SST-3 | Storage containers have a Priority setting to decide deposit order                    | Low      |

# Residents and Livestock

Resident and livestock roles are in [[Requirements/NPC AI#Roles]].

# NPC Settlements

NPC settlement map sizes are in [[Requirements/World#Map Sizes|MAP-6]]. Weekly replacement of deceased fixed-role NPCs is in [[Requirements/World#Weekly Cycle|WKC-1]].

## NPC Roles

| ID    | Requirements                                                                                      | Priority |
| ----- | ------------------------------------------------------------------------------------------------- | -------- |
| NST-1 | NPC settlements contain Healer NPCs that revive defeated companions (see `DTH-12`)                | Medium   |
| NST-2 | NPC settlements contain Merchant NPCs that trade items using Moni (see `CUR-2`)                   | Medium   |
| NST-3 | NPC settlements contain Slave Merchant NPCs that sell slaves (see `COM-3`)                        | Low      |
| NST-4 | NPC settlements contain Adventurer NPCs available for duels (see `DUL-4`)                         | Medium   |
| NST-5 | NPC settlements contain Townsfolk NPCs with fixed roles that refill weekly on reset (see `WKC-1`) | Medium   |
| NST-6 | NPC settlements contain Pet Merchant NPCs that sell pets (see `COM-7`)                            | Low      |
| NST-7 | NPC settlements contain Therapist NPCs that treat Humiliation (see [[Requirements/Relationships#Therapy|HUM-4]]) | Low      |
