# Auto Combat

Combat is automatic: once a target is chosen, the character fights on its own using the preferences below. Party members fight automatically too (see `ROL-2`).

| ID    | Requirements                                                                                                                                                                                           | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- |
| ACB-1 | Once a target is chosen, the character keeps fighting on its own                                                                                                                                       | Implemented |
| ACB-2 | Right-clicking an enemy or neutral character chooses it as the target: the character chases it and attacks until it is defeated, then the fight stops (attacks on neutrals make them hostile, see `TEM-12`) | Implemented |
| ACB-3 | Left-clicking an enemy or adjacent neutral character attacks it once (attacking a neutral makes it hostile, see `TEM-12`)                                                                             | Implemented |
| ACB-4 | Left-clicking a tile further away walks to that tile, without chasing the enemy or neutral character if it moves                                                                                    | Implemented |

## Auto Combat Preferences

| ID    | Requirements                                                                                                                                                                                                   | Priority |
| ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- |
| ACB-5 | Attack preference: Melee, Ranged (using the ranged slot weapon), Adaptive (melee when close, ranged when far), Spellsword Spell (melee when close, spells when far), Spellsword Mystical Arts, Spell, Mystical Arts | Medium   |
| ACB-6 | Targeting preference: Lowest HP, Lowest HP percentage, Closest                                                                                                                                                 | Medium   |
| ACB-7 | Chase preference: Chase the target, Switch to another target, Stop                                                                                                                                             | Medium   |
| ACB-8 | A chase stops once the character cannot get any closer to the target, without spending a turn                                                                                                         | Implemented |

### Auto Combat Preferences Catalog

| Preference Category | Option Setting | Combat Behavior / Priority Logic | Status |
| :--- | :--- | :--- | :--- |
| **Attack Style** | Melee | Always engages adjacent targets using equipped melee weapons | Medium |
| **Attack Style** | Ranged | Attacks targets from distance using ranged slot weapon (`EQP-5`) | Medium |
| **Attack Style** | Adaptive | Uses melee when target is adjacent; switches to ranged when far | Medium |
| **Attack Style** | Spellsword (Spell) | Uses melee when adjacent; casts spells when at distance | Medium |
| **Attack Style** | Spellsword (Mystic)| Uses melee when adjacent; activates mystical arts when at distance | Medium |
| **Attack Style** | Spell | Prioritizes spellcasting at range and in melee | Medium |
| **Attack Style** | Mystical Arts | Prioritizes cultivation techniques and mystical arts | Medium |
| **Targeting** | Closest | Selects the enemy character with the smallest tile distance | Medium |
| **Targeting** | Lowest HP | Selects the valid enemy with the lowest absolute HP pool | Medium |
| **Targeting** | Lowest HP % | Selects the enemy with the lowest percentage of max HP | Medium |
| **Chase Action** | Chase | Continues walking along path towards target until adjacent/in range | Medium |
| **Chase Action** | Switch Target | Retargets to the next priority enemy if the current one runs away | Medium |
| **Chase Action** | Stop | Cancels auto-combat if target moves out of immediate engagement | Medium |

# Hit Rules

| ID    | Requirements                                                                                                                 | Priority    |
| ----- | ---------------------------------------------------------------------------------------------------------------------------- | ----------- |
| HIT-1 | Physical attacks, melee and ranged, can miss: hit chance is Acc minus Eva, clamped between 0 and 100 (see `STA-5`, `STA-6`) | Implemented |
| HIT-2 | Spells and mystical arts never miss: Acc and Eva do not apply to them                                                        | Medium      |
| HIT-3 | Res is the only defence against spells and mystical arts (see `STA-8`)                                                       | Medium      |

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
