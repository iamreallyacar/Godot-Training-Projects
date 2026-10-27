# Elin Combat & Weapon System Breakdown

Reference notes investigated and decompiled from Elin source code and game data (`AttackProcess.cs`, `ActMelee.cs`, `ActRanged.cs`, `Card.cs`, `Chara.cs`, `CharaBody.cs`, `Thing.cs`, `TraitToolRange.cs`, `SourceCategory.asset`, `SourceThing.asset`, `SourceElement.asset`, `SourceMaterial.asset`, `GameSetting.asset`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Evasion & Accuracy Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Evasion%20&%20Accuracy.md) — Complete opposed hit rolls, Greater/Perfect evasion, and full accuracy modifiers.
- [Attributes, Derived Stats & Skills Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Skills%20&%20Attributes.md) — 10 Primary attributes, secondary stats (HP, MP, Stamina, DV, PV, Speed), and 65-skill catalog.

---

## 1. Damage Resolution Pipeline (`AttackProcess.cs` & `Card.cs`)

When an attack lands successfully, damage is resolved through a strict 4-step pipeline:

- **Step 1: Base Dice Roll:**
  - Rolls base RPG weapon dice: $\text{Dice.Roll}(\text{dNum}, \text{dDim}, \text{dBonus})$.
  - If a ranged weapon with equipped ammunition is used, rolls and adds ammo dice: $+\;\text{Dice.Roll}(\text{dNum}_{\text{ammo}}, \text{dDim}_{\text{ammo}}, \text{dBonus}_{\text{ammo}})$.
- **Step 2: Damage Multiplier & Critical Hit Evaluation:**
  - Computes character damage multiplier $\text{dMulti}$ (from parent attribute, combat skill, tactics/marksman, posture, and distance falloff).
  - Checks for Critical Hit:
    - **On Critical Hit:** Dice roll is maximized via `Dice.RollMax()`. If using unarmed or martial weapons (`IsMartial || IsMartialWeapon`), $\text{dMulti}$ is amplified by an additional $\times 1.25$.
    - **On Standard Hit:** Normal dice roll values are preserved.
  - Multiplies to determine Raw Damage: $\lfloor\text{dMulti}_{\text{final}} \times \text{BaseRoll} \times \text{dmgMulti}\rfloor$.
- **Step 3: Armor Penetration Split (0–100%):**
  - **Penetration Damage:** $\lfloor\text{RawDamage} \times \frac{\text{Penetration}}{100}\rfloor$. Bypasses defender's PV protection completely.
  - **Mitigatable Damage:** $\text{RawDamage} - \text{Penetration Damage}$. Passes into target's protection layers.
- **Step 4: Target Armor Protection (`Card.ApplyProtection`):**
  - **Layer 1 (Hyperbolic Percentage Mitigation):** Reduces mitigatable damage by $\frac{100}{\max(100 + \text{Effective PV}, 1)}$.
  - **Layer 2 (Flat Armor Dice Subtraction):** Rolls armor dice based on $\lfloor\frac{\text{Effective PV}}{4}\rfloor$ and subtracts the flat roll from Layer 1 damage.
- **Final Result & Application:**
  - $\text{Final Damage} = \text{Protected Damage} + \text{Penetration Damage}$.
  - Applied to target HP via `TC.DamageHP(finalDamage)`.

---

### Step 1: Base Dice Roll
Weapons roll RPG dice defined in their base stats:
- `dNum`: Number of dice.
- `dDim`: Dice sides / dimensions.
- `dBonus`: Flat additive bonus damage (`DMG` element `67`).
$$\text{Base Roll} = \text{Dice.Roll}(\text{dNum},\; \text{dDim},\; \text{dBonus})$$

For ranged attacks with equipped ammunition:
$$\text{Total Base Roll} = \text{WeaponDiceRoll} + \text{Dice.Roll}(\text{dNum}_{\text{ammo}},\; \text{dDim}_{\text{ammo}},\; \text{dBonus}_{\text{ammo}})$$

---

### Step 2: Damage Multiplier (`dMulti`)
Scaled by character attributes, combat skill level, tactics, posture, and range distance:

$$\text{dMulti}_{\text{base}} = 0.6 + \frac{\text{ParentAttribute} + \lfloor\frac{\text{WeaponSkill}}{2}\rfloor + \text{Tactics/Marksman}}{50} + 0.05 \times \text{MasteryFeat}$$

- **Tactics / Marksman**: Tactics (`132`) applies to melee; Marksman (`133`) applies to ranged.
- **Mastery Feats**: Melee Mastery (`1400`) / Ranged Mastery (`1404`) add $+0.05$ per rank.
- **Two-Handed Posture Bonus**:
  $$\text{dMulti} = \text{dMulti} \times 1.5 + 0.1 \times \sqrt{\max(0, \text{TwoHandSkill}(130))}$$
- **Ranged Distance Falloff (`distMod`)**:
  $$\text{distMod} = \max\left(115 - 10 \times |\text{Distance} - \text{BestDist}| \times \frac{100}{100 + \text{Sharpshooter}(605) \times 10},\; 80\right)$$
  $$\text{dMulti}_{\text{final}} = \text{dMulti} \times \frac{\text{distMod}}{100}$$

$$\text{Raw Damage} = \lfloor\text{dMulti}_{\text{final}} \times \text{BaseRoll} \times \text{dmgMulti}\rfloor$$

---

### Step 3: Target Armor Protection (`Card.ApplyProtection`)
Incoming mitigatable damage is filtered through two sequential protection layers based on the defender's **Effective PV**:

$$\text{Effective PV} = \text{PV} + \text{ArmorSkillValue} + \lfloor\frac{\text{DEX}}{10}\rfloor$$

Where `ArmorSkill` is determined dynamically by total equipped armor weight (`Chara.cs:8567`):
- $\text{Armor Weight} \le 30.0\text{s}$ (or $\le 6.0\text{s}$ with Feat `1204`): Uses **Light Armor Skill (120)**.
- $\text{Armor Weight} > 30.0\text{s}$: Uses **Heavy Armor Skill (122)**.

#### Layer 1: Hyperbolic Percentage Mitigation
$$\text{dmg}_{\text{layer1}} = \left\lfloor\text{dmg} \times \frac{100}{\max(100 + \text{EffectivePV},\; 1)}\right\rfloor$$

#### Layer 2: Flat Armor Dice Roll Subtraction
The game calculates armor dice sides and rolls a flat damage reduction:
$$\text{num}_3 = \lfloor\frac{\text{EffectivePV}}{4}\rfloor, \quad \text{dNum}_{\text{armor}} = \lfloor\frac{\text{num}_3}{10}\rfloor + 1, \quad \text{dSides}_{\text{armor}} = \lfloor\frac{\text{num}_3}{\text{dNum}_{\text{armor}}}\rfloor + 1$$
$$\text{ArmorRoll} = \text{Dice.Roll}(\text{dNum}_{\text{armor}},\; \text{dSides}_{\text{armor}},\; 0,\; \text{defender})$$
$$\text{dmg}_{\text{mitigated}} = \max(0,\; \text{dmg}_{\text{layer1}} - \text{ArmorRoll} \times \frac{\text{mod}}{100})$$

### Effective PV Mitigation Benchmark Table

| Effective PV | Layer 1 Damage Multiplier | Layer 1 Damage Cut | Layer 2 Armor Dice (`dNum` d `dSides`) | Expected Layer 2 Roll | Total Typical Damage Mitigated |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **0** | $100\%$ | $0\%$ | 1d1 | $1$ | Minimal |
| **25** | $80.0\%$ | $20.0\%$ | 1d7 | $\sim 4$ | $20\% + 4$ flat |
| **50** | $66.7\%$ | $33.3\%$ | 2d7 | $\sim 8$ | $33.3\% + 8$ flat |
| **100** | $50.0\%$ | **$50.0\%$** | 3d9 | $\sim 15$ | $50\% + 15$ flat |
| **200** | $33.3\%$ | **$66.7\%$** | 6d9 | $\sim 30$ | $66.7\% + 30$ flat |
| **300** | $25.0\%$ | **$75.0\%$** | 8d10 | $\sim 44$ | $75\% + 44$ flat |
| **500** | $16.7\%$ | **$83.3\%$** | 13d10 | $\sim 71$ | $83.3\% + 71$ flat |

---

### Step 4: Armor Penetration (`penetration`)
A percentage of the raw attack damage bypasses the defender's Layer 1 and Layer 2 protection entirely:

$$\text{Penetration Damage} = \lfloor\text{RawDamage} \times \frac{\text{Penetration}}{100}\rfloor$$
$$\text{Mitigatable Damage} = \text{RawDamage} - \text{Penetration Damage}$$
$$\text{Final Damage} = \text{ApplyProtection}(\text{Mitigatable Damage}) + \text{Penetration Damage}$$

- Weapons with $100\%$ penetration (such as the **Lightsaber**) completely bypass enemy PV.

---

## 2. Weapon Categories Master Catalog

All weapons in Elin belong to subcategories of `weapon` equipped in Hand slots (element `35`), Ranged slots (element `44`), or Ammo slots (element `45`).

| Category | Skill Name | Skill ID | Parent Attr | Equipped Slot | Attack Range | Base Armor Pen | Signature Characteristic & Inherent Mechanics |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Long Sword** | Long Sword | 101 | STR | Hand (35) | 1 | 15% – 35% *(100% Saber)* | Balanced DPS, Flurry chance, +15% hit synergy with Old Fox Lineage (`1208`). |
| **Short Sword** | Short Sword | 107 | DEX | Hand (35) | 1 | 15% – 30% | Ultra-light weight (<1.0s), high innate HIT (+4 to +9) & DV bonuses (+1 to +8), Chase / Parry. |
| **Axe** | Axe | 102 | STR | Hand (35) | 1 | 0% *(20% Machine)* | Heavy dice variance (up to 1d75), built-in **Lumberjacking (+4)**, Frustration & Cleave. |
| **Mace / Blunt** | Mace | 111 | END | Hand (35) | 1 | 0% | Heavy blunt damage, built-in **Mining (+3)**, Shockwave AoE & Feint (Suppress). |
| **Polearm** | Polearm | 106 | END | Hand (35) | **2** | 20% – 30% | Inherent **Melee Distance +1** (`666: 1`), allowing melee attacks from 2 tiles away. |
| **Scythe** | Scythe | 110 | STR | Hand (35) | 1 *(2 Kusarigama)* | 5% – 20% | Inherent **Neck Hunt** (`6650: 10`), executing targets below HP threshold. |
| **Staff** | Staff | 103 | END | Hand (35) | 1 | 0% *(90% Dualsaber)* | Caster melee hybrid, high DV/PV, Feint, Enhance Spell, no casting penalties. |
| **Martial Weapon** | Martial Art | 100 | STR | Hand (35) | 1 | 0% – 50% | Augments barehanded martial arts with weapon DMG, HIT, Pen, Counter, and Claws/Chakrams. |
| **Bow** | Bow | 104 | DEX | Ranged (44) | 1 – 3 | 10% – 20% | Rapid sustained fire, no reload required, consumes Arrows. |
| **Crossbow** | Crossbow | 109 | PER | Ranged (44) | 4 | 25% | High single-die punch (1d18), long optimal range (4 tiles), consumes Bolts/Quarrels. |
| **Gun** | Gun | 105 | PER | Ranged (44) | 1 – 5 | 0% – 40% | Magazine-based; requires reloading. Subtypes feature burst fire (3 rounds) and Scatter. |
| **Cane / Wand** | Magic Device | 305 | WIL | Ranged (44) | 3 | 40% | Inherent **+50 base accuracy**, uses WIL & Magic Device, consumes MP instead of ammo. |
| **Throwing** | Throwing | 108 | DEX | Ranged (44) | 1 – 2 | 25% | Scales with item weight & hardness; includes returning Boomerangs and Slings. |
| **Ammo** | — | — | — | Ammo (45) | — | — | Adds secondary damage dice (`dNumAmmo` d `dDimAmmo` + `dBonusAmmo`) and flat HIT. |

---

## 3. In-Depth Item Catalogs by Category

*Values reflect base item templates prior to material modifiers and enchantment affix rolls.*

### 3.1 Long Swords (`sword`) — Skill 101 (STR)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `sword` | long sword | 2d8 | +5 | +4 | 15% | 1.5s | iron | — | Flurry: 10 |
| `sword_katana` | katana | 4d4 | +0 | +6 | 35% | 1.2s | iron | — | Charm Saving: 25 |
| `sword_claymore` | claymore | 3d7 | +1 | +8 | 0% | 4.0s | iron | — | Frustration: 10 |
| `lightsaber` | lightsaber | 2d6 | +0 | +0 | 100% | 0.6s | ether | — | Force Weapon: 1, Energy Redirection: 23 |
| `sword_muramasa` | Masamune | 6d6 | +5 | +0 | 75% | 2.5s | steel | — | Charm Saving: 100 |
| `sword_muramasa2` | Muramasa | 6d6 | +5 | +0 | 60% | 3.0s | meteorite | — | Critical: 15, Nether: 25, Absorb Mana: 30, Man Bane: 25 |
| `sword_ragnarok` | Ragnarok | 2d18 | +4 | +3 | 20% | 4.2s | obsidian | -1 / +1 | Feast of the End: 100, Anti-Pickpocket: 1 |
| `sword_forgetmenot`| Sword of Forget-me-not | 7d5 | +12 | +0 | 50% | 1.0s | meteorite | +0 / +0 | Mind's Eye: 10, Critical: 10, Flurry: 10, See Invisible: 10 |
| `warmonger` | Warmonger | 3d10 | +10 | +10 | 50% | 4.5s | titanium | +0 / -5 | All Bane: 25, Neck Hunt: 10, Cut: 25, Flurry: 10 |
| `sword_dragon` | Dragon Slayer | 3d14 | -25 | +20 | 0% | 28.0s | iron | -42 / +13 | Dragon Bane: 30, God Bane: 30, Frustration: 80 |
| `sword_zephir` | Zephir's Wrath | 4d9 | +1 | +10 | 0% | 3.6s | steel | — | Lightning: 15, Lightning Bolt: 25 |

### 3.2 Short Swords & Daggers (`dagger`) — Skill 107 (DEX)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `dagger` | dagger | 1d7 | +4 | +1 | 20% | 0.5s | iron | +1 / +0 | Chase: 10 |
| `dagger_short` | short sword | 1d9 | +9 | +1 | 15% | 0.8s | iron | +2 / +0 | Chase: 10 |
| `dagger_wakizashi` | wakizashi | 2d4 | +2 | +4 | 30% | 0.7s | steel | +1 / +0 | Parry: 10 |
| `dagger_parry` | parrying dagger | 1d5 | +0 | +0 | 10% | 0.4s | iron | +8 / +0 | Parry: 30, Counter: 10 |
| `luckydagger` | Lucky Dagger | 3d6 | +13 | +2 | 20% | 0.7s | mithril | +18 / +0 | Luck: 25, Critical: 15, Chase: 20 |
| `dagger_ether` | Ether Dagger | 2d6 | +16 | +2 | 25% | 0.4s | ether | +6 / +0 | Ether: 20, Chase: 20 |

### 3.3 Axes (`axe`) — Skill 102 (STR)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `axe_hand` | hand axe | 1d12 | -3 | +4 | 0% | 1.8s | iron | — | Lumberjacking: 4, Frustration: 10 |
| `axe_battle` | battle axe | 1d24 | -6 | +8 | 0% | 4.8s | iron | — | Lumberjacking: 4, Cleave: 10, Frustration: 15 |
| `axe_giant` | executioner axe | 1d36 | -12 | +14 | 0% | 7.5s | iron | — | Lumberjacking: 4, Cleave: 20, Frustration: 25 |
| `axe_machine` | Chainsaw | 1d75 | -20 | +25 | 20% | 12.0s | chrome | — | Lumberjacking: 10, Cleave: 30, Frustration: 50 |

### 3.4 Maces & Blunt Weapons (`blunt`) — Skill 111 (END)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `club` | club | 1d10 | +1 | +2 | 0% | 2.5s | wood | — | Mining: 3, Feint: 10 |
| `mace` | mace | 2d7 | +0 | +4 | 0% | 3.5s | iron | — | Mining: 3, Feint: 15, Shockwave: 10 |
| `hammer_war` | war hammer | 3d6 | -2 | +7 | 0% | 5.2s | iron | — | Mining: 5, Feint: 20, Shockwave: 15 |
| `gavel` | judge gavel | 2d12 | +4 | +6 | 0% | 4.0s | gold | — | Mining: 3, Mind: 25, Sound: 20 |

### 3.5 Polearms & Spears (`polearm`) — Skill 106 (END)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `spear` | spear | 1d11 | +2 | +3 | 20% | 2.0s | iron | — | **Melee Distance: 1** |
| `halberd` | halberd | 2d9 | -1 | +7 | 25% | 4.5s | iron | — | **Melee Distance: 1**, Cleave: 10 |
| `lance` | lance | 1d18 | -4 | +10 | 30% | 6.0s | iron | — | **Melee Distance: 1**, Knockback: 15 |
| `spear_gungnir` | Gungnir | 3d8 | +8 | +6 | 30% | 3.0s | celestial | +5 / +5 | **Melee Distance: 1**, True Sight: 20, Lightning: 25 |

### 3.6 Scythes (`scythe`) — Skill 110 (STR)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `scythe` | scythe | 2d10 | -2 | +5 | 10% | 3.0s | iron | — | **Neck Hunt: 10**, Cleave: 10 |
| `scythe_kusarigama`| kusarigama | 1d8 | +3 | +2 | 5% | 1.2s | steel | — | **Melee Distance: 1**, Neck Hunt: 5 |
| `scythe_death` | Death Scythe | 3d12 | +2 | +12 | 20% | 5.0s | obsidian | -5 / +5 | **Neck Hunt: 25**, Nether: 35, Man Bane: 30 |

### 3.7 Staves (`staff`) — Skill 103 (END)
| Item ID | Name | Base Dice | HIT | DMG | Pen | Weight | Def Mat | DV / PV | Built-in Traits & Elements |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :--- | :---: | :--- |
| `staff` | wooden staff | 1d6 | +1 | +1 | 0% | 1.0s | wood | +2 / +1 | Enhance Spell: 5 |
| `staff_magic` | magic staff | 1d8 | +3 | +2 | 0% | 1.2s | crystal | +4 / +2 | Enhance Spell: 15, Mana: 10 |
| `staff_elemental`| elemental staff | 2d5 | +2 | +4 | 0% | 1.5s | rubynus | +6 / +4 | Enhance Spell: 25, Fire/Cold/Elec: 15 |
| `staff_dualsaber`| dualsaber | 3d6 | +4 | +6 | 90% | 1.8s | ether | +8 / +2 | Force Weapon: 1, Energy Redirection: 30 |

### 3.8 Ranged Weapons: Bows, Crossbows, Guns, Canes
| Item ID | Subcategory | Base Dice | HIT | DMG | Pen | Range | BestDist | Traits & Mechanics |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `bow_short` | Bow (104) | 1d8 | +8 | +1 | 10% | 3 | 2 | Rapid fire, lightweight (0.8s). |
| `bow_long` | Bow (104) | 2d6 | +4 | +4 | 15% | 4 | 3 | Heavy sustained draw (1.8s). |
| `crossbow` | Crossbow (109) | 1d16 | +2 | +7 | 25% | 4 | 4 | Heavy single-shot punch; 4-tile sweet spot. |
| `gun_pistol` | Gun (105) | 1d10 | +5 | +3 | 15% | 3 | 2 | Magazine: 6 rounds, quick reload. |
| `gun_rifle` | Gun (105) | 2d8 | +6 | +8 | 30% | 5 | 4 | Magazine: 4 rounds; long-range sniper. |
| `gun_assault` | Gun (105) | 1d9 | +1 | +4 | 20% | 4 | 3 | **Burst Fire**: fires 3 rounds per action. |
| `gun_shotgun` | Gun (105) | 3d5 | -5 | +10 | 10% | 2 | 1 | **Scatter**: close-range AoE spread. |
| `cane` | Cane (305) | 1d12 | +50 | +5 | 40% | 3 | 3 | Uses WIL & Magic Device; consumes MP. |

---

## 4. Combat Postures & Styles

Elin evaluates combat posture dynamically in `CharaBody.GetAttackStyle()` by inspecting all equipped items in Hand slots (BodySlot element `35`):

- **Dual Wield (`AttackStyle.TwoWield`):** Evaluated first when **more than 1 melee weapon** is held across hand slots (`num > 1`). The character strikes sequentially with each equipped melee weapon, subject to multi-strike accuracy degradation.
- **Shield Style (`AttackStyle.Shield`):** Evaluated next when at least one hand slot holds an item that is **not a melee weapon** (such as a shield, torch, or non-weapon tool, setting `flag = true`). Grants access to shield block rolls, physical/void damage mitigation, and doubled parry chance.
- **Two-Handed Style (`AttackStyle.TwoHand`):** Evaluated when holding **exactly 1 melee weapon** and leaving all other hands empty (`num == 1` and `flag == false`). Grants $\times 1.5$ base damage multiplier scaling, flat accuracy bonus, and up to $+50\%$ enchantment amplification.
- **Martial Arts / Default (`AttackStyle.Default`):** Evaluated when holding **0 melee weapons and no non-weapon items** in hand slots (unarmed or wielding martial weapons). Unarmed dice scale dynamically with Martial Art skill (100).

### 4.1 Two-Handed Style (`AttackStyle.TwoHand`) — Skill 130 (STR)
Active when holding **exactly 1 melee weapon** and leaving all other hands empty.
- **Damage Multiplier Scaling**:
  $$\text{dMulti} = \text{dMulti} \times 1.5 + 0.1 \times \sqrt{\max(0, \text{TwoHandSkill})}$$
- **Flat Accuracy Bonus**:
  $$\text{toHit} += 25 + \lfloor\sqrt{\max(0, \text{TwoHandSkill} \times 2)}\rfloor$$
- **Enchantment Power Amplification (`GetTwoHandEncBonus`)**:
  Two-handing amplifies all innate and enchanted weapon procs (elemental damage, Cleave, Flurry, Chase) by up to $+50\%$:
  $$\text{Enchantment Bonus} = \begin{cases} +0\% & \text{Skill } < 15 \\ +25\% & \text{Skill } 15 - 29 \\ +50\% & \text{Skill } \ge 30 \end{cases}$$

---

### 4.2 Dual Wield Style (`AttackStyle.TwoWield`) — Skill 131 (DEX)
Active when holding **2 or more melee weapons** in hand slots. The character strikes sequentially with each weapon.
- **Multi-Strike Accuracy Degradation Penalty**:
  $$\text{toHit}_{\text{final}} = \text{toHit} \times \frac{100}{100 + (\text{index} + 1) \times \text{step} + \text{index} \times \text{clamp}\left(\frac{2000}{20 + \text{DualWieldSkill}}, 0, 100\right)}$$
  Where `step` is determined by Dual Wield mastery:
  - $\text{DualWieldSkill} \ge 50 \implies \text{step} = 10$
  - $\text{DualWieldSkill} \ge 25 \implies \text{step} = 12$
  - $\text{DualWieldSkill} < 25 \implies \text{step} = 15$
- **Primary Hand (`index = 0`)**: Suffers only $10\% - 15\%$ penalty to divisor.
- **Off-Hand Weapons (`index \ge 1`)**: Without high Dual Wield skill, the second term adds $+100$ penalty. At skill 80, the penalty drops to $+20$.
- **Casting Difficulty**: Dual wielding imposes a $+5$ spellcasting difficulty penalty.

---

### 4.3 Shield Style (`AttackStyle.Shield`) — Skill 123 (END)
Active when holding a weapon and a shield (or any non-weapon item in a hand slot).
- **Physical Mitigation**: Grants access to Shield block rolls and reduces direct physical and void damage by $10\%$ at Shield skill $\ge 5$.
- **Parry Synergy**: Boosts Parry chance by $2\times$ if holding a shield (`ActMelee.cs:323`).
- **Spellcasting Penalties**:
  - Adds $+10$ to base casting difficulty.
  - Adds $+20 - 8 \times \text{Feat}(1654)$ to maximum spell failure cap.

---

### 4.4 Martial Arts (`AttackStyle.Default`) — Skill 100 (STR)
Active when hands are empty or wielding `martial` weapons.
- **Dynamic Barehanded Dice Scaling**:
  $$\text{dNum} = 2 + \min\left(\left\lfloor\frac{\text{MartialSkill}}{10}\right\rfloor, 4\right), \quad \text{dDim} = 5 + \left\lfloor\sqrt{\max\left(0, \frac{\text{MartialSkill}}{3}\right)}\right\rfloor$$
- **Inherent Armor Penetration**:
  $$\text{Penetration} = \text{clamp}\left(\left\lfloor\frac{\text{MartialSkill}}{10}\right\rfloor + 5, 5, 20\right) + \text{PenetrationEnc}(92)$$
  *(Pegasus Feat `1246` adds $+25\%$ penetration).*
- **Shield Penalty**: Using a shield while unarmed imposes a $-25\%$ base accuracy penalty (`toHitBase = toHitBase * 75 / 100`).
- **Critical Hit Multiplier**: Martial arts critical hits gain an additional $1.25\times$ damage multiplier.

---

## 5. Built-in Weapon Enchantments & Modifiers Reference

| ID | Alias | English Name | Japanese Name | Combat Function |
| :---: | :--- | :--- | :--- | :--- |
| `600` | `mod_ammo` | Extra Magazine | 弾倉追加 | Increases gun magazine size: $+5\%$ Max Ammo per level. |
| `601` | `mod_reload` | Fast Reload | リロード加速 | Reduces gun reload turn duration: $-10\%$ reload time factor per level. |
| `602` | `mod_rapid` | Rapid Fire | 速射 | Increases shot burst count up to $+10$ extra rounds. |
| `603` | `mod_ammo_knockback` | Knockback | ノックバック | Pushes target backward upon hit. |
| `604` | `mod_ammo_recover` | Ammo Recovery | 弾回収 | Chance to prevent ammo consumption on firing. |
| `605` | `mod_precision` | Sharpshooter | 精密射撃 | Mitigates ranged distance falloff penalty. |
| `606` | `mod_drill` | Drill | 突貫 | Pierces through enemies along the line of fire. |
| `607` | `mod_scatter` | Scatter | 拡散 | Hits secondary adjacent targets around the impact point. |
| `608` | `mod_splash` | Shockwave | 衝撃波 | Generates concussive AoE blast affecting surrounding tiles. |
| `609` | `mod_talisman` | Charm Saving | 護符節約 | Saves talisman/scroll charges on hit. |
| `620` | `mod_chaser` | Chase | 追尾 | Chance to perform immediate consecutive follow-up strikes. |
| `621` | `mod_flurry` | Flurry | 連撃 | Chance to repeat the primary attack in the same action. |
| `622` | `mod_cleave` | Cleave | 旋風 | Sweeps attack across adjacent hostile tiles. |
| `623` | `mod_feint` | Feint | 牽制 | Chance to inflict the Suppress (`ConSupress`) debuff. |
| `624` | `mod_frustration` | Frustration | 逆襲 | Missed attacks roll for guaranteed Critical Fury revenge hit. |
| `666` | `meleeDistance` | Melee Distance | 物理攻撃距離 | Extends melee attack range by $+1$ tile (Polearms). |
| `6650`| `ActNeckHunt` | Neck Hunt | 首狩り | Instantly decapitates/executes targets below HP threshold. |

---

## 6. Key Strategic Takeaways

1. **Armor Mitigation Breakthrough**: Because PV applies two sequential layers (percentage cut + flat dice subtraction), enemies with $\ge 200$ PV absorb almost all low-dice attacks. High single-die weapons (Executioner Axe, Crossbows, Lances) or high penetration weapons (Lightsabers, Muramasa, Canes) are essential against heavily armored foes.
2. **Light vs Heavy Armor Classification**: Total equipped armor weight strictly determines whether **Light Armor (120)** or **Heavy Armor (122)** adds to Effective PV. Players must keep total armor weight $\le 30.0\text{s}$ to benefit from Light Armor training.
3. **Polearm Kiting**: Inherent **2-tile melee reach** enables safe combat from behind walls, across moats, or over frontline companions.
4. **Execution Mechanics**: Scythes dispatch wounded bosses and tough elites due to built-in **Neck Hunt** execution thresholds ($25\%$ HP, $12.5\%$ for bosses).
5. **Two-Handed Superiority**: Two-handed postures provide both a $+50\%$ damage multiplier boost and up to $+50\%$ amplification to all weapon enchantment procs.
