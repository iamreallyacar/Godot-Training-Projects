# Arithmetic

These functions and rules are used by the other requirement files.

- All division in the requirement formulas is integer division: the remainder is dropped
- The exceptions are the length of a turn (see [[Requirements/Turn Rules#Next Turn]]) and the tick rate (see [[Requirements/Turn Rules#Pacing]])
- `curve` drops the remainder in every pass

## Percentage Modifiers

- Percentage modifiers to a value add together
- They apply after flat bonuses: `(base + flat bonuses) × (1 + sum of percentages)`
- A stat lowered by percentage modifiers never falls below 0, attribute levels and maxima such as Max HP included (for example Humiliation 100, Starvation and Fatigue together lower attributes by 150%, which gives 0), except SPD, which never falls below 10 (see [[Requirements/Stats#Attributes]])

## curve

- `curve(a, start, step, rate)` returns `a` if `a <= start`
- `rate` is optional and defaults to 75
- Otherwise `curve` makes up to 10 passes, numbered 0 to 9, starting with `num = a`
- In pass `i`, `threshold` is `start + i * step`; if `num <= threshold` the passes stop
- Otherwise `num` becomes `threshold + (num - threshold) * rate / 100`
- `curve` returns `num` after the passes stop, clamped to the integer range

## rnd

- `rnd(n)` is a random whole number from 0 to n - 1

## roll

- `roll(count, sides, bonus)` is the sum of `count` dice, each a random whole number from 1 to `sides`, plus `bonus`
