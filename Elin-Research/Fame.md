# Elin Fame System Breakdown

Reference notes decompiled from Elin source files (`Player.cs`, `Quest.cs`, `QuestRandom.cs`, `QuestDefenseGame.cs`, `Chara.cs`, `ZonePreEnterBoutWin.cs`, `Card.cs`, `FACTION.cs`, `TraitMerchantTravel.cs`, `EClass.cs`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Map & World Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Map%20&%20World.md) — Overworld exploration, world map transit times, and turn conversions.
- [Turn & Time Progression Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Turn%20&%20Time.md) — Accumulator mechanics and game pace.

---

## 1. Master Fame Reference Table

| Category | Mechanic / Event | Mathematical Formula | Code Reference | In-Game Effect & Constraints |
| :--- | :--- | :--- | :--- | :--- |
| **Gain** | **Random Quests** | $\text{rndHalf}(4 + \text{Difficulty} \times 2)$ | `QuestRandom.cs` | Awards $\sim 3\text{–}17$ fame (Difficulty $1\text{–}7$). |
| **Gain** | **Defense Quests** | $\text{rndHalf}\left(\frac{(\text{Waves} \times 8 + \text{Diff} \times 10) \times (100 + \text{Bonus} \times 5)}{100}\right)$ | `QuestDefenseGame.cs` | Scaled by survived enemy waves and completion bonus. |
| **Gain** | **Dungeon Boss Slain** | $\text{rndHalf}(30 + \text{ZoneDangerLv} \times 2)$ | `Chara.Die()` | Boss kill reward; also awards $+5$ Karma. |
| **Gain** | **Duel / Bout Won** | $\text{rndHalf}(\max(10, 10 + (\text{EnemyLV} - \text{PlayerLV}) \times 3))$ | `ZonePreEnterBoutWin.cs`| Base 10; adds $+3$ per enemy level advantage. |
| **Loss** | **Quest Failed** | $-(10 + \lfloor\text{CurrentFame} \times 0.05\rfloor)$ | `Quest.Fail()` | Flat 10 plus $5\%$ current fame loss; karma penalty. |
| **Loss** | **Duel / Bout Lost** | $-(10 + \lfloor\text{CurrentFame} \times 0.05\rfloor)$ | `Card.Die()` | Flat 10 plus $5\%$ current fame loss. |
| **Loss** | **Sell Fame (Shadow Broker)**| $-\lfloor\text{CurrentFame} \times 0.20\rfloor$ | `DramaCustomSequence.cs` | Sells $20\%$ of current fame for illegal rewards. |
| **Cap** | **Without License** | $\min(\text{CurrentFame}, 5{,}000)$ | `Player.ModFame()` | Capped strictly at 5,000 until Adventurer's License bought. |
| **Cap** | **With License** | Up to $2{,}147{,}483{,}647$ (`int.MaxValue`) | `Player.ModFame()` | Purchased from Mayors/Clerks; unbinds cap. |
| **Scaling**| **Fame Level (`FameLv`)** | $\lfloor\frac{\text{Fame}}{100}\rfloor + 1$ | `Card.FameLv` | Base unit for all world and quest scaling. |
| **Scaling**| **Quest Danger Level** | $\max(1, \text{FameLv} \pm \text{rnd}(\lfloor\frac{\text{FameLv}}{10}\rfloor + 5))$ | `Quest.cs` | Board quests center around `FameLv`. |
| **Scaling**| **Traveling Merchant Stock** | $\text{ShopLv} = \text{FameLv} + \lfloor\frac{\text{FameLv}}{2}\rfloor + 10$ | `TraitMerchantTravel.cs` | Dictates traveling merchant equipment tier. |
| **Scaling**| **Faction Fame Tax** | $\text{Tax} = \text{Curve}(\text{Fame} \times 2, 10000, 2000, 80)$ | `FACTION.cs` | Monthly faction tax bill based on fame. |

---

## 2. Core Mechanics & The Adventurer's License Cap

Fame (`EClass.player.fame`) represents the player's renown across the land of Yva. All fame additions and subtractions are routed through:

```csharp
EClass.player.ModFame(int a)
```

### The 5,000 Fame Hard Cap (Without License)
In `Player.cs` (`ModFame`):
```csharp
if (a >= 0 && fame + a >= 5000 && EClass.player.CountKeyItem("license_adv") == 0)
{
    a = 5000 - fame;
    if (a <= 0)
    {
        a = 0;
        Msg.Say("gainFameLimit");
        return;
    }
}
```
- **Without the Adventurer's License (`license_adv`)**:
  - Fame cannot exceed **5,000**.
  - Any gain pushing fame past 5,000 is clipped so current fame reaches exactly 5,000.
  - At 5,000 fame, further gains give 0 and trigger the `gainFameLimit` message.
  - The license is purchased from town Clerks / Mayors (Deed merchants).
- **With the License**:
  - Fame can reach up to `int.MaxValue` ($2{,}147{,}483{,}647$).
  - Built-in overflow protection clamps positive overflow to `int.MaxValue`.
- **Lower Bound**: Fame cannot drop below `0`. If `fame < 0`, it is set to `0`.

---

## 3. The Randomization Function: `rndHalf`

Most fame rewards run through `EClass.rndHalf(int a)`:
```csharp
public static int rndHalf(int a)
{
    return a / 2 + Rand.rnd(a / 2);
}
```
- Because `Rand.rnd(n)` generates an integer in $[0, n - 1]$, `rndHalf(a)` produces a value between **50% and ~100%** of $a$ (specifically $[a / 2,\, a - 1]$).
- Example: If base fame is 20, `rndHalf(20) = 10 + rnd(10)`, returning a number from 10 to 19.

---

## 4. Detailed Fame Gain Sources

### A. Completing Random Quests (`QuestRandom.cs`)
Applies to random board quests (Hunt, Harvest, Escort, Deliver, Subdue, Party/Music, Wedding):
```csharp
public override int FameOnComplete => 4 + difficulty * 2;
```
$$\text{Fame Gained} = \text{rndHalf}(4 + \text{difficulty} \times 2)$$
- Quest difficulty is clamped between 1 and 7, meaning base fame is $6$ to $18$, awarding approximately **3 to 17 fame** per completed random quest.

---

### B. Completing Defense Quests (`QuestDefenseGame.cs`)
```csharp
public override int FameOnComplete => (LastWaveBonus * 8 + difficulty * 10) * (100 + bonus * 5) / 100;
public int LastWaveBonus => Mathf.Min(lastWave, 1000000);
```
$$\text{Fame Gained} = \text{rndHalf}(\text{FameOnComplete})$$

---

### C. Defeating Zone / Dungeon Bosses (`Chara.cs`)
In `Chara.Die()`, when the character slain is the designated zone boss (`EClass._zone.Boss == this`, e.g., Nefia dungeon boss):
```csharp
EClass.player.ModFame(EClass.rndHalf(30 + EClass._zone.DangerLv * 2));
EClass.player.ModKarma(5);
```
$$\text{Fame Gained} = \text{rndHalf}(30 + \text{ZoneDangerLv} \times 2)$$
- Also awards **+5 Karma**.
- *Example: Slaying a Danger Level 35 Nefia boss yields $\text{rndHalf}(30 + 70) = \text{rndHalf}(100)$, rewarding between **50 and 99 fame**.*

---

### D. Winning a Duel / Bout (`ZonePreEnterBoutWin.cs`)
When challenging an NPC to a duel and winning:
```csharp
EClass.player.ModFame(EClass.rndHalf(Mathf.Max(10, 10 + (target.LV - EClass.pc.LV) * 3)));
```
$$\text{Base} = \max\Big(10,\, 10 + (\text{Target LV} - \text{Player LV}) \times 3\Big)$$
- If the opponent is lower or equal level, base is 10 (awards 5 to 9 fame).
- If the opponent is higher level, adds $+3$ to the base per level advantage before rolling `rndHalf`.

---

## 5. Detailed Fame Loss Penalties

| Trigger | Location | Exact Code Formula | Description |
| :--- | :--- | :--- | :--- |
| **Failing a Quest** | `Quest.cs:Fail()` | `ModFame(-10 - (int)(player.fame * 0.05f))` | Loses 10 flat + 5% of current fame (except `QuestTrackCraft`). Also incurs Karma penalty. |
| **Losing a Bout / Duel** | `Card.cs:Die()` | `ModFame(-10 - (int)(player.fame * 0.05f))` | Loses 10 flat + 5% of current fame. |
| **Selling Fame (Shadow Broker)** | `DramaCustomSequence.cs` | `ModFame(-player.fame / 5)` | Sells 20% of current fame via dialogue choice. |

---

## 6. What Fame Governs (Downstream Systems)

### A. Fame Level (`FameLv`)
Defined on character / PC in `Card.cs`:
```csharp
public int FameLv => Mathf.Min(EClass.player.fame / 100 + 1, 21474836);
```
$$\text{FameLv} = \left\lfloor \frac{\text{Fame}}{100} \right\rfloor + 1$$
Every 100 fame increases Fame Level by 1 (starts at level 1).

---

### B. Quest Danger Level Scaling
In `Quest.cs`:
```csharp
int fameLv = EClass.pc.FameLv;
dangerLv = Mathf.Max(fameLv + EClass.rnd(fameLv / 10 + 5) - EClass.rnd(fameLv / 10 + 5), 1);
```
Quest danger levels are centered around `FameLv` with a variance of $\pm \text{rnd}( \lfloor \text{FameLv} / 10 \rfloor + 5 )$.

---

### C. Quest Availability Requirements
In `Zone.cs`:
```csharp
if (row.minFame <= 0 || row.minFame < EClass.player.fame || EClass.debug.enable)
```
Certain special storyline or guild quests require the player to meet a `minFame` threshold before appearing on quest boards.

---

### D. Traveling Merchant Inventory Level
In `TraitMerchantTravel.cs`:
```csharp
return EClass.pc.FameLv + EClass.pc.FameLv / 2 + 10;
```
$$\text{ShopLv} = \text{FameLv} + \lfloor \frac{\text{FameLv}}{2} \rfloor + 10$$
Traveling merchants sell higher tier equipment based on player Fame Level.

---

### E. World Map Encounters & Ambush Scaling
In `ZonePreEnterEncounter.cs` and `Region.cs`:
- Encounter danger levels and mob counts scale directly with `FameLv`.
- Higher fame spawns higher-level ambushes and additional mob reinforcements on world map travel.

---

### F. Faction Fame Tax
In `FACTION.cs`:
```csharp
public int GetFameTax(bool evasion)
{
    int num = EClass.curve(EClass.player.fame * 2, 10000, 2000, 80);
    // ... evasion reductions applied if applicable
}
```
$$\text{Raw Tax} = \text{Curve}(\text{Fame} \times 2,\, 10000,\, 2000,\, 80)$$
Higher fame increases the monthly tax bill sent to the player's faction through the soft-capped `curve()` formula.
