# Elin Food, Nutrition & Attribute Digestion System Breakdown

Reverse-engineered and decompiled from Elin source code (`FoodEffect.cs`, `AI_Eat.cs`, `SourceFood.cs`, `SourceElement.cs`, `SourceThing.cs`, `ElementContainer.cs`, `ELEMENT.cs`, `CraftUtil.cs`, `StatsHunger.cs`, `FEAT.cs`, `FOOD.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Attributes & Skills](./Attributes%20%26%20Skills.md) — 10 Primary attributes, potential scaling, and leveling formulas.
- [Species & Classes](./Species%20%26%20Classes.md) — Innate racial feeder feats (`Light Eater`, `Heavy Eater`).
- [Item Categorization & Classification](./Item%20Categorization%20%26%20Classification.md) — Item categories, `TraitFood`, and decay timers.

---

## 1. System Overview & The Digestion Pipeline

In **Elin**, eating food is the primary deterministic method for permanently increasing character primary attributes (Strength, Endurance, Dexterity, Perception, Learning, Will, Magic, and Charisma) and boosting temporary attribute potentials.

The food-to-attribute conversion pipeline proceeds through five distinct stages:

```mermaid
flowchart TD
    A["1. Food Creation & Cooking<br>(SourceFood / CraftUtil)"] --> B["2. Consumption Trigger<br>(AI_Eat)"]
    B --> C["3. Fullness & Efficiency Scaling<br>(validFill / effP)"]
    C --> D["4. Nutrient Extraction<br>(FoodEffect.ProcNutrition)"]
    D --> E["5. Attribute Gain & Level Up<br>(ElementContainer.ModExp & ModTempPotential)"]
```

1. **Item Definition & Cooking**: Food items possess nutritional fullness (`NUT`), direct attribute EXP values (elements 70–77), and attribute potential sustain values (elements 440–447). Cooking aggregates and enhances these traits.
2. **Eating Action (`AI_Eat`)**: The character spends turns eating based on the item's weight. The action is blocked if the character is already bloated/full.
3. **Efficiency & Stomach Clamping**: The engine calculates digestion efficiency based on cooking quality, dining spots, blessings/curses, and hunger state. The nutrition gained is clamped to the character's available stomach space.
4. **Nutrient Extraction (`FoodEffect.ProcNutrition`)**: Direct attribute EXP and temporary potential are computed from the food's embedded elements.
5. **Growth Application**: EXP is injected into the character's attributes via `ModExp`, scaled by current Potential and attribute level. Leveling up consumes temporary potential.

---

## 2. Food Data Structure & Nutrient Elements

Food items derive their mechanical properties from `SourceFood.cs` and store them directly in the item's element container (`Card.elements`).

### 2.1 Nutrient & Attribute Element Catalog

| Element ID | Alias | Category | `foodEffect` Tag | Function When Digested |
| :---: | :--- | :--- | :--- | :--- |
| **10** | `nutrition` | Food / Stat | — | Restores hunger / fills stomach capacity (`c.hunger.Mod(-NUT)`). |
| **70** | `STR` | Attribute | `exp` | Direct Strength experience gain. |
| **71** | `END` | Attribute | `exp` | Direct Endurance experience gain. |
| **72** | `DEX` | Attribute | `exp` | Direct Dexterity experience gain. |
| **73** | `PER` | Attribute | `exp` | Direct Perception experience gain. |
| **74** | `LER` | Attribute | `exp` | Direct Learning experience gain. |
| **75** | `WIL` | Attribute | `exp` | Direct Will experience gain. |
| **76** | `MAG` | Attribute | `exp` | Direct Magic experience gain. |
| **77** | `CHA` | Attribute | `exp` | Direct Charisma experience gain. |
| **200** | `swimming` | Skill | `exp` | Swimming skill experience gain (special water foods). |
| **306** | `faith` | Skill | `exp` | Faith skill experience gain. |
| **440** | `sustain_STR` | Trait | `pot STR` | Temporary Strength Potential boost (`vTempPotential`). |
| **441** | `sustain_END` | Trait | `pot END` | Temporary Endurance Potential boost (`vTempPotential`). |
| **442** | `sustain_DEX` | Trait | `pot DEX` | Temporary Dexterity Potential boost (`vTempPotential`). |
| **443** | `sustain_PER` | Trait | `pot PER` | Temporary Perception Potential boost (`vTempPotential`). |
| **444** | `sustain_LER` | Trait | `pot LER` | Temporary Learning Potential boost (`vTempPotential`). |
| **445** | `sustain_WIL` | Trait | `pot WIL` | Temporary Will Potential boost (`vTempPotential`). |
| **446** | `sustain_MAG` | Trait | `pot MAG` | Temporary Magic Potential boost (`vTempPotential`). |
| **447** | `sustain_CHA` | Trait | `pot CHA` | Temporary Charisma Potential boost (`vTempPotential`). |

### 2.2 Special Food Trait Elements

Decompiled from `FOOD.cs` and `SourceElement.asset`:

| Element ID | Alias | `foodEffect` | Effect Upon Consumption |
| :---: | :--- | :--- | :--- |
| **700** | `food_CHA` | `exp CHA 10` | Rich Collagen: Direct Charisma EXP with high $10\times$ multiplier. |
| **701** | `food_cat` | `karma -10` | Cat meat: Deducts $-3$ to $-10$ Karma and angers nearby cats. |
| **702** | `food_poison` | `poison` | Applies lethal poison status condition (`value * 10`). |
| **703** | `food_love` | `love` | Aphrodisiac / Love potion effect. |
| **705** | `gainWeight` | `gainWeight` | Increases character body weight by $\text{rndHalf}(\text{value})$. |
| **706** | `loseWeight` | `loseWeight` | Decreases character body weight by $\text{rndHalf}(\text{value})$. |
| **707** | `kirimi` | `sliced` | Processed meat / fish slice. |
| **708** | `food_human` | `—` | Human flesh: Causes insanity and cannibalism feat acquisition if non-cannibal. |
| **709** | `food_undead` | `—` | Tainted / Rotten undead meat: Causes severe attribute EXP drain. |
| **710** | `food_blood` | `—` | Blood meal (vampire sustenance). |
| **711** | `food_catechin` | `catechin` | Boosts END (71) and WIL (75) potentials; reduces body weight. |
| **757** | `justcooked` | `—` | $+10\%$ digestion efficiency bonus if eaten fresh. |
| **758** | `food_god` | `god` | God's flesh: Permanent $+2$ potential to all primary attributes (up to 10 times); costs $-1{,}000$ Faith EXP. |
| **1229** | `featLittleOne`| `little` | Little Sister flesh: Adds $+ \max(5 - \lfloor\frac{\text{eaten}}{2}\rfloor, 1)$ potential to all primary attributes (up to 30 times). |

---

## 3. Cooking & Nutrient Synthesis (`CraftUtil.cs`)

When food is prepared at a cooking station (`TraitCooker`: Cooking Pot, Oven, Hearth, Microwave):

1. **Ingredient Element Inheritance**:
   - Primary nutrient traits (`IsFoodTraitMain`: elements 70–77 and 440–447) from all combined ingredients are **additive**:
     $$\text{DishElementValue} = \sum \text{IngredientElementValue}$$
   - Non-additive traits (e.g. elemental resistances or special perks) take the maximum positive value among all ingredients.
2. **Nutrition (`NUT` / Element 10)**:
   - Cooked dishes start with base nutrition 5, then inherit ingredient nutrition scaled by dish type.
3. **Weight & Quality Scaling**:
   - The dish weight is accumulated from ingredients:
     $$\text{Weight} = \sum \text{clamp}\left(\lfloor\text{IngWeight} \times 0.8\rfloor, 50, 400 + \lfloor\frac{\text{IngWeight}}{20}\rfloor\right)$$
   - Dish Quality (`QualityLv`) scales directly from the chef's Cooking skill (`Skill 287`) and workstation tier.

---

## 4. Eating Mechanics & Fullness Checks (`AI_Eat.cs`)

### 4.1 Hunger Phases & Bloat Prevention

Elin tracks hunger in `StatsHunger.cs` via discrete phases evaluated from current hunger value versus max:

$$\text{Phase} = \text{source.phase}\left[\text{clamp}\left(\left\lfloor 10 \times \frac{\text{hunger.value}}{\text{hunger.max}} \right\rfloor, 0, 9\right)\right]$$

| Phase | State | Mechanical Implication for Eating |
| :---: | :--- | :--- |
| **0** | **Bloated (Full)** | **Cannot Eat.** Action aborts immediately with `"eat_full"`. Prevents infinite eating loops. |
| **1** | **Filled** | Can eat small snacks or drinks; stomach space is minimal. |
| **2** | **Normal** | Standard eating permitted. |
| **3** | **Hungry** | Valid stomach capacity receives a $+10\%$ bonus ($1.1\times$). |
| **4** | **Very Hungry** | Valid stomach capacity receives a $+10\%$ bonus ($1.1\times$). |
| **5** | **Starving** | Character takes periodic HP damage; receives $+10\%$ digestion bonus. |

### 4.2 Eating Duration (Turns)

Eating is not instantaneous. In `AI_Eat.Run()`, eating duration in turns scales with the food's weight:

$$\text{Turns} = \max\left(1, \left\lfloor\frac{\left(\text{weight} < 100 \text{ ? } 1 : 2 + \sqrt{\text{weight} \times \frac{2}{3}}\right) \times 100}{100 + \text{Feat}_{1663} \times 100}\right\rfloor\right)$$

- Heavy meals require multiple turns to consume, leaving the character vulnerable in combat.
- Fast Eater feat (`1663`) cuts consumption duration.

---

## 5. Digestion Efficiency & Stomach Space (`FoodEffect.cs`)

When the eating progress sequence completes, `FoodEffect.Proc(Chara c, Thing food)` calculates digestion efficiency.

### 5.1 Base Digestion Efficiency ($\text{effP}_{\text{base}}$)

$$\text{effP}_{\text{base}} = \max\left(0.1, \frac{100 + \text{JustCookedBonus} + \text{DiningSpotBonus} + \text{CraftPerk} + \min(\text{QualityLv} \times 10, 100)}{200}\right)$$

- **Just Cooked (`757`)**: $+10$
- **Dining Spot (`TraitSpotDining`)**: $+10$ if dining in player faction territory or a tent.
- **Craft Perk (`Feat 1650 >= 3`)**: $+5$ if crafted food.
- **Quality Factor**: Adds $\min(\text{QualityLv} \times 10, 100)$.

#### Multipliers Applied to $\text{effP}_{\text{base}}$:
- **Blessed Food**: $\times 1.5$
- **Cursed Food**: $\times 0.5$
- **Pets & Companions (!c.IsPC)**: $\times 3.0$ *(Allows pets to catch up and grow attributes substantially faster than the player)*.
- **Gourmet Feat (`1200`)**: $\times (1.0 + \text{FeatLevel} \times 0.3)$
- **Cannibal (`1205`)**: Eating human flesh gives $\times 1.3$; non-cannibals get $\times 0.5$.
- **Raw Food Penalties**:
  - Raw Meat: $\times 0.7$
  - Raw Fish: $\times 0.9$ (if human)
  - Raw Dough / Powder: $\times 0.9$

### 5.2 Stomach Capacity Clamping (`validFill`)

A character cannot extract infinite nutrition from oversized food if their stomach cannot hold it.

1. **Food Nutrition Value**:
   $$N = \text{clamp}(\text{food.Evalue}(10), 0, 10000)$$
2. **Valid Stomach Fill**:
   $$\text{validFill} = \min(\text{c.hunger.value}, N)$$
   *(If character hunger phase is $\ge 3$ [Hungry or worse], $\text{validFill} = \text{validFill} \times 1.1$)*.
3. **Final Nutrition Efficiency ($\text{effP}$)**:
   $$\text{effP} = \text{effP}_{\text{base}} \times \frac{\text{validFill}}{10}$$
   *(If character has the Anorexia condition, $\text{effP}$ is forced to $0.01$ and triggers vomiting)*.

### 5.3 Hunger Reduction

After digestion, the character's hunger gauge is satisfied:

$$N_{\text{gained}} = \left\lfloor N \times \frac{100 + \text{LightEater}(1235) \times 10}{100 + \text{HeavyEater}(1234) \times 10 + \text{Norland}(1236) \times 15} \right\rfloor$$

$$\text{c.hunger.Mod}(-N_{\text{gained}})$$

- **Light Eater (`1235`)**: Increases fullness gained per food item (fills up faster, eats less).
- **Heavy Eater (`1234`)**: Reduces fullness gained per food item (empties faster, can eat more frequently).

---

## 6. Converting Nutrients to Attributes (`ProcNutrition`)

`FoodEffect.ProcNutrition` translates the digested food elements into permanent character growth.

### 6.1 Rotten / Tainted Food Penalties

If the food is decayed or undead (`709`) and the character lacks Rot Resistance (`resDecay` 480 / `ConRotResist`):
- Digestion fails and inflicts severe direct attribute EXP loss:
  - **Strength (70)**: $-300\text{ EXP}$
  - **Endurance (71)**: $-300\text{ EXP}$
  - **Dexterity (72)**: $-200\text{ EXP}$
  - **Perception (73)**: $-200\text{ EXP}$
  - **Learning (74)**: $-200\text{ EXP}$
  - **Magic (76)**: $-200\text{ EXP}$
  - **Charisma (77)**: $-300\text{ EXP}$
  - **Will (75)**: **$+500\text{ EXP}$** *(Gains Willpower EXP from enduring the disgusting ordeal)*.
- Inflicts Paralyze (`ConParalyze`) and Confusion (`ConConfuse` 200).

### 6.2 Direct Attribute EXP Gain (`foodEffect == "exp"`)

For each attribute element (70–77) on valid food:

1. **Scaled Element Power ($v$)**:
   $$v = \text{effP} \times \min(\text{element.Value}, 10000)$$
2. **Raw Experience Generated**:
   $$\text{RawExp} = \left\lfloor v \times \text{Multiplier} \times \frac{2}{3} \right\rfloor$$
   *(Default Multiplier is $4$; Collagen element 700 uses Multiplier $10$)*.
3. **Application via `ElementContainer.ModExp`**:
   The generated raw experience is passed to `c.ModExp(attributeId, RawExp)`. Inside `ModExp`, the gain is scaled by attribute Potential and current level:
   $$\text{NetExp} = \text{RawExp} \times \frac{\text{clamp}(\text{Potential}, 10, 1000)}{100 + 25 \times \text{AttributeLevel}}$$
   *(Fractional remainders are probabilistically rounded: if $\text{rndf}(1.0) < \text{NetExp} \pmod 1$, add $+1$)*.

### 6.3 Attribute Potential Boosts (`foodEffect == "pot"`)

For each sustain element (440–447, e.g. `sustain_STR`):

1. **Scaled Increment Calculation**:
   $$\text{RawPot} = \text{rndHalf}\left(\left\lfloor\frac{v}{5}\right\rfloor + 1\right)$$
   $$\text{PotGained} = \left\lfloor \text{RawPot} \times \frac{100}{\max\left(100, \left\lfloor\frac{2 \times \text{vTempPotential}}{3}\right\rfloor\right)} \right\rfloor$$
   *(where $\text{rndHalf}(a) = \lfloor\frac{a}{2}\rfloor + \text{rnd}(\lfloor\frac{a}{2}\rfloor)$)*.
2. **Application via `ModTempPotential`**:
   $$\text{vTempPotential} = \min(1000, \text{vTempPotential} + \text{PotGained})$$
   - Total attribute Potential is:
     $$\text{TotalPotential} = \text{vPotential} + \text{vTempPotential} + \text{vSourcePotential} + 100$$
   - Notice the diminishing returns: As `vTempPotential` increases above 150, further potential gains from food are resisted by the denominator divisor $\lfloor\frac{2 \times \text{vTempPotential}}{3}\rfloor$.

---

## 7. Attribute Level Up & Potential Decay

When an attribute accumulates enough EXP to level up:

$$\text{element.vExp} \ge \text{element.ExpToNext}$$

1. The attribute increases by $+1$ level (`ModBase(ele, 1)`).
2. Excess experience is clamped and halved:
   $$\text{NewExp} = \text{clamp}\left(\left\lfloor\frac{\text{vExp} - \text{ExpToNext}}{2}\right\rfloor, 0, \left\lfloor\frac{\text{ExpToNext}}{2}\right\rfloor\right)$$
3. **Temporary Potential Decay**:
   Every time an attribute levels up, its temporary potential drops:
   $$\Delta \text{vTempPotential} = -\left(\left\lfloor\frac{\text{vTempPotential}}{4}\right\rfloor + \text{rnd}(5) + 5\right)$$
   *(Clamped to a minimum of $0$)*.

This decay mechanism ensures that characters must continually consume nutritious food with sustain elements to maintain high growth rates as their attributes reach higher levels.

---

## 8. Taste Ratings & Psychological Effects

`FoodEffect.cs` evaluates an overall taste score from the food's attributes:

$$\text{TasteScore} = \left(25 + \text{STR} + \frac{\text{DEX}}{2} + \frac{\text{PER}}{2} + \frac{\text{WIL}}{2} + \frac{3 \times \text{MAG}}{2} + \text{pot}_{\text{STR}} + \frac{\text{pot}_{\text{WIL}}}{2} - \text{END} + \text{QualityLv} + \frac{\text{NUT}}{2}\right) \times \text{TasteMult}$$

| Taste Score | Rating | Dialogue Key | Character Reaction |
| :---: | :--- | :--- | :--- |
| $> 100$ | **Great / Delicious** | `food_great` | High morale, positive dialogue, companion affinity gain. |
| $> 70$ | **Good** | `food_good` | Pleased reaction. |
| $> 50$ | **So-so** | `food_soso` | Neutral acceptance. |
| $> 30$ | **Average** | `food_average` | Mild dissatisfaction. |
| $\le 30$ | **Bad / Disgusting** | `food_bad` | Negative dialogue; companion complaints (`foodBored`). |

---

## 9. Key Architectural Takeaways for Implementation

1. **Dual-Stat Growth Model**: Food in Elin is not just raw EXP; it provides both **direct attribute EXP** (raising levels) and **temporary Potential** (keeping the leveling multiplier high).
2. **Bloat Valve Prevents Abuse**: The hard block on eating when hunger phase is 0 (`Bloated`) coupled with the weight-based turn duration prevents players from binge-eating thousands of food items in a single turn.
3. **Companion Growth Catch-Up**: Giving companions a flat $3.0\times$ efficiency multiplier ensures pets and residents scale their attributes effectively from routine meals without needing player micromanagement.
4. **Stomach Clamping**: Eating when partially full clamps the nutrient multiplier to available stomach space ($\frac{\text{validFill}}{10}$), disincentivizing "topping off" when not truly hungry.
5. **Decay on Level Up**: Because temporary potential drops by $\sim 25\% + [5\dots 9]$ on every attribute level-up, high-level characters require increasingly sophisticated, high-tier cooked dishes to maintain progression speed.
