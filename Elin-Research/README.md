# Elin Research Documentation

Reference notes on the gameplay systems of **Elin**, extracted from the decompiled C# source in `Elin/src/Elin/` and game asset catalogs in `Elin/assets/ExportedProject/Assets/Resources/data/export/`.

> [!WARNING]
> Documents listed as `Unaudited` predate the standards in [AGENTS.md](./AGENTS.md) and have not yet been verified against the source code. Treat all unverified statements, formulas, and citations as unverified claims until an audit is completed.

## Research Documents Index

| Document | Summary | Status |
| :--- | :--- | :--- |
| [Attributes & Skills](./Attributes%20%26%20Skills.md) | Primary attributes, derived statistics, the 65-skill catalog, and training/potential scaling mechanics. | Unaudited |
| [Combat & Weapons](./Combat%20%26%20Weapons.md) | Physical combat resolution pipeline, accuracy, evasion, damage calculation, weapon categories, and armor mitigation. | Unaudited |
| [Fame](./Fame.md) | Fame gain formulas, Adventurer's License cap, quest danger scaling, and world difficulty modifiers. | Unaudited |
| [Food & Nutrition](./Food%20%26%20Nutrition.md) | Eating actions, hunger stages, digestion efficiency, and attribute EXP and potential gains. | Unaudited |
| [Item Categorization & Classification](./Item%20Categorization%20%26%20Classification.md) | Item taxonomy hierarchy, behavioral traits, equipment slot assignments, and spatial container filtering. | Unaudited |
| [Item Manipulation](./Item%20Manipulation.md) | Inventory and ground manipulation actions, free UI interactions versus in-world turn costs, and pickup mechanics. | Unaudited |
| [Luck](./Luck.md) | Luck stat effects, dice roll advantage/disadvantage algorithm, damage skewing, and gamble chest odds. | Unaudited |
| [Magic & Spellcasting](./Magic%20%26%20Spellcasting.md) | Spellcasting success calculation, casting armor penalties, mana capacity, and over-casting backfire damage. | Unaudited |
| [Map & World](./Map%20%26%20World.md) | Local map dimensions, room boundaries, overworld travel duration, weather effects, and terrain penalties. | Unaudited |
| [MDA Analysis](./MDA%20Analysis.md) | Mechanics-Dynamics-Aesthetics framework analysis of core game loops, emergent systems, and player aesthetic experience. | Unaudited |
| [Mouse Controls & Contexts](./Mouse%20Controls%20%26%20Contexts.md) | Contextual mouse input handling across gameplay modes, drag-and-drop actions, targeting, and quick transfer. | Unaudited |
| [Resistances & Status Conditions](./Resistances%20%26%20Status%20Conditions.md) | The 20 damage resistances, debuff saving throw pipeline, condition duration decay, and status mitigation. | Unaudited |
| [Species & Classes](./Species%20%26%20Classes.md) | Species and class base attributes, starting potentials, racial traits and body slots, and job skill modifiers. | Unaudited |
| [Turn & Time](./Turn%20%26%20Time.md) | Turn progression, hybrid continuous accumulator loop, relative NPC speed ratios, and autopause behavior. | Unaudited |
| [Weapon Generation & Crafting](./Weapon%20Generation%20%26%20Crafting.md) | Weapon stat generation, material scaling tiers, player crafting proficiency, quality bonuses, and socket affixes. | Unaudited |

## Terminology Dictionary (Unaudited)

> [!NOTE]
> **Status: Unaudited.** The terms, code mappings, and definitions below have not yet been audited against the source code under the rules in [AGENTS.md](./AGENTS.md).

To ensure consistency across research documents, the table below maps terms to their engine classes and concepts:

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
| **Effective PV** | `EffectivePV` | `Card.ApplyProtection()` | Total PV input after adding armor mastery skill and ⌊DEX / 10⌋. |
| **Trait** | `Trait` | `Trait.cs` (and subclasses) | Decoupled behavioral execution script attached to an item instance (e.g., `TraitFood`, `TraitContainer`, `TraitBed`). |
| **Category** | `SourceCategory` | `SourceCategory.cs` | Static N-ary taxonomy tree defining what an item is conceptually (slots, craft categories, delivery jobs). |
| **Dice Roll** | `Dice.Roll` | `Dice.cs` | Centralized dice roller supporting advantage/disadvantage skewing based on Luck. |
