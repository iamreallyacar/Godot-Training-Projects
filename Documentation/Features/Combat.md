# Auto Combat

Combat is automatic: once a target is chosen, the character fights on its own using the preferences below. Party members fight automatically too (see `ROL-12`).

- `ACB-1` Once a target is chosen, the character keeps fighting on its own - [Implemented]
- `ACB-2` Right-clicking an enemy chooses it as the target: the character chases it and attacks until it is defeated, then the fight stops - [Implemented]
- `ACB-8` A chase stops once the character can't get any closer to the target, without spending a turn - [Implemented]
- `ACB-3` Targeting preference: Lowest HP, Lowest HP percentage, or Closest - [Medium]
- `ACB-4` Chase preference, for when the target is out of range: Chase the target, Switch to another target, or Stop - [Medium]
- `ACB-6` Left-clicking an enemy beside the player attacks it once - [Implemented]
- `ACB-7` Left-clicking an enemy further away walks to the tile clicked, without chasing the enemy if it moves - [Implemented]
- `ACB-5` Attack preference: - [Medium]
	- Melee: always melee
	- Ranged: always ranged, using the weapon in the ranged slot
	- Adaptive: melee when close, ranged when far
	- Spellsword (Spell): melee when close, spells when far
	- Spellsword (Mystical Arts): melee when close, mystical arts when far
	- Spell: always use spells
	- Mystical Arts: always use mystical arts

# Hit Rules

Magic users get no weapon or wielding style bonuses to damage; never missing balances that.

- `HIT-1` Physical attacks, melee and ranged, can miss: Acc against Eva (see `STA-5`, `STA-6`) - [Implemented]
- `HIT-2` Spells and mystical arts never miss: Acc and Eva do not apply to them - [Medium]
- `HIT-3` Res is the only defence against spells and mystical arts (see `STA-8`) - [Medium]

# Death

Death should be easy to recover from, but not so lenient that players stop trying to avoid it.

## Player Defeat

- `DTH-1` Defeated players wake up immediately at their home settlement (see [[Features/Settlement#Home Settlement]]) - [Implemented]
- `DTH-15` Defeated players can act as soon as they wake up - [Implemented]
- `DTH-10` Defeat ends the fight - [Implemented]
- `DTH-11` Defeat returns all of the player's party members to the home settlement with them - [Medium]
- `DTH-3` A defeated player never loses items, because that is luck-based and unfair (a stack of blocks versus a main weapon) - [Implemented]
- `DTH-4` Death in the first 90 days has no penalties, giving new players a period to experiment - [Low]
- `DTH-5` A player's first death gives +1 humiliation (on the same meter as [[Features/Relationships#Humiliation]]) - [Low]
- `DTH-12` The humiliation from dying grows slightly with every further death - [Low]
- `DTH-6` Each death lowers one random stat by up to 5 - [Low]
- `DTH-13` The stat lowered by death is picked from the easier-to-increase stats - [Low]
- `DTH-7` The stat penalty permanently reduces the attribute's current level (stats in general are easy to increase with food) - [Low]

Challenge duels are not deaths, see [[Features/Relationships#Challenge Duels]].

## Companion Defeat

- `DTH-8` Party members, slaves and pets respawn 7 days after death, on their own timer independent of the weekly reset - [Medium]
- `DTH-14` Visiting a healer in a town respawns them immediately (see [[Features/NPC AI#NPC Types]]) - [Medium]
- `DTH-9` NPCs suffer no penalty for dying, because the player can't fully control them - [Medium]
