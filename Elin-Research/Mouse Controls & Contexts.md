# Elin Mouse Interaction & Contextual Input Controls Breakdown

Reference notes decompiled from Elin assembly source code (`ActionMode.cs`, `AM_Adv.cs`, `ActPlan.cs`, `BaseTileSelector.cs`, `InvOwner.cs`, `ButtonGrid.cs`, `ButtonAbility.cs`, `ButtonHotItem.cs`, `WidgetHotbar.cs`, `DragItemCard.cs`, `UI.cs`, `CoreConfig.cs`, `Scene.cs`, `BaseGameScreen.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Item Manipulation Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Item%20Manipulation.md) — Free inventory UI actions vs in-world turn costs, drag-and-drop, and batch pickup.
- [Turn & Time Progression Breakdown](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Turn%20&%20Time.md) — The hybrid accumulator loop, turn consumption, autopause, and action timing.

---

## 1. Executive Summary & Master Mouse Control Matrix

In **Elin**, mouse interaction is heavily polymorphic. Input resolution branches through three distinct layers:
1. **Hardware / State Layer (`EInput` & `ButtonState`)**: Tracks instantaneous clicks (`down`, `clicked`), continuous presses (`pressing`, `pressedLong`), and spatial deltas (`draggedOverMargin`, `dragging2`, `wheel`).
2. **Context Dispatcher (`ActionMode` & active sub-modes)**: Determines whether input is routed to GUI elements, spatial map tiles, build placement grids, or camera navigation.
3. **Execution Pipeline (`ActPlan`, `InvOwner`, `BaseTileSelector`)**: Resolves the specific game action (melee, ranged, speak, harvest, transfer, drag-drop, rotate, or altitude change).

The following master table maps out how **Left Click**, **Right Click**, and **Middle Click** operate across every distinct gameplay context in Elin.

### Master Contextual Mouse Action Table

| Context / Domain | Left Click (`EInput.leftMouse`) | Right Click (`EInput.rightMouse`) | Middle Click (`EInput.middleMouse`) | Modifiers & Drag Gestures | Core Engine Classes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Adventure Mode: Ground & Tiles (`AM_Adv`)** | **Contextual Tile Act / Move:**<br>• If act available: executes act.<br>• If no act: pathfinds and walks to tile (`PressedActionMove`).<br>• Hold: continuous walking. | **Held Item / Tool Act (`planRight`):**<br>• Uses active hotbar/held tool (axe chops, pickaxe mines, etc.).<br>• If empty hands: lifts object into hands (`actHold`) or bare-hand harvests (`TaskHarvest`).<br>• Hold: repeated action (`isRepeated`). | **Mode Utility / Rotate:**<br>• If holding build recipe: rotates piece (`recipe.Rotate()`).<br>• Otherwise: executes configured `config.input.middleClick`.<br>• Hold: executes `middlePressLong`. | **Middle + Scroll Wheel:**<br>• Changes build altitude (`ModAltitude`) or cycles overlapping targets (`CycleTarget`).<br>**Middle Drag:** Camera pan. | `AM_Adv.cs`<br>`ActPlan.cs`<br>`HotItem.cs` |
| **Adventure Mode: NPCs & Entities** | **Primary Entity Interaction:**<br>• Hostile / Dummy: Melee attack (`ACT.Melee`).<br>• Neutral / Ally: Dialog talk (`ACT.Chat`).<br>• Sleeping target (Succubus feat): Succubus act (`AI_Fuck`). | **Tool / Combat Execution:**<br>• Executes held weapon/wand/tool.<br>• If hostile & `autoCombat.enable`: triggers autonomous tactical combat (`GoalAutoCombat`). | **Configured Function / Inspect:**<br>• Triggers configured `middleClick` game function.<br>• If mapped to `AllAction`: opens multi-action menu (Kick, Cuddle, Inspect, Restrain). | **Shift + Left Click:**<br>• Gives held item as gift (`actGive` / `actMilk`).<br>• Banishes party summons (`ActBanishSummon`). | `ActPlan.cs`<br>`Chara.cs`<br>`GoalAutoCombat.cs` |
| **Adventure Mode: Self Tile (`pos == pc.pos`)** | **Self Maintenance / Wait:**<br>• If holding item: stashes to inventory (`actPick`, 0 turns).<br>• If restrained: escapes restraint (`ActUnrestrain`).<br>• If empty hands & idle: Waits 1 turn (`ACT.Wait`). | **Tool Self-Target:**<br>• Uses held tool or consumable on self (e.g. read scroll, drink potion, apply ointment). | **Configured Function:**<br>• Executes assigned `middleClick` function (e.g. Show Inventory, Show Character sheet). | **Shift + Left Click:**<br>• If holding item and standing on container: drops into container. | `AM_Adv.cs`<br>`ActPlan.cs`<br>`Chara.cs` |
| **Targeting Mode (`AM_ADV_Target`)** | **Confirm Action:**<br>• Fires ranged weapon, throws item, or casts spell at targeted tile/entity. | **Cancel Mode:**<br>• Immediately deactivates target mode (`Deactivate()`) and restores exploration mode. | **Target Cycling:**<br>• Cycles between visible enemy targets across the field. | **Scroll Wheel:** Cycles targeted cards. | `AM_ADV_Target.cs`<br>`Act.cs` |
| **Build & Placement Mode (`AM_Build`)** | **Place / Confirm Build:**<br>• Single select: Validates tile (`_HitTest`) and constructs block/furniture.<br>• Area select: 1st click sets start; 2nd click/drag confirms rectangular build box. | **Cancel / Backstep:**<br>• If area box active: resets start selection (`OnSelectEnd(cancel: true)`).<br>• If idle: exits build mode if `rightClickExitBuildMode` enabled. | **Rotate Item (`b_middleClick`):**<br>• Rotates active blueprint/block clockwise (`OnRotate`).<br>• Long Press: Executes `b_middlePressLong`. | **Right Click or Shift during Rotate:**<br>• Rotates counter-clockwise (`_dir--`).<br>**Middle + Wheel:** Modifies placement altitude. | `AM_Build.cs`<br>`BaseTileSelector.cs`<br>`Recipe.cs` |
| **Inspect & Move Installed (`AM_Inspect`)** | **Select / Place Furniture:**<br>• 1st click on installed object: picks up into placement mold.<br>• 2nd click: installs object at new coordinates. | **Cancel / Deselect:**<br>• Deselects current object mold or exits inspect mode. | **Rotate Target:**<br>• Rotates selected furniture piece prior to re-installation. | **Middle Drag:** Moves viewport camera freely without moving player. | `AM_Inspect.cs`<br>`AM_MoveInstalled.cs` |
| **Tile Selection Modes (`AM_Select`, `AM_Deconstruct`, `AM_Dig`, etc.)** | **Designate Work Area:**<br>• Click and drag defines designation box for mining, digging, or harvesting.<br>• On release in `AM_Select`: opens Context Menu if multi-target. | **Abort Designation:**<br>• Cancels current bounding box or exits the designation mode. | **Configured Build Function:**<br>• Triggers assigned `b_middleClick` action. | **Shift + Left Drag:** Additive multi-tile selection without resetting previous box. | `AM_Select.cs`<br>`AM_Deconstruct.cs`<br>`BaseTileSelector.cs` |
| **Inventory GUI: Item Slots (`InvOwner`, `ButtonGrid`)** | **Select / Drag / Buy:**<br>• In player bag: Begins drag-and-drop (`StartDrag`).<br>• In shop/trader: Buys 1 unit or initiates purchase transaction.<br>• Double-click (< 0.35s): Equips/holds item into hands (`TryHold`). | **Quick Auto-Use:**<br>• Runs highest-priority interaction (`AutoUse`: eat, drink, read, equip, open).<br>• In shop: quick-transfers/buys immediately to player bag.<br>• On empty window background: closes window. | **Full Context Menu:**<br>• Single Click: Opens item context menu with all verbs (`ShowContextMenu`).<br>• Long Press: Equips/holds item into hands (`TryHold`). | **Shift + Click:** Instant container transfer.<br>**Ctrl + Click:** Opens stack split menu.<br>**Alt + Click:** Drops item to floor (0 turns).<br>**Right Drag:** Sweeping transfer over slots. | `InvOwner.cs`<br>`ButtonGrid.cs`<br>`LayerInventory.cs` |
| **Active Item Drag (`DragItemCard`, `UI.cs`)** | **Drop Whole Stack:**<br>• Releasing over slot: transfers full stack.<br>• Releasing outside GUI: drops stack onto floor at player's feet. | **Split 1 Unit (`OnDragSpecial`):**<br>• Clicking Right Click while holding Left Drag drops exactly **1 unit** from dragged stack into hovered slot. | **Ignored / Suppressed:**<br>• Middle click has no effect while drag is active. | **Right Click without Left Drag (or Esc):**<br>• Cancels drag and returns stack to origin slot (`EndDrag(canceled: true)`). | `DragItemCard.cs`<br>`UI.cs`<br>`ActionMode.cs` |
| **Hotbar Slots (`WidgetHotbar`, `ButtonHotItem`)** | **Activate / Equip:**<br>• Slotted item: Activates skill, equips tool to hands, or casts spell.<br>• Empty slot: Opens hotbar assignment dialog. | **Slot Context Menu:**<br>• Selects hot item or opens slot configuration menu (rebind, clear, toggle visible). | **Widget Configuration:**<br>• Middle-clicking hotbar frame opens HUD widget settings (`TryShowWidgetMenu`). | **Shift + Left Click on Slot:** Clears or swaps hotbar assignment. | `WidgetHotbar.cs`<br>`ButtonHotItem.cs`<br>`HotItem.cs` |
| **Abilities & Spells Window (`LayerAbility`, `ButtonAbility`)** | **Select / Assign:**<br>• Click selects spell/ability.<br>• Dragging assigns to hotbar slot.<br>• Double-click (< 0.35s): Equips ability into hands. | **Quick Cast / Equip:**<br>• If self-castable: instantly casts ability.<br>• Otherwise: equips ability as active hand action (`HoldAbility`).<br>• If ability is floating on cursor: clears cursor. | **Toggle Favorite:**<br>• Single Click: Toggles favorite star status (`ToggleFav()`).<br>• Long Press: Equips ability into hands (`HoldAbility()`). | **Right Click:** Dismisses ability picked up on cursor (`ClearHotElement`). | `ButtonAbility.cs`<br>`LayerAbility.cs`<br>`ActionMode.cs` |
| **General UI Widgets & Dialogs (`Widget`, `UIButton`)** | **Primary Activation:**<br>• Triggers button callback, moves slider, or activates toggle. | **Close / Dismiss:**<br>• If `RightClickToClose` is enabled on widget: closes widget.<br>• Closes dropdowns and context menus. | **Widget Customization:**<br>• Opens Widget Menu (`ShowContextMenu`) to lock position, resize, or alter theme. | **Right Click on UI Background:** Closes top non-pinned floating window. | `ActionMode.cs`<br>`Widget.cs`<br>`UIContextMenu.cs` |
| **Viewport & Camera Navigation** | **Cursor Focus / Target Select:**<br>• Updates `Scene.HitPoint` and refreshes mouseover tooltip entity. | **Camera Pan (Conditional):**<br>• If `game.rightScroll` enabled: Right-drag pans camera view across the map. | **Camera Pan (Default):**<br>• Middle Mouse Drag pans camera across map (`EInput.buttonScroll = middleMouse`). | **Scroll Wheel:** Zoom in/out (`ModTargetZoomIndex`).<br>**Shift + Scroll Wheel:** Building height adjust. | `BaseGameScreen.cs`<br>`ActionMode.cs`<br>`CoreConfig.cs` |
| **World Map / Overworld (`AM_Region`, `AM_EloMap`)** | **Overworld Movement / Entry:**<br>• Adjacent tile: travels 1 overworld hex.<br>• Distant tile: automated marching.<br>• Current location tile: Enters local zone (`actNewZone`). | **Inspect Tile / Cancel:**<br>• Cancels active automated march or inspects overworld node. | **Camera Pan:**<br>• Panning overworld map view across regional nodes. | **Middle + Wheel:** Zooms overworld map between regional and global scales. | `AM_Region.cs`<br>`AM_EloMap.cs`<br>`ActPlan.cs` |
| **Hoard & Mini-Games (`LayerHoard`)** | **Physics Interaction:**<br>• Grabs, drags, and flings physics figurines. | **Exit Mini-Game:**<br>• Exits hoard / mini-game view. | **Reset Simulation:**<br>• Instantly resets hoard actor positions and physics simulation state (`Reset()`). | — | `LayerHoard.cs`<br>`AM_Bird.cs` |

---

## 2. Global Input Architecture & Event Dispatch Pipeline

Elin routes all mouse hardware events through a unified engine pipeline before any gameplay code receives click notifications:

- **1. Hardware Polling & State Tracking (`EInput.Update`):**
  - Raw Unity mouse events (`Input.GetMouseButtonDown`, `Input.GetMouseButton`, mouse coordinates) are evaluated every frame into high-level `ButtonState` instances (`leftMouse`, `rightMouse`, `middleMouse`).
  - Tracks specific button interaction phases: `down` (first frame down), `clicked` (tapped and released within $\le 0.35\text{ s}$), `pressing` (held down), `pressedLong` (held $> 0.35\text{ s}$), and `dragging` / `dragging2` (sweeping motion across UI or world).
- **2. UI Interception Gate (`EClass.ui.isPointerOverUI`):**
  - **Pointer Over UI (`true`):** Map world spatial input is blocked. Clicks are intercepted by Unity's `GraphicRaycaster` / `EventSystem` and dispatched to focused UI widgets:
    - `ButtonGrid`: Inventory item slots, container grids, and equipment slots.
    - `ButtonHotItem`: Hotbar shortcuts and toolbelt slots.
    - `ButtonAbility`: Spellbooks, special abilities, and feat action triggers.
    - `Widget`: Window headers, movable HUD frames, and widget customization menus.
  - **Pointer Over World (`false`):** Unconsumed mouse events pass to the active map mode via `ActionMode.UpdateInput()`.
- **3. Spatial World Routing (`ActionMode.UpdateInput()`):**
  - **Adventure Mode (`AM_Adv`):** Evaluates targeted world tiles using dual-plan resolution:
    - *Left Click (`planLeft`):* Locomotion, NPC dialogue, melee combat, harvesting, and ground item pickup.
    - *Right Click (`planRight`):* Hand tool execution, spellcasting, ranged combat, auto-combat, and lifting items.
    - *Middle Click (`buttonScroll` / game functions):* Camera panning, item/recipe rotation, or assigned quick game functions.
  - **Combat Target Mode (`AM_ADV_Target`):** Left click confirms fire/target spellcasting; Right click cancels target mode.
  - **Construction Mode (`AM_Build`):** Managed by `BaseTileSelector` for tile/blueprint placement, orientation rotation, and altitude adjustments.
  - **Multi-Entity Selection Mode (`AM_Select`):** Left-drag defines an area bounding box to select multiple terrain objects or cards for batch operations; Right click terminates selection.

### 2.1 The `ButtonState` Input Engine (`EInput.cs`)

Mouse buttons in Elin are wrapped in `ButtonState` tracking structures with distinct timing phases:
- `down`: True strictly on the initial frame the button is depressed (`Input.GetMouseButtonDown`).
- `clicked`: True when released within click duration threshold ($\le 0.35\text{ s}$).
- `pressing`: True continuously as long as the button is held down (`Input.GetMouseButton`).
- `pressedLong`: True once held continuously for longer than `clickDuration` ($> 0.35\text{ s}$).
- `dragging`: True when moving while pressing down past mouse margin.
- `dragging2`: True during sweeping motions across UI slots (`!GetMouseButtonDown && GetMouseButton`).

### 2.2 The `buttonScroll` Dynamic Assignment

Camera panning is governed by a user setting toggle in `CoreConfig.cs:917`:

```csharp
// CoreConfig.cs
EInput.rightScroll = game.rightScroll;
EInput.buttonScroll = (game.rightScroll ? EInput.rightMouse : EInput.middleMouse);
```

- **Default Setting (`game.rightScroll == false`):**
  - **Middle Mouse Drag** drags/scrolls the camera view.
  - **Right Click** is dedicated entirely to tools, abilities, and context cancellation.
- **Inverted Setting (`game.rightScroll == true`):**
  - **Right Mouse Drag** drags/scrolls the camera view.
  - **Right Mouse Click** checks `(EInput.rightScroll && EInput.rightMouse.clicked)` instead of `down` so that quick clicks still trigger actions without preventing dragging.

---

## 3. Adventure Mode (`AM_Adv`) & The Dual-Plan Pipeline

When exploring zones, mouse interaction on map tiles is governed by `AM_Adv.cs` and resolved by two parallel instances of `ActPlan`: `planLeft` and `planRight`.

### 3.1 Left Click Resolution Pipeline (`planLeft`)

In `AM_Adv.SetPressedAction(EInput.leftMouse)`, Elin evaluates the clicked coordinate in order of priority:

1. **Active Map Interaction (`planLeft.HasAct`):**
   - **Hostile Entities:** If an enemy or practice dummy is on the tile and visible, generates `ACT.Melee` ($1\text{ turn}$).
   - **Neutral / Friendly NPCs:** If adjacent ($\le 2$ tiles), generates `ACT.Chat` ($0\text{ turns}$). If player has the Succubus feat ($1216$) and target is asleep, generates `AI_Fuck`.
   - **Installed Objects:** Triggers toggle or primary act (`trait.TrySetToggleAct` or `trait.TrySetAct`, e.g., open/close door, sleep in bed, operate loom/forge).
   - **Roaming Ground Items:** If loose items lie on the tile, generates `actPickOne` or batch `actPickAll` ($1\text{ turn total}$).
   - **Self Tile (`pos == pc.pos`):**
     - If holding an item in hands: Stashes into inventory (`actPick`, $0\text{ turns}$).
     - If restrained: Attempts escape (`ActUnrestrain`, $1\text{ turn}$).
     - If idle and unhindered: Waits $1\text{ turn}$ (`ACT.Wait`).
   - **Zone Border:** If clicking outside border, exits map (`ExitBorder`).
2. **Fallback Spatial Movement (`!planLeft.HasAct`):**
   - If no actionable object or enemy exists on the tile, calls `PressedActionMove(pos)`.
   - Routes player through A* pathfinding towards the target coordinate (`AI_Goto`).
   - Holding down Left Click continues continuous pathfinding locomotion.

### 3.2 Right Click Resolution Pipeline (`planRight`)

In `AM_Adv.SetPressedAction(EInput.rightMouse)`, the right mouse button is bound to the player's active hand action (`EClass.player.currentHotItem`):

```csharp
// ActPlan.cs
HotItem hotItem = EClass.player.currentHotItem;
if (!hotItem.IsGameAction)
{
    TrySetAct(hotItem.Name, () => {
        hotItem.OnClick(hotItem.button, hotItem.hotbar);
        return false;
    }, null, -1);
}
else
{
    hotItem.TrySetAct(this);
}
```

1. **Active Tool / Ability Execution:**
   - If holding an axe: Chops tree / fells wood.
   - If holding a pickaxe: Mines wall / rock.
   - If holding a hoe: Tills soil.
   - If holding a ranged weapon / spell: Fires projectile or casts magic at target.
   - If holding furniture / seed: Installs furniture or plants seed.
2. **Auto-Combat Trigger (`GoalAutoCombat`):**
   - If `EClass.game.config.autoCombat.enable` is true and hovering over a hostile enemy (and held tool does not suppress auto-combat), right-click overrides normal actions and activates `GoalAutoCombat(targetChara)`.
   - The player character automatically maneuvers, selects weapons, and attacks until the target is dead or health drops below thresholds (`abortOnHalfHP`, `abortOnAllyDying`).
3. **Empty Hand Fallback (`HotItemNoItem._TrySetAct`):**
   - If hands are empty (`HotItemNoItem`):
     - **Lift Object (`actHold`):** Picks up liftable furniture, chest, or heavy item into hands (`pc.HoldCard(tg)`). If a mimic, reveals it with surprise.
     - **Forage / Bare-Hand Harvest (`TaskHarvest`):** Gathers weeds, herbs, or crops without tools.
4. **Continuous Right Press (`rightMouse.pressedLong`):**
   - If `EClass.pc.ai is TaskDesignation` and `isRepeated == true`, holding down Right Click executes repeated uninterrupted harvesting, digging, or mining until released.
5. **No Action Available:**
   - If right-clicking empty terrain with no valid hot item act: Plays `SE.Play("noAction")`.

### 3.3 Middle Click Resolution Hierarchy

In `AM_Adv._OnUpdateInput()`, Middle Click functions as follows:

1. **Held Building Recipe Manipulation:**
   ```csharp
   if (EInput.middleMouse.clicked)
   {
       if (HotItemHeld.CanRotate())
       {
           HotItemHeld.taskBuild.recipe.Rotate();
           SE.Rotate();
       }
       else
       {
           DoFunc(input.middleClick);
       }
   }
   ```
   - If holding a placeable building blueprint: Middle Click rotates the piece $90^\circ$ clockwise.
2. **Configurable Game Function (`input.middleClick`):**
   - If not rotating, dispatches the user-selected `GameFunc` configured in Settings:
     - `None` (default)
     - `ToggleZoom` (switches camera zoom scale)
     - `ShowInv` / `ShowChara` / `ShowAbility` / `ShowJournal` (toggles UI menus)
     - `ToggleBuild` (enters building mode)
     - `AllAction` (pops up multi-action context menu for the tile)
     - `ToggleNoRoof` / `ToggleLog`
     - `OpenAllyInv` / `Talk` / `EmptyHand` / `Fire` / `PropertySearch`
3. **Long Middle Press (`middlePressLong`):**
   - Dispatches user-selected `input.middlePressLong` game function.
4. **Middle Mouse Wheel (`EInput.wheel`):**
   - **Altitude Adjustment:** If `HotItemHeld.CanChangeHeightByWheel()` is true, holding Middle Mouse (or Shift) and scrolling adjusts placement altitude up or down (`ActionMode.Build.ModAltitude(wheel)`).
   - **Target Cycling:** If multiple overlapping cards exist on the hovered tile, holding Middle Mouse and scrolling cycles through them (`mouseTarget.CycleTarget(wheel)`).

---

## 4. Building, Inspect & Tile Selection Modes

Elin features dedicated action modes for settlement construction, furniture re-arrangement, and zone designations.

### 4.1 Construction Mode (`AM_Build`)

`AM_Build` relies on `BaseTileSelector.cs` to handle spatial grids and placement state transitions:

- **State Transitions & Flow:**
  - **Enter Mode (`AM_Build` Activated):** Initializes `BaseTileSelector` in the **Idle** state waiting for input (`start == null`).
  - **Single Tile Placement (`SelectType.Single`):**
    - *Transition:* Idle $\to$ Selecting Single on Left Click.
    - *Execution:* Validates placement via `_HitTest` and constructs block/furniture immediately (`TryProcessTiles`), then returns to Idle.
  - **Area / Volume Selection (`SelectType.Multiple`):**
    - *Transition:* Idle $\to$ Selecting Area on initial Left Click, anchoring origin coordinate (`start = hitPoint.Copy()`). Moving cursor projects dynamic preview volume.
    - *Execution:* Second Left Click (or drag release) builds the entire designated area, resetting `start = null` and returning to Idle.
    - *Cancellation:* Right Click while area is active cancels selection box (`mode.OnSelectEnd(cancel: true); start = null`) and returns to Idle without leaving build mode.
  - **Orientation Rotation:**
    - *Clockwise (+1):* Middle Click triggers `DoFunc(CoreConfig.GameFuncBuild.Rotate)` in standard state.
    - *Counter-Clockwise (-1):* Shift + Middle Click, or Right Click during placement preview.
  - **Exit Build Mode:**
    - Right Click while Idle (`start == null`) exits build mode if `config.input.rightClickExitBuildMode` is enabled.
    - Pressing Escape (`KeyCode 27`) unconditionally exits build mode.

- **Left Click:**
  - **Single Tile Mode:** Validates placement rules (`_HitTest`) and constructs block/furniture immediately.
  - **Multiple / Box Mode:** Initial click records origin (`start = hitPoint.Copy()`). Moving cursor displays dynamic preview grid. Second click or drag release builds the entire designated volume.
- **Right Click:**
  - **During Area Selection (`start != null`):** Clears the active selection box (`mode.OnSelectEnd(cancel: true); start = null;`) without leaving build mode.
  - **When Idle (`start == null`):** If `config.input.rightClickExitBuildMode` is enabled (or Esc is pressed), deactivates build mode and returns to adventure mode.
- **Middle Click (`b_middleClick`):**
  - Triggers `DoFunc(CoreConfig.GameFuncBuild.Rotate)`, rotating the held item or hovered block.
  - Direction rule in `Recipe.Rotate()` and `Cell.RotateAll()`:
    $$\Delta\text{dir} = \begin{cases} -1 & \text{if } \text{Shift is held or Right Mouse down} \\ +1 & \text{otherwise (Clockwise)} \end{cases}$$

### 4.2 Inspect & Move Installed Mode (`AM_Inspect` / `AM_MoveInstalled`)

Used to pick up and re-position installed home furnishings:
- **Left Click on Furniture:**
  - If no object is held: picks up the target card into a floating blueprint mold (`SetTarget(t)`).
  - If object has context choices (`trait.ShowContextOnPick`): displays interaction popup (`UIContextMenu`) offering options (Move, Change Direction, Interact).
  - If object is already held: places and anchors the furniture at target tile.
- **Right Click:**
  - Cancels active furniture mold or exits inspect mode.
- **Middle Click:**
  - Rotates held furniture mold before placement.

### 4.3 Multi-Entity Selection (`AM_Select`)

- **Left Click Drag:** Drags a marquee selection box over cards and terrain.
- **Left Click Release:** If multiple distinct entity groups are captured, pops up a `UIContextMenu` listing all valid batch operations (Harvest, Deconstruct, Move, Store), then deactivates.
- **Right Click:** Immediately terminates selection and deactivates mode.

---

## 5. Inventory GUI & Item Slot Interaction (`InvOwner` & `ButtonGrid`)

Elin’s inventory interface (`InvOwner.cs` and `ButtonGrid.cs`) features an intricate interaction scheme combining single clicks, long presses, drag gestures, and keyboard modifiers.

### 5.1 Click Resolution Architecture on Inventory Slots

When a mouse action is received by an item slot (`ButtonGrid`), click resolution branches according to the pressed mouse button, duration, and active keyboard modifiers:

- **Left Click Branch:**
  - **Alt Held Down (`OnAltClick`):** Instantly drops item from inventory onto the ground at player's feet as a free UI action (0 turns).
  - **Ctrl Held Down (`OnCtrlClick`):** Opens the stack-splitting slider popup (`ShowSplitMenu`).
  - **Shift Held Down (`OnShiftClick`):** Instantly transfers item stack to the opposite open container.
  - **Double Click (< 0.35 s):** Directly equips or holds item into hands (`TryHold`).
  - **Plain Click (Player Bag):** Initiates drag-and-drop item movement (`StartDrag` with `DragItemCard`).
  - **Plain Click (Shop / Trader):** Buys item unit or executes transaction dialogue (`Transaction.Process`).
- **Right Click Branch:**
  - **Single Click Tap (`AutoUse`):** Automatically executes highest-priority interaction verb (eat food, drink potion, equip weapon/armor, open container).
  - **Held Down (> 0.35 s, `OnRightPressed`):** Accelerating rapid continuous consumption (1x up to 50x repeat rate).
  - **Right Drag Gesture (`dragging2`):** Sweeps across multiple item slots, continuously transferring each hovered item into the open container.
  - **Empty Window Space:** Dismisses and closes the clicked floating inventory/container window (`LayerInventory.Close()`).
- **Middle Click Branch:**
  - **Single Click Tap:** Opens the complete item context menu (`ShowContextMenu`) displaying all available interaction verbs.
  - **Long Press (> 0.35 s):** Directly equips or holds the item into character hands (`TryHold`) without opening the context menu.

### 5.2 Left Click & Keyboard Modifiers

In `InvOwner.OnClick(ButtonGrid button)`:
1. **Plain Left Click (Player Inventory):**
   - Initiates Drag-and-Drop (`EClass.ui.StartDrag(new DragItemCard(button))`).
   - If double-clicked within $0.35\text{ s}$ (`doubleClickToHold` config): Holds item in character's hands (`TryHold`).
2. **Plain Left Click (Shop / Container / Ally Inventory):**
   - In shops: buys 1 unit or initiates transaction dialog (`new Transaction(button, 1).Process()`).
   - In ally bags: handles item exchange or gift negotiation.
3. **Shift + Left Click (`OnShiftClick`):**
   - Instantly routes item to destination container (`GetShitDestOwner`):
     - If viewing player bag + chest: transfers item into chest.
     - If viewing chest: transfers item into player inventory.
     - Automatically stacks into existing stacks if available (`container.things.TryStack(thing)`).
4. **Ctrl + Left Click (`OnCtrlClick`):**
   - Opens the stack splitting slider popup (`ShowSplitMenu`). Releasing slider creates a new partial stack.
5. **Alt + Left Click (`OnAltClick`):**
   - Instantly drops item from inventory onto the ground at player's feet (`EClass.pc.DropThing(button.card.Thing)`).
   - Consumes **0 turns (Free UI action)**, allowing emergency weight shedding mid-combat.

### 5.3 Right Click: `AutoUse` & Sweeping Transfer

In `InvOwner.OnRightClick(ButtonGrid button)`:
1. **Priority Auto-Use (`AutoUse`):**
   - Queries all valid interactions for the item (`ListInteractions(button, context: false)`).
   - Reorders list based on player priority preferences (`IsPriorityAction`).
   - Automatically executes the top action:
     - Food $\to$ Eats food (`AI_Eat`).
     - Potion $\to$ Drinks potion (`AI_Drink`).
     - Scroll / Spellbook $\to$ Reads scroll (`AI_Read`).
     - Weapon / Armor $\to$ Equips into appropriate equipment slot.
     - Bag / Container $\to$ Opens container window.
     - Recipe $\to$ Learns crafting recipe.
2. **Accelerated Repeat Consumption (`OnRightPressed`):**
   - If Right Click is held down on a repeatable item (rations, potions, seeds), `clickTimer` accelerates consumption exponentially:
     $$\text{Consumption Pace Multiplier} = \begin{cases} 1\times & \text{for } t < 2\text{ s} \\ 2\times & \text{for } 2\text{ s} \le t < 4\text{ s} \\ 5\times & \text{for } 4\text{ s} \le t < 6\text{ s} \\ 50\times & \text{for } t \ge 6\text{ s} \end{cases}$$
3. **Sweeping Quick-Transfer (`dragging2`):**
   - In `ActionMode.cs:668`:
     ```csharp
     if ((EInput.isShiftDown && Input.GetMouseButton(0)) || 
         (EInput.rightMouse.dragging2 && !Input.GetMouseButtonDown(1) && Input.GetMouseButton(1)))
     {
         bool rightMouse = !Input.GetMouseButtonDown(1) && Input.GetMouseButton(1);
         componentOf4.invOwner.OnShiftClick(componentOf4, rightMouse);
     }
     ```
   - Holding down Right Click and dragging across inventory slots rapidly sweeps and transfers every hovered item into the active container!
4. **Window Dismissal:**
   - Right-clicking empty space on an inventory window closes that specific container layer (`LayerInventory.Close()`).

### 5.4 Middle Click: Full Context Menu & Hand Holding

In `ButtonGrid.cs`:
1. **Single Middle Click (`o.ShowContextMenu(this)`):**
   - Bypasses `AutoUse` and pops up a comprehensive `UIContextMenu` listing **every possible verb** for the item:
     - Use / Eat / Drink / Read / Equip
     - Throw / Give / Offer to Deity / Drop
     - Blend / Coat / Dip
     - Change Name / Lock / Mark Important / Set Favorite
     - Disassemble / Trash
2. **Long Middle Press (`pressedLongAction`):**
   - If `config.game.holdMiddleButtonToHold` is enabled: holds the item directly into character's hands (`TryHold`), closing open context menus.

---

## 6. Drag-and-Drop Interaction (`DragItemCard` & `UI.cs`)

When an inventory item or ability is actively dragged, mouse click mechanics change into a specialized state machine.

### The Drag-and-Drop Action Table

| Mouse Action | Context / Hover Target | Mechanics & Behavior | Code Method |
| :--- | :--- | :--- | :--- |
| **Left Click Release** | Over valid empty inventory slot | Places the entire dragged stack into the slot. | `DragItemCard.OnDrag` $\to$ `Container.AddThing` |
| **Left Click Release** | Over compatible stack | Merges and stacks items together (`CanStackTo`). | `things.TryStack` |
| **Left Click Release** | Outside all GUI windows (on map) | Drops the entire stack onto the floor at character's feet. | `InvOwner.Grab` $\to$ `Chara.DropThing` |
| **Left Click Release** | Over quick-tool / hotbar slot | Binds the item to that hotbar slot. | `InvOwnerHotbar.OnDrag` |
| **Right Click Press** (while Left Drag held) | Over valid slot (`OnDragSpecial`) | Splits and drops **exactly 1 item** from the dragged stack into the hovered slot! Repeated clicks drop 1 by 1. | `DragItemCard.OnDragSpecial()` |
| **Right Click Press** (alone or on cancel) | Anywhere | Aborts drag operation; returns items to original slot without changes. | `UI.EndDrag(canceled: true)` |
| **Middle Click** | Anywhere | Suppressed and ignored while drag is active. | `ActionMode.UpdateInput` |

---

## 7. Hotbar, Abilities & UI Widget Controls

### 7.1 Hotbar Slots (`WidgetHotbar` & `ButtonHotItem`)

- **Left Click:**
  - Slotted item: Activates the assigned action, casts the spell, or equips tool into hands (`item.OnClick`).
  - Empty slot: Prompts the player with the assignment interface (`OnClickEmptyItem`).
- **Right Click:**
  - Selects the item or opens the hotbar slot's context menu (`ShowContextMenu`), allowing unbinding, hiding, or setting auto-fire rules.
- **Middle Click on Widget Frame:**
  - In `ActionMode.cs:1287` (`TryShowWidgetMenu`): Opens widget configuration context menu to reposition, lock, or scale the hotbar widget.

### 7.2 Abilities & Spells Window (`ButtonAbility`)

- **Left Click:** Selects spell or drags to hotbar slot.
- **Right Click:**
  - If spell is self-targetable: casts immediately (`Use()`).
  - Otherwise: equips spell into hands (`HoldAbility()`).
  - If an ability element is currently picked up on cursor (`LayerAbility.hotElement`): Right Click clears/drops it (`ClearHotElement()`).
- **Middle Click:**
  - Single Click: Toggles Favorite Star (`ToggleFav()`), pinning it to the top of spell lists.
  - Long Press: Equips ability directly into hands (`HoldAbility()`).

### 7.3 General HUD Widgets (`Widget.cs`)

- **Left Click:** Normal widget interaction (toggle log tab, click compass, select hotkey).
- **Right Click:** Closes widget if `RightClickToClose` is enabled on the widget.
- **Middle Click:** Triggers `TryShowWidgetMenu()`, opening the global widget customization menu (lock position, change skin, anchor style, scale).

---

## 8. Viewport, Overworld & Specialized Mode Controls

### 8.1 Viewport Camera Manipulation (`BaseGameScreen.cs` & `Scene.cs`)

```csharp
// ActionMode.cs
if (EInput.buttonScroll != null && EInput.buttonScroll.pressing && (flag || !EClass.ui.BlockActions))
{
    num = EInput.dragAmount.x * (0.1f + EClass.core.config.camera.sensDrag);
    num2 = EInput.dragAmount.y * (0.1f + EClass.core.config.camera.sensDrag);
    if (!EClass.core.config.camera.invertX) num *= -1f;
    if (!EClass.core.config.camera.invertY) num2 *= -1f;
    EClass.screen.ScrollMouse(smoothX * 0.1f, smoothY * 0.1f);
}
```

- **Middle Mouse Drag (Default):** Scrolls / pans viewport camera smoothly across the map with configurable sensitivity (`sensDrag`), momentum smoothing, and axis inversion (`invertX`, `invertY`).
- **Right Mouse Drag (Optional):** Operates as the camera drag if `game.rightScroll` is enabled in options.
- **Scroll Wheel (Middle Wheel):**
  - Normal gameplay: Modifies camera zoom level (`EClass.screen.ModTargetZoomIndex(-wheel)`).
  - While placing blocks/furniture: Adjusts vertical height / altitude offset.
  - While hovering multiple entities: Cycles targeted entity.
  - While hovering hotbar: Cycles selected hotbar slot.

### 8.2 Overworld Map Travel (`AM_Region` & `AM_EloMap`)

- **Left Click on Neighbor Hex:** Moves character 1 overworld hex ($\sim 3.0\text{ hours}$ travel time).
- **Left Click on Distant Hex:** Initiates automated travel along Dijkstra path.
- **Left Click on Current Hex:** Enters local zone (`actNewZone`).
- **Right Click:** Cancels automated march / inspects overworld terrain.
- **Middle Mouse Drag:** Pans overworld regional map view.

### 8.3 Hoard Physics Mini-Game (`LayerHoard`)

- **Left Click:** Grabs and flings physics figurines.
- **Right Click:** Closes hoard display.
- **Middle Click (`Input.GetMouseButtonDown(2)`):** Instantly resets all physics collectibles and actor coordinates to initial state (`Reset()`).

---

## 9. Architectural Takeaways for Applied Insanity

When designing the input architecture for **Applied Insanity** in Godot 4:

1. **Strict Separation of UI vs World Mouse Dispatch:**
   Elin never allows world grid interactions to fire if `EClass.ui.isPointerOverUI` is true. In Godot, all mouse input should route through `_unhandled_input(event)` for spatial grid actions, allowing `Control` UI nodes (`_gui_input`) to consume events first.
2. **Dual-Plan Architecture (`planLeft` vs `planRight`):**
   Decoupling the left click (locomotion and context interaction) from the right click (held tool / active ability) creates an intuitive controls loop where players never have to manually switch between "movement mode" and "action mode".
3. **Single-Item Right-Click Split During Drag (`OnDragSpecial`):**
   The ability to hold Left Click to drag a stack and tap Right Click to drop single items into slots is a gold standard in sandbox inventory UX.
4. **Sweeping Quick Transfer (`dragging2`):**
   Right-click dragging across multiple item slots enables swift inventory sorting without requiring repetitive click-per-slot operations.
5. **Contextual Fallbacks for Empty Hands (`HotItemNoItem`):**
   Right-clicking with empty hands in Elin gracefully falls back to lifting furniture or foraging crops, ensuring the right mouse button always does something useful.
