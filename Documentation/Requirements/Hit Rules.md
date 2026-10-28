# Hit Rules

- Melee and ranged attacks make a hit check, then a damage check
- Spells and mystical arts make only a damage check
- Spells and mystical arts never miss
- Acc and Eva do not apply to spells and mystical arts
- Def defends against physical damage
- Res defends against spell and mystical art damage

## Hit Check

- ToHit is ToHitBase plus ToHitFix
- ToHitBase is `curve(Acc / 3 + Weapon Skill, 50, 25) + 50`
- ToHitFix is the weapon's hit bonus
- ToEva is Eva × 1.5 for ranged attacks
- ToEva is Eva × 1.25 for melee attacks
- An attack hits if `rnd(ToHit)` is greater than `rnd(ToEva)`
- Otherwise the attack misses
