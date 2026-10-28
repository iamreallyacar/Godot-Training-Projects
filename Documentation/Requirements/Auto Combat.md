# Auto Combat

Relations (Enemy, Neutral, Friendly) are in [[Requirements/Teams]].

- Auto Combat starts when the player right-clicks an Enemy
- The clicked character becomes the target
- The character chases the target and attacks it on its own
- Auto Combat follows the Auto Combat Preferences
- Auto Combat stops when the target is defeated
- Auto Combat stops when the character is defeated
- Attacking a Neutral NPC makes it an Enemy of the attacker's group (see [[Requirements/Teams#Attacking]])

## Single Attacks

- Left-clicking an Enemy attacks it once
- Left-clicking a tile further away walks to that tile
- Walking this way does not chase an Enemy that moves
- Middle-clicking a Neutral or Friendly character opens a context menu
- The context menu has an Attack option

## Auto Combat Preferences

- The attack preference is one of: Melee, Ranged, Adaptive, Spellsword Spell, Spellsword Mystical Arts, Spell, Mystical Arts
- The targeting preference is one of: Lowest HP, Lowest HP percentage, Closest
- The chase preference is one of: Chase, Switch Target, Stop
- A chase stops once the character cannot get any closer to the target
- That stop spends no turn

| Category | Option | Behavior |
| :--- | :--- | :--- |
| **Attack** | Melee | Always engages adjacent targets using equipped melee weapons |
| **Attack** | Ranged | Attacks targets from a distance using the ranged slot weapon |
| **Attack** | Adaptive | Uses melee when the target is adjacent, ranged when far |
| **Attack** | Spellsword Spell | Uses melee when adjacent, casts spells at a distance |
| **Attack** | Spellsword Mystical Arts | Uses melee when adjacent, activates mystical arts at a distance |
| **Attack** | Spell | Prioritizes spellcasting at range and in melee |
| **Attack** | Mystical Arts | Prioritizes cultivation techniques and mystical arts |
| **Targeting** | Closest | Selects the enemy with the smallest tile distance |
| **Targeting** | Lowest HP | Selects the enemy with the lowest absolute HP |
| **Targeting** | Lowest HP percentage | Selects the enemy with the lowest percentage of max HP |
| **Chase** | Chase | Keeps walking towards the target until adjacent or in range |
| **Chase** | Switch Target | Retargets to the next priority enemy if the current one runs away |
| **Chase** | Stop | Cancels Auto Combat if the target moves out of immediate engagement |
