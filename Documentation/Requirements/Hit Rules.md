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
- `curve(a, start, step)` returns `a` if `a <= start`
- Otherwise `curve` makes up to 10 passes, numbered 0 to 9, starting with `num = a`
- In pass `i`, `threshold` is `start + i * step`; if `num <= threshold` the passes stop
- Otherwise `num` becomes `threshold + (num - threshold) * 75 / 100`
- `curve` returns `num` after the passes stop, clamped to the integer range
- ToHitFix is the weapon's hit bonus
- ToEva is Eva × 1.5 for ranged attacks
- ToEva is Eva × 1.25 for melee attacks
- `rnd(n)` is a random whole number from 0 to n - 1
- An attack hits if `rnd(ToHit)` is greater than `rnd(ToEva)`
- A tie misses
- Otherwise the attack misses
