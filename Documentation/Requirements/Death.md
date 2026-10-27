# Death

## Player Defeat

| ID    | Requirements                                                                                                     | Priority    |
| ----- | ---------------------------------------------------------------------------------------------------------------- | ----------- |
| DTH-1 | Defeated players wake up immediately at their home settlement (see [[Requirements/Settlement#Home Settlement]]) | Implemented |
| DTH-2 | Defeat ends the fight and clears queued actions                                                                  | Implemented |
| DTH-3 | A defeated player never loses items                                                                              | Implemented |
| DTH-4 | Defeated players wake up with full HP and full energy, able to act right away                                   | Implemented |
| DTH-5 | Defeat returns all living (undefeated) party members to the home settlement with the player                     | Medium      |

## Player Death Penalties

| ID     | Requirements                                                                                             | Priority |
| ------ | -------------------------------------------------------------------------------------------------------- | -------- |
| DTH-6  | Death in the first 90 days has no penalties                                                              | Low      |
| DTH-7  | A player's first death after day 90 gives +1 humiliation (see [[Requirements/Relationships#Humiliation]]) | Low      |
| DTH-8  | Humiliation from dying grows slightly with every further death                                           | Low      |
| DTH-9  | Each death after day 90 lowers one random stat by up to 5, picked from stats that increase from food     | Low      |
| DTH-10 | The stat penalty permanently reduces that stat's level                                                   | Low      |

## Companion Defeat

| ID     | Requirements                                                                                                                                         | Priority |
| ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| DTH-11 | Defeated party members, slaves, and pets respawn 7 days after death, independent of the weekly reset (see [[Requirements/NPC AI#NPC Types\|NPT-2]]) | Medium   |
| DTH-12 | Visiting a healer in a town respawns them immediately (see [[Requirements/Settlement#NPC Roles\|NST-1]])                                             | Medium   |
| DTH-13 | NPCs suffer no penalty for dying                                                                                                                     | Medium   |
| DTH-14 | Defeated party members do not return immediately with the player and must wait out their 7-day respawn timer (see `DTH-11`)                           | Medium   |
