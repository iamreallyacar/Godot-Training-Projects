# Elin Turn & Time Progression System Breakdown

Reference notes decompiled from Elin source files (`GameUpdater.cs`, `Chara.cs`, `AM_Adv.cs`, `Player.cs`, `GoalManualMove.cs`, `Core.cs`, `Scene.cs`, `CoreConfig.cs`, `GameSetting.cs`, `StatsBurden.cs`, `ActPlan.cs`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Item Manipulation Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Item%20Manipulation.md) — Exact turn costs for dropping, picking, and inventory actions.
- [Attributes, Derived Stats & Skills Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Skills%20&%20Attributes.md) — Speed formula (`RefreshSpeed`), encumbrance, and fatigue penalties.

---

## 1. Architectural Philosophy: The Hybrid Accumulator Model

Unlike traditional roguelikes (such as *Elona*, *NetHack*, or *Caves of Qud*) which rely on discrete, turn-blocking energy loops where the engine halts until all entities complete sequential steps, **Elin** employs a **continuous-time accumulator model** integrated into Unity's game loop (`FixedUpdate`).

### Core Mechanics:
1. **Accumulator-Based Simulation:** Entities accumulate elapsed time (`roundTimer`) via continuous delta increments (`gameDelta`).
2. **Action Threshold (`actTime`):** A character executes an action whenever their `roundTimer` exceeds their required action threshold (`actTime`).
3. **Simultaneous Frame Resolution:** All entities process timers within the same frame loop. No individual NPC pauses the game loop to play a single animation.
4. **Autopause Engine:** Simulation time only advances while the player is actively executing an action or movement goal. As soon as the player becomes idle (`HasNoGoal == true`), the world instantly freezes.

---

## 2. The Accumulator Simulation Loop (`GameUpdater.cs`)

Character simulation is executed in `GameUpdater.CharaUpdater`:

```csharp
public class CharaUpdater : Updater
{
    public override void FixedUpdate()
    {
        if (Game.isPaused)
        {
            return;
        }
        List<Chara> charas = EClass._map.charas;
        float gameDelta = Core.gameDelta;
        bool flag = false;
        for (int i = 0; i < charas.Count; i++)
        {
            Chara chara = charas[i];
            if (Game.isPaused && !chara.IsPC)
            {
                break;
            }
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
                if (i > charas.Count)
                {
                    flag = true;
                    break;
                }
            }
            if (flag)
            {
                break;
            }
        }
    }
}
```

### Key Loop Variables:
- `gameDelta`: In-game elapsed time per tick, scaled by action mode speed:
  $$\text{gameDelta} = \text{delta} \times \text{scene.actionMode.gameSpeed}$$
- `roundTimer`: Running time accumulator counting upward for each character.
- `actTime`: The duration required before the entity triggers a turn (`chara.Tick()`).

---

## 3. The Player Character as Time Anchor & Speed Ratios

In `Chara.Tick()`, action pacing is evaluated relative to the Player Character (PC):

```csharp
if (IsPC)
{
    actTime = EClass.player.baseActTime;
    EClass.player.stats.turns++;
    turn++;
}
else
{
    actTime = EClass.player.baseActTime * Mathf.Max(0.1f, (float)EClass.pc.Speed / (float)Speed);
    hasMovedThisTurn = false;
}
```

### Action Threshold Formulas:
- **Player (PC):**
  $$\text{actTime}_{\text{PC}} = \text{baseActTime} \quad (\text{default: } 0.26\text{ seconds / } 260\text{ ms})$$
- **NPCs / Enemies:**
  $$\text{actTime}_{\text{NPC}} = \text{baseActTime} \times \max\left(0.1,\; \frac{\text{PC.Speed}}{\text{NPC.Speed}}\right)$$

### Proportional Speed Frequency Table

| NPC Speed (vs PC Speed 100) | Speed Ratio ($\frac{\text{PC.Speed}}{\text{NPC.Speed}}$) | $\text{actTime}_{\text{NPC}}$ | NPC Actions per 1 PC Action | Tactical Implication |
| :---: | :---: | :---: | :---: | :--- |
| **Speed 25** | $4.00$ | $1.040\text{s}$ | **0.25** | Enemy acts once every 4 player turns. |
| **Speed 50** | $2.00$ | $0.520\text{s}$ | **0.50** | Enemy acts once every 2 player turns. |
| **Speed 100** | $1.00$ | $0.260\text{s}$ | **1.00** | 1:1 synchronized lockstep turns. |
| **Speed 150** | $0.67$ | $0.173\text{s}$ | **1.50** | Enemy acts 3 times per 2 player turns. |
| **Speed 200** | $0.50$ | $0.130\text{s}$ | **2.00** | Enemy acts twice per 1 player turn. |
| **Speed 300** | $0.33$ | $0.087\text{s}$ | **3.00** | Enemy acts 3 times per 1 player turn. |
| **Speed $\ge$ 1,000** | $\le 0.10$ | $0.026\text{s}$ | **10.00** (Engine Cap) | Capped at 10 NPC actions per 1 player turn via $\max(0.1, \dots)$. |

---

## 4. The Autopause State Machine

In `AM_Adv.cs` (Adventure Mode), the engine monitors player goal state:

```csharp
public override bool ShouldPauseGame
{
    get
    {
        if (EClass.core.config.game.autopause)
        {
            return EClass.pc.HasNoGoal;
        }
        return false;
    }
}
```

And in `Scene.cs`:
```csharp
paused = EMono.ui.IsPauseGame || actionMode.ShouldPauseGame || Game.IsWaiting;
```

When `paused == true`, `GameUpdater.FixedUpdate()` returns early before invoking `CharaUpdater`.

- **Player Idle (`HasNoGoal == true`):** Time freezes completely. NPCs cannot take steps, cast spells, or strike.
- **Player Acts (`HasNoGoal == false`):** Time unfreezes immediately. The simulation advances until the goal completes, then re-engages autopause.

---

## 5. Step-by-Step Chronology of a Single Step

```
   T = 0 ms               T = 130 ms                    T = 260 ms
      |                       |                             |
[Player Inputs Step]          |                      [Action Window Ends]
[Logical Move to (11,10)]     |                      - Sprite reaches (11,10)
[Sprite Animation Starts]     |                      - PC HasNoGoal becomes true
      |                       |                      - Autopause re-engages
      |               [Wolf Acts #1]                 [Wolf Acts #2]
      |               (Bites/Moves)                  (Bites/Moves)
      |                       |                      [Goblin Acts #1]
      |                       |                      (Takes a step)
      |                       |                      [Turtle accumulates 260/520 ms]
      |                       |                      (Does NOT act yet)
```

### Chronological Stages:

1. **Input Registration ($T = 0\text{ ms}$):**
   - Player taps movement key (`D` / Right Arrow).
   - `AM_Adv.AxisMove()` calculates destination $(X+1, Z)$.
   - Invokes `EClass.pc.SetAIImmediate(new GoalManualMove())`.
2. **Frame-Zero State Mutation ($T = 0\text{ ms}$):**
   - Turn counter increments (`player.stats.turns++`).
   - `_map.MoveCard(newPoint, this)` **instantly mutates logical grid position** to target tile.
   - Floor items trigger auto-pickup checks.
   - `CharaRenderer` begins interpolating visual sprite position toward the target tile over $260\text{ ms}$.
   - Single tap sets `willEnd = true` and yields `Success()`.
3. **Simultaneous NPC Simulation ($T = 0\text{ ms} \to 260\text{ ms}$):**
   - At $T = 130\text{ ms}$, Dire Wolf ($200$ speed) trips `roundTimer > 130ms` and executes **Action #1**.
   - At $T = 260\text{ ms}$, Goblin ($100$ speed) trips `roundTimer > 260ms` and executes **Action #1**.
   - At $T = 260\text{ ms}$, Dire Wolf trips its timer a second time and executes **Action #2**.
   - Rock Turtle ($50$ speed) accumulates $260 / 520\text{ ms}$ and does not act yet.
4. **Settling & Autopause ($T = 260\text{ ms}$):**
   - Player sprite reaches destination.
   - `pc.HasNoGoal` evaluates to `true`.
   - `scene.paused = true` halts `CharaUpdater`. Time freezes, awaiting next command.

---

## 6. Continuous Movement & Turbo Mode

When the player holds down a directional key instead of tapping:

1. **No Autopause Delay:** `GoalManualMove` remains active across consecutive tiles. `pc.HasNoGoal` never becomes true, skipping autopause entirely at the $260\text{ ms}$ boundary.
2. **Turbo Acceleration:**
   - Holding movement for $> 0.45\text{ seconds}$ (or holding `Shift` / enabling autorun) calls `SetTurbo()`.
   - Turbo factor defaults to **$2.2\times$** (`EClass.setting.defaultTurbo`).
3. **Accelerated Turn Pace:**
   $$\text{Turn Pace} = \frac{0.26\text{s}}{2.2} \approx \mathbf{0.118\text{ seconds}} \ (118\text{ ms})$$
   Movement and NPC turns cycle every $0.118\text{s}$, providing fluid real-time responsiveness while strictly preserving exact mathematical turn ratios.

---

## 7. Action Turn Cost Classification

Actions in Elin are classified into three distinct categories based on turn consumption:

| Action Category | Turn Cost (`stats.turns`) | World Time Advanced | NPC Opportunities to Act | Examples |
| :--- | :---: | :---: | :---: | :--- |
| **Instant / Free UI Actions** | **0 turns** | $0\text{ ms}$ | **0 actions** | Dropping items from inventory UI, checking character sheet, managing equipment/spells, stashing held item into bag (`PickHeld`). |
| **Standard Tactical Actions** | **1 turn** | $260\text{ ms}$ | Proportional to NPC speed ratio | Moving 1 tile, melee attack, firing ranged weapon, manual ground item pickup (`actPickOne` / `actPickAll`), dropping a held item into the world (`actDrop`), casting a spell. |
| **Multi-Turn Activities** | **Varies ($N$ turns)** | $N \times 260\text{ ms}$ | $N \times \text{Speed Ratio}$ | Chopping trees, mining ore, digging trenches, reading spellbooks, sleeping, performing music. |

---

## 8. Key Source File Reference Map

| File | Primary Architecture Responsibilities |
| :--- | :--- |
| `GameUpdater.cs` | Runs `CharaUpdater.FixedUpdate()`, maintains the accumulator loop and `gameDelta`. |
| `Chara.cs` | Calculates `actTime` based on speed ratio (`PC.Speed / Speed`), handles `_Move()` and `Tick()`. |
| `AM_Adv.cs` | Manages player input, `AxisMove()`, `SetTurbo()`, and `ShouldPauseGame` (autopause). |
| `GoalManualMove.cs` | Coroutine driving directional movement and multi-step grid pathing. |
| `Player.cs` | Manages `EndTurn()`, `baseActTime`, and `GoalEndTurn`. |
| `GameSetting.cs` | Configures engine defaults (`defaultActPace: 0.26`, `defaultTurbo: 2.2`, `autopause: true`). |
