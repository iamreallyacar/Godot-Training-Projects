# Elin Item Categorization & Classification System Breakdown

Reference notes decompiled from Elin source code (`SourceCategory.cs`, `SourceThing.cs`, `CardRow.cs`, `RenderRow.cs`, `Card.cs`, `Thing.cs`, `Trait.cs`, `Props.cs`, `CardFilter.cs`, `UIInventory.cs`, `TaskDump.cs`) and asset catalogs (`SourceCategory.asset`, `SourceThing.asset`, `SourceMaterial.asset`) located in `Elin/src/Elin/` and `Elin/assets/ExportedProject/Assets/Resources/data/export/`.

For related systems, see:
- [Item Manipulation (Pick, Drop & Inventory)](file:///home/amia/Godot-Training-Projects/Elin-Research/Item%20Manipulation.md) — Inventory GUI actions, ground manipulation, turn costs.
- [Combat & Weapons Breakdown](file:///home/amia/Godot-Training-Projects/Elin-Research/Combat%20&%20Weapons.md) — Weapon categories, damage dice, armor mitigation.
- [Master Research README](file:///home/amia/Godot-Training-Projects/Elin-Research/README.md) — Index of decompiled Elin systems.

---

## 1. Executive Summary & The 4-Layer Classification Architecture

In Elin, items (represented by the `Thing` class, inheriting from `Card`) are not classified by a single monolithic enum or tag. Instead, Elin uses a **4-layer decoupled architecture**:

```mermaid
graph TD
    A["Item Instance (Thing / Card)"] --> B["1. Taxonomic Hierarchy (SourceCategory)"]
    A --> C["2. Behavioral Execution (Trait)"]
    A --> D["3. Material & Physical Composition (SourceMaterial & tileType)"]
    A --> E["4. Dynamic Runtime State (Rarity, BlessedState, Elements, Decay)"]

    B --> B1["Category Tree (Root -> Sub -> Leaf)"]
    B --> B2["Equipment Slots (slot: 30..46)"]
    B --> B3["Governing Skills (Swords, Bows, etc.)"]
    B --> B4["Economy & Divine Rules (offer, deliver, gift)"]

    C --> C1["Interactive Capabilities (Eat, Read, Open, Craft, Sleep)"]
    C --> C2["Context Actions & Click Plans"]

    D --> D1["Weight Multiplier, HP, PV/DV Scales"]
    D --> D2["Grid Placement & Rendering Rules"]

    E --> E1["Rarity & Quality Modifiers"]
    E --> E2["Curse / Blessing Status"]
    E --> E3["Food Freshness & Decay"]
    E --> E4["Sockets & Enchantments"]
```

1. **Taxonomic Hierarchy (`SourceCategory`)**: Defines *what the item is* conceptually in the game taxonomy (e.g., `weapon -> melee -> sword`). Governs equip slots, governing skills, god offerings, town noticeboard deliveries, crafting recipe categories, and automated chest filters.
2. **Behavioral Trait (`Trait`)**: Defines *what the item can do* mechanically when interacted with (e.g., `TraitFood`, `TraitPotion`, `TraitSpellbook`, `TraitContainer`, `TraitBed`, `TraitWorkbench`).
3. **Material & Physical Composition (`SourceMaterial` & `tileType`)**: Defines *what the item is made of* and how it sits in the physical world (material hardness, weight multipliers, color tinting, burnability, and world grid tile classification).
4. **Dynamic Runtime State**: Defines *the item's transient condition* (blessed/cursed status, rarity tier, socketed element enchantments, freshness/rot counters, and ownership).

---

## 2. Layer 1: The Category Hierarchy (`SourceCategory`)

All categories form an N-ary tree initialized in `SourceCategory.OnInit()`:

```csharp
// SourceCategory.cs
public class Row : BaseRow
{
    public string id;          // Category unique string ID (e.g., "sword", "meat", "container")
    public int uid;             // Unique integer ID
    public string name;         // Localized English name
    public string name_JP;      // Localized Japanese name
    public string _parent;      // String ID of the parent category
    public string recipeCat;    // Crafting bench grouping category
    public int slot;            // Equipment slot ID (0 if non-equippable)
    public int skill;           // Governing skill ID (e.g., skill.sword, skill.bow)
    public int maxStack;        // Default stack size limit (e.g., 999 for resources, 1 for gear)
    public string[] tag;        // Category flags ("enc", "noEnc", "foodEnc", "randomRarity")
    public int costSP;          // Base stamina cost if applicable
    public int gift;            // Gift value / preference weighting for NPCs
    public int deliver;         // Delivery quest eligibility weight
    public int offer;           // Divine offering value to deities
    public int ticket;          // Casino / reward ticket exchange value
    public int sortVal;         // Inventory sort priority order

    [NonSerialized] public Row parent;
    [NonSerialized] public List<Row> children;
}
```

### Hierarchy Traversal & Membership API
The `Row` class provides recursive tree queries:
- `IsChildOf(string id)` / `IsChildOf(Row r)`: Returns `true` if this category or any ancestor matches `id`.
- `GetRoot()`: Climbs parent links until reaching the top-level root category (`parent == null`).
- `GetSecondRoot()`: Returns the category directly below the root (useful for high-level grouping like distinguishing `melee` vs `ranged` under `weapon`).
- `Contatin(int uid)`: Recursively checks whether this category or any descendant contains the target category UID.

### Master Category Tree & Equipment Slot Catalog

Elin defines **14 top-level root categories** containing ~141 subcategories:

| Root Category | Key Subcategories & Leaf Nodes | Equip Slot (`slot`) | Governing Skill (`skill`) | Max Stack | Key Gameplay Mechanics & Hooks |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **`weapon`** | • `melee`: `sword`, `dagger`, `blunt`, `staff`, `axe`, `polearm`, `scythe`, `martial`<br>• `ranged`: `bow`, `crossbow`, `gun`, `cane`, `throw`, `ammo` | **35** (Melee/Hand)<br>Ranged uses weapon traits | Hand-to-hand / weapon masteries | 1 (Weapons)<br>999 (Ammo) | Damage dice formulas, posture checks (2-hand, dual-wield, shield), combat animations. |
| **`armor`** | • `head` (30)<br>• `neck` (31) / `amulet`<br>• `torso` (32)<br>• `back` (33)<br>• `arm` (34)<br>• `shield` (35)<br>• `finger` (36) / `ring`<br>• `waist` (37)<br>• `foot` (39)<br>• `toolbelt` (44)<br>• `lightsource` (45)<br>• `relic` (46) | **30 – 46** | Shield / Evasion styles | 1 | Base PV/DV calculations, encumbrance weight brackets, element resistances, attribute modifiers. |
| **`food`** | • `meal`: `meal_meat`, `meal_fish`, `meal_vegi`, `meal_fruit`, `meal_cake`, `meal_bread`, `meal_cookie`, `meal_noodle`, `meal_egg`, `meal_rice`, `meal_soup`, `meal_lunch`<br>• `foodstuff`: `meat`, `vegi`, `fruit`, `grain`, `dough`, `mushroom`, `egg`, `fish`, `nuts`, `filling`<br>• `seasoning`: `herb`, `sauce`, `spice`<br>• `preserved`<br>• `foodstuff_raw` | 0 | Cooking | 1 – 999 | Nutrition value, rot counters, cooking recipe inputs, permanent attribute exp gains upon digestion. |
| **`drink`** | • `_drink` (potions)<br>• `booze` (alcohol)<br>• `milk` (dairy)<br>• `drug` (medicines) | 0 | Alchemy | 999 | Quaffing effects, drunkenness, thirst quenching, throwing splash effects. |
| **`resource`** | • `wood`, `stone`, `ore`, `textile`, `flora`, `seed`, `bodyparts`, `dna`, `fertilizer`, `_resource` | 0 | Gathering / Mining / Logging | 999 | Crafting ingredient resolution, base building materials, farming cultivation. |
| **`furniture`** | • `container`<br>• `bed`, `chair`, `table`<br>• `crafter`, `processor`, `generator`<br>• `light`, `window`, `deco`, `plantpot`<br>• `door`, `card`, `figure`, `mech`, `util`, `ext` | 0 | Carpentry / Crafting | 1 | Home decoration value, territory comfort/appeal score, interactive base utilities. |
| **`book`** | • `spellbook`, `skillbook`<br>• `ancientbook`<br>• `scroll`<br>• `map` | 0 | Literacy / Magic | 1 (Books)<br>999 (Scrolls) | Spell stock charging, ancient book decoding, magic reading checks, map exploration. |
| **`tool`** | • `instrument`<br>• `rod` (wands)<br>• `catalyst`<br>• `_tool` (pickaxes, axes, etc.) | 0 | Performance / Specific tool skills | 1 – 999 | Gathering efficiency multipliers, musical performance tips/evaluation, spell zapping. |
| **`block`** | • `wall`, `fence`, `floor`, `floor_field`, `floor_deco`, `foundation`, `obj` | 0 | Construction | 999 | Architectural grid placement, pathfinding blockers, territory walls. |
| **`item`** | • `rune`, `mod`, `bait`, `_item` | 0 | None | 999 | Socket modding, fishing bait attachments, general consumables. |
| **`currency`** | • `currency` | 0 | None | 999999 | Gold pieces, platinum coins, casino chips, orens. |
| **`other`** | • `junk`, `valuable`, `souvenir`, `bill`, `trap`, `garbage`, `globe`, `pot`, `chara`, `ability` | 0 | None | 1 – 999 | Taxes, notices, trade souvenirs, dungeon traps, waste disposal. |
| **`new`** | • `new` | 0 | None | 999 | Fallback / initial ingestion bucket for newly spawned items. |
| **`none`** | • `none` | 0 | None | 0 | Null/untyped category reference. |

---

## 3. Layer 2: Behavioral Classification (`Trait`)

While `SourceCategory` indicates *what category* an item belongs to, **all execution logic is governed by concrete `Trait` classes** (set via `CardRow.trait` in game data):

```csharp
// Card.cs
public Trait trait => _trait ?? (_trait = Trait.Create(this));
```

### Decoupling Example
| Item | Category (`SourceCategory`) | Trait Class (`Trait`) | Concrete Behavior |
| :--- | :--- | :--- | :--- |
| **Oak Bed** | `furniture -> bed` | `TraitBed` | Opens sleep dialog; calculates fatigue recovery & dream events. |
| **Iron Anvil** | `furniture -> crafter` | `TraitAnvil` (`TraitWorkbench`) | Opens blacksmithing crafting recipe interface. |
| **Wooden Chest** | `furniture -> container` | `TraitContainer` | Holds an internal `ThingContainer`; manages inventory capacity & filtering. |
| **Apple** | `food -> foodstuff -> fruit` | `TraitFood` | Consumed via `ActEat`; handles rot timer, nutrition, and stomach fullness. |
| **Healing Potion** | `drink -> _drink` | `TraitPotion` | Consumed via `ActDrink` or thrown; applies healing spell effects. |
| **Fire Wall Wand**| `tool -> rod` | `TraitRod` | Consumed via `ActZap`; casts wand spell charges. |

### Trait Class Hierarchy Highlights
```
Trait
 ├── TraitItem
 │    ├── TraitEquipItem
 │    │    ├── TraitWeapon
 │    │    ├── TraitShield
 │    │    └── TraitBait
 │    ├── TraitFood
 │    ├── TraitDrink (Potion, Booze)
 │    ├── TraitBaseSpellbook (Spellbook, Ancientbook)
 │    ├── TraitScroll
 │    ├── TraitRod
 │    └── TraitAmmo (Arrow, Bolt, Bullet)
 ├── TraitContainer (Chest, Cooler, DeliveryBox)
 ├── TraitWorkbench (Anvil, AlchemyBench, Loom, Kitchen)
 ├── TraitBed
 ├── TraitDoor
 └── TraitTrap
```

---

## 4. Layer 3: Physical & Material Composition (`SourceMaterial` & `tileType`)

### A. Material System (`SourceMaterial`)
Every physical item is assigned a `material` (e.g. `wood`, `iron`, `mithril`, `adamantine`, `rubynus`, `dragon_scale`, `silk`, `bone`):
- **Material Categories**: Grouped into `metal`, `wood`, `stone`, `leather`, `textile`, `bone`, `organic`.
- **Derived Attribute Impact**:
  - **Weight**: $\text{Effective Weight} = \text{Base Weight} \times \frac{\text{Material.weight}}{100}$
  - **Weapon Dice & PV/DV**: Material tier multipliers scale base attack dice and armor protection.
  - **Durability & HP**: High-tier metals and scales increase card HP.
  - **Color Palette & Visuals**: Material palettes apply dynamic sprite tinting (`colorMod`).
  - **Elemental Vulnerabilities**: Wood/cloth items can burn; ice/acid can melt or corrode vulnerable materials.

### B. World Placement Classification (`tileType`)
Defined in `RenderRow._tileType`:
- **`Obj`**: Standard furniture, props, or dropped floor items.
- **`Block`**: Solid structural tile (wall) blocking vision and movement.
- **`Floor` / `FloorField`**: Walkable terrain surface.
- **`Door`**: Interactive pathfinding boundary toggle.
- **`Fence` / `HalfBlock`**: Vision-transparent movement obstacles.

---

## 5. Layer 4: Dynamic Runtime State

Every instantiated `Thing` carries dynamic gameplay states evaluated alongside categories:

1. **Rarity Tier (`Rarity`)**:
   - `Normal` (White) $\to$ `Superior` (Green) $\to$ `Legendary` (Blue) $\to$ `Mythical` (Purple) $\to$ `Artifact` (Orange).
   - Dictates socket count, enchantment count, and monetary resale value.
2. **Blessing Status (`BlessedState`)**:
   - `Blessed` ($+20\%$ effectiveness / positive perk modifications).
   - `Normal` (standard).
   - `Cursed` (stat penalties, sticky equipment, inverted spell effects).
   - `Doomed` (severe recurring penalties and backfires).
3. **Food Freshness & Decay**:
   - Items where `category.IsChildOf("food")` track decay ticks:
     - $\text{Fresh} \to \text{Stale} \to \text{Rotten}$
   - Preserved items (`preserved` category or salted/pickled traits) freeze the decay clock.
4. **Socketed Element Container (`thing.elements`)**:
   - Stores enchantments, elemental damage bonuses, stat boosts, and skill modifiers.

---

## 6. Logistics, UI, and Automation Integration

### A. Container Filters & Auto-Dumping (`ContainerFlag`)
In `UIInventory.cs` and `TaskDump.cs`, automated chest distribution maps directly to category roots:

```csharp
// TaskDump.cs / ThingContainer.cs
ContainerFlag containerFlag = t.category.GetRoot().id.ToEnum<ContainerFlag>();
if (containerFlag == ContainerFlag.none) {
    containerFlag = ContainerFlag.other;
}
```

Players and NPCs can configure containers to accept or reject items based on these root category flags:
- `weapon`, `armor`, `food`, `drink`, `resource`, `furniture`, `book`, `tool`, `item`, `other`.

### B. Map Zone Spatial Indexing (`Props` & `PropSetCategory`)
Rather than scanning every tile on the map when checking settlement supplies or crafting ingredients, each zone maintains a hierarchical `Props.categoryMap`:

```csharp
// Props.cs
foreach (SourceCategory.Row row in EClass.sources.categories.rows)
{
    categoryMap.Add(row.id, new PropSetCategory { source = row });
}
```

- When an item is placed or dropped in the territory, it is indexed under its category node and propagated up the category tree to parent nodes.
- Settlement queries such as `Props.ListThingsInCategory(cat)` or looking up available cooking ingredients run in near $O(1)$ time by querying the category node directly.

### C. Recipe and Spawn Filtering (`CardFilter`)
Crafting stations and loot generation use `CardFilter` rules:
- `categoriesInclude`: List of `SourceCategory.Row` subtrees allowed.
- `strTag`: Specific tags required or excluded (e.g., `foodEnc`, `noEnc`).
- `filterCategory`: Direct category matching strings.
