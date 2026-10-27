# Elin Stat Formulas & Combat Mechanics Breakdown

Reverse-engineered and decompiled from Elin source files (`AttackProcess.cs`, `Card.cs`, `Chara.cs`, `StatsMana.cs`, `StatsStamina.cs`, `BaseCondition.cs`, `ActEffect.cs`, `ActZap.cs`, `Dice.cs`, `Player.cs`, `SourceElement.asset`, and `SourceStat.asset`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Attributes, Derived Stats & Skills Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Skills%20&%20Attributes.md) — 10 Primary attributes, secondary stats (HP, MP, Stamina, DV, PV, Speed), and 65-skill catalog.
- [Combat & Weapon System Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Combat%20&%20Weapons.md) — Damage calculation pipeline, PV protection layers, weapon catalogs, and combat postures.
- [Evasion & Accuracy System Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Evasion%20&%20Accuracy.md) — Complete opposed hit rolls, Greater/Perfect evasion, and full accuracy modifiers.
- [Species & Classes Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Species%20&%20Classes.md) — All species/races and classes/jobs, base stats, potentials, traits.

---

## 1. Master Attribute Impact Matrix

Elin structures character mechanics around 10 primary stats defined in `Card.cs:2410-2428` (`STR`, `END`, `DEX`, `PER`, `LER`, `WIL`, `MAG`, `CHA`, `LUC`, `SPD`). Unlike games where primary attributes only feed skills, Elin uses these stats directly in arithmetic combat equations:

| Stat | Element ID | Primary Combat Functions & Formulas | Governing Defensive Role (`defenseAttb`) | Secondary Pools & Limits Governed |
| :--- | :---: | :--- | :--- | :--- |
| **STR** (Strength) | `70` | • Melee damage multiplier ($\text{dMulti}$) for Swords, Axes, Scythes.<br>• Unarmed flat bonus damage ($\sqrt{\text{STR} / 5}$).<br>• Throwing dice dimension ($\text{dDim}$) and weight clamp ($400 + 50\sqrt{\text{STR}}$).<br>• Mitigates mounted riding accuracy penalty.<br>• Mount STR mitigates rider speed degradation. | Physical force checks, burden resistance | • **Max HP**: Adds $1\times \text{STR} \times \frac{\min(\text{LV}, 25)}{25}$.<br>• **Carrying Weight**: $+0.5\text{s}$ ($500\text{ mS}$) limit per point. |
| **END** (Endurance) | `71` | • Melee damage multiplier ($\text{dMulti}$) for Maces, Polearms, Staves.<br>• Base accuracy input for Maces, Polearms, Staves.<br>• Heavy armor spell penalty reduction ($20 - \frac{\text{HeavyArmor (END)}}{5}$). | **Resists physical debuffs**:<br>• Poison (`ConPoison`)<br>• Bleeding (`ConBleed`)<br>• Suffocation (`ConSuffocation`)<br>• Elemental Scar (`ConWeakResEle`) | • **Max HP Core**: Doubled ($2\times \text{END}$) in base pool + adds $+1\text{ END}$ flat.<br>• **Max Stamina Core**: Base pool starts with $\text{END} + \sum \text{Skills}$.<br>• **Carrying Weight**: $+0.25\text{s}$ ($250\text{ mS}$) limit per point. |
| **DEX** (Dexterity) | `72` | • Universal baseline for all weapon accuracy ($\text{toHitBase}$).<br>• Ranged damage multiplier ($\text{dMulti}$) for Bows.<br>• Effective PV defense boost ($+\lfloor\frac{\text{DEX}}{10}\rfloor$ PV).<br>• Mitigates parasite stance accuracy penalty. | **Resists mobility debuffs**:<br>• Entangled (`ConEntangle`) | • Light armor mastery input.<br>• Dual-wield multi-strike penalty decay. |
| **PER** (Perception) | `73` | • **Base Evasion Core**: TC.PER directly drives evasion input ($\lfloor\frac{\text{PER}}{3}\rfloor$).<br>• **Natural Critical Hit Roll**: $\frac{\text{PER} + 50}{5000}$ chance per landed hit.<br>• Ranged damage multiplier ($\text{dMulti}$) for Guns and Crossbows.<br>• Crossbow and Gun accuracy scaling ($\lfloor\frac{\text{PER}}{3}\rfloor$).<br>• Magic wand & rod zapping power ($\lfloor\frac{\text{PER}}{2}\rfloor$). | **Resists sensory debuffs**:<br>• Blindness (`ConBlind`)<br>• Paralysis (`ConParalyze`)<br>• Fainting (`ConFaint`) | • Stealth detection & trap awareness.<br>• Mind's Eye critical confirmation. |
| **LER** (Learning) | `74` | • **Hex Breakthrough Roll**: Enables debuffs to penetrate enemy resistance ($10 + \frac{\text{curve}(\text{LER}, 100, 50)}{10}\%$).<br>• Memorization & spell stock capacity. | **Resists mental/hex debuffs**:<br>• Insanity (`ConInsane`)<br>• Hex Bane (`ConBane`)<br>• Excommunication (`ConExcommunication`)<br>• Nightmare (`ConNightmare`) | • **Max MP Secondary**: Adds $+0.5\text{ LER} \times \frac{\min(\text{LV}, 25)}{25}$.<br>• Skill training exp absorption rates. |
| **WIL** (Will) | `75` | • **Hex Defense Threshold**: TC.WIL directly cuts incoming hostile spell power.<br>• Cane & magic device accuracy input ($\lfloor\frac{7\text{WIL}}{12}\rfloor$).<br>• Cane damage multiplier ($\text{dMulti}$). | **Resists spirit/mental debuffs**:<br>• Fear (`ConFear`)<br>• Sleep (`ConSleep`)<br>• Confusion (`ConConfuse`)<br>• Dim / Stun (`ConDim`)<br>• Silence (`ConSilence`)<br>• Weakness (`ConWeakness`) | • **Max HP Secondary**: Adds $+0.5\text{ WIL} \times \frac{\min(\text{LV}, 25)}{25}$.<br>• **Max MP Core**: Adds $+1\times \text{WIL} \times \frac{\min(\text{LV}, 25)}{25}$. |
| **MAG** (Magic) | `76` | • **Spellcasting Success**: Drives Casting skill (304) divisor in `CalcCastingChance`.<br>• Magic wand & rod zapping power ($\lfloor\frac{\text{MAG}}{2}\rfloor$).<br>• Over-casting backfire mitigation (via Magic Capacity 303). | Resists mana burn and magical backlash | • **Max MP Core**: Doubled ($2\times \text{MAG}$) in base pool + adds $+1\text{ MAG}$ flat. |
| **CHA** (Charisma) | `77` | • **Party Ally Capacity**: $\text{clamp}(\lfloor\frac{\text{CHA}}{10}\rfloor, 1, 5)$.<br>• HoT (Healing over Time) buff power ($\text{curve}(50 + 5\text{CHA}, 400, 100)$).<br>• Hostile charm/seduction saving throw. | Resists charm and betrayal checks | • Shop purchase price discount ($\frac{100}{100 + \text{CHA}/2 + \text{Negotiation}}$).<br>• Symbiosis companion scaling. |
| **LUC** (Luck) | `78` | • **Dice Advantage / Disadvantage**: Re-rolls weapon damage dice, ammo dice, and defender armor dice (up to 20 re-rolls, taking best).<br>• Equipment curse resistance roll ($\text{rnd}(150 + 5\text{LUC} + 20\text{HolyRes}) \ge \text{power}$). | Equipment curse resistance | • Gamble chest jackpot chance ($\frac{100 + \text{LUC}}{10000}$).<br>• Rare loot drops and high-tier affixes. |
| **SPD** (Speed) | `79` | • **Action Pace / Simulation Accumulator**: Player-to-NPC turn ratio ($\text{baseActTime} \times \max(0.1, \frac{\text{PC}}{\text{NPC}})$).<br>• Evasion against sequential multi-attacks in the same turn. | Turn frequency advantage | • World simulation travel pace.<br>• Movement action consumption. |

> [!NOTE]
> **Legacy Attribute `INT` (Element 80)**: In original *Elona*, Intelligence existed as a separate attribute. In *Elin*, `SourceElement.asset` maps all cognitive, crafting, and spell learning mechanics strictly to **LER (Learning, 74)** and **MAG (Magic, 76)**. The property `Card.INT` remains solely as a serialized compatibility stub.

---

## 2. Primary Secondary Pools & Attribute Formulas

### 2.1 Maximum Health Points (`Chara.MaxHP`)

Decompiled from `Chara.cs:8540`:

$$\text{MaxHP} = \left\lfloor \left( (2\text{END} + \text{STR} + \lfloor\frac{\text{WIL}}{2}\rfloor) \times \frac{\min(\text{LV}, 25)}{25} + \text{END} + 10 \right) \times \frac{\text{LifeFactor}(60)}{100} \times \frac{\text{FactionMod}}{100} \right\rfloor$$

- **Endurance Multiplier**: **END** contributes twice as much as any other stat to the level-scaling pool, plus an additional flat $+1\text{ HP}$ per point.
- **Strength Contribution**: **STR** adds $+1\text{ HP}$ per point to the scaled base pool.
- **Will Contribution**: **WIL** adds $+0.5\text{ HP}$ per point to the scaled base pool.
- **Level Scaling Factor**: Scales linearly from Level 1 ($\frac{1}{25} = 4\%$) up to Level 25 ($\frac{25}{25} = 100\%$). Past Level 25, attributes scale at maximum efficiency.
- **FactionMod**: PC and player party minions use $100\%$. Bosses scale by $100 + 300 \times \text{rarity}$. Lone wolf feat (`1646`) adds $+(\text{EmptyAllySlots} \times \text{FeatLevel})\%$.

---

### 2.2 Maximum Mana Points (`StatsMana.max`)

Decompiled from `StatsMana.cs:5`:

$$\text{MaxMP} = \left\lfloor \left( (2\text{MAG} + \text{WIL} + \lfloor\frac{\text{LER}}{2}\rfloor) \times \frac{\min(\text{LV}, 25)}{25} + \text{MAG} + 10 \right) \times \frac{\text{ManaFactor}(61) - \text{AntiMagic}(93)}{100} \times \frac{\text{FactionMod}}{100} \right\rfloor$$

- **Magic Multiplier**: **MAG** is doubled ($2\times$) in the scaling term, plus an additional flat $+1\text{ MP}$ per point.
- **Will Contribution**: **WIL** adds $+1\text{ MP}$ per point to the scaled base pool.
- **Learning Contribution**: **LER** contributes half its value ($\lfloor\frac{\text{LER}}{2}\rfloor$) to the scaled pool.
- **AntiMagic Penalty (Element 93)**: Directly subtracts from the percentage multiplier, severely reducing maximum mana if equipped with anti-magic gear.

---

### 2.3 Maximum Stamina (`Chara.CalculateMaxStamina`)

Decompiled from `Chara.cs:2247-2264` and `StatsStamina.cs:13`:

$$\text{BaseStaminaInput} = \text{END} + \sum_{\text{all skills}} \text{SkillBaseRank}$$
$$\_maxStamina = \max\left(10,\; \text{curve}(\text{BaseStaminaInput},\; 30,\; 10,\; 60)\right) + 15$$
$$\text{MaxStamina} = \left\lfloor \_maxStamina \times \frac{\text{VigorFactor}(62)}{100} \right\rfloor$$

- **Endurance Foundation**: **END** serves as the initial anchor for stamina before adding the total base ranks of every learned skill on the character.
- **Soft-Cap Curve**: Inputs above 30 are compressed using square-root dampening (`EClass.curve`), ensuring stamina does not run away infinitely while maintaining progression.

---

### 2.4 Carrying Weight Limit (`Chara.WeightLimit`)

Decompiled from `Chara.cs:8560`:

$$\text{WeightLimit (mS)} = \left( 500\text{STR} + 250\text{END} + 2000\text{Weightlifting}(207) \right) \times (\text{Feat}_{1411} ? 5 : 1) + 45{,}000\text{ mS}$$

- **Base Allowance**: All characters begin with a baseline carrying capacity of $45.0\text{s}$ ($45{,}000\text{ mS}$).
- **Strength Scaling**: Every point of **STR** adds $+0.5\text{s}$ ($500\text{ mS}$).
- **Endurance Scaling**: Every point of **END** adds $+0.25\text{s}$ ($250\text{ mS}$).
- **Weightlifting Scaling**: Every rank of Weightlifting adds $+2.0\text{s}$ ($2{,}000\text{ mS}$).
- **Titan Pack Feat (`1411`)**: Multiplies attribute and skill carrying capacity by $5\times$.

---

## 3. Offensive Combat Formulas (Damage & Accuracy)

### 3.1 Base Accuracy Formula (`toHitBase`)

Decompiled from `AttackProcess.cs:187, 215, 275`:

The base accuracy before item bonuses and enchantments is evaluated through three distinct archetypes:

- **Melee Weapons (Long Sword, Short Sword, Axe, Mace, Polearm, Scythe, Staff):**
  $$\text{toHitBase} = \text{curve}\left( \left\lfloor\frac{\text{DEX}}{4}\right\rfloor + \left\lfloor\frac{\text{ParentAttribute}}{3}\right\rfloor + \text{WeaponSkill},\; 50,\; 25 \right) + 50$$
  - Long Sword (`101`), Axe (`102`), Scythe (`110`) use **STR** as Parent Attribute:
    $$\text{Input} = \lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{STR}}{3}\rfloor + \text{Skill}$$
  - Mace (`111`), Polearm (`106`), Staff (`103`) use **END** as Parent Attribute:
    $$\text{Input} = \lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{END}}{3}\rfloor + \text{Skill}$$
  - Short Sword (`107`) uses **DEX** as Parent Attribute:
    $$\text{Input} = \lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{DEX}}{3}\rfloor + \text{Skill} = \lfloor\frac{7\text{DEX}}{12}\rfloor + \text{Skill}$$

- **Ranged Weapons (Bows, Crossbows, Guns):**
  - Bow (`104`) uses **DEX** as Parent Attribute:
    $$\text{Input} = \lfloor\frac{7\text{DEX}}{12}\rfloor + \text{BowSkill}$$
  - Crossbow (`109`) and Gun (`105`) use **PER** as Parent Attribute:
    $$\text{Input} = \lfloor\frac{\text{DEX}}{4}\rfloor + \lfloor\frac{\text{PER}}{3}\rfloor + \text{RangedSkill}$$

- **Cane / Magic Wand (`305`):**
  Uses **WIL** instead of DEX:
  $$\text{toHitBase} = \text{curve}\left( \left\lfloor\frac{\text{WIL}}{4}\right\rfloor + \left\lfloor\frac{\text{WIL}}{3}\right\rfloor + \text{MagicDeviceSkill},\; 50,\; 25 \right) + 50 = \text{curve}\left( \left\lfloor\frac{7\text{WIL}}{12}\right\rfloor + \text{Skill},\; 50,\; 25 \right) + 50$$

- **Unarmed Martial Arts:**
  $$\text{toHitBase} = \text{curve}\left( \left\lfloor\frac{\text{DEX}}{3}\right\rfloor + \left\lfloor\frac{\text{STR}}{3}\right\rfloor + \text{MartialSkill},\; 50,\; 25 \right) + 50$$

- **Throwing Attacks:**
  $$\text{toHitBase} = \text{curve}\left( \left\lfloor\frac{\text{DEX}}{4}\right\rfloor + \left\lfloor\frac{\text{STR}}{2}\right\rfloor + \text{ThrowingSkill},\; 50,\; 25 \right) + 75$$

---

### 3.2 Damage Multiplier Formula (`dMulti`)

Decompiled from `AttackProcess.cs:213, 273`:

The character's damage multiplier is the primary scaling coefficient applied to base weapon and ammo dice rolls:

- **Standard Melee & Ranged Weapons:**
  $$\text{dMulti} = 0.6 + \frac{\text{ParentAttribute} + \lfloor\frac{\text{WeaponSkill}}{2}\rfloor + \text{Tactics/Marksman}}{50} + 0.05 \times \text{MasteryFeat}$$
  - **STR**: Drives $\text{dMulti}$ for Long Swords, Axes, and Scythes.
  - **END**: Drives $\text{dMulti}$ for Maces, Polearms, and Staves.
  - **DEX**: Drives $\text{dMulti}$ for Short Swords and Bows.
  - **PER**: Drives $\text{dMulti}$ for Guns and Crossbows.
  - **WIL**: Drives $\text{dMulti}$ for Canes.
  - **Scaling Rate**: Every **50 points** in the governing parent attribute adds $+1.0\times$ to the final damage multiplier!

- **Martial Arts (Unarmed):**
  $$\text{dMulti}_{\text{martial}} = 0.6 + \frac{\lfloor\frac{\text{STR}}{2}\rfloor + \lfloor\frac{\text{MartialSkill}}{2}\rfloor + \lfloor\frac{\text{Tactics}}{2}\rfloor}{50} + 0.05 \times \text{MeleeMastery}$$
  - On a critical hit, martial arts damage multiplier is amplified by an additional $1.25\times$:
    $$\text{dMulti}_{\text{crit}} = \text{dMulti} \times 1.25$$

---

### 3.3 Throwing Combat Formulas

Decompiled from `AttackProcess.cs:175-190`:

Throwing mechanics feature unique attribute scaling tied directly to item weight and Strength:

1. **Throwing Weight Factor (`num2`):**
   $$\text{WeightFactor} = \text{clamp}\left( 3\sqrt{\text{Weight}} + 25,\; 10,\; 400 + 50\sqrt{\text{STR}} \right)$$
   Higher **STR** raises the ceiling on how much damage can be extracted from heavy objects (such as boulders and anvils).
2. **Dice Dimension Scaling (`dDim`):**
   $$\text{dDim} = \left\lfloor \left( (\text{IsNPC} ? \text{LV} : 0) + \text{STR} + \text{ThrowingSkill}(108) \right) \times \frac{\text{WeightFactor}}{100} \times \frac{\text{HardnessFactor}}{100} \times \frac{1}{2} \right\rfloor$$
   **STR** directly expands the damage dice sides of thrown items.

---

### 3.4 Posture Accuracy Mitigations

Decompiled from `AttackProcess.cs:354-364`:

- **Riding Penalty Mitigation (Mounted Combat):**
  $$\text{toHit} = \text{toHit} \times \frac{100}{100 + \frac{1000}{\max(5,\; 10 + \text{STR})}}$$
  **STR** directly reduces the accuracy penalty caused by riding an unruly mount.
- **Parasite Penalty Mitigation:**
  $$\text{toHit} = \text{toHit} \times \frac{100}{100 + \frac{2000}{\max(5,\; 10 + \text{DEX})}}$$
  **DEX** directly reduces the penalty when attacking while latched onto a host.

---

## 4. Defensive Combat Formulas (Evasion, PV, Debuff Resistance)

### 4.1 Base Evasion Formula (`AttackProcess.evasion`)

Decompiled from `AttackProcess.cs:396`:

$$\text{EvasionInput} = \left\lfloor\frac{\text{TC.PER}}{3}\right\rfloor + \text{EvasionSkill}(150)$$
$$\text{evasion} = \text{curve}(\text{EvasionInput},\; 50,\; 10) + \text{TC.DV} + 25$$

- **Perception as Core Evasion**: Every 3 points of **PER** provides $+1$ base evasion input before the soft-cap curve.
- **Opposed Hit Roll Resolution**:
  ```csharp
  // AttackProcess.cs:1183
  if (EClass.rnd(toHit) < EClass.rnd(evasion * (IsRanged ? 150 : 125) / 100))
  {
      return false; // Dodged / Evaded
  }
  ```
  Modified evasion is boosted by $+25\%$ against melee attacks and $+50\%$ against ranged attacks.

---

### 4.2 Effective Protection Value (`Card.ApplyProtection`)

Decompiled from `Card.cs:4253`:

$$\text{Effective PV} = \text{PV} + \text{ArmorSkillValue} + \left\lfloor\frac{\text{DEX}}{10}\right\rfloor$$

- **Dexterity Armor Synergy**: Every 10 points of **DEX** grants $+1$ Effective PV.
- **Mitigation Pipeline**:
  - **Layer 1 (Hyperbolic Cut):** $\text{dmg} = \lfloor\text{dmg} \times \frac{100}{\max(100 + \text{Effective PV},\; 1)}\rfloor$.
  - **Layer 2 (Dice Roll):** Subtracts a rolled armor dice pool based on $\lfloor\frac{\text{Effective PV}}{4}\rfloor$.

---

### 4.3 Status Effect & Debuff Resistance (`defenseAttb`)

Decompiled from `Chara.cs:10122-10137` and `BaseCondition.cs:459`:

Every negative condition in Elin specifies a **Defense Attribute** (`defenseAttb`) in `SourceStat.asset`. When a condition is inflicted, its initial power is filtered through hyperbolic attribute mitigation:

$$\text{Power}_{\text{mitigated}} = \left\lfloor \frac{100 \times \text{Power}_{\text{incoming}}}{\max(100 + \text{DefenseAttribute},\; 1)} \right\rfloor$$

- **The 40-Power Nullification Threshold**:
  If the target possesses elemental resistance and the mitigated power drops to $\le 40$ (or $\le 0$), the debuff is **completely nullified and prevented from taking effect**:
  ```csharp
  // Chara.cs:10133
  c.power /= num * num + 1;
  if (c.power <= 40)
  {
      return null; // Completely resisted!
  }
  ```

#### Condition Defense Attribute Mapping Table

| Defense Attribute | Governed Combat Debuffs | In-Game Condition Effect & Combat Impact |
| :---: | :--- | :--- |
| **END** (Endurance) | **Poison** (`ConPoison`)<br>**Bleeding** (`ConBleed`)<br>**Suffocation** (`ConSuffocation`)<br>**Elemental Scar** (`ConWeakResEle`) | Directly cuts incoming poison ticks ($\text{rnd}(\text{END}/10 + 2) + 1$), slows blood loss rate, prevents suffocation choke, and resists elemental vulnerability debuffs. |
| **WIL** (Will) | **Fear** (`ConFear`)<br>**Sleep** (`ConSleep`)<br>**Confusion** (`ConConfuse`)<br>**Dim / Stun** (`ConDim`)<br>**Silence** (`ConSilence`)<br>**Weakness** (`ConWeakness`) | Shields mental integrity: prevents forced flee (Fear), prevents 100% crit vulnerability from sleep, halves confusion turn length, and prevents casting silence. |
| **PER** (Perception) | **Blindness** (`ConBlind`)<br>**Paralysis** (`ConParalyze`)<br>**Fainting** (`ConFaint`) | Shields sensory organs: avoids catastrophic accuracy reduction ($/10$ for ranged, $/3$ for melee), prevents total paralysis lock, and resists knockout blows. |
| **DEX** (Dexterity) | **Entangled** (`ConEntangle`) | Enables agile slip and escape from web traps, entangling vines, and constraining nets. |
| **LER** (Learning) | **Insanity** (`ConInsane`)<br>**Hex Bane** (`ConBane`)<br>**Excommunication** (`ConExcommunication`)<br>**Nightmare** (`ConNightmare`) | Shields cognitive fortitude: mitigates sanity loss from eldritch abominations, prevents divine curses, and cuts hex bane duration. |

---

## 5. Magical Combat Formulas (Spells, Devices, Backfire)

### 5.1 Spellcasting Success Rate (`Chara.CalcCastingChance`)

Decompiled from `Chara.cs:6668-6746`:

$$\text{Difficulty} = 100 + \text{SpellLevel} - 10 - \frac{\text{SpellSourceLV} \times \text{ManaCost} \times \text{ArmorPenalty}}{\max(10 + \text{CastingSkill} \times 10,\; 1)}$$
$$\text{Success Rate} = \text{clamp}\left(\text{Difficulty},\; 0,\; 100 - \text{FailureCap}\right)\%$$

- **Magic Drives Casting**: Casting skill (`304`) uses **MAG** as parent attribute. Raising MAG directly accelerates Casting skill learning and boosts its value.
- **Armor Penalty Mitigation**:
  - Light Armor (`120`, parent **DEX**): $\text{Penalty} = 10 - \lfloor\frac{\text{LightArmorSkill}}{5}\rfloor$.
  - Heavy Armor (`122`, parent **END**): $\text{Penalty} = 20 - \lfloor\frac{\text{HeavyArmorSkill}}{5}\rfloor$.

---

### 5.2 Hex Defense & Breakthrough System

Decompiled from `ActEffect.cs:2360-2395`:

When casting debuff spells or hostile hexes:

1. **Target Willpower Defense Threshold (`num13`):**
   $$\text{Hex Defense Threshold} = \frac{\text{TC.WIL} \times (\text{IsBoss} ? 20 : 5) + 5 \times \text{HolyVeil}}{\text{hexPower}}$$
   Target's **WIL** directly creates an opposing roll hurdle against incoming hexes.
2. **Attacker Learning Breakthrough Roll (`num14`):**
   If the target's Will threshold exceeds incoming power, the caster can still force the hex to land via a **Learning Breakthrough**:
   $$\text{Breakthrough Chance} = 10 + \frac{\text{curve}(\text{CC.LER},\; 100,\; 50)}{10}\%$$
   $$\text{Hex Lands if: } \text{rnd}(100) \le \text{Breakthrough Chance}$$
   High **LER** enables casters to pierce through the mental wards of high-WIL bosses.

---

### 5.3 Magic Wand & Rod Zapping Power (`ActZap.cs`)

Decompiled from `ActZap.cs:31`:

$$\text{Zap Power} = \text{WandBasePower} \times \frac{100 + 10 \times \text{MagicDevice}(305) + \lfloor\frac{\text{MAG}}{2}\rfloor + \lfloor\frac{\text{PER}}{2}\rfloor}{100}$$

- **Dual-Stat Synergy**: Wand damage and effect potency scale directly with both **Magic** and **Perception** ($\frac{\text{MAG} + \text{PER}}{2}$).

---

### 5.4 Over-Casting Mana Backfire Damage (`StatsMana.Mod`)

Decompiled from `StatsMana.cs:36-50`:

When casting spells with insufficient MP, the character enters negative mana and suffers direct HP damage from **Mana Backfire**:

$$\text{Backfire Damage} = \lfloor -\text{NegativeMP} \times \frac{400}{100 + 10 \times \text{MagicCapacity}(303)} \rfloor$$

- **Magic Drives Magic Capacity**: Magic Capacity (`303`) has **MAG** as parent attribute. High MAG reduces the backfire multiplier from $4.0\times$ down to negligible levels.
- **Bonded With Mana Feat (`1201`)**: Divides all backfire damage by $3\times$.

---

## 6. Critical Hits, Luck & Action Economy

### 6.1 Natural Critical Hit Formula (`AttackProcess.CalcHit`)

Decompiled from `AttackProcess.cs:1188`:

$$\text{Natural Crit Chance} = \frac{\text{PER} + 50}{5000} = 1.0\% + \frac{\text{PER}}{50}\%$$

- At $\text{PER} = 50$: $2.0\%$ chance.
- At $\text{PER} = 100$: $3.0\%$ chance.
- At $\text{PER} = 200$: $5.0\%$ chance.
- At $\text{PER} = 300$: $7.0\%$ chance.

---

### 6.2 Luck Advantage & Curse Resistance (`Dice.cs` & `ActEffect.cs`)

- **Dice Advantage Algorithm (`Dice.cs:66`):**
  When Luck is positive, rolls for weapon dice, ammunition dice, and defender's PV armor mitigation re-roll up to 20 times taking the highest value:
  $$\text{Re-Roll Count} = \min\left(20,\; \left\lfloor\frac{\text{LUC}}{50}\right\rfloor + 1\right)$$
- **Equipment Curse Resistance (`ActEffect.cs:2199`):**
  $$\text{Curse Ward Check} = \text{rnd}\left(150 + 5\text{LUC} + 20\text{HolyResistance}\right) \ge \text{SpellPower}$$
  Every point of **LUC** adds $+5$ to the curse ward roll.

---

### 6.3 Speed Ratio & Action Pace (`GameUpdater.cs`)

$$\text{Action Pace} = \text{baseActTime} \times \max\left(0.1,\; \frac{\text{Player Speed}}{\text{NPC Speed}}\right)$$

- When Player Speed is $200$ and NPC Speed is $100$, the player executes 2 complete turns for every 1 action the NPC receives.
- **Mount Speed Degradation Mitigation (`Chara.RefreshSpeed:2113`):**
  Mount's **STR** and Rider's Riding skill directly mitigate the mount's speed degradation divisor:
  $$\text{Divisor} = 100 + \text{Speed} \times \text{RidingFactor} - \text{Mount.STR} - 2\times\text{Rider.RidingSkill}$$
