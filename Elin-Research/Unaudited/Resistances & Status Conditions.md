# Elin Resistances & Status Conditions System Breakdown

Reverse-engineered and decompiled from Elin source code (`SourceElement.cs`, `BaseCondition.cs`, `Condition.cs`, `Chara.cs`, `ELEMENT.cs`, `ActEffect.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Attributes & Skills](./Attributes%20%26%20Skills.md) — 10 Primary attributes and core character mechanics.
- [Combat & Weapons](./Combat%20%26%20Weapons.md) — Damage pipeline, penetration, and armor mitigation.
- [Magic & Spellcasting](./Magic%20%26%20Spellcasting.md) — Spell success rates, over-casting, and wand mechanics.

---

## 1. Complete 20-Resistance Catalog

Elin defines 20 discrete damage and elemental resistances under `category: resistance` in `SourceElement.asset`. Resistances mitigate elemental spell damage, breath attacks, environmental hazards, and debuff penetration.

| ID | Alias | English Name | Japanese Name | Mitigated Attack Types & Environmental Hazards |
| :---: | :--- | :--- | :--- | :--- |
| **950** | `resFire` | **Fire Resistance** | 火炎耐性 | Fire spells, flame breath, burning floor tiles, lava, and equipment incineration. |
| **951** | `resCold` | **Cold Resistance** | 冷気耐性 | Frost spells, blizzard breath, freezing waters, and food preservation. |
| **952** | `resLightning` | **Lightning Resistance** | 電撃耐性 | Shock bolts, thunder breath, and paralyzing electrical currents. |
| **953** | `resDarkness` | **Darkness Resistance** | 暗黒耐性 | Shadow magic, dark breath, blindness debuffs, and stealth procs. |
| **954** | `resMind` | **Mind Resistance** | 精神耐性 | Psychic attacks, confusion spells, madness whispers, and panic procs. |
| **955** | `resPoison` | **Poison Resistance** | 毒耐性 | Venom strikes, poison breath, toxic food, and virulent miasma. |
| **956** | `resNether` | **Nether Resistance** | 地獄耐性 | Nether drains, life leeching, vampire bites, and undeath magic. |
| **957** | `resSound` | **Sound Resistance** | 音耐性 | Sonic screams, banshee wails, and stun/dim shockwaves. |
| **958** | `resChaos` | **Chaos Resistance** | 混沌耐性 | Random chaotic elemental damage and randomized mutative conditions. |
| **959** | `resMagic` | **Magic Resistance** | 魔法耐性 | Pure arcane magic darts, magic storms, and non-elemental hexes. |
| **960** | `resNerve` | **Nerve Resistance** | 神経耐性 | Neurotoxins, tranquilizer darts, paralysis, and body lock. |
| **961** | `resHoly` | **Holy Resistance** | 聖なる耐性 | Divine smites, exorcism spells, and equipment uncursing power. |
| **963** | `resAcid` | **Acid Resistance** | 酸耐性 | Acid puddles, corrosion attacks, and equipment rust/decay. |
| **964** | `resCut` | **Cut Resistance** | 切断耐性 | Slashing wounds, deep lacerations, and heavy bleeding status. |
| **965** | `resImpact` | **Impact Resistance** | 衝撃耐性 | Crushing blunt force, gravity drops, and wall knockback collision. |
| **970** | `resDecay` | **Rot Resistance** | 腐敗耐性 | Necrotic rot, spoiled food penalties, and festering debuffs. |
| **971** | `resDamage` | **Damage Resistance** | ダメージ耐性 | Universal flat damage mitigation across all incoming attack sources. |
| **972** | `resCurse` | **Curse Resistance** | 呪い耐性 | Deflects equipment cursing, doom hexes, and dark whisper procs. |
| **973** | `resCat` | **Cat Resistance** | 猫耐性 | Special playful resistance against feline charms and cat attacks. |
| **974** | `resEther` | **Ether Resistance** | エーテル耐性 | Slows Ether Disease corruption rate during Ether Wind storms. |

---

### Resistance Rating & Discrete Level Tiers (`ResistLv`)

While resistance points accumulate continuously on gear and traits, the game converts raw values into discrete resistance tiers (`Card.ResistLv`):

```csharp
// Card.cs
public int ResistLv(int idEle)
{
    int value = Evalue(idEle);
    if (value >= 500) return 5;  // Immune / Absorb
    if (value >= 300) return 4;  // Superb
    if (value >= 200) return 3;  // Strong
    if (value >= 100) return 2;  // Normal
    if (value >= 50)  return 1;  // Slight
    if (value >= 0)   return 0;  // None
    if (value >= -50) return -1; // Weak
    return -2;                   // Vulnerable
}
```

---

## 2. Status Condition Mechanics & Saving Throws

When an offensive debuff or status condition (e.g., Poison, Confusion, Blindness, Paralysis) targets a character, the application is governed by the target's **Defensive Attribute** (`defenseAttb`) and **Elemental Resistance**.

Decompiled from `Chara.cs:10122-10140`:

```csharp
Element defenseAttribute = c.GetDefenseAttribute(this);
if (defenseAttribute != null)
{
    c.power = MathEx.ClampToInt(100L * (long)c.power / Mathf.Max(100 + defenseAttribute.Value, 1));
}
if (c.source.resistance.Length != 0)
{
    int num = ResistLv(EClass.sources.elements.alias[c.source.resistance[0]].id);
    if (num > 0)
    {
        c.power /= num * num + 1;
        if (c.power <= 40)
        {
            return null; // Condition Completely Resisted / Nullified!
        }
    }
}
c.power = c.EvaluatePower(c.power);
if (c.power <= 0)
{
    return null;
}
```

---

### 3-Step Debuff Mitigation Pipeline:

```mermaid
graph TD
    A["Raw Incoming Debuff (Power)"] --> B["Step 1: Hyperbolic Attribute Mitigation<br>Power = Power * 100 / (100 + DefenseAttr)"]
    B --> C["Step 2: Resistance Divisor<br>Power = Power / (ResistLv² + 1)"]
    C --> D{"Step 3: Power <= 40 Threshold?"}
    D -- "Power <= 40" --> E["Completely Nullified!<br>(Condition Fizzles, return null)"]
    D -- "Power > 40" --> F["Apply Condition to Target<br>Duration = EvaluateTurn(Power)"]
```

#### Step 1: Hyperbolic Attribute Mitigation
$$\text{Power}_{\text{mitigated}} = \left\lfloor\frac{100 \times \text{Power}_{\text{raw}}}{\max(100 + \text{DefenseAttribute},\; 1)}\right\rfloor$$

- **High Attribute Value**: If a character has $100$ in the governing defense attribute, incoming debuff power is halved ($50\%$). At $200$ attribute, power is reduced to $33.3\%$.

#### Step 2: Resistance Divisor
If the condition has an associated elemental resistance (`source.resistance`):
$$\text{Power}_{\text{final}} = \left\lfloor\frac{\text{Power}_{\text{mitigated}}}{\text{ResistLv}^2 + 1}\right\rfloor$$

| Resistance Level (`ResistLv`) | Divisor ($\text{ResistLv}^2 + 1$) | Percentage Power Remaining |
| :---: | :---: | :---: |
| **0 (None)** | $0^2 + 1 = \mathbf{1}$ | $100\%$ |
| **1 (Slight)** | $1^2 + 1 = \mathbf{2}$ | $50.0\%$ |
| **2 (Normal)** | $2^2 + 1 = \mathbf{5}$ | $20.0\%$ |
| **3 (Strong)** | $3^2 + 1 = \mathbf{10}$ | $10.0\%$ |
| **4 (Superb)** | $4^2 + 1 = \mathbf{17}$ | $5.9\%$ |
| **5 (Immune)** | $5^2 + 1 = \mathbf{26}$ | $3.8\%$ |

#### Step 3: The 40-Power Nullification Threshold
In `Chara.cs:10133`:
$$\text{if } (\text{Power}_{\text{final}} \le 40) \longrightarrow \text{Return null (Completely Deflected!)}$$

This is one of the most critical defensive mechanics in Elin: **Even moderate resistance drops debuff power below 40, rendering the character completely immune to low and mid-tier status effects.**

---

## 3. Debuff Taxonomy & Governing Defense Attributes

The table below catalogs common status conditions in Elin, mapped to the attribute that resists them (`defenseAttb`):

| Condition Class | Condition Alias | In-Game Condition Name | Governing Defense Attribute | Associated Resistance | Gameplay Penalties & Hazards |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **Physical** | `ConPoison` | Poison | **Endurance (END)** | `resPoison` | Periodic HP damage per turn; halts natural regeneration. |
| **Physical** | `ConBleed` | Bleeding | **Endurance (END)** | `resCut` | Heavy damage on movement; pools of blood on floor. |
| **Physical** | `ConSuffocation` | Suffocating | **Endurance (END)** | — | Rapid HP drain from vacuum, water immersion, or strangling. |
| **Physical** | `ConWeakResEle` | Elemental Scar | **Endurance (END)** | — | Strips target of all elemental resistances. |
| **Sensory** | `ConBlind` | Blindness | **Perception (PER)** | `resDarkness` | Melee accuracy $\div 3$, ranged accuracy $\div 10$, vision darkened. |
| **Sensory** | `ConParalyze` | Paralysis | **Perception (PER)** | `resNerve` | Complete inability to act or dodge for several turns. |
| **Sensory** | `ConFaint` | Fainting | **Perception (PER)** | `resImpact` | Sudden loss of consciousness from massive blunt damage. |
| **Mental** | `ConInsane` | Insanity | **Learning (LER)** | `resMind` | Chaotic actions, hostile delusions, and self-harm. |
| **Mental** | `ConBane` | Hex Bane | **Learning (LER)** | `resCurse` | Severe penalty to all primary attributes and defenses. |
| **Mental** | `ConExcommunication`| Excommunication | **Learning (LER)** | `resHoly` | Severed connection to patron deity; prayer failure. |
| **Spirit** | `ConFear` | Fear | **Will (WIL)** | `resMind` | Uncontrollable fleeing away from the enemy source. |
| **Spirit** | `ConSleep` | Sleep | **Will (WIL)** | `resNerve` | Incapacitated; incoming attacks land as automatic criticals. |
| **Spirit** | `ConConfuse` | Confusion | **Will (WIL)** | `resMind` | Random drunken walking; spells suffer $+10{,}000$ fail penalty. |
| **Spirit** | `ConDim` | Dim / Stunned | **Will (WIL)** | `resSound` | Accuracy $\div 2$, evasion $\div 2$, casting penalty $+2{,}500$, $25\%$ enemy crit chance. |
| **Spirit** | `ConSilence` | Silence | **Will (WIL)** | `resMagic` | Complete inability to chant or cast verbal spells. |
| **Spirit** | `ConWeakness` | Weakness | **Will (WIL)** | — | Halves positive DV/PV; doubles negative DV/PV. |
| **Mobility** | `ConEntangle` | Entangled | **Dexterity (DEX)** | — | Movement speed reduced to crawl; prevented from dodging. |

---

## 4. Condition Duration & Ticking (`EvaluateTurn`)

Once successfully inflicted, the duration (in turn ticks) is evaluated via:

$$\text{Duration} = \min\left(\max\left(1,\; \text{source.duration.Calc}(\text{Power})\right),\; \text{MaxDuration}\right)$$

Every turn tick, condition power decays naturally:
- If `power <= 0`, the condition expires and is removed from the character's active condition list.
- Natural resting and high governing attributes accelerate condition recovery rate.
