# Teams

## Team Rules

| ID    | Requirements                                                                                                          | Priority    |
| ----- | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| TEM-1 | Teams: Player, Friendly, Neutral, Hostile                                                                             | Implemented |
| TEM-2 | Hostiles are enemies of Players and Friendlies                                                                        | Implemented |
| TEM-3 | Neutrals are nobody's enemy                                                                                           | Implemented |
| TEM-4 | A character cannot share a tile with an enemy                                                                         | Implemented |
| TEM-5 | Hostiles cannot share tiles with each other                                                                           | Implemented |
| TEM-6 | Player and Friendly characters can share a tile                                                                       | Implemented |
| TEM-7 | UI labels display character names colored by team: green for Player and Friendly, red for Hostile, white for Neutral  | Implemented |

## Friendly Team

| ID    | Requirements                                                   | Priority |
| ----- | -------------------------------------------------------------- | -------- |
| TEM-8 | Party members are on the Friendly team                         | Medium   |
| TEM-9 | Pets, slaves and the player's master are on the Friendly team | Medium   |

## Hostility

| ID     | Requirements                                                                                               | Priority    |
| ------ | ---------------------------------------------------------------------------------------------------------- | ----------- |
| TEM-10 | Friendlies automatically fight Hostiles without waiting for the player                                     | High        |
| TEM-11 | Players and Friendlies cannot attack members of their own or allied team (see [[Requirements/Relationships#Challenge Duels]]) | Implemented |
| TEM-12 | Attacking a Neutral makes it Hostile, even on a miss                                                       | Implemented |
| TEM-13 | Character overhead names in the world are colored by team: green for Player and Friendly, red for Hostile, white for Neutral | Medium      |
