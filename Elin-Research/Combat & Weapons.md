# Elin Combat & Weapon System Breakdown

Reverse-engineered and decompiled from Elin source code (`AttackProcess.cs`, `ActMelee.cs`, `ActRanged.cs`, `Card.cs`, `Chara.cs`, `CharaBody.cs`, `Dice.cs`, `Thing.cs`, `TraitToolRange.cs`, `SourceCategory.asset`, `SourceThing.asset`, `SourceElement.asset`, `SourceMaterial.asset`) located in `Elin/src/Elin/`.

For related systems, see:
- [Weapon Generation & Crafting](./Weapon%20Generation%20%26%20Crafting.md) — Stat formulas (dice, HIT, DMG), material scaling, artisan crafting, and socket/affix generation.
- [Attributes & Skills](./Attributes%20%26%20Skills.md) — 10 Primary attributes, derived stats (HP, MP, Stamina, DV, PV, Speed), and 65-skill catalog.
- [Luck](./Luck.md) — The `Dice.Roll` advantage/disadvantage algorithm, weapon/ammo damage skewing, and PV armor dice re-rolls.
- [Magic & Spellcasting](./Magic%20%26%20Spellcasting.md) — Spellcasting chance, armor casting penalties, and over-casting backfire.
- [Resistances & Status Conditions](./Resistances%20%26%20Status%20Conditions.md) — Elemental damage mitigation, status debuffs, and saving throws.

---

## 1. Master Combat Pipeline Overview

In Elin, every physical attack (melee, ranged, unarmed, or throwing) resolves through a deterministic, multi-phase execution pipeline inside `AttackProcess.cs`:

```mermaid
graph TD
    A["Attack Triggered (ActMelee / ActRanged)"] --> B["Phase 1: Hit Determination (CalcHit)"]
    B --> B1{"Pre-Roll States & Evasion Checks"}
    B1 -- "Miss / Evaded" --> M["Attack Misses (No Damage)"]
    B1 -- "Hit Confirmed" --> C["Check Critical Confirmations"]
    C --> D["Phase 2: Base Damage Roll (Dice.Roll)"]
    D --> E["Calculate Damage Multiplier (dMulti)"]
    E --> F{"Is Critical Hit?"}
    F -- "Yes" --> G["Maximize Dice (RollMax) + Martial x1.25"]
    F -- "No" --> H["Normal Dice Value"]
    G --> I["Raw Damage = dMulti * BaseRoll * dmgMulti"]
    H --> I
    I --> J["Phase 3: Penetration Split (0..100%)"]
    J --> K["Penetration Damage: Bypasses All PV"]
    J --> L["Mitigatable Damage: Passes to Defender PV"]
    L --> M1["Layer 1: Hyperbolic Cut (100 / (100 + EffectivePV))"]
    M1 --> M2["Layer 2: Flat Armor Dice Roll Subtraction"]
    M2 --> N["Final Damage = Protected Damage + Penetration Damage"]
    K --> N
    N --> O["Apply to Target HP (TC.DamageHP)"]
```

---

## 2. Phase 1: Hit Determination & Opposed Contest (`CalcHit`)

Physical attacks resolve hit or miss through the hierarchical decision sequence in `AttackProcess.CalcHit()`:

### Complete Step-by-Step Decision Hierarchy:

1. **Pre-Roll Guaranteed Criticals & States**:
   - **Ambush (`ConAmbush`)**: If attacker has Ambush, immediately confirms Critical Hit (`Crit()`).
   - **Critical Fury (`critFury`)**: If attacker triggered revenge rage, immediately confirms Critical Hit (`Crit()`).
   - **Seventh Sense (`ConSevenSense`)**: If attacker has `ConSevenSense` combined with an Astral feat (Centaur `1244`, Pegasus `1246`, Libra `1247`, or Cancer `1253`), the attack **automatically hits** (`return true`).
2. **Target State Conditions**:
   - **Dim / Stunned (`ConDim`)**: Target has a $25\%$ chance (`rnd(4) == 0`) to suffer an immediate Critical Hit (`Crit()`).
   - **Dead or Sleeping (`IsDeadOrSleeping`)**: Immediately confirms Critical Hit (`Crit()`).
   - **Greater Evasion (Skill `151` / 見切り)**: If target has Greater Evasion and $\text{toHit} < \text{Skill} \times 10$, compares evasion-to-hit ratio ($\frac{\text{evasion} \times 100}{\text{toHit}}$):
     - Ratio $> 300\%$ and $\text{rnd}(\text{Skill} + 250) > 100 \longrightarrow$ Evaded (`EvadePlus()`).
     - Ratio $> 200\%$ and $\text{rnd}(\text{Skill} + 250) > 150 \longrightarrow$ Evaded (`EvadePlus()`).
     - Ratio $> 150\%$ and $\text{rnd}(\text{Skill} + 250) > 200 \longrightarrow$ Evaded (`EvadePlus()`).
   - **Perfect Evasion (Element `57` / 完全回避)**:
     - Positive (`Evalue(57) > 0`): Target has an $\text{Evalue}\%$ chance (`Evalue(57) > rnd(100)`) to evade completely (`EvadePlus()`).
     - Negative (`Evalue(57) < 0`): Attack has $|\text{Evalue}|\%$ chance to bypass evasion and auto-hit (`return true`).
3. **Natural 5% Rolls (D20 Engine Rules)**:
   - **Natural 5% Hit Guarantee**: `if (EClass.rnd(20) == 0) return true;`
   - **Natural 5% Miss Guarantee**: `if (EClass.rnd(20) == 0) return false;`
4. **Hard Boundary Clamps**:
   - If $\text{toHit} < 1$: Attack automatically misses (`return false;`).
   - If $\text{evasion} < 1$: Attack automatically hits (`return true;`).
5. **Final Opposed Contest Roll**:
   The engine rolls two uniform random numbers and compares them:
   ```csharp
   if (EClass.rnd(toHit) < EClass.rnd(evasion * (IsRanged ? 150 : 125) / 100))
   {
       return false; // Miss / Evaded
   }
   ```
   *Note: Ranged attacks grant the defender a $+50\%$ evasion multiplier ($150\%$), while melee grants $+25\%$ ($125\%$).*
6. **Critical Hit Confirmation** (after hit confirms):
   - **Perception Check**: If $\text{rnd}(5000) < \text{Attacker.PER} + 50$, upgrades to Critical Hit (`Crit()`).
   - **Mind's Eye & Affixes**: If $\text{Attacker.Evalue}(90) + \text{Weapon.Evalue}(90) + \sqrt{\text{MindsEye}(134)} > \text{rnd}(200)$, upgrades to Critical Hit (`Crit()`).
   - **Desperation Feat (`1420`)**: At $\text{HP} \le 50\%$, rolls 4th-power desperation check to upgrade to Critical Hit.

---

### Accuracy Formula (`toHit`)

Total attacker accuracy is evaluated as:

$$\text{toHit} = (\text{toHitBase} + \text{toHitFix}) \times \frac{100 + \text{TrueSight}(414)}{100} \times \frac{\text{distMod}}{100}$$

#### A. Base Accuracy (`toHitBase`)
Decompiled from `AttackProcess.cs:215, 275`. Categorized into 3 canonical engine branches:

| Attack Archetype                                                | Governing Attributes & Skills                                                      | Canonical Formula                                                                                                                                                           |     Faction Baseline     |
| :-------------------------------------------------------------- | :--------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------: |
| **Unarmed / Martial Arts**                                      | DEX, STR, Martial Art (`100`)                                                      | $$\text{curve}\left(\left\lfloor\frac{\text{DEX}}{3}\right\rfloor + \left\lfloor\frac{\text{STR}}{3}\right\rfloor + \text{MartialSkill},\; 50,\; 25\right) + 50$$           |       $+50$ (All)        |
| **Throwing Weapons**                                            | DEX, STR, Throwing (`108`)                                                         | $$\text{curve}\left(\left\lfloor\frac{\text{DEX}}{4}\right\rfloor + \left\lfloor\frac{\text{STR}}{2}\right\rfloor + \text{ThrowingSkill},\; 50,\; 25\right) + \text{Base}$$ | PC: $+75$<br>NPC: $+250$ |
| **Standard Melee & Ranged**<br>(Swords, Axes, Bows, Guns, etc.) | DEX ($\text{Attr}_{\text{base}}$), Weapon Parent Attr, Weapon Skill                | $$\text{curve}\left(\left\lfloor\frac{\text{DEX}}{4}\right\rfloor + \left\lfloor\frac{\text{ParentAttr}}{3}\right\rfloor + \text{WeaponSkill},\; 50,\; 25\right) + 50$$     |       $+50$ (All)        |
| **Cane / Magic Wand**<br>(Ranged slot `TraitToolRangeCane`)     | WIL ($\text{Attr}_{\text{base}}$), MAG ($\text{ParentAttr}$), Magic Device (`305`) | $$\text{curve}\left(\left\lfloor\frac{\text{WIL}}{4}\right\rfloor + \left\lfloor\frac{\text{MAG}}{3}\right\rfloor + \text{MagicDeviceSkill},\; 50,\; 25\right) + 100$$      |       $+100$ (All)       |

- **Parent Attribute Mapping**:
  - Swords (`101`), Axes (`102`), Scythes (`110`) use **STR** ($\lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{STR}}{3}\rfloor$).
  - Maces (`111`), Polearms (`106`), Staves (`103`) use **END** ($\lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{END}}{3}\rfloor$).
  - Short Swords (`107`) and Bows (`104`) use **DEX** ($\lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{DEX}}{3}\rfloor = \lfloor\frac{7\text{DEX}}{12}\rfloor$).
  - Guns (`105`) and Crossbows (`109`) use **PER** ($\lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{PER}}{3}\rfloor$).
  - Canes / Magic Wands (`305`): Equipped in ranged slot; `IsCane` sets $\text{Attr}_{\text{base}} = \mathbf{WIL}$, parent attribute is $\mathbf{MAG}$ (`aliasParent` of Magic Device), and gains $+50$ additional bonus ($50 + 50 = 100$).
- **Old Fox Lineage Feat (`1208`)**: Long Sword `toHitBase` receives $+15\%$ ($\lfloor\text{toHitBase} \times 1.15\rfloor$).
- **Unarmed Shield Penalty**: Holding a shield while barehanded cuts `toHitBase` by $25\%$ ($\lfloor\text{toHitBase} \times 0.75\rfloor$).

#### B. Flat Hit Modifiers (`toHitFix`)
$$\text{toHitFix} = \text{weapon.HIT} + \text{ammo.HIT} + \text{styleBonus} + \text{ridingMod}$$

- **Two-Handed Posture Bonus**: Adds $+25 + \lfloor\sqrt{\max(0, \text{TwoHandSkill}(130) \times 2)}\rfloor$.
- **Dual Wield Penalty**: Decreases subsequent strikes based on attack index and Dual Wield skill (131).
- **Mounted Riding Penalty**:
  $$\text{toHit} = \text{toHit} \times \frac{100}{100 + \frac{500}{\max(5, 10 + \text{RidingSkill}(226))}}$$

#### C. Battlefield & Status Multipliers
- **True Sight (414)**: Multiplies total toHit by $\frac{100 + \text{TrueSight}}{100}$.
- **Ranged Sweet Spot (`distMod`)**: Multiplies toHit by up to $+15\%$ at optimal distance ($\text{distMod} = 115$).
- **High Ground / Levitation**: Grants $+20\%$ accuracy bonus ($\times 1.2$).
- **Blindness (`isBlind`)**: Melee accuracy $\div 3$; Ranged accuracy $\div 10$.
- **Dim / Stunned (`ConDim`)**: Cuts accuracy in half ($\div 2$).

---

### Evasion Formula (`evasion`)

Decompiled from `AttackProcess.cs:396`:

$$\text{evasion} = \text{curve}\left(\left\lfloor\frac{\text{Target.PER}}{3}\right\rfloor + \text{Target.EvasionSkill}(150),\; 50,\; 10\right) + \text{Target.DV} + 25$$

- **Perception Anchor**: Perception provides baseline unarmored evasion before skill ranks.
- **Equipment DV**: DeDV fense Value from armor and shields adds directly to the final evasion rating without soft-cap dampening.
- **Situational Modifiers**:
  - Blindness (`isBlind`): Evasion cut in half ($\div 2$).
  - Dim / Stunned (`ConDim`): Evasion cut in half ($\div 2$).
  - High Ground: Target standing on higher elevation increases evasion by $+20\%$ ($\times 1.2$).

---

## 3. Phase 2: Damage Resolution Pipeline

Once hit determination succeeds, damage calculation progresses through dice rolls, multipliers, and critical amplification:

### Step 1: Base Dice Roll
Weapons roll base RPG dice defined in their item stats:
$$\text{BaseRoll} = \text{Dice.Roll}(\text{dNum},\; \text{dDim},\; \text{dBonus},\; \text{Attacker})$$

- If using a ranged weapon with ammunition:
  $$\text{TotalBaseRoll} = \text{WeaponRoll} + \text{Dice.Roll}(\text{dNum}_{\text{ammo}},\; \text{dDim}_{\text{ammo}},\; \text{dBonus}_{\text{ammo}},\; \text{Attacker})$$
- *Attacker's Luck (LUC) skews dice rolls toward maximum via [Dice Advantage](./Luck.md).*

### Step 2: Attacker & Weapon Damage Multiplier (`dMulti`)
In Elin (`AttackProcess.cs`), **`dMulti`** is the single floating-point multiplier representing how effectively the attacker wields their weapon. It is initialized from primary stats and skills, and then modified sequentially across combat steps:

1. **Initial Value (Attributes, Weapon Skill, & Feats)**:
   $$\text{dMulti} = 0.6 + \frac{\text{ParentAttribute} + \lfloor\frac{\text{WeaponSkill}}{2}\rfloor + \text{Tactics or Marksman}}{50} + 0.05 \times \text{MasteryFeat}$$
   - **Tactics (132)** applies to melee; **Marksman (133)** applies to ranged.
   - **Melee / Ranged Mastery Feats (`1400` / `1404`)**: Add $+0.05$ per feat level.

2. **Two-Handed Posture Modification**:
   If wielding a weapon Two-Handed (`AttackStyle.TwoHand`), `dMulti` is scaled up:
   $$\text{dMulti} = \text{dMulti} \times 1.5 + 0.1 \times \sqrt{\max(0, \text{TwoHandSkill}(130))}$$

3. **Ranged Distance Falloff (`distMod`)**:
   For ranged weapons, `dMulti` scales with target distance (`distMod` is 100 for melee):
   $$\text{distMod} = \max\left(115 - 10 \times |\text{Distance} - \text{BestDist}| \times \frac{100}{100 + \text{Sharpshooter}(605) \times 10},\; 80\right)$$
   $$\text{dMulti} = \text{dMulti} \times \frac{\text{distMod}}{100}$$

4. **Martial Critical Amplification**:
   Inside `GetRawDamage()`, if a critical hit lands and the attack is unarmed or uses a martial weapon (`IsMartial || IsMartialWeapon`):
   $$\text{dMulti} = \text{dMulti} \times 1.25$$

---

### Step 3: Raw Damage Resolution (`GetRawDamage`)
Raw physical damage combines the base weapon dice roll, the attacker's weapon multiplier (`dMulti`), and the action/skill multiplier (`dmgMulti`):

$$\text{Raw Damage} = \lfloor\text{dMulti} \times \text{BaseRoll} \times \text{dmgMulti}\rfloor$$

- **`BaseRoll`**: Rolled from weapon (+ ammo) dice. On a critical hit (`crit | maxRoll`), dice are maximized via `Dice.RollMax(dNum, dDim, dBonus)`.
- **`dMulti`**: The attacker's weapon multiplier after applying all stat, posture, distance, and martial crit modifications above.
- **`dmgMulti`**: The **action / skill damage multiplier** passed into `AttackProcess.Perform(..., dmgMulti = 1f)` by the specific maneuver being executed (distinct from `dMulti`):
  - **Standard Attack**: `1.0`
  - **Multi-Strike Maneuvers (e.g. BladeStorm)**: Scaled down (e.g. `BaseDmgMTP = 0.2`, so each strike deals 20% normal damage).
  - **Ranged Spread / Area Off-Targets**: Scaled down based on distance from the focal tile (clamped down to 0.2).

---

## 4. Phase 3: Armor Protection & Penetration (`ApplyProtection`)

Raw attack damage is split into armor-penetrating and mitigatable components:

### Step 1: Armor Penetration Split (0–100%)
- **Penetration Damage**: Bypasses defender's PV and armor dice entirely:
  $$\text{Penetration Damage} = \left\lfloor\text{Raw Damage} \times \frac{\text{Penetration}}{100}\right\rfloor$$
- **Mitigatable Damage**: Enters defender's protection layers:
  $$\text{Mitigatable Damage} = \text{Raw Damage} - \text{Penetration Damage}$$

### Step 2: Target Protection Layers (`Card.ApplyProtection`)
Incoming mitigatable damage passes sequentially through **Effective PV**:

$$\text{Effective PV} = \text{PV} + \text{ArmorSkillValue} + \left\lfloor\frac{\text{DEX}}{10}\right\rfloor$$

- **Armor Weight Classification (`Chara.GetArmorSkill`)**:
  - Total armor weight $\le 30.0\text{s}$ (or $\le 6.0\text{s}$ with Feat `1204`): Uses **Light Armor Skill (120)**.
  - Total armor weight $> 30.0\text{s}$: Uses **Heavy Armor Skill (122)**.

#### Layer 1: Hyperbolic Percentage Mitigation
$$\text{dmg}_{\text{layer1}} = \left\lfloor\text{MitigatableDamage} \times \frac{100}{\max(100 + \text{EffectivePV},\; 1)}\right\rfloor$$

#### Layer 2: Flat Armor Dice Roll Subtraction
The engine rolls a dedicated armor dice pool based on Effective PV:
$$\text{num}_3 = \left\lfloor\frac{\text{EffectivePV}}{4}\right\rfloor, \quad \text{dNum}_{\text{armor}} = \left\lfloor\frac{\text{num}_3}{10}\right\rfloor + 1, \quad \text{dSides}_{\text{armor}} = \left\lfloor\frac{\text{num}_3}{\text{dNum}_{\text{armor}}}\right\rfloor + 1$$
$$\text{ArmorRoll} = \text{Dice.Roll}(\text{dNum}_{\text{armor}},\; \text{dSides}_{\text{armor}},\; 0,\; \text{Defender})$$
$$\text{Protected Damage} = \max\left(0,\; \text{dmg}_{\text{layer1}} - \text{ArmorRoll} \times \frac{\text{mod}}{100}\right)$$

*Note: Defender's Luck skews armor dice rolls toward the maximum reduction via [Dice Advantage](./Luck.md).*

### Effective PV Mitigation Benchmark Table

| Effective PV | Layer 1 Cut | Layer 2 Armor Dice (`dNum` d `dSides`) | Expected Layer 2 Subtraction | Total Typical Protection |
| :---: | :---: | :---: | :---: | :---: |
| **0** | $0\%$ | 1d1 | $1$ | Minimal |
| **25** | $20.0\%$ | 1d7 | $\sim 4$ | $20\% + 4$ flat |
| **50** | $33.3\%$ | 2d7 | $\sim 8$ | $33.3\% + 8$ flat |
| **100** | **$50.0\%$** | 3d9 | $\sim 15$ | $50\% + 15$ flat |
| **200** | **$66.7\%$** | 6d9 | $\sim 30$ | $66.7\% + 30$ flat |
| **300** | **$75.0\%$** | 8d10 | $\sim 44$ | $75\% + 44$ flat |
| **500** | **$83.3\%$** | 13d10 | $\sim 71$ | $83.3\% + 71$ flat |

### Final Applied Damage:
$$\text{Final Damage} = \text{Protected Damage} + \text{Penetration Damage}$$

---

## 5. Weapon Classes & Combat Postures

### Master Weapon Category Catalog

| Weapon Category | Skill ID | Parent Attr | Ranged? | Innate Combat Trait / Special Scaling |
| :--- | :---: | :---: | :---: | :--- |
| **Martial Art (Unarmed)** | `100` | **STR** | No | Innate penetration ($\lfloor\text{Skill}/10\rfloor + 5$), $\times 1.25$ critical multiplier. |
| **Long Sword** | `101` | **STR** | No | High base dice dimensions, Old Fox Feat (+15% toHitBase). |
| **Axe** | `102` | **STR** | No | Heavy cutting damage, innate Lumberjacking boost (+4). |
| **Staff** | `103` | **END** | No | Spellcaster hybrid melee, blunt damage. |
| **Bow** | `104` | **DEX** | Yes | Sustained rapid ranged fire, optimal distance $3\text{–}4$ tiles. |
| **Gun** | `105` | **PER** | Yes | High ammunition dice damage, reload turn mechanics. |
| **Polearm** | `106` | **END** | No | Innate $+1$ melee attack reach (strikes from 2 tiles away). |
| **Short Sword (Dagger)** | `107` | **DEX** | No | High innate DV/HIT, parrying, dual-wielding synergy. |
| **Throwing** | `108` | **DEX** | Yes | Darts, shurikens, boomerangs; uses DEX/STR hybrid toHitBase. |
| **Crossbow** | `109` | **PER** | Yes | High single-shot armor penetration, optimal distance $4\text{–}5$ tiles. |
| **Scythe** | `110` | **STR** | No | Sweeping cleave, innate execution neck hunt procs. |
| **Mace / Blunt** | `111` | **END** | No | Crushing blunt damage, innate Mining boost (+3). |
| **Cane / Magic Wand** | `305` | **MAG** | Hybrid | Base accuracy uses WIL ($\lfloor\text{WIL}/4\rfloor + \lfloor\text{MAG}/3\rfloor$), $+100$ innate toHitBase bonus. |
| **Shield** | `123` | **END** | Defensive | Direct block chance, bash procs, $+10\%$ physical/void mitigation at skill $\ge 5$. |

---

### Combat Postures & Styles

1. **Two-Handed Posture (`twohand`, ID 130)**:
   - Wielding a single 1-handed or 2-handed melee weapon with empty off-hand.
   - Grants $+50\%$ damage multiplier boost ($\text{dMulti} \times 1.5 + 0.1\sqrt{\text{Skill}}$) and $+25 + \sqrt{\text{Skill} \times 2}$ flat accuracy.
2. **Dual Wield Style (`twowield`, ID 131)**:
   - Wielding two or more weapons in equipped hand slots.
   - Subsequent strikes incur accuracy degradation; trained Dual Wield skill mitigates off-hand hit penalties.
3. **Shield Posture (`shield`, ID 123)**:
   - Wielding weapon + shield.
   - Provides substantial flat PV and DV; imposes casting chance caps unless mitigated by Feats.
4. **Martial Arts / Barehanded (`martial`, ID 100)**:
   - Empty hands. Attacks scale directly with STR and DEX.
   - Kicks and punches roll dynamic dice dimension ($5 + \sqrt{\text{Skill}/3}$) and deal amplified critical damage.
