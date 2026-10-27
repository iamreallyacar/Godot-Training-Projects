# Elin Evasion & Accuracy System Breakdown

Reference notes decompiled from Elin source files (`AttackProcess.cs`, `Chara.cs`, `Card.cs`, `Thing.cs`, `FEAT.cs`, `ENC.cs`, `ActMelee.cs`, `ActRanged.cs`, `ActEffect.cs`, `EClass.cs`, `SourceMaterial.asset`, `SourceReligion.asset`, `SourceThing.asset`, and `Plugins.BaseCore.dll`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Combat & Weapon System Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Combat%20&%20Weapons.md) — Damage calculation pipeline, PV protection layers, weapon catalogs, and combat postures.
- [Attributes, Derived Stats & Skills Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Skills%20&%20Attributes.md) — 10 Primary attributes, secondary stats (HP, MP, Stamina, DV, PV, Speed), and 65-skill catalog.

---

## 1. Overview & Combat Hit Flow

When a physical attack (melee, ranged, unarmed, or throwing) is executed, hit determination is resolved through the sequential check pipeline in `AttackProcess.CalcHit()`:

- **1. Pre-Roll Guaranteed Results & State Conditions:**
  - **Ambush (`ConAmbush`):** If attacker has the Ambush condition, immediately results in a Critical Hit (`Crit()`).
  - **Critical Fury (`critFury`):** If attacker triggered Critical Fury (e.g. via Frustration revenge), immediately results in a Critical Hit (`Crit()`).
  - **Seventh Sense (`ConSevenSense`):** If attacker has `ConSevenSense` combined with an Astral feat (Centaur `1244`, Pegasus `1246`, Libra `1247`, or Cancer `1253`), the attack **automatically hits** (`return true`).
- **2. Target State Checks (if target exists):**
  - **Dim Stun Critical:** If target has `ConDim`, there is a $25\%$ chance (`rnd(4) == 0`) to immediately land a Critical Hit (`Crit()`).
  - **Dead or Sleeping Target:** If target is dead or asleep (`TC.IsDeadOrSleeping`), the attack immediately lands a Critical Hit (`Crit()`).
  - **Greater Evasion (Skill 151 / 見切り):** Evaluated if target has the skill and $\text{toHit} < \text{Skill} \times 10$. Compares the evasion-to-hit ratio ($\frac{\text{evasion} \times 100}{\text{toHit}}$) against skill-scaled rolls; if triggered, the attack is evaded (`EvadePlus()`).
  - **Perfect Evasion (Element 57 / 完全回避):**
    - If positive (`Evalue(57) > 0`): Target has an $\text{Evalue}\%$ chance (`Evalue(57) > rnd(100)`) to evade (`EvadePlus()`).
    - If negative (`Evalue(57) < 0`): Attack has an $|\text{Evalue}|\%$ chance to bypass evasion and automatically hit (`return true`).
- **3. Natural Rolls (5% Hit / 5% Miss):**
  - **Natural 5% Hit Guarantee:** `if (EClass.rnd(20) == 0) return true;`
  - **Natural 5% Miss Guarantee:** `if (EClass.rnd(20) == 0) return false;`
- **4. Boundary Clamps:**
  - If $\text{toHit} < 1$: Attack automatically misses (`return false;`).
  - If $\text{evasion} < 1$: Attack automatically hits (`return true;`).
- **5. Final Opposed Contest Roll:**
  - Compares attacker accuracy against stance-modified evasion:
    ```csharp
    if (EClass.rnd(toHit) < EClass.rnd(evasion * (IsRanged ? 150 : 125) / 100))
    {
        return false; // Miss / Evaded
    }
    ```
- **6. Critical Hit Confirmation (if hit succeeded):**
  - **Perception Roll (73):** If `rnd(5000) < CC.Evalue(73) + 50`, upgrades to Critical Hit (`Crit()`).
  - **Mind's Eye (134) & Critical Affixes (90):** If $(\text{CC.Evalue}(90) + \text{Weapon.Evalue}(90) + \sqrt{\text{MindsEye}}) > \text{rnd}(200)$, upgrades to Critical Hit (`Crit()`).
  - **Desperation Feat (1420):** If attacker HP is low ($\le 50\%$), rolls 4th-power desperation formula to potentially upgrade to Critical Hit (`Crit()`).
  - **Standard Hit:** If no critical check passes, confirms normal damage hit (`return true;`).

---

## 2. Accuracy Formula (`toHit`)

Total attacker accuracy is evaluated in `AttackProcess.cs`:

$$\text{toHit} = (\text{toHitBase} + \text{toHitFix}) \times \frac{100 + \text{TrueSight}}{100} \times \frac{\text{distMod}}{100}$$

---

### A. Base Accuracy (`toHitBase`)

Base accuracy is calculated according to the weapon/attack category:

| Attack Category                | Governing Attributes & Skills                | Decompiled `toHitBase` Formula                                                                                                                               |     Faction Baseline     |
| :----------------------------- | :------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------: |
| **Throwing (`isThrow`)**       | DEX, STR, Throwing (108)                     | $$\text{Curve}\left(\lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{STR}}{2}\rfloor + \text{ThrowingSkill},\; 50,\; 25\right) + \text{FactionBase}$$ | PC: $+75$<br>NPC: $+250$ |
| **Martial Arts (`IsMartial`)** | DEX, STR, Martial Art (100)                  | $$\text{Curve}\left(\lfloor\frac{\text{DEX}}{3}\rfloor + \lfloor\frac{\text{STR}}{3}\rfloor + \text{MartialSkill},\; 50,\; 25\right) + 50$$                  |       $+50$ (All)        |
| **Canes / Wands (`IsCane`)**   | WIL, Weapon Skill Parent, Magic Device (305) | $$\text{Curve}\left(\lfloor\frac{\text{WIL}}{4}\rfloor + \lfloor\frac{\text{ParentStat}}{3}\rfloor + \text{Skill},\; 50,\; 25\right) + 100$$                 |       $+100$ (All)       |
| **Standard Melee & Ranged**    | DEX / PER, Parent Attribute, Weapon Skill    | $$\text{Curve}\left(\lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{ParentStat}}{3}\rfloor + \text{WeaponSkill},\; 50,\; 25\right) + 50$$            |       $+50$ (All)        |

- **Old Fox Lineage (`Feat 1208`)**: When wielding a Long Sword (`101`), `toHitBase` receives a flat $+15\%$ multiplier:
  $$\text{toHitBase} = \lfloor\text{toHitBase} \times 1.15\rfloor$$
- **Unarmed Shield Penalty**: Holding a shield while fighting unarmed imposes a $-25\%$ penalty:
  $$\text{toHitBase} = \lfloor\text{toHitBase} \times 0.75\rfloor$$

---

### B. Flat Hit Modifiers (`toHitFix`)

$$\text{toHitFix} = \text{weapon.HIT} + \text{ammo.HIT} + \text{encMod} + \text{styleBonus} + \text{ridingMod} + \text{tempBonus}$$

| Component | Source Element / Property | Value & Scaling Behavior |
| :--- | :---: | :--- |
| **Weapon HIT** | Element `66` | Flat additive bonus on equipped weapon (`weapon.HIT`). |
| **Ammo HIT** | Element `66` | Flat additive bonus on equipped ammo (`ammo.HIT`). |
| **Two-Handed Bonus** | AttackStyle.TwoHand (130) | $$+25 + \lfloor\sqrt{\max(0, \text{TwoHandSkill} \times 2)}\rfloor$$ |
| **Dual Wield Penalty**| AttackStyle.TwoWield (131) | Decreases subsequent strikes based on attack index and Dual Wield skill (see [Combat Styles](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Combat%20&%20Weapons.md#42-dual-wield-style-attackstyletwowield--skill-131-dex)). |
| **Mounted Combat** | Riding Skill (226) | $$\text{toHit} = \text{toHit} \times \frac{100}{100 + \frac{500}{\max(5, 10 + \text{RidingSkill})}}$$ |
| **Temporary Buffs** | `ConHero`, `ConLevitate`, etc. | Hero status grants $+(\text{Power}/30 + 5)$ STR & DEX. |

---

### C. Situational & Multiplicative Modifiers

$$\text{toHit}_{\text{final}} = \text{toHit} \times \text{ConditionModifiers} \times \frac{100 + \text{TrueSight}}{100} \times \frac{\text{distMod}}{100}$$

| Condition / Battlefield Modifier | Multiplier Applied | Notes |
| :--- | :---: | :--- |
| **True Sight (Element 414)** | $\times \frac{100 + \text{TrueSight}}{100}$ | Multiplicative scaling across all physical attacks. |
| **Ranged Sweet Spot (`distMod`)** | Up to **$+15\%$** (`distMod = 115`) | Active when firing at optimal weapon range (`Distance == BestDist`). |
| **Ranged Distance Falloff** | Down to **$-20\%$** (`distMod = 80`) | Mitigated by Sharpshooter enchantment (`605`). |
| **High Ground / Levitation** | **$+20\%$** (`toHit * 120 / 100`) | Attacking from higher elevation or while levitating. |
| **Blindness (`isBlind`)** | **$\div 3$ (Melee)** \| **$\div 10$ (Ranged)** | Catastrophic hit penalty: ranged accuracy is cut by $90\%$. |
| **Dim / Confusion (`ConDim`)** | **$\div 2$** (`toHit /= 2`) | Severe mental debuff cutting accuracy by half. |
| **Bane (`ConBane`)** | **$-25\%$** (`toHit * 75 / 100`) | Direct percentage penalty to accuracy. |

---

## 3. Evasion Formula (`evasion`)

Total defender evasion is evaluated in `AttackProcess.CalcHit()`:

$$\text{evasion} = \left(\text{Curve}\left(\lfloor\frac{\text{PER}}{3}\rfloor + \text{EvasionSkill}(150),\; 50,\; 10\right) + \text{target.DV} + 25\right) \times \text{EvasionModifiers}$$

> [!IMPORTANT]
> **The Power of DV (Defense Value / 64)**:
> Notice that `target.DV` is added **outside** `EClass.curve()`. While Perception and Evasion skill suffer diminishing returns past 50, **DV is never soft-capped**. Every point of DV directly increases evasion by a full integer.

### Evasion Battlefield Modifiers

| Status / Condition | Evasion Modifier | Notes |
| :--- | :---: | :--- |
| **High Ground / Levitation** | **$+20\%$** (`evasion * 120 / 100`) | Target is levitating or at higher elevation than attacker. |
| **Blindness (`isBlind`)** | **$\div 2$** (`evasion /= 2`) | Defender cannot clearly see incoming strikes. |
| **Dim / Confusion (`ConDim`)** | **$\div 2$** (`evasion /= 2`) | Defender is disoriented. |
| **Weakness (`ConWeakness`)** | **Halves positive DV** | Cuts raw DV in half (`DV /= 2`) inside `Chara.DV`. |

---

## 4. Special Evasion Layers

### A. Greater Evasion (見切り / Skill 151)
Triggers before the standard hit roll if the defender has Greater Evasion and the incoming attack's accuracy is low relative to their skill level:

```csharp
if (TC.Evalue(151) > 0 && toHit < TC.Evalue(151) * 10)
{
    int num10 = evasion * 100 / Mathf.Max(1, toHit);
    if (num10 > 100 && EClass.rnd(num10) > 100)
    {
        return EvadePlus(); // Guaranteed Miss
    }
}
```

$$\text{Trigger Condition: } \text{toHit} < \text{GreaterEvasionSkill} \times 10$$
$$\text{EvadePlus Probability} = \frac{\text{evasion} - \text{toHit}}{\text{evasion}}$$
- If $\text{evasion} = 2 \times \text{toHit}$, Greater Evasion grants a **$50\%$ chance** of instant dodge before any d20 or contest rolls occur.

---

### B. Perfect Evasion (完全回避 / Element 57)
A flat percentage chance to evade any incoming attack, tested immediately after Greater Evasion:

```csharp
if (TC.Evalue(57) > EClass.rnd(100))
{
    return EvadePlus(); // Guaranteed Miss
}
```
- Each point of Element 57 gives a flat $+1\%$ dodge chance.
- **Bat Transformation (`ConTransmuteBat`)** grants **$+65$ Perfect Evasion** ($65\%$ flat dodge).

---

### C. Mist of Darkness (Spell 8800 / Cell Effect 6)
If the attack crosses or targets a cell covered in Mist of Darkness:
```csharp
if (attackType != AttackType.Spell && cell.effect != null && cell.effect.id == 6 && EClass.rnd(2) == 0)
{
    return false; // Missed inside darkness mist
}
```
- Provides a flat **$50\%$ miss chance** (`rnd(2) == 0`) against all physical attacks targeting the cell.

---

## 5. The Soft-Cap Curve Function (`EClass.curve`)

```csharp
public static int curve(int a, int start, int step, int rate = 100)
{
    if (a <= start) return a;
    float num = a - start;
    int num2 = (int)Mathf.Sqrt(num / (float)step) * step;
    return start + num2 * rate / 100;
}
```

```
Stat Output
 ^
 |             / (Linear: y = x)
 |            /
50|          /── Soft-Cap Transition Point (start = 50)
 |         /
 |       /      ___---- (Square root curve: y = 50 + sqrt(x - 50) * step)
 |     / __---
0+----+-------------------------> Raw Stat Input
 0    50
```

- When input $\le \text{start}$, output is $1:1$ linear.
- When input $> \text{start}$, every additional point scales with square-root compression.
- **Accuracy**: Uses `curve(x, 50, 25)` — Moderate compression past 50.
- **Evasion**: Uses `curve(x, 50, 10)` — Aggressive compression past 50.

---

## 6. The Opposed Contest Roll & Probability

### Opposed Roll Code (`AttackProcess.CalcHit`)
```csharp
int evasionMultiplier = IsRanged ? 150 : 125;
if (EClass.rnd(toHit) < EClass.rnd(evasion * evasionMultiplier / 100))
{
    return false; // Miss
}
return true; // Hit
```

In Elin, evasion is amplified by **$1.25\times$ against melee attacks** and **$1.50\times$ against ranged attacks** in the contest roll.

### Probability Distribution
Let $A = \text{toHit}$ and $B = \text{modifiedEvasion}$:
* When $A = B$: Hit rate is exactly **$50\%$**.
* When $A > B$: Hit probability is:
  $$P(\text{Hit}) = 1 - \frac{B - 1}{2A}$$
* When $A < B$: Hit probability is:
  $$P(\text{Hit}) = \frac{A + 1}{2B}$$

Bounded by the natural $5\%$ miss and natural $5\%$ hit limits, the actual hit rate is always clamped between **$5\%$ and $95\%$** unless bypassed by crits, ambush, or Seventh Sense.

---

## 7. Optimization Catalog: Maximizing Accuracy & Evasion

### A. Material Factors for Equipment (`SourceMaterial.asset`)

Materials dynamically scale the base HIT and DV stats of equipment:

| Material | Category | Base DV Factor | Base ATK / HIT Factor | Weight Factor | Signature Synergies |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **Rubynus** | Metal | **31** | **38** (Highest in game) | 220 | Massive HIT bonus for weapons; high DV for armor. |
| **Ether** | Metal | **35** (Top tier) | 18 | 80 | Ultra-lightweight armor; highest DV. |
| **Dawn Cloth** | Cloth | **35** (Top tier) | 10 | 45 | Featherweight robes with top DV. |
| **Eternal Sand** | Stone | **35** (Top tier) | 15 | 80 | High DV stone gear. |
| **Spirit Cloth** | Cloth | **34** | 12 | 40 | Low weight, top-tier evasion fabric. |
| **Griffon Scale**| Scale | **32** | 18 | 90 | Balanced high DV (32) and solid PV (24). |
| **Dragon Scale** | Scale | **29** | **25** | 160 | High weapon HIT (25) and solid armor DV/PV. |
| **Emerald** | Jewel | 18 | **22** | 100 | High weapon accuracy. |
| **Rose Quartz** | Jewel | 15 | **22** | 90 | High weapon accuracy. |
| **Titanium** | Metal | 18 | **21** | 140 | Heavy weapon hit modifier. |
| **Mithril** | Metal | **25** | **20** | 120 | Balanced physical defense and accuracy. |

---

### B. Top Base-DV Equipment

*Base values prior to material multipliers and quality affixes.*

| Item ID | Item Name | Equip Slot | Base DV | Base PV | Special Defensive Properties |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `shirt_wind` | **Wind's Wrap** | Torso | **+42** | +5 | Lulwy artifact; Speed +30, Evasion +14. |
| `wear_swim_danger`| **Dangerous Swimsuit** | Torso | **+29** | -8 | Ultra-high evasion at the cost of PV. |
| `luckydagger` | **Lucky Dagger** | Hand (35) | **+18** | +0 | Luck +25, Critical +15, Chase +20, Base HIT +13. |
| `robe_pope` | **Pope Robe** | Torso | **+18** | +12 | High caster DV and PV. |
| `boots_dal` | **Dal-i-thalion** | Feet | **+16** | +10 | Artifact footwear with heavy evasion. |
| `armor_bullet` | **Bulletproof Jacket** | Torso | **+14** | +18 | Balanced ranged defense. |
| `armor_coat` | **Coat** | Torso | **+13** | +10 | High light armor evasion. |
| `boots_shiawase` | **Elevating Shoes** | Feet | **+10** | +6 | Passive levitation (High Ground +20%). |
| `cloak_wing` | **Wing Cloak** | Back | **+9** | +4 | Featherweight back evasion. |
| `dagger_parry` | **Parrying Dagger** | Hand (35) | **+8** | +0 | Inherent Parry +30, Counter +10. |

---

### C. Top Base-HIT Weapons & Accessories

| Item ID | Item Name | Equip Slot | Base HIT | Base DMG | Special Accuracy Properties |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `dagger_ether` | **Ether Dagger** | Hand (35) | **+16** | +2 | Fast follow-up chase attacks. |
| `luckydagger` | **Lucky Dagger** | Hand (35) | **+13** | +2 | High Luck and critical strike rate. |
| `sword_forgetmenot`| **Sword of Forget-me-not**| Hand (35) | **+12** | +0 | Mind's Eye +10, Critical +10, Flurry +10. |
| `spear_gungnir` | **Gungnir** | Hand (35) | **+12** | +6 | Melee Distance +1, True Sight +20. |
| `dagger_short` | **Short Sword** | Hand (35) | **+9** | +1 | Ultra-lightweight offhand weapon. |
| `amulet_begger` | **Beggar's Pendant** | Neck | **+8** | +0 | High accessory hit bonus. |
| `bow_short` | **Short Bow** | Ranged (44) | **+8** | +1 | High rate of fire short bow. |
| `gun_mani` | **Winchester Premium**| Ranged (44) | **+7** | +12 | Sniper rifle accuracy. |

---

### D. Scroll of Flying / Feather Lightening (`ActEffect.cs`)

Reading a blessed or uncursed **Scroll of Flying / Feather Lightening** on equipment modifies its weight and directly alters its core combat ratings:
- **On Armor Pieces (`tc.elements.ModBase(64, ...)`):**
  Lightening the piece directly **increments its base DV rating**, boosting evasion while keeping total armor weight under the $30.0\text{s}$ Light Armor threshold.
- **On Weapons (`tc.elements.ModBase(66, ...)`):**
  Lightening the weapon directly **increments its base HIT rating**, granting permanent flat accuracy bonuses.

---

### E. Deity Blessings & Piety (`SourceReligion.asset`)

Devoting to a deity and building piety awards major passive accuracy, evasion, and stat scaling:

| Deity | Piety Scaling Elements & Skills | Key Combat Gifts |
| :--- | :--- | :--- |
| **Lulwy of Wind (`wind`)** | **Evasion Skill +14**, **Perception +10**, **Speed +30**, Bows +16, Crossbows +12 | Grants *Wind's Wrap* (DV 42) and *Lulwy's Bow*. |
| **Mani of Machine (`machine`)** | **Firearms +18**, **Perception +14**, **Dexterity +14**, Strategy +10 | Grants *Winchester Premium* sniper rifle. |
| **Ehekatl of Luck (`luck`)** | **Evasion Skill +15**, **Luck +25**, Charisma +10 | Grants *Lucky Dagger* (DV 18, HIT 13). |
| **Yevan of Strife (`strife`)** | **Two-Handed +12**, **Dual Wield +12**, **Tactics +12**, DEX +9, STR +10 | Boosts melee accuracy and damage multipliers. |
