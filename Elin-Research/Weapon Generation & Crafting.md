# Elin Weapon Stat Generation & Crafting Architecture

Reverse-engineered and decompiled from Elin source code (`Thing.cs`, `Card.cs`, `ThingGen.cs`, `RecipeCard.cs`, `Recipe.cs`, `MATERIAL.cs`, `SourceThing.cs`, `SourceMaterial.cs`, `SourceElement.cs`, `Trait.cs`, `TraitMerchant.cs`, `TraitMerchantTravel.cs`, `Chara.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Combat & Weapons](./Combat%20%26%20Weapons.md) — 4-step damage calculation pipeline, weapon classes, and postures.
- [Item Categorization & Classification](./Item%20Categorization%20%26%20Classification.md) — 4-layer taxonomy, item traits, and equipment slot layouts.
- [Luck](./Luck.md) — Dice advantage / disadvantage and damage skewing.
- [Attributes & Skills](./Attributes%20%26%20Skills.md) — Crafting skills (Blacksmith, Carpentry, Crafting) and governing attributes.

---

## 1. Executive Summary & Stat Resolution Architecture

In **Elin**, weapons do not have static combat statistics. When a weapon is created—whether through artisan player crafting, procedural dungeon generation, or merchant shop stocking—its final combat profile is computed dynamically.

The weapon instantiation pipeline follows four sequential stages:

```mermaid
graph TD
    A["Trigger Creation<br>(Crafting, Dungeon Spawn, Shop Restock)"] --> B["1. Base Item & Blueprint Setup<br>(SourceThing.offense, CardBlueprint, Rarity)"]
    B --> C["2. Material Assignment<br>(SourceMaterial: dice, atk, dmg, dv, pv)"]
    C --> D["3. Stat Scaling Pipeline (Thing.ApplyMaterial)<br>Computes c_diceDim, HIT, DMG, DV, PV via Rarity Divisor"]
    D --> E["4. Post-Creation & Affix Inscription (Thing.OnCreate)<br>Sets encLV (+N), Sockets, Random Enchantments, Runes"]
    E --> F["Final Weapon Instance Ready"]
```

---

## 2. Core Weapon Stat Scaling Pipeline (`Thing.ApplyMaterial`)

Decompiled from `Thing.cs:400-471`, when a weapon material is applied or updated, its primary combat attributes are calculated using its base template (`SourceThing.Row`), assigned material (`SourceMaterial.Row`), and assigned rarity tier (`Rarity`).

### 2.1 The Rarity Quality Divisor ($num$)
The base scaling divisor $num$ acts as an efficiency threshold. Higher rarity tiers drastically reduce the divisor, resulting in substantially higher final stats:

$$\text{Quality Divisor } (num) = \begin{cases} 
150 & \text{if Rarity } \le \text{Crude} \\
120 & \text{if Rarity } = \text{Normal} \\
100 & \text{if Rarity } = \text{Superior} \\
80 & \text{if Rarity } \ge \text{Legendary / Mythical} 
\end{cases}$$

---

### 2.2 The Mathematical Stat Formulas

Let:
- $\text{BaseDim} = \text{source.offense}[1]$ (Base RPG dice sides from `SourceThing.asset`)
- $\text{BaseHIT} = \text{source.offense}[2]$ (Base accuracy rating from `SourceThing.asset`)
- $\text{BaseDMG} = \text{source.offense}[3]$ (Base damage rating from `SourceThing.asset`)
- $\text{BaseDV} = \text{source.defense}[0]$ (Base Defense Value from `SourceThing.asset`)
- $\text{BasePV} = \text{source.defense}[1]$ (Base Protection Value from `SourceThing.asset`)

For all standard melee and ranged weapons (where `!IsAmmo`):

#### 1. RPG Dice Sides (`c_diceDim`):
$$\text{Dice Sides } (\text{dDim}) = \left\lfloor\frac{\text{BaseDim} \times \text{Material.dice}}{num + \text{rnd}(25)}\right\rfloor$$
*(Dice count $\text{dNum} = \text{source.offense}[0]$ remains static to the weapon archetype).*

#### 2. Flat Hit Modifier (`HIT` / Element 66):
$$\text{HIT} = \left\lfloor\frac{\text{BaseHIT} \times \text{Material.atk} \times 9}{num - \text{rnd}(30)}\right\rfloor$$

#### 3. Flat Damage Modifier (`DMG` / Element 67):
$$\text{DMG} = \left\lfloor\frac{\text{BaseDMG} \times \text{Material.dmg} \times 5}{num - \text{rnd}(30)}\right\rfloor + \text{encLV} + (\text{Blessed ? } 1 : 0) + \sum \text{SocketBonuses}$$

#### 4. Defensive Values (`DV` / Element 64 and `PV` / Element 65):
$$\text{DV} = \left\lfloor\frac{\text{BaseDV} \times \text{Material.dv} \times 7}{num - \text{rnd}(30)}\right\rfloor$$
$$\text{PV} = \left\lfloor\frac{\text{BasePV} \times \text{Material.pv} \times 9}{num - \text{rnd}(30)}\right\rfloor$$

---

### 2.3 Special Quality Exceptions

- **Artifacts (`sourceCard.quality == 4`)**:
  Fixed unique artifacts (e.g. *Ragnarok*, *Murasame*, *Zephyr*) completely bypass material scaling divisors. They take their stats directly from `source.offense` without degradation:
  $$\text{dDim} = \text{BaseDim}, \quad \text{HIT} = \text{BaseHIT}, \quad \text{DMG} = \text{BaseDMG}, \quad \text{DV} = \text{BaseDV}, \quad \text{PV} = \text{BasePV}$$
- **Replicas (`isReplica == true`)**:
  Crafted or cloned decorative replicas suffer catastrophic combat penalties; all base offense and defense values are divided by 3:
  $$\text{dDim} = \max\left(\lfloor\frac{\text{BaseDim}}{3}\rfloor,\; 1\right), \quad \text{HIT} = \lfloor\frac{\text{BaseHIT}}{3}\rfloor, \quad \text{DMG} = \lfloor\frac{\text{BaseDMG}}{3}\rfloor$$

---

## 3. Weapon Crafting Lifecycle (`RecipeCard.cs` & `Recipe.cs`)

When a player crafts a weapon at an Anvil, Carpentry Bench, or Tinker Table, the stats are determined through artisan proficiency and ingredient composition.

```mermaid
graph TD
    A["Select Weapon Recipe (RecipeCard)"] --> B["Identify Ingredients (ings)"]
    B --> C["1. Material Inheritance<br>Weapon Material = Main Ingredient Material"]
    C --> D["2. Calculate Crafting Skill Check<br>SkillDeficit = ReqSkill.Value - PC.Skill"]
    D --> E{"Skill Deficit Check"}
    E -- "Deficit >= 5" --> F["Quality Penalty: -(Deficit - 4) * 10<br>Forced Rarity: Crude"]
    E -- "Deficit < 5 and >= 0" --> G["Quality Bonus: 0<br>Rarity: Normal"]
    E -- "Skill >= Req (Proficient)" --> H["Quality Bonus: curve(Proficiency) + RecipeLv Bonus<br>Rarity: Normal"]
    F --> I["3. Generation Level Calculation<br>genLv = Recipe.LV + QualityBonus"]
    G --> I
    H --> I
    I --> J{"QualityBonus >= 10?"}
    J -- "Yes" --> K["Proc Automatic Enhancement (+N):<br>encLV = min(QualityBonus/10 + 2, 8) + rnd(rnd(5)+1)"]
    J -- "No" --> L["No Innate Enhancement (encLV = 0)"]
    K --> M["4. Inscribe Sockets & Fuse Runes"]
    L --> M
    M --> N["5. Apply Blessed / Cursed Ingredient State"]
```

### 3.1 Material Inheritance
The material of the resulting weapon is inherited directly from the primary crafting ingredient:
- **Anvil Smithing (`weapon_anvil`)**: Uses the metal ingot placed in ingredient slot 1 (`num = ings[1].material.id`).
- **Wood / Stone Weapons (`weapon_wood`, `weapon_stone`)**: Inherits the wood log or stone block material.
- If ingredients are blessed, the finished weapon becomes **Blessed**; if cursed ingredients are used, the finished weapon becomes **Cursed**.

---

### 3.2 The Quality Bonus Formula (`Recipe.GetQualityBonus`)

Decompiled from `Recipe.cs:409-432`:

$$\text{SkillDeficit } (num) = \text{RequiredSkill.Value} - \text{PC.Evalue}(\text{RequiredSkill.id})$$

1. **Under-Skilled Penalty ($num > 0$)**:
   - If $num < 5$: $\text{QualityBonus} = 0$.
   - If $num \ge 5$: $\text{QualityBonus} = -(num - 4) \times 10$, and weapon rarity is forced to **Crude** (`Rarity.Crude`).
2. **Proficient Bonus ($num \le 0$)**:
   $$\text{Proficiency} = -num = \text{PC.Skill} - \text{RequiredSkill.Value}$$
   $$\text{QualityBonus} = \left\lfloor\frac{\text{curve}(\text{Proficiency},\; 10,\; 20,\; 80)}{10}\right\rfloor \times 10 + 10 + \lfloor\sqrt{\max(0, \text{RecipeLv} - 1)}\rfloor \times 10$$

---

### 3.3 Automatic Enhancement Level Proc (`encLV` / `+N`)

In `Thing.cs:317-329`, if $\text{QualityBonus} \ge 10$, the crafted weapon automatically procs an innate enhancement bonus (`+1` to `+12`):

$$\text{encLV} = \min\left(\lfloor\frac{\text{QualityBonus}}{10}\rfloor + 2,\; 8\right) + \text{rnd}(\text{rnd}(5) + 1)$$

$$\text{encLV} = \min(\text{encLV},\; 12)$$

- **Combat Benefit**: Every point of `encLV` adds directly to weapon `DMG` ($+1$ flat damage per `+1` enhancement) and scales damage dice bonuses.

---

### 3.4 Rune Socketing During Crafting
If the recipe includes a Rune (`TraitRune`) among its ingredients:
1. `thing.CanAddRune(rune)` verifies slot compatibility.
2. `thing.AddRune(rune)` permanently inscribes the rune's enchantment into the weapon.
3. Automatically sets Element `484` (Rune Inscription indicator).

---

## 4. World & Dungeon Spawning Lifecycle (`ThingGen.cs` & `MATERIAL.cs`)

When weapons spawn in the open world, in dungeon rooms, or inside treasure chests, their generation level (`genLv`) is anchored to the zone's danger level (`Zone.DangerLv`) or dungeon floor depth.

### 4.1 Material Tier Selection (`MATERIAL.GetRandomMaterial`)

Decompiled from `MATERIAL.cs:56-92`. Materials are organized into 5 discrete tiers ($0\text{–}4$) per category group (`metal`, `leather`, `wood`):

$$\text{TierFloor} = \begin{cases} 
2 & \text{if } genLv \ge 60 \\
1 & \text{if } genLv \ge 25 \\
0 & \text{if } genLv < 25 
\end{cases}$$

$$\text{Selected Tier } (0\text{–}4) = \text{clamp}\left(\text{rnd}\left(\text{rnd}\left(\text{rnd}\left(\lfloor\frac{genLv}{10}\rfloor + 2\right) + 1\right) + 1\right),\; \text{TierFloor},\; 4\right)$$

#### Material Tier Progression Table (Metal Weapons)

| Material Tier | Metal Examples | Material Modifiers (`dice` / `atk` / `dmg`) | Primary Combat Profiles |
| :---: | :--- | :---: | :--- |
| **Tier 0** | Bronze, Iron, Lead | $\text{dice: } 100\text{–}110, \text{ atk: } 100, \text{ dmg: } 100$ | Baseline starting equipment. Heavy weight. |
| **Tier 1** | Steel, Silver, Chrome | $\text{dice: } 115\text{–}125, \text{ atk: } 110, \text{ dmg: } 115$ | Solid mid-game upgrade. Silver grants undead bane. |
| **Tier 2** | Gold, Rosewood, Platinum | $\text{dice: } 120\text{–}135, \text{ atk: } 115, \text{ dmg: } 125$ | High trade value, increased dice dimensions. |
| **Tier 3** | Mithril, Titanium, Dragon Scale | $\text{dice: } 140\text{–}160, \text{ atk: } 125, \text{ dmg: } 140$ | Lightweight, sharp critical scaling, acid immune. |
| **Tier 4** | Adamantite, Rubynus, Ether | $\text{dice: } 165\text{–}190, \text{ atk: } 140, \text{ dmg: } 165$ | Pinnacle end-game materials. Massive dice sides and flat HIT/DMG. |

---

### 4.2 Locked Treasure Chests (`CreateTreasureContent`)

Decompiled from `ThingGen.cs:271-460`:

$$\text{miracleChance} = genLv + 20 + \lfloor\sqrt{\text{LockLv} \times 5}\rfloor$$

- If the chest is a **Boss Chest** (`TreasureType.BossQuest`), it guarantees at least one **Mythical** weapon (`guaranteedMythical = 1`).
- For standard chests, equipment rarity is evaluated via `SetRarity(mtp)`:
  $$\text{Rarity} = (\text{miracleChance} \times mtp / 100 < \text{rnd}(100)) \mathbin{?} \text{Superior} : ((\text{rnd}(20) == 0) \mathbin{?} \text{Mythical} : \text{Legendary})$$

---

### 4.3 Monster Starting Equipment (`Chara.SetEQQuality`)

Decompiled from `Chara.cs:5481-5528`. When monsters spawn, their level determines an equipment quality parameter $num$:

$$\text{Threshold } (num) = \begin{cases} 
7 & \text{if } LV \ge 1000 \\
5 & \text{if } LV \ge 500 \\
3 & \text{if } LV \ge 250 \\
2 & \text{if } LV \ge 100 \\
1 & \text{if } LV \ge 50 \\
0 & \text{if } LV < 50 
\end{cases}$$

- **Superior Monster**: $\text{rnd}(10) \le num \longrightarrow$ Generates **Superior** weapon.
- **Legendary Monster**: $\text{rnd}(10) \le num \longrightarrow$ **Legendary**; else $\text{rnd}(5) \le num \longrightarrow$ **Superior**.
- **Mythical Monster**: $\text{rnd}(30) \le num \longrightarrow$ **Mythical**; else **Legendary** or **Superior**.

---

## 5. Shop & Merchant Stock Generation (`Trait.cs`)

### 5.1 Shop Level (`ShopLv`)

The level of equipment stocked by merchants is determined strictly by shop type:

#### 1. Town Blacksmiths & Shopkeepers (`Trait.cs:527`):
$$\text{ShopLv} = \max\left(1,\; \lfloor\frac{\text{Zone.Development}}{10}\rfloor + \text{Investments} \times \frac{100 + \text{MerchantGuildBonus}}{100} + 1\right)$$

- Investing gold into town shops raises `owner.c_invest`, directly elevating the material tiers and enchantment ceilings of stocked weapons.

#### 2. Traveling Merchants (`TraitMerchantTravel.cs:20`):
$$\text{ShopLv} = \text{PC.FameLv} + \lfloor\frac{\text{PC.FameLv}}{2}\rfloor + 10$$

- Traveling merchant inventory scales purely with player renown across Yva.

---

### 5.2 Blackmarket Rarity Selection

Decompiled from `Trait.cs:2664-2689`. Blackmarkets roll higher rarity equipment controlled by parameter $num2$:

| Blackmarket Location | Parameter $num2$ | Chance for Mythical | Chance for Legendary | Chance for Superior |
| :--- | :---: | :---: | :---: | :---: |
| **Standard Town** | $30$ | $\frac{1}{150} = \mathbf{0.67\%}$ | $\frac{1}{30} = \mathbf{3.33\%}$ | $20.0\%$ |
| **Thief Guild** | $25$ | $\frac{1}{125} = \mathbf{0.80\%}$ | $\frac{1}{25} = \mathbf{4.00\%}$ | $20.0\%$ |
| **Merchant Guild** | $15$ | $\frac{1}{75} = \mathbf{1.33\%}$ | $\frac{1}{15} = \mathbf{6.67\%}$ | $20.0\%$ |

---

## 6. Sockets & Random Enchantments (`AddEnchant` & `GetEnchant`)

Decompiled from `Thing.cs:211-285` and `Thing.cs:2119-2155`.

### 6.1 Socket Count by Rarity Tier

Ranged weapons and high-tier equipment spawn with dedicated modding sockets:

| Equipment Rarity | Innate Socket Capacity | Extra Socket Roll ($10\%$ Chance) | Total Sockets |
| :--- | :---: | :---: | :---: |
| **Normal / Crude** | $1$ | $+1$ | **$1\text{–}2$** |
| **Superior** | $2$ | $+1$ | **$2\text{–}3$** |
| **Legendary** | $3\text{–}4$ | $+1$ | **$3\text{–}5$** |
| **Mythical** | $4\text{–}5$ | $+1$ | **$4\text{–}6$** |
| **God Artifact** | Fixed $2$ | — | **$2$** |

*(Note: Bow of Vindale has a fixed baseline of 4 sockets).*

---

### 6.2 Random Enchantment Quantity

In `Thing.cs:210-235`, weapons belonging to equipment slots receive random enchantments based on rarity:

- **Superior**: $\text{rnd}(3) \longrightarrow \mathbf{0\text{–}2}$ enchantments.
- **Legendary**: $\text{rnd}(4) + 2 \longrightarrow \mathbf{2\text{–}5}$ enchantments.
- **Mythical**: $\text{rnd}(3) + 5 \longrightarrow \mathbf{5\text{–}7}$ enchantments.
- **Artifact**: $\text{rnd}(2) + 1 \longrightarrow \mathbf{1\text{–}2}$ random enchantments (in addition to fixed unique artifact attributes).

---

### 6.3 Affix Selection & Magnitude Formula (`GetEnchant`)

1. **Eligibility Filter**:
   An element row is eligible if:
   - `row.IsEncAppliable(category) == true` (Matches weapon category).
   - $\text{row.LV} < genLv + 5 + \text{rndSqrt}(10)$.
2. **Weighted Selection**:
   Chosen randomly with probability proportional to `row.chance`.
3. **Magnitude & Power Formula**:
   $$\text{Power} = 3 + \min\left(\lfloor\frac{genLv}{10}\rfloor,\; 15\right) + \lfloor\sqrt{\frac{genLv \times \text{row.encFactor}}{100}}\rfloor$$
   $$\text{Final Value} = \left\lfloor\frac{\text{row.mtp} + \text{rnd}(\text{row.mtp} + \text{Power})}{\text{row.mtp}}\right\rfloor \times (\text{Cursed ? } -1 : 1)$$

- If $\text{row.encFactor} == 0$, the maximum value is capped at $+25$.
- Negative values invert the affix into a curse penalty on cursed weapons.
