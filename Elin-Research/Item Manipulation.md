# Elin Item Manipulation (Pick, Drop & Inventory) System Breakdown

Reference notes decompiled from Elin source code (`Chara.cs`, `ActPlan.cs`, `ActPick.cs`, `InvOwner.cs`, `GameUpdater.cs`, `Player.cs`, `Map.cs`, `Thing.cs`) located in `/home/amia/Dissect/elin/src/Elin/`.

For related systems, see:
- [Turn & Time Progression Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Turn%20&%20Time.md) — The accumulator model, speed ratios, and autopause engine.
- [Attributes, Derived Stats & Skills Breakdown](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Skills%20&%20Attributes.md) — Weight limits, encumbrance penalties, and carrying capacity formulas.

---

## 1. Executive Summary & Action Turn Cost Catalog

In Elin, item manipulation actions differ dramatically in turn costs depending on whether they are performed through the inventory graphical user interface (GUI) or through direct in-world spatial interactions.

| Manipulation Action | Trigger / Execution Method | Turn Cost (`stats.turns`) | World Time Advanced | Code Path & Pipeline | Tactical Impact |
| :--- | :--- | :---: | :---: | :--- | :--- |
| **Drop from Inventory UI** | Right-click context "Drop", Alt+Click, Drag to ground | **0 turns (Free)** | $0\text{ ms}$ | `InvOwner.cs` $\to$ `Chara.DropThing` | Instantaneous. Can drop infinite items mid-combat without enemies acting. |
| **Drop Held Item in World** | Default world click with held item (`actDrop`) | **1 turn** | $260\text{ ms}$ | `ActPlan.cs` $\to$ `DynamicAct("actDrop")` | Triggers `EndTurn()`; enemies act based on speed ratio. |
| **Auto-Pickup (Walking)** | Walking onto tile with roaming items | **0 extra turns** | Handled by move | `Chara.cs` $\to$ `_Move()` $\to$ `Pick()` | Absorbs ground items during the move step; costs no additional turns. |
| **Manual Pick Single** | Direct click on single ground item (`actPickOne`) | **1 turn** | $260\text{ ms}$ | `ActPlan.cs` $\to$ `DynamicAct("actPickOne")` | Triggers `EndTurn()`; enemies act. |
| **Manual Pick All (Batch)** | Action prompt on multi-item tile or `ActPick` skill | **1 turn total** | $260\text{ ms}$ | `ActPlan.cs` $\to$ `DynamicAct("actPickAll")` | Picks **all** items on tile in a single loop; consumes only 1 turn total. |
| **Stash Held Item into Bag** | Action prompt on self tile with held item (`PickHeld`)| **0 turns (Free)** | $0\text{ ms}$ | `ActPlan.cs` $\to$ `Chara.PickHeld` | Returns `false`; does not end turn. |
| **Harvest / Smooth Pick** | Completing tree felling, mining, or harvesting | **0 extra turns** | Handled by harvest | `Map.TrySmoothPick` $\to$ `Chara.PickOrDrop` | Dropped harvest yields automatically funnel into inventory or floor. |

---

## 2. Dropping Items Deep Dive

### A. Dropping via Inventory UI (`InvOwner.cs` / `Chara.DropThing`)
- **Triggers:**
  - Alt-clicking an inventory item: `InvOwner.OnAltClick()`
  - Dragging an item outside inventory UI bounds: `InvOwner.Grab()`
  - Right-click context menu $\to$ "Drop": `InvOwner` interaction list
- **Underlying Logic in `Chara.DropThing(Thing t, int num = -1)`:**
  ```csharp
  if (t.c_isImportant) { Msg.Say("markedImportant"); return; }
  if (!t.trait.CanBeDropped) { Msg.Say("cantDrop", t); return; }
  if (t.trait is TraitAbility) { SE.Trash(); t.Destroy(); return; }
  Msg.Say("dropItem", t.Name);
  t.ignoreAutoPick = true; // Prevents immediately picking it back up
  PlaySound("drop");
  EClass._zone.AddCard(t, pos);
  if (t.trait.CanOnlyCarry) { t.Install(); }
  ```
- **Turn Analysis:**
  `DropThing()` directly places the card into the map zone at the character's coordinate. It does **not** invoke `EndTurn()`, does not modify `actTime`, and sets no AI goal. Dropping items from inventory is a **free, instantaneous action**. A player can drop hundreds of heavy boulders or equipment pieces in the heat of combat without granting enemies a single frame of action.

---

### B. Dropping a Held Item via World Action (`actDrop` in `ActPlan.cs`)
- When the player is holding an item (`EClass.pc.held != null`) and clicks the ground:
  ```csharp
  if (input == ActInput.AllAction && EClass.pc.held != null && !EClass.pc.held.trait.CanOnlyCarry)
  {
      TrySetAct("actDrop", () =>
      {
          EClass.pc.DropThing(EClass.pc.held.Thing);
          return true; // Triggers turn end
      });
  }
  ```
- **Turn Analysis:**
  Because `actDrop` is wrapped in `DynamicAct` (which inherits `Act.WillEndTurn => true`) and returns `true`, the game loop calls `EClass.player.EndTurn()`, consuming **1 full tactical turn** ($260\text{ ms}$).

---

## 3. Picking Up Items Deep Dive

### A. Auto-Pickup During Movement (`Chara._Move`)
Executed inside `Chara._Move(Point newPoint, MoveType type = MoveType.Walk)` immediately following the coordinate mutation:

```csharp
if (IsPC)
{
    PlaySound("Footstep/Extra/pcfootstep");
    if (pos.HasThing)
    {
        foreach (Card item2 in pos.ListCards())
        {
            if (!item2.isThing || item2.placeState != PlaceState.roaming || item2.ignoreAutoPick)
                continue;

            // Advanced filter checks (userFilter, category flags, decay filters)
            ...
            Pick(item2.Thing);
        }
    }
}
```

- **Turn Analysis:**
  Auto-pickup is executed as an immediate side effect of entering a tile. The character spends turns exclusively on the movement step itself. Auto-picking any number of valid floor items costs **0 additional turns**.

---

### B. Manual World Pickup (`ActPlan.cs` & `ActPick.cs`)
When targeting a tile containing roaming items (e.g., adjacent or blocked tiles):

1. **Single Item (`actPickOne` in `ActPlan.cs`):**
   ```csharp
   TrySetAct("actPickOne", () =>
   {
       EClass.pc.Pick(_t);
       return true;
   }, listPick[0], CursorSystem.Hand, 1, isHostileAct: false, localAct: false);
   ```
   Returns `true` $\to$ calls `EClass.player.EndTurn()` $\to$ **Consumes 1 turn**.

2. **Multiple Items on Tile (`actPickAll` in `ActPlan.cs` / `ActPick.cs`):**
   ```csharp
   TrySetAct("actPickAll", () =>
   {
       foreach (Card item2 in _cards)
       {
           if (item2.isThing && item2.placeState == PlaceState.roaming)
           {
               EClass.pc.Pick(item2.Thing);
           }
       }
       return true;
   }, null, CursorSystem.Hand, 1, isHostileAct: false, localAct: false);
   ```
   > [!IMPORTANT]
   > **Batch Collection Efficiency:**
   > Picking up 10 items from a single tile through `actPickAll` or the `ActPick` ability collects all eligible items in a single loop and returns `true` once. It ends the player's turn **only once** (1 turn total, not 10 turns).

---

### C. Stashing Held Items (`PickHeld` in `ActPlan.cs`)
When standing on the same tile and holding an item (`cc.held != null`):
```csharp
TrySetAct("actPick", () =>
{
    _ = cc.held;
    cc.PickHeld(msg: true);
    ActionMode.AdvOrRegion.updatePlans = true;
    return false; // Does NOT end turn
}, cc.held, CursorSystem.Inventory, 1, isHostileAct: false, localAct: false);
```
- **Turn Analysis:**
  Returning `false` signals to the engine that the action was local and non-terminating. Stashing a held item directly into your bag costs **0 turns**.

---

## 4. Tactical Combat Implications & Speed Scaling

When an action ends the player's turn (`EClass.player.EndTurn()`):

1. **PC EndTurn Execution (`Player.cs`):**
   ```csharp
   public void EndTurn(bool consume = true)
   {
       if (!EClass.pc.isDead)
       {
           if (consume) EInput.Consume();
           EClass.pc.SetAI(new GoalEndTurn());
           EClass.player.baseActTime = EClass.setting.defaultActPace;
       }
   }
   ```
2. **Relative NPC Action Opportunity:**
   During the 1 turn spent manually picking up an item or dropping a held item into the world, NPCs accumulate time based on the ratio of their speed to yours:
   $$\text{actTime}_{\text{NPC}} = \text{baseActTime} \times \max\left(0.1,\; \frac{\text{PC.Speed}}{\text{NPC.Speed}}\right)$$

### Action Windows Comparison Table

| Player Action Performed | Turn Cost | World Time Advanced | Enemy Opportunity (Speed 100) | Enemy Opportunity (Speed 200) | Recommended Combat Strategy |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Drop Gear via Inventory UI** | **0 turns** | $0\text{ ms}$ | **0 actions** | **0 actions** | Drop heavy cursed items or overburdening loot freely during combat. |
| **Walk over floor loot** | **1 turn (step)** | $260\text{ ms}$ | 1 action | 2 actions | Combine tactical repositioning with looting. |
| **Manual World Pick (`actPickOne`)** | **1 turn** | $260\text{ ms}$ | 1 action | 2 actions | Avoid picking up ground items adjacent to dangerous melee threats. |
| **Manual Batch Pick (`actPickAll`)**| **1 turn** | $260\text{ ms}$ | 1 action | 2 actions | Far superior to individual picking when multiple items are stacked on a tile. |
| **Drop Held Item (`actDrop`)** | **1 turn** | $260\text{ ms}$ | 1 action | 2 actions | Prefer opening inventory and dropping via UI to save the 1 turn cost. |
