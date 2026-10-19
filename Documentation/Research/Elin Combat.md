# Elin Combat System Breakdown

Reference notes decompiled from Elin (`AttackProcess.cs` and `Card.cs`) in `/home/amia/Dissect/elin/src/Elin/`.

## 1. Damage Calculation Pipeline

### Step 1: Base Dice Roll
Weapons roll traditional RPG dice:
- `dNum`: Number of dice (e.g. 2)
- `dDim`: Dice sides / dimension (e.g. 6)
- `dBonus`: Flat damage addition
- Base roll = `Dice.Roll(dNum, dDim, dBonus)`
- Ammo adds its own dice roll: `+ Dice.Roll(dNumAmmo, dDimAmmo, dBonusAmmo)`

### Step 2: Damage Multiplier (dMulti)
Scaled by character attributes and weapon skill level:
```csharp
dMulti = 0.6f + (parentAttribute + weaponSkill / 2 + attributeBonus) / 50f;
```
Two-handed style provides a massive scaling boost:
```csharp
if (attackStyle == AttackStyle.TwoHand) {
    dMulti = dMulti * 1.5f + 0.1f * Mathf.Sqrt(Mathf.Max(0, TwoHandSkill));
}
```
Distance modifier for ranged attacks:
```csharp
distMod = Mathf.Max(115 - 10 * Mathf.Abs(distance - toolRange.BestDist) * 100 / (100 + weapon.AccuracyEnc * 10), 80);
dMulti = dMulti * distMod / 100f;
```

Raw outgoing damage before protection:
```csharp
long rawDamage = (long)(dMulti * baseDiceRoll * dmgMulti);
```

### Step 3: Target Protection (Card.ApplyProtection)
Target armor uses two sequential mitigation layers:

```csharp
int effectivePV = PV + ArmorSkill + DEX / 10;

// Layer 1: Percentage Mitigation (Hyperbolic curve)
if (effectivePV > 0) {
    dmg = dmg * 100 / Mathf.Max(100 + effectivePV, 1);
}

// Layer 2: Flat Armor Dice Roll (Subtracted from remaining damage)
int num3 = effectivePV / 4;
int dNum = num3 / 10 + 1;
int dSides = num3 / dNum + 1;
long armorRoll = Dice.Roll(dNum, dSides, 0, this);

dmg -= armorRoll;
if (dmg < 0) dmg = 0;
```
Key notes:
- At 100 effective PV, damage is cut by 50% in Layer 1, then further reduced by Layer 2 dice.
- At 200 effective PV, damage is cut by 66% in Layer 1, then further reduced by Layer 2 dice.

### Step 4: Armor Penetration
A percentage of damage (0% to 100%) ignores Layer 1 and Layer 2:
```csharp
long penetrationDamage = rawDamage * penetration / 100;
long mitigatableDamage = rawDamage - penetrationDamage;
long finalDamage = target.ApplyProtection(mitigatableDamage) + penetrationDamage;
```

---

## 2. Accuracy (toHit) vs Evasion (DV)

### toHit Calculation
```csharp
toHitBase = Curve((DEX / 4) + (weaponSkillParent / 3) + weaponSkill, 50, 25) + 50;
toHit = (toHitBase + toHitFix) * (100 + AccModifiers) / 100;
```
Dual Wield penalty:
```csharp
// Penalizes subsequent attacks based on Dual Wield skill
toHit = toHit * 100 / (100 + (attackIndex + 1) * penaltyRate + attackIndex * DualWieldMitigation);
```

### Evasion Calculation
```csharp
evasion = Curve((PER / 3) + EvasionSkill, 50, 10) + target.DV + 25;
```

### Opposed Roll (CalcHit)
```csharp
// 5% auto-hit and 5% auto-miss
if (Random(20) == 0) return true;
if (Random(20) == 0) return false;

if (toHit < 1) return false;
if (evasion < 1) return true;

// Opposed random roll
int evasionMultiplier = IsRanged ? 150 : 125;
if (Random(toHit) < Random(evasion * evasionMultiplier / 100)) {
    return false; // Miss
}

return true; // Hit
```

---

## 3. Critical Hits
- Critical hits automatically bypass the evasion check (guaranteed hit).
- Forces weapon damage dice to roll the maximum possible value (`Dice.RollMax`).
- Martial arts / unarmed critical hits gain an additional 1.25x damage multiplier.
- Triggered by crit rate element (Eye of Mind / Marksman) or special conditions (sleeping targets, ambush).

---

## 4. Weapon Skills and Styles

Elin distinguishes between Weapon Types and Attack Styles:

1. **Weapon Category Skills**:
   - Short sword, Long sword, Axe, Blunt, Polearm, Scythe, Bow, Crossbow, Firearms, Throwing, Martial arts.
   - Determines base toHit, base damage dice, and penetration.

2. **Attack Styles**:
   - **Two-Hand**:
     - Bonus to hit: +25 + sqrt(TwoHandSkill * 2).
     - Bonus to damage multiplier: dMulti * 1.5 + 0.1 * sqrt(TwoHandSkill).
   - **Dual Wield (Two-Wield)**:
     - Allows offhand attacks.
     - Imposes substantial toHit penalty on additional attacks; penalty decreases as Dual Wield skill levels up.
   - **Shield**:
     - Lowers toHit slightly.
     - Adds high PV and DV.
     - Can trigger shield bash / proc enchants upon blocking or being attacked.
   - **Martial (Unarmed)**:
     - Attack types: Punches and Kicks.
     - Dice scale dynamically with Martial Arts skill: `dNum = 2 + skill / 10`, `dDim = 5 + sqrt(skill / 3)`.
