# Auto Combat

- Auto Combat is initiated when right clicking a hostile or neutral target
- Auto Combat will allow PCs to fight on their own based on Auto Combat Settings
- Auto Combat stops when the target or PC is defeated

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
