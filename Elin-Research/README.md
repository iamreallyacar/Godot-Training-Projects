# Elin Decompiled Systems & Mechanics Research

This repository contains verified, decompiled reverse-engineering documentation for the core gameplay systems of **Elin**, extracted directly from assembly source code and game asset catalogs (`Elin/src/Elin/` and `Elin/assets/ExportedProject/Assets/Resources/data/export/`).

All systems have been verified against C# decompilations and arranged into structured mathematical formulas, flowcharts, and reference catalog tables.

---

## 1. Master Research Documentation Index

### A. Character & Progression Systems
| Research Document | Primary Systems Covered | Key Decompiled Mechanics & Tables | Source Files |
| :--- | :--- | :--- | :--- |
| **[Attributes & Skills](./Attributes%20%26%20Skills.md)** | 10 Primary attributes, derived stats, 65 skills, speed mechanics | • 10 Primary Attributes catalog (`AttbMain`, IDs 70–79).<br>• Exact formulas for Max HP, Max MP, Max Stamina (with base END), Weight Limit, DV, PV, and Speed.<br>• Speed penalties table (Encumbrance, Stamina, Sleep, Water).<br>• Complete 65-Skill Catalog (62 active learnable + 3 unused) with tags and roles.<br>• Platinum coin trainer scaling and skill books. | `SourceElement.cs`, `Chara.cs`, `Card.cs`, `StatsMana.cs`, `StatsStamina.cs`, `DNA.cs`, `SKILL.cs` |
| **[Species & Classes](./Species%20%26%20Classes.md)** | All species/races and classes/jobs, base stats, potentials, traits | • Additive attribute aggregation formula ($\text{Race} + \text{Job}$).<br>• Level 1 attribute potential scaling ($80 + \max(30, (\text{Attr}-8)\times 7)$) and UI chevron tiers.<br>• Complete 18-Species catalog (9 Standard + 9 Extra) with Life, Mana, Speed, body slots, and feats.<br>• Complete 20-Class catalog (10 Standard + 5 Extra + 5 NPC) with modifiers, skill potentials, and spell domains. | `SourceRace.cs`, `SourceJob.cs`, `Chara.cs`, `ElementContainer.cs`, `SKILL.cs`, `FEAT.cs` |

---

### B. Combat & Resolution Systems
| Research Document | Primary Systems Covered | Key Decompiled Mechanics & Tables | Source Files |
| :--- | :--- | :--- | :--- |
| **[Combat & Weapons](./Combat%20%26%20Weapons.md)** | Physical combat pipeline, accuracy, evasion, damage, armor mitigation | • Complete hierarchical hit pipeline (Ambush $\to$ Seventh Sense $\to$ Dim Stun $\to$ Greater Evasion $\to$ Perfect Evasion $\to$ D20 rolls $\to$ Opposed contest $\to$ Critical confirmation).<br>• Canonical 3-branch `toHitBase` formula and `evasion` scaling.<br>• 4-step damage resolution (`Dice.Roll` $\to$ `dMulti` $\to$ `ApplyProtection` $\to$ `Penetration`).<br>• 2-layer PV protection (hyperbolic cut + armor dice roll).<br>• 14 weapon categories catalog & combat postures (Two-Hand, Dual Wield, Shield, Martial Arts). | `AttackProcess.cs`, `Card.cs`, `Chara.cs`, `Dice.cs`, `SourceCategory.asset`, `SourceThing.asset` |
| **[Weapon Generation & Crafting](./Weapon%20Generation%20%26%20Crafting.md)** | Stat resolution, material scaling, player crafting, dungeon/chest drops, shop stock | • Exact `Thing.ApplyMaterial()` stat formulas (Dice sides, HIT, DMG, DV, PV) via the 4-tier Rarity Divisor ($150 \to 80$).<br>• Player crafting proficiency, Quality Bonus formula, and automatic `+1` to `+12` enhancement level (`encLV`) procs.<br>• 5-tier Material progression ($0\text{–}4$), locked chest miracle scaling, and monster equipment thresholds.<br>• Merchant ShopLv equations and specialized Blackmarket rarity rolls.<br>• Socket capacities ($1\text{–}6$) and level-scaled affix power formulas. | `Thing.cs`, `RecipeCard.cs`, `Recipe.cs`, `MATERIAL.cs`, `ThingGen.cs`, `Trait.cs`, `SourceMaterial.cs` |
| **[Luck](./Luck.md)** | Dice Advantage / Disadvantage, combat rolls, gamble jackpots, curse resistance | • Master Luck Reference Table.<br>• `Dice.Roll` advantage/disadvantage algorithm ($\max/\min$ roll selection, up to 20 re-rolls).<br>• Weapon and ammo damage skewing toward maximum rolls.<br>• PV armor damage mitigation dice re-rolling for defenders.<br>• Gamble chest jackpot formula ($\frac{100 + \text{LUC}}{10000}$).<br>• Equipment curse resistance formula ($150 + 5\times \text{LUC}$). | `Dice.cs`, `AttackProcess.cs`, `Card.cs`, `AI_OpenGambleChest.cs`, `ActEffect.cs`, `FactionBranch.cs`, `ElementContainerCard.cs` |

---

### C. Magic, Spells & Status Systems
| Research Document | Primary Systems Covered | Key Decompiled Mechanics & Tables | Source Files |
| :--- | :--- | :--- | :--- |
| **[Magic & Spellcasting](./Magic%20%26%20Spellcasting.md)** | Spellcasting chance, armor casting penalties, over-casting backfire | • Full deterministic `CalcCastingChance` formula with skill divisors and spell complexity.<br>• Encumbrance penalty factors (Heavy/Light armor, Riding, Parasite, Shield, Confusion, Dim).<br>• Equipment maximum casting chance cap reductions ($100 - \text{num5}$).<br>• Over-casting mana backfire formula ($\frac{-\text{MP} \times 400}{100 + \text{MagicCapacity}\times 10}$) and HP damage.<br>• Magic wand & device zapping power and Willpower accuracy. | `Chara.cs`, `StatsMana.cs`, `ActCasting.cs`, `ActZap.cs`, `ELEMENT.cs`, `TraitBookSpell.cs` |
| **[Resistances & Status Conditions](./Resistances%20%26%20Status%20Conditions.md)** | 20 Resistances, debuff saving throws, condition nullification | • Complete 20-Resistance catalog (`resFire` through `resCat`) and discrete `ResistLv` (-2 to +5).<br>• 3-step debuff mitigation pipeline: Hyperbolic attribute cut $\to$ Resistance divisor ($\text{ResistLv}^2 + 1$) $\to$ 40-power nullification threshold.<br>• Debuff taxonomy mapped to governing defense attributes (`END`, `PER`, `LER`, `WIL`, `DEX`).<br>• Condition duration and decay (`EvaluateTurn`). | `SourceElement.cs`, `BaseCondition.cs`, `Condition.cs`, `Chara.cs`, `ActEffect.cs` |

---

### D. Items, Inventory & World Simulation
| Research Document | Primary Systems Covered | Key Decompiled Mechanics & Tables | Source Files |
| :--- | :--- | :--- | :--- |
| **[Item Categorization & Classification](./Item%20Categorization%20%26%20Classification.md)** | Item taxonomy tree, behavioral traits, material scaling, container filters | • 4-layer classification model (Category $\to$ Trait $\to$ Material $\to$ Runtime State).<br>• 14 Root categories and subcategories catalog.<br>• Equipment slot IDs (`slot: 30..46`) and governing skills.<br>• Trait behavioral decoupling (`TraitFood`, `TraitContainer`, `TraitWorkbench`, etc.).<br>• `ContainerFlag` storage filters and `Props.categoryMap` zone spatial indexing. | `SourceCategory.cs`, `SourceThing.cs`, `CardRow.cs`, `Trait.cs`, `Props.cs`, `SourceCategory.asset` |
| **[Item Manipulation](./Item%20Manipulation.md)** | Inventory actions, ground manipulation, turn costs | • Free UI actions (0 turns) vs in-world spatial actions (1 turn).<br>• Inventory dropping (0 turns) vs dropping held items (1 turn).<br>• Auto-pickup during walking (0 extra turns).<br>• Batch pickup (`actPickAll`) single-turn efficiency.<br>• Tactical enemy action window implications. | `InvOwner.cs`, `Chara.cs`, `ActPlan.cs`, `ActPick.cs`, `Player.cs` |
| **[Turn & Time](./Turn%20%26%20Time.md)** | Game loop, accumulator model, speed ratios, autopause | • Hybrid continuous accumulator model (`roundTimer` vs `actTime`).<br>• NPC speed ratio formula ($\text{baseActTime} \times \max(0.1, \frac{\text{PC}}{\text{NPC}})$).<br>• Autopause state machine (`ShouldPauseGame`).<br>• Step-by-step chronology of an action.<br>• Turbo mode ($2.2\times$ pace reduction). | `GameUpdater.cs`, `Chara.cs`, `AM_Adv.cs`, `Player.cs`, `GameSetting.cs` |
| **[Map & World](./Map%20%26%20World.md)** | Local map bounds, overworld travel, turn conversions | • Local grid dimensions (Base $31\times 31 \to 98\times 98$, Nefia, Cities). Room size limit (2,000 tiles).<br>• World map grid matrix ($184 \times 184$).<br>• Overworld travel time: $180\text{ minutes}$ base ($3.0\text{ hours}$ = $\sim 288\text{ turns}$).<br>• Weather & terrain penalties (Rain, Snow, Tundra mat 48).<br>• Travel skill & Fast Journey reduction table down to $36\text{ min}$.<br>• 120 condition ticks per step and low HP travel abort valve ($< 20\%$ HP). | `MapBounds.cs`, `Chara.cs`, `MapGenRegion.cs`, `MapGenDungen.cs`, `Weather.cs` |
| **[Fame](./Fame.md)** | Fame gains, adventurer license, quest danger scaling | • Master Fame Reference Table.<br>• 5,000 Fame hard cap without Adventurer's License.<br>• The `rndHalf(a)` randomization formula.<br>• Gain formulas (Random quests, Defense quests, Nefia bosses, Arena bouts).<br>• Downstream scaling (`FameLv`, merchant inventory, ambushes, taxes). | `Player.cs`, `Quest.cs`, `QuestRandom.cs`, `Chara.cs`, `FACTION.cs` |
| **[Mouse Controls & Contexts](./Mouse%20Controls%20%26%20Contexts.md)** | Contextual mouse inputs (Left, Right, Middle click) | • Master Contextual Mouse Action Table across 12 gameplay contexts.<br>• Dual-plan pipeline (`planLeft` vs `planRight`).<br>• Single-item right-click split during drag (`OnDragSpecial`).<br>• Sweeping quick-transfer (`dragging2`).<br>• Rotation, altitude, auto-combat, and auto-use mechanics. | `ActionMode.cs`, `AM_Adv.cs`, `ActPlan.cs`, `InvOwner.cs`, `ButtonGrid.cs`, `BaseTileSelector.cs` |

---

### E. Design Analysis
| Research Document | Primary Systems Covered | Key Decompiled Mechanics & Tables | Source Files |
| :--- | :--- | :--- | :--- |
| **[MDA Analysis](./MDA%20Analysis.md)** | Mechanics → Dynamics → Aesthetics breakdown of the whole game | • Core loop overview.<br>• Mechanics grouped by system, linked to the notes above.<br>• 12 emergent dynamics.<br>• 8 MDA aesthetics rated.<br>• M→D→A trace table and design tensions. | `FactionBranch.cs`, `Religion.cs`, `Player.cs`, `DNA.cs`, `Hobby.cs`, `Zone_RandomDungeon.cs` |

---

## 2. Master Terminology & Code Mapping Dictionary

To ensure consistency across design documents, research notes, and requirement specifications, the table below maps user-facing terms to their exact C# decompiled classes and concepts:

| User-Facing Term | Engine / Code Name | C# Class / Enum | Description & Definition |
| :--- | :--- | :--- | :--- |
| **Species** | `Race` | `SourceRace.cs`, `Chara.race` | Biological species of an entity (e.g. Human, Elea, Eulderna, Juere). Determines body slots, base attributes, and racial traits. |
| **Class** | `Job` | `SourceJob.cs`, `Chara.job` | Profession or archetype (e.g. Warrior, Thief, Wizard, Farmer). Adds starting attribute bonuses, skill potentials, and spell domains. |
| **Element** | `Element` | `SourceElement.cs`, `ELEMENT.cs` | Universal data node representing attributes, skills, spells, feats, and resistances under unified integer IDs. |
| **Primary Attribute** | `AttbMain` | `SourceElement.Row.category == "attribute"` | The 10 core stats (STR, END, DEX, PER, LER, WIL, MAG, CHA, LUC, SPD; IDs 70–79). |
| **Skill** | `Skill` | `SourceElement.Row.category == "skill"`, `SKILL.cs` | The 65 actionable proficiencies (62 active learnable + 3 unused; IDs 100–307). |
| **Derived Stat** | Property | Properties on `Chara`, `Card`, `Stats*.cs` | Mathematically computed stats derived from attributes and skills (`MaxHP`, `MaxMP`, `MaxStamina`, `WeightLimit`, `DV`, `PV`, `Speed`). |
| **Resistance** | `Resistance` | `SourceElement.Row.category == "resistance"` | The 20 damage mitigation elements (IDs 950–974). Evaluated as discrete tiers (`ResistLv` from -2 to +5). |
| **Accuracy** | `toHit` | `AttackProcess.toHit` | Total offensive hit rating after base formula (`toHitBase`), flat modifiers (`toHitFix`), and distance multipliers. |
| **Evasion** | `evasion` | `AttackProcess.evasion` | Total defensive dodge rating derived from Perception, Evasion skill, and equipment DV. |
| **Defense Value** | `DV` | `Chara.DV`, Element `64` | Flat evasion rating granted primarily by light armor, shields, and agility enchantments. |
| **Protection Value**| `PV` | `Chara.PV`, Element `65` | Armor value that drives the 2-layer damage reduction pipeline (hyperbolic cut + armor dice pool). |
| **Effective PV** | `EffectivePV` | `Card.ApplyProtection()` | Total PV input after adding armor mastery skill and $\lfloor\text{DEX}/10\rfloor$. |
| **Trait** | `Trait` | `Trait.cs` (and subclasses) | Decoupled behavioral execution script attached to an item instance (e.g., `TraitFood`, `TraitContainer`, `TraitBed`). |
| **Category** | `SourceCategory` | `SourceCategory.cs` | Static N-ary taxonomy tree defining what an item is conceptually (slots, craft categories, delivery jobs). |
| **Dice Roll** | `Dice.Roll` | `Dice.cs` | Centralized dice roller supporting advantage/disadvantage skewing based on Luck. |

---

## 3. Global Architectural Conventions in Elin

1. **Deterministic Resolution Over Probability:**
   Game stats (DV, PV, penetration, attributes, derived pools) follow strict arithmetic models. Opposed random contests (`rnd(A) < rnd(B)`) are reserved strictly for binary hit/evasion checks.
2. **Soft-Cap Architecture (`EClass.curve`):**
   Secondary attributes, stamina, and scaling skills use square-root compression past threshold $50$ (or $30$) to prevent runaway stats while keeping higher tiers meaningful. Equipment DV and flat HIT bonuses sit outside the curve and are never soft-capped.
3. **Dual-Layer Armor Protection:**
   Rather than simple percentage reduction or flat subtraction, Elin applies both sequentially: PV first cuts mitigatable damage hyperbolically ($\frac{100}{100 + \text{Effective PV}}$), then subtracts a rolled armor dice pool ($\text{Dice.Roll}$). High PV renders low-die attacks ineffective, making armor penetration critical.
4. **Hybrid Turn/Continuous Loop:**
   While visually playing like a continuous real-time simulation, the underlying loop is strictly anchored to the player character's action pace, pausing on idle frames and granting NPCs turns strictly proportional to their relative speed ratio.
5. **Autopause State Machine:**
   Simulation time only advances while the player is actively executing an action or movement goal. As soon as the player becomes idle (`HasNoGoal == true`), the world instantly freezes.
