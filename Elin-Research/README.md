# Elin Decompiled Systems & Mechanics Research

This repository contains comprehensive, decompiled reverse-engineering documentation for the core gameplay systems of **Elin**, decompiled from assembly source code and game asset catalogs (`/home/amia/Dissect/elin/src/Elin/` and `/home/amia/Dissect/elin/assets/`).

All systems have been verified directly against C# decompilations and arranged into structured mathematical formulas, flowcharts, and reference catalog tables.

---

## 1. Master Research Documentation Index

| Research Document | Primary Systems Covered | Key Decompiled Mechanics & Tables | Source Files |
| :--- | :--- | :--- | :--- |
| **[Combat & Weapons.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Combat%20&%20Weapons.md)** | Damage pipeline, weapon classes, postures, armor mitigation | • 4-step damage calculation pipeline (`Dice` $\to$ `dMulti` $\to$ `ApplyProtection` $\to$ `Penetration`).<br>• 2-layer PV protection (hyperbolic cut + armor dice roll).<br>• 14 weapon categories catalog.<br>• Combat postures (Two-Hand, Dual Wield, Shield, Martial Arts). | `AttackProcess.cs`, `Card.cs`, `Chara.cs`, `SourceCategory.asset`, `SourceThing.asset` |
| **[Evasion & Accuracy.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Evasion%20&%20Accuracy.md)** | Hit determination, opposed rolls, Greater/Perfect evasion | • Hierarchical hit pipeline (Ambush $\to$ Seventh Sense $\to$ Greater Evasion $\to$ Perfect Evasion $\to$ D20 rolls $\to$ Opposed contest).<br>• `toHit` and `evasion` formulas & `curve()` soft-caps.<br>• Material factors (Rubynus, Ether, Dawn cloth).<br>• Top base-DV equipment & base-HIT weapon catalogs. | `AttackProcess.cs`, `Chara.cs`, `Card.cs`, `SourceMaterial.asset`, `SourceReligion.asset` |
| **[Skills & Attributes.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Skills%20&%20Attributes.md)** | Attributes, derived stats, 65 skills, 20 resistances | • 10 Primary Attributes catalog (`AttbMain`).<br>• Exact formulas for Max HP, Max MP, Stamina, Carrying Capacity, DV, PV, and Speed.<br>• Speed penalties table (Encumbrance, Stamina, Sleepiness, Water).<br>• Mana backfire & stamina fatigue formulas.<br>• Complete 65-Skill Catalog with tags & roles.<br>• 20 Elemental resistances table. | `SourceElement.asset`, `Chara.cs`, `Card.cs`, `StatsMana.cs`, `StatsStamina.cs`, `DNA.cs` |
| **[Turn & Time.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Turn%20&%20Time.md)** | Game loop, accumulator model, speed ratios, autopause | • Hybrid continuous accumulator model (`roundTimer` vs `actTime`).<br>• NPC speed ratio formula ($\text{baseActTime} \times \max(0.1, \frac{\text{PC}}{\text{NPC}})$).<br>• Autopause state machine (`ShouldPauseGame`).<br>• Step-by-step chronology of an action.<br>• Turbo mode ($2.2\times$ pace reduction). | `GameUpdater.cs`, `Chara.cs`, `AM_Adv.cs`, `Player.cs`, `GameSetting.cs` |
| **[Item Manipulation.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Item%20Manipulation.md)** | Inventory actions, ground manipulation, turn costs | • Free UI actions (0 turns) vs in-world actions (1 turn).<br>• Inventory dropping (0 turns) vs dropping held items (1 turn).<br>• Auto-pickup during walking (0 extra turns).<br>• Batch pickup (`actPickAll`) single-turn efficiency.<br>• Tactical enemy action window implications. | `InvOwner.cs`, `Chara.cs`, `ActPlan.cs`, `ActPick.cs`, `Player.cs` |
| **[Map & World.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Map%20&%20World.md)** | Local map bounds, overworld travel, turn conversions | • Local grid dimensions (Base $31\times 31 \to 98\times 98$, Nefia, Cities).<br>• Overworld travel time: $180\text{ minutes}$ base ($3.0\text{ hours}$ = $\sim 288\text{ turns}$).<br>• Weather & terrain penalties (Rain, Snow, Tundra mat 48).<br>• Travel skill & Fast Journey reduction table down to $36\text{ min}$.<br>• 120 condition ticks per step.<br>• Low HP travel abort valve ($< 20\%$ HP). | `MapBounds.cs`, `Chara.cs`, `MapGenRegion.cs`, `MapGenDungen.cs`, `Weather.cs` |
| **[Fame.md](file:///home/amia/Godot-Training-Projects/Dissect/elin/Elin-Research/Fame.md)** | Fame gains, adventurer license, quest danger scaling | • Master Fame Reference Table.<br>• 5,000 Fame hard cap without Adventurer's License.<br>• The `rndHalf(a)` randomization formula.<br>• Gain formulas (Random quests, Defense quests, Nefia bosses, Arena bouts).<br>• Downstream scaling (FameLv, merchant inventory, ambushes, taxes). | `Player.cs`, `Quest.cs`, `QuestRandom.cs`, `Chara.cs`, `FACTION.cs` |

---

## 2. Global Architectural Conventions in Elin

1. **Deterministic Resolution Over Probability:**
   Game stats (DV, PV, penetration, attributes) follow strict arithmetic models. Opposed contests (`rnd(A) < rnd(B)`) are reserved strictly for binary resolution checks (such as physical hit vs evasion).
2. **Soft-Cap Architecture (`EClass.curve`):**
   Secondary attributes and scaling skills use square-root compression past threshold $50$ to prevent runaway stats while keeping higher tiers meaningful. Equipment DV and flat HIT bonuses sit outside the curve and are never soft-capped.
3. **Dual-Layer Armor Protection:**
   Rather than simple percentage reduction or flat subtraction, Elin applies both sequentially: PV first cuts damage hyperbolically ($\frac{100}{100 + \text{PV}}$), then subtracts a rolled armor dice pool ($\text{Dice.Roll}$). High PV renders low-die attacks ineffective, making armor penetration critical.
4. **Hybrid Turn/Continuous Loop:**
   While visually playing like a modern continuous simulation, the underlying loop is strictly anchored to the player character's action pace, pausing on idle frames and granting NPCs turns strictly proportional to their relative speed ratio.
