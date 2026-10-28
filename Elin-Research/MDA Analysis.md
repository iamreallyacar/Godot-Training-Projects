# MDA Analysis of Elin

An analysis of Elin through the **Mechanics → Dynamics → Aesthetics** framework (Hunicke, LeBlanc & Zubek, 2004).

- **Mechanics**: the rules and data the designer writes (formulas, systems, content).
- **Dynamics**: the behaviour that emerges when players act on those mechanics over time.
- **Aesthetics**: the emotional responses those dynamics produce in the player.

The designer builds from M toward A; the player experiences from A toward M.

> **Evidence levels.** Mechanics are cited to the research notes in this folder or to decompiled source in `Elin/src/Elin/`. Dynamics and aesthetics are *interpretation*: they describe likely play patterns and feelings, and are not facts extracted from code. Claims marked *(unverified)* were not checked against source.

---

## 1. Core Loop Overview

```
Explore (overworld, towns, Nefia dungeons)
   │  loot, materials, recruits, fame, money
   ▼
Develop the base (claim land → build → residents work → income/produce)
   │  crafted gear, stat/skill growth, faith gifts
   ▼
Push deeper (higher DangerLv dungeons, harder quests)
   └──────────── repeat, with each pass feeding the next
```

Elin pairs an **outward loop** (adventuring and risk) with an **inward loop** (base and community). The two loops trade resources with each other, and neither loop is enough to progress alone.

---

## 2. Mechanics

### 2.1 Time & Turn Structure
- A hybrid accumulator loop: the world advances only while the player acts and pauses when the player is idle. NPCs act at a rate set by their speed relative to the PC. See [Turn & Time](./Turn%20%26%20Time.md).
- Overworld travel turns map distance into hours, modified by weather, terrain and the Travel skill. See [Map & World](./Map%20%26%20World.md).
- Bases are simulated per hour, day and month even while the player is away (`FactionBranch.OnSimulateHour/Day/Month`).

### 2.2 Character Progression
- 10 primary attributes, derived pools, and 65 skills that grow through use, trainers and books. Potentials are set by Species + Class. See [Attributes & Skills](./Attributes%20%26%20Skills.md) and [Species & Classes](./Species%20%26%20Classes.md).
- Soft caps (`EClass.curve`) compress high values instead of capping them hard.
- Gene splicing: `DNA.cs` / `TraitGene` let traits from other creatures be applied to a character, limited by slot and cost.

### 2.3 Combat & Resolution
- A deterministic stat pipeline with random opposed hit checks, two-layer PV mitigation, and penetration. See [Combat & Weapons](./Combat%20%26%20Weapons.md).
- Luck biases every `Dice.Roll` through advantage or disadvantage. See [Luck](./Luck.md).
- Spell casting chance depends on skill, armour encumbrance and over-casting backfire. See [Magic & Spellcasting](./Magic%20%26%20Spellcasting.md).
- 20 resistances and debuff saving throws. See [Resistances & Status Conditions](./Resistances%20%26%20Status%20Conditions.md).

### 2.4 Items & Crafting
- A four-layer item model: Category → Trait → Material → Runtime state. See [Item Categorization](./Item%20Categorization%20%26%20Classification.md).
- Material tiers and rarity divisors set item stats. Crafting proficiency can raise quality and enhancement level. See [Weapon Generation & Crafting](./Weapon%20Generation%20%26%20Crafting.md).
- Inventory and ground actions have explicit turn costs. See [Item Manipulation](./Item%20Manipulation.md).

### 2.5 Base (Faction Branch)
Source: `FactionBranch.cs`.
- Claiming a zone creates a branch with levels, EXP and upgrades (`OnClaimZone`, `ModExp`, `Upgrade`).
- Members have roles (`FactionMemberType`, e.g. Livestock) and happiness (`HappinessManager`). Recruits rotate through `UpdateReqruits`.
- Residents work through hobbies and works (`Hobby.cs`, `GoalWork.cs`), and their efficiency scales with level. `DailyOutcome` turns that work into produce; for example, livestock on a pasture make eggs and milk.
- Economy hooks include resident tax (`GetResidentTax`, which depends on each resident's faith), inn and tourism income, package delivery, generated garbage, and auto-clean.
- Policies (`POLICY.cs`, `PolicyManager.cs`) are toggled modifiers, e.g. tax-free (2514).
- Farming uses growth systems per plant type (`GrowSystemCrop`, `GrowSystemHerb`, …). Power generators (solar, wind, wheel, hamster…) are traits.
- Defense events come in waves scaled by DangerLv (`ZoneEventDefenseGame`).

### 2.6 Social, Faith & Morality
- **Karma**: a value clamped to −100…100 (`Player.ModKarma`). Messages and quest hooks fire when it crosses 0.
- **Faith**: 13+ gods (`Religion*.cs`). Each faith has offerings (`GetOfferingValue`), gift ranks (`TryGetGift`), joining and leaving, and punishment types `Wrath`, `Takeover` and `Pervert`.
- **Affinity**: per-NPC relationship value (`Affinity.cs`).
- **Fame**: gates quest danger and merchant stock. It is capped at 5,000 without a licence. See [Fame](./Fame.md).

### 2.7 World Content
- Procedural Nefia dungeons (`Zone_RandomDungeon`) with DangerLv-scaled bosses and deepest-level tracking (`Zone_Dungeon.GetDeepestLv`).
- Random quests (`QuestManager`, `ZoneInstanceRandomQuest`) and towns with shops whose stock scales with ShopLv.
- The context-sensitive mouse plans and drag operations are covered in [Mouse Controls & Contexts](./Mouse%20Controls%20%26%20Contexts.md).

---

## 3. Dynamics

| # | Dynamic | Arises from |
| :--- | :--- | :--- |
| D1 | **Thoughtful pacing on demand.** Each action can be weighed indefinitely, yet routine travel and work flow almost like real time. | Autopause loop (2.1), turbo mode |
| D2 | **Speed as the master stat.** Higher SPD gives more actions per enemy action, so players chase speed above most other stats. | NPC speed ratio (2.1), SPD attribute (2.2) |
| D3 | **Grind-by-doing.** Players repeat cheap actions (casting, crafting, walking while encumbered) to raise skills, often in safe places. | Use-based skill growth, soft caps (2.2) |
| D4 | **Gear-gated depth.** Material tier and enhancement decide how deep a player can survive, which drives material hunting and crafting. | Material scaling, PV mitigation (2.3, 2.4), DangerLv (2.7) |
| D5 | **The base as a passive engine.** Residents produce, pay tax and attract tourists while the player is away, so leaving the base becomes an investment. | Off-screen simulation (2.1), DailyOutcome and income (2.5) |
| D6 | **Community curation.** Players recruit, banish and assign residents to optimise happiness, work fit and faith tax. NPCs become assets with personalities. | Member types, happiness, hobbies, faith-dependent tax (2.5, 2.6) |
| D7 | **Spatial self-expression.** Bases grow into personal builds (farms, workshops, decorated houses) because function and decoration share one tile system. | Free building, traits on furniture, room limits (2.4, 2.5, [Map & World](./Map%20%26%20World.md)) |
| D8 | **Moral risk accounting.** Stealing and killing pay off in the short term but lower karma, which pulls in consequences, so players either play "clean" or commit to villainy. | Karma clamp and threshold hooks (2.6) |
| D9 | **Faith as a build choice.** Gods are chosen for their gifts and passives. Switching gods risks punishment, so the choice is sticky. | Offerings, gift ranks, punish types (2.6) |
| D10 | **Luck stacking & gambling.** Because LUC skews every roll, it becomes a niche high-value stat for jackpot and curse play. | Dice advantage (2.3) |
| D11 | **Systemic exploit discovery.** Because items, traits and elements are decoupled and compose freely, players find unintended combos (gene stacking, production loops). | Element and Trait architecture (README §3), DNA (2.2) |
| D12 | **Escalating ambition.** Higher fame unlocks harder quests and better stock, which leads to more ambitious expeditions. | Fame gating (2.6), DangerLv bosses (2.7) |

---

## 4. Aesthetics

Ratings are this analysis's judgement of how central each aesthetic is to Elin: ●●● core, ●● strong, ● present.

| Aesthetic      | Rating | How Elin delivers it                                                                                                                     | Dynamics          |
| :------------- | :----: | :--------------------------------------------------------------------------------------------------------------------------------------- | :---------------- |
| **Discovery**  |  ●●●   | Deep, opaque systems reward experiments and wiki-digging. Procedural Nefia keep exploration fresh.                                       | D4, D10, D11, D12 |
| **Expression** |  ●●●   | Free base building, species/class/gene builds, choice of faith, and moral alignment.                                                     | D6, D7, D8, D9    |
| **Fantasy**    |  ●●●   | Living as a settler-adventurer in a reactive world with a village of named, working inhabitants.                                         | D5, D6, D8        |
| **Submission** |  ●●●   | Pausable, low-pressure pottering: farming, crafting, tidying the base, and watching residents' routines.                                 | D1, D3, D5        |
| **Challenge**  |   ●●   | Deep dungeons, bosses and defense waves are hard, but players choose when to face them. Grinding can lower the difficulty.               | D2, D4, D12       |
| **Narrative**  |   ●●   | Main story and character dramas exist, but most stories emerge from the systems: a resident's quirk, a god's wrath, a near-death escape. | D6, D8, D9        |
| **Sensation**  |   ●    | Pixel-art charm, music and small animations. These are pleasant but not the main draw.                                                   | —                 |
| **Fellowship** |   ●    | Fellowship comes through NPC companions, pets and residents, not other players *(Elin has no native multiplayer, unverified)*.           | D6                |

**Aesthetic signature:** *Discovery + Expression + Submission*, framed by Fantasy. Elin is mainly a "tinker in a living world at your own pace" game, with Challenge as an opt-in dial and not the main driver.

---

## 5. M → D → A Trace Table

| Mechanic | Dynamic | Aesthetic |
| :--- | :--- | :--- |
| Autopause accumulator loop | D1 Thoughtful pacing | Submission, Challenge |
| PC/NPC speed ratio | D2 Speed as master stat | Challenge, Discovery |
| Use-based skills + soft caps | D3 Grind-by-doing | Submission |
| Material tiers + two-layer PV | D4 Gear-gated depth | Challenge, Discovery |
| Off-screen `FactionBranch` simulation | D5 Passive engine | Fantasy, Submission |
| Member types, happiness, hobbies, faith tax | D6 Community curation | Expression, Fantasy, Narrative |
| Tile building + furniture traits | D7 Spatial expression | Expression |
| Karma clamp & threshold hooks | D8 Moral risk | Expression, Narrative |
| Religion offerings/gifts/punishments | D9 Faith as build | Expression, Narrative |
| Luck-skewed `Dice.Roll` | D10 Luck stacking | Discovery |
| Element/Trait decoupling, DNA | D11 Exploit discovery | Discovery, Expression |
| Fame gating + DangerLv scaling | D12 Escalating ambition | Challenge |

---

## 6. Tensions Observed

These are design tensions in Elin itself, described for analysis only.

1. **Submission vs Challenge.** Grinding (D3) and the passive base (D5) let players flatten difficulty. Elin accepts this trade-off, and the result is low frustration but also low stakes.
2. **Discovery vs Opacity.** System depth rewards discovery, but many formulas are invisible in game, so players rely on outside documentation.
3. **Community scale vs Attention.** As the number of residents grows, each one gets less individual narrative attention, and residents tend to become production units.

---

## 7. Sources

- Research notes in this folder (linked inline).
- `Elin/src/Elin/`: `FactionBranch.cs`, `Player.cs` (karma), `Religion.cs` and `Religion*.cs`, `Hobby.cs`, `GoalWork.cs`, `DNA.cs`, `TraitGene.cs`, `Affinity.cs`, `GrowSystem*.cs`, `TraitGenerator*.cs`, `POLICY.cs`, `PolicyManager.cs`, `Zone_Dungeon.cs`, `Zone_RandomDungeon.cs`, `ZoneEventDefenseGame.cs`, `QuestManager.cs`.
