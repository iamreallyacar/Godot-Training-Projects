# Combat

Melee

- Dual Wield - at least two weapons
- Two Handed - only 1 weapon
- Barehanded - no weapons

## Attack Type

- Melee/Range: Hit Check -> Damage Check
- Spells/Mystical Arts: Damage Check

## Accuracy and Evasion

### ToHit

- ToHit = ToHitBase + ToHitFix
- ToHitBase =
	- curve(Acc, 50, 25) + 50
	- curve(Acc/3 + Weapon Skill, 50, 25) + 50
- ToHitFix =
	- Weapon Hit Bonus

### ToEva

- ToEva = Eva × (if ranged ? 1.5 : 1.25)

### Hit Calculation

- if rnd(ToHit) > rnd(ToEva) ? Hit : Miss

## Attack and Defence




# Hit Rules
