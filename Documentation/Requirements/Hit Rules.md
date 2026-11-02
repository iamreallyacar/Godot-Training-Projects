# Hit Rules

- Melee and ranged attacks make a hit check, then a damage check
- Protection defends against physical damage (see [[Requirements/Hit Rules#Protection Reduction]])

## Arithmetic

- `curve`, `rnd`, `roll` and integer division are in [[Requirements/Arithmetic]]

## Hit Check

- ToHit is ToHitBase plus ToHitFix
- ToHitBase is `curve(floor(DEX / 4) + floor(Parent Attribute / 3) + Weapon Skill, 50, 25) + 50`
- Parent Attribute is the attribute that the weapon's skill trains (see [[Requirements/Skills#Skill Catalog]])
- ToHitFix is the weapon's hit bonus
- Weapon an attack uses when several are wielded: [?]; swings per attack action: [?]
- ToEva is `curve(floor(Target PER / 3) + Target Evasion Skill, 50, 10) + Target Dodge + 25`
- Dodge is the Target's Dodge: the sum from its worn armor and shields, or 0 without equipment (see [[Requirements/Equipment#Armor]])
- EvaMultiplier is 150 for ranged attacks and 125 for melee attacks
- A negative Parent Attribute, DEX, PER, Weapon Skill, Evasion Skill or Dodge fails loudly
- A negative ToHit or ToEva fails loudly
- An attack hits if `rnd(ToHit)` is greater than `rnd(ToEva × EvaMultiplier / 100)`; ToEva is multiplied by EvaMultiplier before the division
- A tie misses
- Otherwise the attack misses

## Damage Check

- A physical attack's base roll is `roll(Dice Count, Dice Sides, Bonus)` of its weapon (see [[Requirements/Equipment#Weapons]])
- [Provisional] The base roll of an attack without a weapon (Barehanded) is `roll(Barehanded Dice Count, Barehanded Dice Sides, 0)`
- [Provisional] Barehanded Dice Base is `floor(Barehanded Skill / 4) + 4`
- [Provisional] Barehanded Dice Count is `floor(Barehanded Dice Base / 10) + 1`
- [Provisional] Barehanded Dice Sides is `floor(Barehanded Dice Base / Barehanded Dice Count) + 1`
- [Provisional] For a Barehanded attack, Weapon Skill is the Barehanded skill, Parent Attribute is WIL and ToHitFix is 0
- Parent Attribute and Weapon Skill are those of the weapon used (see [[Requirements/Hit Rules#Hit Check]])
- Raw Damage is `base roll × (60 + 2 × Parent Attribute + Weapon Skill) / 100`
- Effective Protection is `Protection + Armor Skill + DEX / 10`
- Protection, Armor Skill and DEX are the Target's

### Protection Reduction

- Protection reduces Raw Damage in two layers: a hyperbolic layer, then a flat layer
- If Effective Protection is 0 or less, the Protection Reduction formulas use 0 in its place
- A target with 0 or less Effective Protection therefore takes no amplified damage and loses exactly 1 damage to the Armor Roll
- Reduced Damage is `Raw Damage × 100 / (100 + Effective Protection)`
- Armor Dice Base is `floor(Effective Protection / 4)`
- Armor Dice Count is `floor(Armor Dice Base / 10) + 1`
- Armor Dice Sides is `floor(Armor Dice Base / Armor Dice Count) + 1`
- Armor Roll is `roll(Armor Dice Count, Armor Dice Sides, 0)`
- Final Damage is Reduced Damage minus Armor Roll, and is never less than 0
