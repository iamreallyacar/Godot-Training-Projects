# Elin Luck System Breakdown

Reference notes decompiled from Elin source files (`Dice.cs`, `AttackProcess.cs`, `Card.cs`, `ElementContainerCard.cs`, `ELEMENT.cs`, `AI_OpenGambleChest.cs`, `ActEffect.cs`, `FactionBranch.cs`, `FEAT.cs`, `SKILL.cs`, `ReligionLuck.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Combat & Weapons Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Combat%20&%20Weapons.md) — Damage pipeline, weapon classes, and PV protection layers.
- [Evasion & Accuracy Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Evasion%20&%20Accuracy.md) — Critical strike evaluation and Perception scaling.
- [Skills & Attributes Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Skills%20&%20Attributes.md) — Attribute structure, derived stats, and skill catalogs.

---

## 1. Master Luck Reference Table

| Category | Mechanic / System | Mathematical Formula / Condition | Code Reference | In-Game Effect & Constraints |
| :--- | :--- | :--- | :--- | :--- |
| **Dice Rolls** | **Dice Advantage / Disadvantage** | $\text{Attempts} = 1 + \lfloor\frac{|\text{LUC}|}{100}\rfloor + (\|\text{LUC}\| \bmod 100 > \text{rnd}(100) \mathbin{?} 1 : 0)$<br>$\text{Rolls} = \min(20, \text{Attempts})$ | `Dice.Roll()` | Re-rolls dice up to 20 times. Takes **highest** roll if $\text{LUC} \ge 0$; takes **lowest** roll if $\text{LUC} < 0$. |
| **Offense** | **Melee & Range Weapon Damage** | $\text{Dice.Roll}(dNum, dDim, dBonus, CC)$ | `AttackProcess.cs:550` | Attacker Luck skews weapon damage dice toward the maximum possible value. |
| **Offense** | **Ammo Damage** | $\text{Dice.Roll}(dNumAmmo, dDimAmmo, dBonusAmmo, CC)$ | `AttackProcess.cs:553` | Attacker Luck skews ammunition bonus dice toward maximum damage. |
| **Defense** | **Armor PV Damage Mitigation** | $\text{Dice.Roll}(num2, sides, bonus, \text{defender})$ | `Card.cs:4265` | Defender Luck re-rolls the flat PV damage reduction pool to minimize damage taken. |
| **Gambling** | **Gamble Chest Jackpot** | $\text{Chance} = \frac{100 + \text{LUC}}{10{,}000}$ | `AI_OpenGambleChest.cs:50` | Base $1\%$ chance to win the cash jackpot when opening `chest_gamble`, $+0.01\%$ per Luck. |
| **Defense** | **Curse Equipment Resistance** | $\text{rnd}(150 + \mathbf{5 \times \text{LUC}} + 20 \times \text{Resist}) \ge \text{Power}$ | `ActEffect.cs:2199` | Luck adds $+5$ effective power toward deflecting `EffectId.CurseEQ` equipment curses. |
| **Faction** | **Settlement Lucky Month** | $\text{Base} + \sqrt{\text{fLuck}} \times \text{Mult} > \text{rnd}(720)$ | `FactionBranch.cs:635` | Territory luck (`fLuck`, ID 2118) triggers the annual settlement "Lucky Month" prosperity state. |
| **Deity** | **Fish Shipping Multiplier** | $\text{Price} \times 1.5$ (if faith == `Luck`) | `Card.cs:8181` | Direct $50\%$ bonus to fish sale price for worshippers of Ehekatl of Luck. |
| **Passive** | **Lucky Coin Key Item** | $+2 \text{ LUC}$ per `lucky_coin` | `ElementContainerCard.cs:225` | Passive party-wide Luck bonus per coin held in the key item pouch. |
| **Feat** | **Every Day Is Lucky Day** | $\text{LUC} = \text{LUC} \times 2 + (\text{base} + \text{vLink})$ | `ElementContainerCard.cs:228` | Feat ID 663 doubles effective Luck attribute. |

---

## 2. The Core Engine Mechanic: `Dice.Roll`

In Elin, Luck does not act as a generic statistical modifier across every random check. Instead, its primary engine footprint is implemented in the centralized **`Dice.Roll`** method:

```csharp
public static long Roll(int num, int sides, int bonus = 0, Card card = null)
{
    int num2 = 1;
    bool flag = true;
    long num3 = 0L;
    if (card != null)
    {
        int num4 = card.Evalue(78); // 78 = SKILL.LUC
        flag = num4 >= 0;
        num2 = 1 + Mathf.Abs(num4 / 100) + ((Mathf.Abs(num4 % 100) > rnd(100)) ? 1 : 0);
    }
    for (int i = 0; i < Mathf.Min(num2, 20); i++)
    {
        long num5 = ((num >= 10) ? Roll_Normal(num, sides, bonus) : Roll_Precise(num, sides, bonus));
        if (i == 0 || (flag && num5 > num3) || (!flag && num5 < num3))
        {
            num3 = num5;
        }
    }
    return num3;
}
```

### Mathematical Behavior
1. **Roll Attempts:**
   $$\text{Attempts} = 1 + \left\lfloor\frac{|\text{Luck}|}{100}\right\rfloor + \left(\text{if } (|\text{Luck}| \bmod 100) > \text{rnd}(100) \text{ then } 1 \text{ else } 0\right)$$
   * Every $100$ Luck grants **$+1$ guaranteed re-roll**.
   * Any remainder serves as an exact **percentage chance** for an additional re-roll (e.g., $45$ Luck gives a $45\%$ chance of rolling 2 dice instead of 1).
   * Attempts are capped at **20 rolls** (`Mathf.Min(num2, 20)`).
2. **Advantage vs. Disadvantage:**
   * **$\text{Luck} \ge 0$ (Advantage):** The game keeps the **maximum** value among all rolls (`num5 > num3`).
   * **$\text{Luck} < 0$ (Disadvantage):** If Luck is negative (due to cursed equipment or unlucky mutations), the game keeps the **minimum** value among all rolls (`num5 < num3`).

### Systems Powered by `Dice.Roll`
- **Weapon Damage:** Attacker's Luck passes into `Dice.Roll(dNum, dDim, dBonus, CC)` in `AttackProcess.cs:550`. Higher Luck heavily concentrates weapon damage toward the maximum roll.
- **Ammo Damage:** Attacker's Luck passes into ammo damage calculation in `AttackProcess.cs:553`.
- **Armor PV Mitigation:** When taking damage in `Card.cs:4265`, flat damage reduction is determined via:
  $$\text{num3} = \frac{\text{PV} + \text{ArmorSkill} + \lfloor\text{DEX}/10\rfloor}{4}$$
  $$\text{diceCount} = \lfloor\text{num3}/10\rfloor + 1, \quad \text{sides} = \lfloor\text{num3}/\text{diceCount}\rfloor + 1$$
  $$\text{Mitigation} = \text{Dice.Roll}(\text{diceCount}, \text{sides}, 0, \text{defender})$$
  High Luck guarantees the defender consistently rolls near-maximum flat mitigation against physical strikes.

---

## 3. Formulaic System Checks

### 1. Gamble Chest Jackpot (`chest_gamble`)
In `AI_OpenGambleChest.cs`:
```csharp
bool flag2 = 100 + owner.LUC > EClass.rnd(10000);
```
- When a character successfully lockpicks a gamble chest, they roll for a jackpot payout (`ThingGen.Create("money")`).
- Base chance: $\frac{100}{10{,}000} = 1.0\%$.
- Every point of Luck increases jackpot probability by $+0.01\%$ (e.g., $150$ Luck $\to 2.5\%$).

### 2. Equipment Curse Resistance (`EffectId.CurseEQ`)
In `ActEffect.cs`:
```csharp
if (EClass.rnd(150 + TC.LUC * 5 + TC.Evalue(972) * 20) >= power + (flag ? 200 : 0) || TC.TryNullifyCurse())
```
- Defending against an equipment curse spell calculates a random resistance roll based on:
  $$\text{Roll} = \text{rnd}(150 + 5 \times \text{LUC} + 20 \times \text{ResCurse})$$
- Luck provides **$+5$ power per point** toward beating the spell power threshold.

### 3. Settlement "Lucky Month" (`luckyMonth`)
In `FactionBranch.cs`:
```csharp
bool flag = EClass.pc.faith == EClass.game.religions.Luck;
luckyMonth = (float)(flag ? 30 : 5) + Mathf.Sqrt((float)Evalue(2118)) * (float)(flag ? 4 : 2) > (float)EClass.rnd(720);
```
- Base Luck factor uses Land Luck (`fLuck`, Element ID `2118`).
- Without Ehekatl: $5 + 2\sqrt{\text{fLuck}} > \text{rnd}(720)$.
- With Ehekatl: $30 + 4\sqrt{\text{fLuck}} > \text{rnd}(720)$ (dramatically higher likelihood of prosperity events).

---

## 4. Ehekatl of Luck & Religion Synergy

Worshipping **Ehekatl of Luck** (`ReligionLuck.cs`, id `"luck"`) provides several direct interactions:

1. **Fish Shipping Value Bonus:**
   In `Card.cs:8181`, selling items in the `"fish"` category receives a flat $1.5\times$ value multiplier:
   ```csharp
   if (category.IsChildOf("fish"))
   {
       p *= ((EClass.pc.faith == EClass.game.religions.Luck) ? 1.5f : 1f);
   }
   ```
2. **Lucky Dagger (`luckydagger`):**
   Deity gift weapon granting:
   - Base Luck: $+25$
   - Critical Chance: $+15$
   - Chase Attack: $+20$
   - Base DV: $+18$, Base HIT: $+13$
3. **Favor of the Luck (Element ID 1330):**
   Special divine perk: randomizes mana and stamina consumption, and enhances fish shipping profits.
4. **First Catch (Element ID 1659):**
   Sleeping divine revelation: first 5 casts of the day have boosted high-grade fish probability, with the 1st cast guaranteeing a high-grade fish.

---

## 5. Sources of Luck & Modifiers

### 1. Element Container Calculation (`ElementContainerCard.cs`)
```csharp
if (e.id == 78)
{
    num += EClass.player.CountKeyItem("lucky_coin") * 2;
    if (Chara != null && Chara.Evalue(663) > 0)
    {
        num = num * 2 + (e.ValueWithoutLink + e.vLink);
    }
}
```
- **Lucky Coins (`lucky_coin`):** Each coin stored in the key item wallet grants a permanent passive $+2$ Luck bonus to the player and party members.
- **Every Day Is Lucky Day (Feat 663):** Doubles effective Luck ($2\times$) and adds base link values.

### 2. Feats and Mutations
| Element ID | Alias / Name | Type | Value / Formula | Description |
| :--- | :--- | :--- | :--- | :--- |
| **1628** | `featLuck` (Lucky / Incredibly Lucky / Goddess of Luck) | Feat | $+2 \times \text{tier}$ LUC | Acquired from falling stars or wishes. |
| **1401** | `featThief` (Thief's Luck) | Profession Feat | $+15 \times \text{tier}$ LUC | Thief specialization passive bonus. |
| **1206** | `mutationUnlucky` (Unlucky) | Mutation | $-10 \times \text{tier}$ LUC | Negative mutation decreasing Luck. |
| **663** | `Every Day Is Lucky Day` | Domain / Feat | Double total Luck | Doubles Luck calculation in `ElementContainerCard`. |

---

## 6. Common Misconceptions vs. Elona

Players familiar with *Elona* often assume Luck influences drops, critical hits, and wishing in Elin. In Elin's decompiled codebase, these systems operate independently:

| Mechanic | Elona Implementation | Elin Actual Implementation | Verified Code Source |
| :--- | :--- | :--- | :--- |
| **Critical Hit Rate** | Scaled with Luck & Eye of Mind | Scales with **Perception** (`PER`, ID 73: $\text{rnd}(5000) < \text{PER} + 50$) and Eye of Mind (`134`). | `AttackProcess.cs:1188` |
| **Enemy Loot Drops** | Influenced by Luck | Uses fixed chances per species/race and Codex bonus levels (`BonusDropLv`). | `Card.cs:5780` |
| **Item Rarity & Quality** | Influenced by Luck | Uses fixed probability tiers (Crude $1/10$, Superior $1/10$, Legendary $1/80$, Mythical $1/250$) or specific feats (e.g. `Evalue(1660)`). | `Card.cs:2950`, `Zone.cs:3128` |
| **Well Drinking / Wishing** | Luck determined wishing chance | Wishing requires the `well_wish` key item or specific random rolls; does not read Luck. | `TraitWell.cs:107` |
| **Blackjack / Casino** | Luck assisted card draws | Blackjack minigame is isolated in `Minigame.Blackjack.dll`; does not query `Card.LUC`. | `MiniGame_Blackjack.cs` |
