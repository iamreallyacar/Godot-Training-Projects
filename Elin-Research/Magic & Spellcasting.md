# Elin Magic & Spellcasting System Breakdown

Reverse-engineered and decompiled from Elin source code (`Chara.cs`, `StatsMana.cs`, `ActCasting.cs`, `ActZap.cs`, `ELEMENT.cs`, `SourceElement.cs`, `TraitBookSpell.cs`, `Spell.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Attributes & Skills](./Attributes%20%26%20Skills.md) — 10 Primary attributes, Max MP formula, and skill catalogs.
- [Combat & Weapons](./Combat%20%26%20Weapons.md) — Physical attack resolution, weapon classes, and armor protection.
- [Resistances & Status Conditions](./Resistances%20%26%20Status%20Conditions.md) — Elemental affinities, hex debuffs, and saving throws.

---

## 1. Executive Summary & Spellcasting Architecture

In Elin, magic resolution differs substantially from physical combat. While physical attacks determine success via opposed accuracy/evasion rolls, spells follow an **internal execution probability model** (`CalcCastingChance`):

```mermaid
graph TD
    A["Initiate Spell Cast (ActCasting)"] --> B["Evaluate Casting Chance (CalcCastingChance)"]
    B --> C{"Roll EClass.rnd(100) < Chance?"}
    C -- "Success" --> D["Consume Mana & Spell Stock"]
    D --> E["Execute Spell Effect (ActEffect)"]
    C -- "Failure" --> F["Spell Fizzles / Misfires"]
    F --> G["Consume Mana & Trigger Cooldown"]

    D --> H{"Current MP < 0?"}
    H -- "Yes" --> I["Over-Casting Backfire (StatsMana.Mod)"]
    I --> J["Damage Target HP via Backfire Formula"]
    H -- "No" --> K["Normal Cast Complete"]
```

---

## 2. Spellcasting Success Rate (`CalcCastingChance`)

Decompiled from `Chara.cs:6668-6746`:

```csharp
public int CalcCastingChance(Element e, int num = 1)
```

If the action element is not a spell (`!(e is Spell)`), casting success is always $100\%$. For spells, success is evaluated as follows:

### Non-Player Characters (NPCs / Pets)
- **Baseline Chance**: $95\%$
- **Mounted / Host Penalty**:
  - If mounted as steed: $\text{Chance} = \lfloor\frac{95 \times 100}{100 + \frac{300}{\max(5, 10 + \text{host.RidingSkill})}}\rfloor$
  - If hosted as parasite: $\text{Chance} = \lfloor\frac{95 \times 100}{100 + \frac{300}{\max(5, 10 + \text{host.SymbiosisSkill})}}\rfloor$

### Player Character (PC)
For the player character, casting chance is calculated deterministically through skill ranks, spell complexity, equipment burden, and active status debuffs:

$$\text{Chance} = \text{clamp}\left(100 + \text{SpellRank} - 10 - \frac{\text{SpellLV} \times \text{SpellCost} \times \text{PenaltyFactor}}{\max(10 + \text{CastingSkill} \times 10,\; 1)},\; 0,\; 100 - \text{CapReduction}\right)$$

Where:
- $\text{SpellRank}$: Current player proficiency rank in the specific spell element (`e.Value`).
- $\text{SpellLV}$: Base required tier/level of the spell (`e.source.LV`).
- $\text{SpellCost}$: Base mana cost of the spell (`e.source.cost[0]`).
- $\text{CastingSkill}$: Rank in Casting skill (ID `304`, governed by MAG). For non-PC faction members, clamped to at least $\text{LV} + 5$.
- $\text{PenaltyFactor}$ (`num4`): Aggregated casting encumbrance.
- $\text{CapReduction}$ (`num5`): Maximum ceiling reduction on casting chance.

---

### Encumbrance & Penalty Factor Breakdown (`num4`)

Base penalty begins with equipped armor weight class:

| Equipment / Posture / Condition | Penalty Added to `PenaltyFactor` (`num4`) | Source Code Reference | Notes |
| :--- | :---: | :--- | :--- |
| **Heavy Armor** ($> 30.0\text{s}$) | $\max\left(5,\; 20 - \lfloor\frac{\text{HeavyArmor (122)}}{5}\rfloor\right)$ | `Chara.cs:6701` | High Heavy Armor skill reduces this penalty toward the floor of $5$. |
| **Light Armor** ($\le 30.0\text{s}$) | $\max\left(5,\; 10 - \lfloor\frac{\text{LightArmor (120)}}{5}\rfloor\right)$ | `Chara.cs:6706` | Significantly less restrictive than Heavy Armor. |
| **Mounted on Pet** | $+5$ | `Chara.cs:6714` | Distraction from riding. |
| **Parasite Attached** | $+10$ | `Chara.cs:6718` | Host interference. |
| **Dual Wielding** (`TwoWield`) | $+5$ | `Chara.cs:6722` | Cluttered hands. |
| **Shield Equipped** | $+10$ | `Chara.cs:6726` | Shield encumbrance. |
| **Rapid Repeat Casts** ($num > 1$) | $+5 \times num$ | `Chara.cs:6739` | Multi-casting penalty in a single turn. |
| **Confused** (`isConfused`) | $+10{,}000$ | `Chara.cs:6731` | Guarantees casting failure. |
| **Dim / Stunned** (`ConDim`) | $+1{,}500$ (with Feat 1654 $\ge 3$) \| $+2{,}500$ | `Chara.cs:6735` | Extreme casting penalty. |

---

### Maximum Success Cap Reduction (`CapReduction` / `num5`)

Certain bulky defensive equipment imposes a hard ceiling on maximum casting probability, preventing spells from ever reaching $100\%$ regardless of skill:

| Factor | Ceiling Reduction (`num5`) | Max Achievable Chance | Mitigation |
| :--- | :---: | :---: | :--- |
| **Shield Equipped** | $20 - \text{Feat}_{1654} \times 8$ | **$80\%\text{–}100\%$** | Feat 1654 rank 3 completely negates the shield ceiling penalty ($20 - 24 \le 0$). |
| **Heavy Armor Equipped** | $10 - \text{Feat}_{1654} \times 4$ | **$90\%\text{–}100\%$** | Feat 1654 rank 3 completely negates the heavy armor ceiling penalty. |

---

## 3. Over-Casting & Mana Backfire (`StatsMana.cs`)

When casting a spell whose mana cost exceeds current mana points ($\text{MP} < 0$), the spell still fires, but excess mana consumption induces **Mana Overflow Backfire**:

Decompiled from `StatsMana.cs:33-58`:

```csharp
if (value < 0)
{
    int num = -value * 400 / (100 + BaseStats.CC.EvalueMax(303, -5) * 10);
    if (BaseStats.CC.HasElement(1201)) // Feat: Mana Battery / Resilience
    {
        num /= 3;
    }
    if (!BaseStats.CC.IsPC)
    {
        num /= 5;
        if (num < 10) return;
    }
    BaseStats.CC.Say("mana_overflow", BaseStats.CC);
    BaseStats.CC.DamageHP(num, 921, 100, AttackSource.ManaBackfire);
    if (cC.IsAliveInCurrentZone)
    {
        cC.elements.ModExp(303, Mathf.Clamp(-a * 10, 10, 200));
    }
}
```

### Mathematical Formula for Backfire Damage:

$$\text{Backfire Damage} = \left\lfloor\frac{-\text{CurrentMP} \times 400}{100 + \max(-5, \text{MagicCapacity}(303)) \times 10}\right\rfloor \times \frac{1}{\text{FeatMod}} \times \frac{1}{\text{NPCMod}}$$

- **Negative MP Scaling**: Damage scales directly with negative MP depth (a 50 MP deficit with 0 Magic Capacity deals $200\text{ HP}$ raw backfire damage!).
- **Magic Capacity Skill (303)**: Every point of Magic Capacity adds $+10$ to the divisor, drastically mitigating damage:
  - Skill 0: Divisor $= 100$ ($4.0\times$ negative MP).
  - Skill 20: Divisor $= 300$ ($1.33\times$ negative MP).
  - Skill 50: Divisor $= 600$ ($0.67\times$ negative MP).
- **Anti-Backfire Feat (`1201`)**: Divides backfire damage by $3$ ($\div 3$).
- **NPC Protection**: NPCs divide backfire damage by $5$ ($\div 5$) and ignore damage if $< 10$.
- **Skill Training Progression**: Surviving mana backfire awards Magic Capacity experience:
  $$\text{Exp} = \text{clamp}(-\Delta\text{MP} \times 10,\; 10,\; 200)$$

---

## 4. Magic Devices & Wand Zapping (`ActZap.cs`)

Wands and staves (`IsCane` or `TraitToolRange`) provide deterministic magical effects without consuming player MP or spell stock, utilizing item charges instead.

### Wand Accuracy:
Canes and magic wands evaluate base accuracy using Willpower (**WIL**) rather than Dexterity, combined with Magic (**MAG**) as the parent attribute of Magic Device (`AttackProcess.cs:275`):

$$\text{toHitBase} = \text{curve}\left(\left\lfloor\frac{\text{WIL}}{4}\right\rfloor + \left\lfloor\frac{\text{MAG}}{3}\right\rfloor + \text{MagicDeviceSkill}(305),\; 50,\; 25\right) + 100$$

Notice that wands receive an innate flat $+100$ accuracy bonus (vs $+50$ for standard weapons: $+50$ base plus $+50$ from `if (IsCane) toHitBase += 50L;`), making them exceptionally reliable tools even for non-mage archetypes.

### Wand Zap Power:
Spell potency from wands scales with:
$$\text{ZapPower} = \text{WandBasePower} \times \left(1 + \frac{\text{MagicDevice}(305) \times 2 + \lfloor\text{PER} / 2\rfloor + \lfloor\text{MAG} / 2\rfloor}{100}\right)$$

---

## 5. Spell Stock & Spellbook Memorization

Unlike *Elona* where spell stock decayed steadily over time, *Elin* utilizes a hybrid stock-and-cooldown mechanic:

1. **Deciphering Ancient Spellbooks (`TraitBookSpell.cs`)**:
   - Reading success is checked against **Literacy** (ID `285`, governed by Learning / LER) and character Level.
   - Failure causes confusion, book disintegration, or demonic summoning.
2. **Stock Replenishment (`Memorization`, ID 307)**:
   - Successfully reading a spellbook adds spell stock charges based on the **Memorization** skill:
     $$\text{StockGained} = \text{BaseStock} \times \left(1 + \frac{\text{Memorization}(307)}{20}\right)$$
   - Memorization also raises the maximum safe spell stock capacity before diminishing returns.
