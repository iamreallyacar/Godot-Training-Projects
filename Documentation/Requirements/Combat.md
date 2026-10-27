# Combat

Wielding Style

if more than one weapon:
- Dual Wield
elif has one shield:
- Shield
elif has one weapon:
- Two Handed
elif has no weapon or shield:
- Barehanded

- Wielding Style only considers hand slots

## Attack Type

- Melee/Range: Hit Check -> Damage Check
- Spells/Mystical Arts: Damage Check

## Hit Rules

### ToHit

- ToHit = ToHitBase + ToHitFix
- ToHitBase =
	- curve(Acc/3 + Weapon Skill, 50, 25) + 50
- ToHitFix =
	- Weapon Hit Bonus

### ToEva

- ToEva = Eva × (if ranged ? 1.5 : 1.25)

### Hit Calculation

- if rnd(ToHit) > rnd(ToEva) ? Hit : Miss

## Attack and Defence

