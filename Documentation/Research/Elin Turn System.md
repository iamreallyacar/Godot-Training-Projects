# Elin Turn and Action System Breakdown

Reference notes decompiled from Elin (`GameUpdater.cs`, `Chara.cs`, `Player.cs`, `AM_Adv.cs`, `ACT.cs`, `ActMelee.cs`, `ActPick.cs`, `StatsBurden.cs`).

---

## 1. Core Turn Architecture (Relative Speed & Time Anchoring)

Unlike *Elona*'s fixed 10,000-point energy gauge, *Elin* uses an internal relative-time accumulator (`roundTimer` vs `actTime`) combined with turn-based auto-pausing (`GameUpdater.CharaUpdater` and `AM_Adv`):

```csharp
// GameUpdater.cs - CharaUpdater.FixedUpdate()
chara.roundTimer += gameDelta;
while (chara.roundTimer > chara.actTime)
{
    chara.Tick();
    chara.roundTimer -= chara.actTime;
    if (chara.ai is GoalEndTurn)
    {
        chara.SetNoGoal();
        return;
    }
}
```

### The Player Character as Time Anchor
The player character (PC) acts as the baseline unit of time:
- Standard PC actions reset `EClass.player.baseActTime = EClass.setting.defaultActPace` (~0.25s - 0.3s).
- In `Chara.Tick()`, the PC advances the global turn counter (`EClass.player.stats.turns++`).
- NPC action intervals are calculated **relative to the player's current speed**:

```csharp
// Chara.cs - Tick()
if (IsPC)
{
    actTime = EClass.player.baseActTime;
    EClass.player.stats.turns++;
}
else
{
    actTime = EClass.player.baseActTime * Mathf.Max(0.1f, (float)EClass.pc.Speed / (float)Speed);
}
```

### Turn Economy by Speed Ratio
- **PC Speed 100 vs NPC Speed 100:** NPC `actTime = 1.0 * baseActTime`. Both act at a 1:1 ratio.
- **PC Speed 100 vs NPC Speed 200:** NPC `actTime = 0.5 * baseActTime`. The NPC acts **2 times** for every 1 player turn.
- **PC Speed 200 vs NPC Speed 100:** NPC `actTime = 2.0 * baseActTime`. The player acts **2 times** for every 1 NPC turn.

---

## 2. Movement Calculation (`Chara._Move`)

When moving manually or via keyboard axis (`GoalManualMove` -> `Chara._Move()`):

### Base Cost
- Standard movement costs **1 turn** (`actTime = defaultActPace`).

### Encumbrance / Terrain Multiplier
Unlike other actions, movement duration is directly scaled by encumbrance phase and environmental factors:

```csharp
// Chara.cs - _Move()
float num = EClass.setting.defaultActPace;
switch (burden.GetPhase())
{
    case 3: // OverWeight (Phase 3)
        num *= 1.5f;
        break;
    case 4: // Squashed / Overburdened (Phase 4)
        num *= 2f;
        break;
}

// World region travel modifiers (rain/snow * 1.5, rough floor * 1.8)
if (num > EClass.setting.defaultActPace * 3f)
{
    num = EClass.setting.defaultActPace * 3f;
}
actTime = num;
```

### Auto-Pickup During Movement
Moving into a tile containing roaming items runs auto-pickup **during the exact same move step**:
```csharp
if (pos.HasThing)
{
    foreach (Card item in pos.ListCards())
    {
        if (item.isThing && item.placeState == PlaceState.roaming && !item.ignoreAutoPick)
        {
            Pick(item.Thing);
        }
    }
}
```
Auto-pickup consumes **0 additional turns**—it is entirely free alongside movement.

---

## 3. Attacking Calculation (`ActMelee.cs`, `ActRanged.cs`, `AttackProcess.cs`)

When performing a melee or ranged attack:
- Turn cost is **1 standard turn** (`baseActTime = defaultActPace`).
- `ActMelee.Perform()` executes the attack sequence and calls `EClass.player.EndTurn(consume: false)`.

### Multi-Weapon / Dual-Wield Attacks
All equipped weapons strike in sequence within the **same single turn**:
```csharp
// ActMelee.cs - Attack()
foreach (BodySlot slot in Act.CC.body.slots)
{
    _Attack(slot);
    if (parried) break;
}
if (!usedWeapon)
{
    _Attack(null); // Unarmed fallback
}
```
Attacking with 2 or more weapons does **not** cost extra turns or extra time.

### Immunity to Move Encumbrance Multiplier
Attacking does **not** check the `switch (burden.GetPhase())` multiplier found in `_Move()`. Even when heavily overburdened, attacking always takes standard `1.0 * defaultActPace` base duration.

---

## 4. Picking Up Items (`ActPick.cs`, `ActPlan.cs`, `Chara.Pick`)

Items can be picked up through three distinct methods:

1. **Auto-Pickup (Walking Over Items):**
   - **Cost: 0 extra turns**. Executed within `Chara._Move()`.
2. **Inventory UI / Drag & Drop (`LayerInventory.cs`, `DragItemCard.cs`):**
   - **Cost: 0 turns**. Opening inventory, moving items, or looting containers does not call `EndTurn()`.
3. **Manual Pickup Action (`ActPick`, `actPickOne`, `actPickAll`):**
   - **Cost: 1 turn** (`baseActTime = defaultActPace`).
   - Triggered by right-clicking ground items without stepping onto them. `ActPick` inherits `Act.WillEndTurn => true`, ending the player's turn upon execution.

---

## 5. Encumbrance (Burden) & The "Double Penalty" on Movement

Burden has two distinct layers that stack on movement:

### Burden Phases (`StatsBurden.cs`)
- **Phase 0:** None (< 100% capacity)
- **Phase 1:** Burdened (100%+)
- **Phase 2:** Heavy (110%+)
- **Phase 3:** OverWeight (120%+)
- **Phase 4:** Squashed (130%+)

### Layer 1: Core Speed Stat Reduction (`Chara.RefreshSpeed`)
Applied to PC speed across all actions:
- Phase 1: **-10%** Speed
- Phase 2: **-20%** Speed
- Phase 3: **-30%** Speed
- Phase 4: **-50%** Speed (PC)

### Layer 2: Movement Pace Multiplier (`Chara._Move`)
- Phase 0 - 2: `1.0x` pace
- Phase 3 (OverWeight): **`1.5x`** pace
- Phase 4 (Squashed): **`2.0x`** pace (up to `3.0x` max with weather/terrain)

### Compounding Combat Impact
Assuming PC and enemy both have baseline **100 Speed**:

| State | Action | Player Action Duration | Enemy Action Interval | Enemy Turns per Player Action |
| :--- | :--- | :--- | :--- | :--- |
| **Normal (Phase 0)** | Attack | `1.0 × pace` | `1.0 × pace` | **1.0 turn** |
| *(PC Speed = 100)* | **Move** | `1.0 × pace` | `1.0 × pace` | **1.0 turn** |
| **OverWeight (Phase 3)** | Attack | `1.0 × pace` | `0.70 × pace` | **~1.4 turns** |
| *(PC Speed = 70)* | **Move** | **`1.5 × pace`** | `0.70 × pace` | **~2.1 turns** |
| **Squashed (Phase 4)** | Attack | `1.0 × pace` | `0.50 × pace` | **2.0 turns** |
| *(PC Speed = 50)* | **Move** | **`2.0 × pace`** | `0.50 × pace` | **4.0 turns** |

*Note: Characters in Phase 3 or 4 also suffer a 1-in-30 chance per turn to take crush damage (`DamageHP(MaxHP * weightRatio / 1000 + 1, AttackSource.Burden)`).*

---

## 6. Summary Comparison

| Action | Turn Count (`stats.turns`) | Real Duration (`actTime`) | Affected by Burden Pace? | Free with Movement? |
| :--- | :--- | :--- | :--- | :--- |
| **Movement (Normal)** | 1 Turn | `1.0 × defaultActPace` | No | N/A |
| **Movement (OverWeight)**| 1 Turn | **`1.5 × defaultActPace`** | **Yes** | N/A |
| **Movement (Squashed)** | 1 Turn | **`2.0 × defaultActPace`** | **Yes** | N/A |
| **Attack (Melee / Ranged)**| 1 Turn | `1.0 × defaultActPace` | No | No |
| **Auto-Pickup (Step on tile)**| **0 Extra** | Inherits from Move | No | **Yes** |
| **Manual Item Pickup (`ActPick`)**| 1 Turn | `1.0 × defaultActPace` | No | No |
| **Inventory UI Interaction** | **0 Turns** | Instant (Paused) | No | No |
