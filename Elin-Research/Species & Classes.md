# Elin Species & Classes (Races & Jobs) Master Breakdown

Reverse-engineered and decompiled from Elin source code and game asset catalogs (`SourceRace.cs`, `SourceJob.cs`, `SourceRace.asset`, `SourceJob.asset`, `Chara.cs`, `ElementContainer.cs`, `ELEMENT.cs`, `AttbMain.cs`, `SKILL.cs`, `FEAT.cs`, and `UICharaMaker.cs`) located in `/home/amia/Dissect/elin/src/Elin/` and `Elin/assets/ExportedProject/Assets/Resources/data/export/`.

For related systems, see:
- [Attributes & Skills](./Attributes%20%26%20Skills.md) — 10 Primary attributes, secondary stats (HP, MP, Stamina, DV, PV, Speed), and 65-skill catalog.
- [Combat & Weapons](./Combat%20%26%20Weapons.md) — Damage calculation pipeline, PV protection layers, weapon catalogs, and combat postures.
- [Luck](./Luck.md) — Advantage / disadvantage dice skewing, curse resistance, and gamble odds.

---

## 1. Character Creation & Stat Resolution Mechanics

When a character is created in Elin (`UICharaMaker.cs` and `Chara.cs`), the player chooses a **Species (Race)** and a **Class (Job)**. Their base attributes, potentials, secondary pools, body slots, and starting skill sets are computed through deterministic additive and scaling formulas.

### 1.1 Attribute Aggregation Formula

At Level 1, primary attributes are aggregated additively from the selected species and class (`Chara.cs:1687-1688` via `ApplyRace()` and `ApplyJob()`):

$$\text{Base Attribute} = \text{Attribute}_{\text{race}} + \text{Attribute}_{\text{job}}$$

Where primary attributes comprise 8 distinct core attributes:
- **STR** (Strength, Element `70`)
- **END** (Endurance, Element `71`)
- **DEX** (Dexterity, Element `72`)
- **PER** (Perception, Element `73`)
- **LER** (Learning, Element `74`)
- **WIL** (Will, Element `75`)
- **MAG** (Magic, Element `76`)
- **CHA** (Charisma, Element `77`)

*(Speed and Luck are governed by dedicated secondary rules).*

### 1.2 Attribute Potential Formula

In Elin, **Potential** directly determines how quickly attributes gain experience points when trained or exercised. 

At character generation, `ElementContainer.ApplyPotential()` (`ElementContainer.cs:155-164`) computes temporary potential based on the character's base attribute value:

$$\text{vTempPotential} = \max\left(30,\; (\text{Base Attribute} - 8) \times 7\right)$$

Because primary attributes have a minimum base potential of $\text{MinPotential} = 80\%$ (`AttbMain.cs:17`), total Level 1 attribute potential is:

$$\text{Potential}_{\text{attribute}} = 80 + \text{vTempPotential} = 80 + \max\left(30,\; (\text{Base Attribute} - 8) \times 7\right)\%$$

- **Attribute Value $\le 12$**: Potential sits at the minimum floor of $80 + 30 = \mathbf{110\%}$.
- **Attribute Value $13$**: $80 + (13 - 8) \times 7 = \mathbf{115\%}$.
- **Attribute Value $15$**: $80 + (15 - 8) \times 7 = \mathbf{129\%}$.
- **Attribute Value $20$**: $80 + (20 - 8) \times 7 = \mathbf{164\%}$.
- **Attribute Value $24$**: $80 + (24 - 8) \times 7 = \mathbf{192\%}$.

#### Potential Display Chevron Tiers
In the character sheet UI (`ELEMENT.cs:1065-1068`), potential icons are rendered in 20% steps relative to the 80% baseline:

$$\text{Tier} = \left\lfloor\frac{\text{Potential} - 80}{20}\right\rfloor$$

- **Tier 0 ($80\% - 99\%$)**: Below baseline (desaturated).
- **Tier 1 ($100\% - 119\%$)**: 1 Chevron (standard starting baseline for low/mid stats).
- **Tier 2 ($120\% - 139\%$)**: 2 Chevrons.
- **Tier 3 ($140\% - 159\%$)**: 3 Chevrons.
- **Tier 4 ($160\% - 179\%$)**: 4 Chevrons.
- **Tier 5 ($180\% - 199\%$)**: 5 Chevrons.
- **Tier 6+ ($\ge 200\%$)**: 6 Chevrons (maximum icon rating).

### 1.3 Skill Levels & Skill Potential Formula

Skills (`category == "skill"`) granted by Species or Class are registered into `ElementContainerCard`:

- Base skill minimum potential is $\text{MinPotential} = 100\%$ (`ELEMENT.cs:305`).
- For each starting skill level $v > 1$ granted by Race or Job, bonus potential is granted according to `SKILL.cs:316`:

$$\text{vSourcePotential} = \begin{cases} v \times 10 & \text{if } v > 1 \\ 0 & \text{if } v \le 1 \end{cases}$$

$$\text{Potential}_{\text{skill}} = 100 + \text{vSourcePotential}\%$$

- If both Race and Job grant the same skill, their levels sum together:
  $$\text{Level}_{\text{total}} = v_{\text{race}} + v_{\text{job}}$$
  $$\text{Potential}_{\text{total}} = 100 + (v_{\text{race}} + v_{\text{job}}) \times 10\%$$

### 1.4 Secondary Stat Scaling

- **Life (HP Factor)**: Scaled by `race.life`. Base HP is calculated from Life factor, Endurance, and Strength (`Chara.cs:8540`).
- **Mana (MP Factor)**: Scaled by `race.mana`. Base MP is calculated from Mana factor, Magic, and Will (`Chara.cs:8552`).
- **Speed**: $\text{Speed}_{\text{base}} = \text{race.SPD} + \text{job.SPD}$.
- **Gene Capacity (`geneCap`)**: Dictates maximum genetic traits and body enhancements graftable into the character.
- **Body Slots (`figure`)**: Dictates the physical anatomy and equipment slots available for weapons, armor, and accessories.

---

## 2. Species (Races) Master Breakdown

Elin categorizes races into standard playable races (`playable: 1`) and extended/extra races (`playable: 4..5`, unlocked via the `extraRace` toggle in `UICharaMaker.cs:96`).

### 2.1 Standard Playable Species (`playable: 1`)

| Race ID    | English Name    | Japanese Name |  Life  |  Mana   |   SPD   |  Gene  | STR | END | DEX | PER | LER | WIL | MAG | CHA | Inherent Body Slots                                                                    | Inherent Skills & Potentials                                              | Inherent Feats & Traits                                                                                                                        |
| :--------- | :-------------- | :------------ | :----: | :-----: | :-----: | :----: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :------------------------------------------------------------------------------------- | :------------------------------------------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------- |
| `yerles`   | **Yerles**      | イエルス          |  110   |   90    |   100   |   3    |  7  |  8  |  8  |  8  | 12  |  7  |  7  |  8  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Gun 3 (130%), Negotiation 3 (130%), Investing 3 (130%), Marksman 3 (130%) | **Fast Learner** (+20 bonus skill experience rate / `ModBase(403, 20)`).                                                                       |
| `eulderna` | **Eulderna**    | エウダーナ         |   90   |   110   |   100   |   3    |  7  |  7  |  7  |  8  |  7  | 10  | 12  |  9  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Literacy 2 (120%), Casting 3 (130%), Magic Device 4 (140%)                | **Magic Precision** (enhances spell accuracy), **Bonded With Mana** (reduces mana over-cast backlash), **Flowers in Both Arms** (+3).          |
| `fairy`    | **Fairy**       | 妖精            | **35** |   130   | **180** |   3    |  3  |  4  |  9  | 10  |  8  |  7  | 13  | 12  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Casting 4 (140%), Stealth 3 (130%), Pickpocket 3 (130%)                   | **Tiny Body** (+50 DV, permanent Floating levitation, gear weight strictly capped at 1.0s), **Elemental Dust** (+5 all elemental resistances). |
| `dwarf`    | **Hillfolk**    | 丘の民           |  120   |   80    |   100   |   3    | 12  | 11  |  8  |  6  |  6  |  8  |  6  |  6  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Mining 4 (140%), Weightlifting 2 (120%), Heavy Armor 3 (130%)             | **Mead Blood** (alcohol resilience & poison tolerance), **Underground Dweller** (+5 Cold/Dark res), **Heavy Eater** (+2).                      |
| `juere`    | **Juere**       | ジューア          |  100   |   100   |   105   |   3    |  7  |  7  | 12  | 11  |  9  |  6  |  7  | 10  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Stealth 3 (130%), Spot Hidden 3 (130%), Travel 4 (140%), Cooking 4 (140%) | **Efficient Feeder** (starvation rate cut in half), **Traveling Chef** (+1 food buffs), **Flowers in Both Arms** (+1).                         |
| `elea`     | **Elea**        | エレア           |   80   |   130   |   110   |   3    |  5  |  6  | 10  | 10  |  7  | 12  | 13  | 13  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Magic Capacity 3 (130%), Casting 5 (150%), Meditation 4 (140%)            | **Bonded With Mana** (mitigates mana burn damage), **Old Forest Dweller** (+20 Ether resistance / `ModBase(962, 20)`).                         |
| `mutant`   | **Chaos Shape** | カオスシェイプ       |  100   |   100   |   100   |   3    |  6  |  5  |  5  |  7  |  7  |  9  |  7  |  1  | **Body, Hand (2 slots base!)**                                                         | Regeneration 3 (130%), Meditation 3 (130%)                                | **Mutating Body** (gains 1 random body slot every 5 levels up to Lv 50, maximum 12 slots), **Tranquilizer** (-20).                             |
| `snail`    | **Snail**       | かたつむり         |  100   |   80    | **40**  | **10** |  4  |  5  |  3  |  6  |  3  |  4  |  2  |  4  | **Back (1 slot only!)**                                                                | None                                                                      | **Snaily** (ultra-vulnerable to salt; dies in seconds if salted; unable to equip weapons or armor on limbs).                                   |
| `lich`     | **Lich**        | リッチ           |   60   | **150** |   100   |   3    |  5  |  6  |  6  |  7  |  8  | 13  | 15  |  5  | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Waist, Leg, Feet (12) | Meditation 4 (140%), Casting 3 (130%), Magic Device 3 (130%)              | **Undead** (+10 Dark/Nether res, +5 Cold/Poison res, -5 Fire/Holy res, no breathing), **Light Eater** (+1).                                    |

---

### 2.2 Extra / Extended Playable Species (`playable: 4..5`)

| Race ID | English Name | Japanese Name | Playable Tier | Life | Mana | SPD | Gene | STR | END | DEX | PER | LER | WIL | MAG | CHA | Inherent Body Slots | Inherent Skills & Potentials | Inherent Feats & Traits |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- | :--- |
| `wraith` | **Wraith** | 幽鬼 | 4 | 40 | 125 | 100 | 3 | 8 | 6 | 8 | 7 | 8 | 10 | 12 | 6 | Standard 12 Humanoid | Meditation 4 (140%), Casting 3 (130%), Magic Device 3 (130%) | **Undead** (+10 Dark/Nether res, no breathing), **Mana Body** (+2), **Light Eater** (+2). |
| `golem` | **Golem** | ゴーレム | 4 | **150** | 70 | 70 | 3 | 10 | 14 | 4 | 5 | 4 | 10 | 6 | 5 | Standard 12 Humanoid | Two Handed 4 (140%), Magic Capacity 3 (130%), Weightlifting 3 (130%) | **Arcane Core** (immune to Dim/Stun, +20 Cold/Mind res, -10 Lightning res), **Light Eater** (+2). |
| `mifu` | **Mifu** | ミフ | 5 | 70 | 110 | 130 | 3 | 5 | 5 | 8 | 8 | 12 | 7 | 11 | 9 | Standard 12 Humanoid | Literacy 4 (140%), Casting 3 (130%), Pickpocket 3 (130%) | **Fox Ward** (wards off curses), **Fluffy Tail** (+1), **Heavy Eater** (+1). |
| `nefu` | **Nefu** | ネフ | 5 | 80 | 120 | 125 | 3 | 6 | 5 | 10 | 6 | 7 | 9 | 11 | 12 | Standard 12 Humanoid | Meditation 2 (120%), Casting 4 (140%), Negotiation 3 (130%), Long Sword 4 (140%) | **Old Fox Lineage** (+15% sword accuracy synergy), **Fluffy Tail** (+1). |
| `succubus` | **Succubus** | サキュバス | 5 | 85 | 120 | 100 | 3 | 5 | 9 | 7 | 11 | 5 | 3 | 10 | 14 | Standard 12 Humanoid | Meditation 4 (140%), Literacy 2 (120%), Symbiosis 4 (140%) | **Moonlit Kin** (night-time stat empowerment, enables `AI_Fuck` on sleeping targets). |
| `vampire` | **Vampire** | 吸血鬼 | 5 | 110 | 110 | 100 | 3 | 12 | 11 | 8 | 7 | 7 | 6 | 12 | 11 | Standard 12 Humanoid | Meditation 3 (130%), Literacy 3 (130%), Magic Device 3 (130%), Stealth 3 (130%) | **Lord of the Night** (absorbs life on melee hit), **Undead**, **Ashborn** (sunlight sensitivity). |
| `demigod` | **Demigod** | 半神 | 5 | 110 | 110 | 100 | 3 | 7 | 7 | 7 | 7 | 7 | 7 | 7 | 10 | Standard 12 Humanoid | Tactics 4 (140%), Casting 4 (140%), Regeneration 2 (120%), Meditation 3 (130%) | **Sacred Twilight** (innate divine protection), **Peacemaker** (+1). |
| `centaur` | **Centaur** | ケンタウロス | 5 | 100 | 40 | 120 | 3 | 11 | 9 | 12 | 9 | 11 | 7 | 4 | 6 | Head, Neck, Body, Back, Hand $\times 2$, Finger $\times 2$, Arm, Leg, **Feet $\times 2$ (12 slots, 2 foot slots)** | Marksman 4 (140%), Regeneration 3 (130%), Evasion 3 (130%) | **Sagittarius** (shooting multiplier boost), **Seventh Sense** (astral auto-hit guarantee when combined with astral feats). |
| `slime` | **Slime** | スライム | 4 | 80 | 120 | 70 | 9 | 4 | 5 | 7 | 5 | 6 | 8 | 4 | 14 | **Head (1 slot base!)** | Swimming 4 (140%), Regeneration 5 (150%), Symbiosis 5 (150%) | **Predatory Evolution** (absorbs stats from ingested entities), **Rich Collagen** (+30), **Acid Resistance** (+20). |

---

## 3. Classes (Jobs) Master Breakdown

Classes in Elin define secondary attribute bonuses, starting weapon and spell school proficiencies, starting spell domains, and signature combat feats.

### 3.1 Standard Playable Classes (`playable: 1`)

| Job ID | Class Name | Japanese Name | STR | END | DEX | PER | LER | WIL | MAG | CHA | SPD | Inherent Skills & Initial Potentials | Starting Spell Domains | Class Feats & Starting Perks | Starting Weapons & Armor Profile |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- | :--- | :--- |
| `warrior` | **Warrior** | 戦士 | **+10** | **+10** | +2 | +0 | +0 | +3 | +0 | +0 | +0 | Long Sword 6 (160%), Short Sword 4 (140%), Mace 6 (160%), Axe 6 (160%), Polearm 4 (140%), Scythe 5 (150%), Two Handed 4 (140%), Tactics 4 (140%), Regeneration 5 (150%), Shield 3 (130%), Heavy Armor 3 (130%) | Fire, Cold, Cut | **Weapon Mastery (+2)**: +10% physical weapon damage multiplier per rank. | Sword, Axe, Blunt, Polearm, Scythe; Heavy armor equip profile. |
| `thief` | **Thief** | 遺跡荒らし | +4 | +4 | **+8** | +5 | +4 | +0 | +0 | +0 | +0 | Long Sword 3 (130%), Short Sword 4 (140%), Axe 3 (130%), Staff 3 (130%), Crossbow 4 (140%), Lockpicking 3 (130%), Pickpocket 4 (140%), Disarm Trap 4 (140%), Evasion 3 (130%), Negotiation 3 (130%), Dual Wield 5 (150%) | Poison, Darkness, Chaos | **Thief's Luck (+2)**: Enhances disarming, lockpicking success, and trap evasion. | Short sword, Dagger; Light armor equip profile. |
| `wizard` | **Wizard** | 魔法使い | +0 | +0 | +0 | +4 | +3 | +8 | **+10** | +0 | +0 | Staff 3 (130%), Short Sword 2 (120%), Literacy 3 (130%), Casting 5 (150%), Magic Device 3 (130%), Memorization 3 (130%), Control Magic 4 (140%) | Fire, Cold, Lightning, Mind, Magic | **Magic Mastery (+2)**: +10% spell damage and casting success rate per rank. | Staff, Wand; Robe / cloth equip profile. |
| `farmer` | **Farmer** | 農民 | +5 | +5 | +2 | +0 | **+8** | +5 | +0 | +0 | +0 | Scythe 6 (160%), Polearm 3 (130%), Staff 3 (130%), Regeneration 3 (130%), Faith 2 (120%), Farming 5 (150%), Cooking 4 (140%), Riding 3 (130%) | Fire, Cold, Lightning | **Farming Legs (+2)** (harvesting stamina efficiency), **Gourmet (+1)** (food buff amplifier). | Scythe, Hoe; Farmer clothes equip profile. |
| `archer` | **Archer** | 狩人 | +6 | +4 | **+8** | +5 | +2 | +0 | +0 | +0 | +0 | Bow 5 (150%), Crossbow 5 (150%), Axe 3 (130%), Short Sword 4 (140%), Light Armor 3 (130%), Evasion 4 (140%), Marksman 5 (150%), Anatomy 3 (130%), Riding 3 (130%) | Lightning, Poison, Cut | **Ranged Mastery (+2)**: +10% ranged attack damage multiplier per rank. | Bow, Crossbow; Light armor equip profile. |
| `warmage` | **Warmage** | 魔法戦士 | +6 | +6 | +2 | +0 | +0 | +4 | +7 | +0 | +0 | Long Sword 4 (140%), Mace 4 (140%), Staff 4 (140%), Polearm 4 (140%), Literacy 3 (130%), Casting 4 (140%), Evasion 4 (140%), Tactics 3 (130%), Symbiosis 3 (130%) | Fire, Cold, Nether, Nerve | **Weapon Mastery (+1)**, **Magic Mastery (+1)**: Balanced physical and spell scaling. | Sword, Mace, Staff; Medium armor equip profile. |
| `tourist` | **Tourist** | 観光客 | +0 | +0 | +0 | +0 | +0 | +0 | +0 | +0 | +0 | Swimming 3 (130%), Fishing 3 (130%), Travel 3 (130%) | Fire, Sound, Chaos | **Vacation Vibe (+5)**: Increases unique souvenir discovery and passive relaxation. | Casual wear; Camera, Fishing rod. |
| `pianist` | **Pianist** | ピアニスト | +4 | +0 | +2 | +5 | +6 | +0 | +2 | **+8** | +0 | Weightlifting 5 (150%), Music 5 (150%), Throwing 4 (140%), Literacy 3 (130%), Negotiation 3 (130%) | Sound, Mind, Nerve | **Musician (+2)**: Amplifies performance income and audience tips. | Musical instrument, Throwing items; Formal outfit. |
| `priest` | **Priest** | 神官 | +2 | +2 | +0 | +2 | +2 | **+10** | +7 | +2 | +0 | Mace 5 (150%), Polearm 3 (130%), Short Sword 3 (130%), Staff 3 (130%), Faith 5 (150%), Shield 4 (140%), Literacy 3 (130%), Casting 3 (130%), Heavy Armor 4 (140%) | Fire, Lightning, Holy, Magic | **Devout (+1)** (piety acquisition rate), **Magic Mastery (+1)**. | Mace, Shield, Cross; Cleric vestments. |
| `gunner` | **Gunner** | 機工兵 | +0 | +2 | +5 | **+8** | +5 | +4 | +3 | +0 | +0 | Gun 6 (160%), Mace 3 (130%), Crossbow 3 (130%), Marksman 5 (150%), Disarm Trap 4 (140%), Spot Hidden 4 (140%), Evasion 3 (130%), Stealth 3 (130%) | Fire, Lightning, Sound | **Ranged Mastery (+1)**, **Thief's Luck (+1)**. | Firearm, Crossbow; Engineer tools & leather. |

---

### 3.2 Extra / Advanced Playable Classes (`playable: 4..5`)

| Job ID | Class Name | Japanese Name | Playable Tier | STR | END | DEX | PER | LER | WIL | MAG | CHA | SPD | Inherent Skills & Initial Potentials | Starting Spell Domains | Class Feats & Starting Perks |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- | :--- |
| `inquisitor` | **Inquisitor** | 異端審問官 | 4 | +7 | +4 | +4 | +7 | +0 | +4 | +0 | +0 | +0 | Long Sword 3 (130%), Short Sword 3 (130%), Gun 5 (150%), Crossbow 4 (140%), Faith 4 (140%), Marksman 4 (140%), Literacy 3 (130%), Casting 4 (140%), Evasion 4 (140%) | Darkness, Mind, Nerve | **Inquisition (+1)** (extra damage to heretics and demons), **Devout (+1)**. |
| `paladin` | **Paladin** | パラディン | 4 | +7 | +8 | +0 | +0 | +0 | +4 | +0 | +6 | +0 | Long Sword 6 (160%), Mace 6 (160%), Polearm 6 (160%), Two Handed 5 (150%), Tactics 4 (140%), Regeneration 3 (130%), Casting 3 (130%), Heavy Armor 4 (140%) | Fire, Lightning, Holy | **Devout (+2)** (accelerated god favor), **Defensive Instinct (+1)** (+10% block chance). |
| `witch` | **Witch** | 魔女 | 5 | +0 | +0 | +0 | +5 | +8 | +4 | +7 | +4 | +0 | Staff 3 (130%), Short Sword 4 (140%), Scythe 3 (130%), Throwing 4 (140%), Casting 3 (130%), Magic Device 4 (140%), Alchemy 5 (150%), Riding 3 (130%) | Fire, Poison, Chaos, Magic | **Way of Witch (+1)** (potion amplification & concoction speed), **Magic Mastery (+1)**. |
| `executioner` | **Executioner** | 処刑人 | 4 | **+12** | +8 | +5 | +0 | +0 | +0 | +0 | +0 | +0 | Long Sword 4 (140%), Axe 7 (170%), Scythe 6 (160%), Two Handed 6 (160%), Tactics 4 (140%), Regeneration 3 (130%), Anatomy 4 (140%), Throwing 5 (150%) | Cold, Cut, Nerve | **Heart of Death (+1)** (amplified execution threshold / Neck Hunt synergy), **Mana Body (+1)**. |
| `swordsage` | **Sword Sage** | 陰陽師 | 4 | +7 | +6 | +0 | +0 | +0 | +5 | +7 | +0 | +0 | Long Sword 5 (150%), Polearm 3 (130%), Staff 5 (150%), Crossbow 2 (120%), Tactics 5 (150%), Meditation 3 (130%), Literacy 3 (130%), Casting 4 (140%), Magic Device 4 (140%) | Fire, Cold, Lightning, Nether, Holy | **Talisman Mastery (+2)**: Saves charges and boosts talisman spell power. |

---

### 3.3 NPC & Special Classes (`playable: 8`)

*(Inherent archetypes used by adventurer NPCs, dungeon bosses, and special companions)*

| Job ID | Class Name | Japanese Name | STR | END | DEX | PER | LER | WIL | MAG | CHA | SPD | Inherent Skills & Initial Potentials | Starting Domains |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- |
| `predator` | **Predator** | プレデター | +8 | +11 | +8 | +0 | +0 | +0 | +0 | +0 | **+10** | Regeneration 3 (130%), Tactics 3 (130%), Casting 3 (130%), Marksman 3 (130%), Spot Hidden 3 (130%), Evasion 3 (130%) | Fire, Cold, Lightning |
| `bard` | **Bard** | 唄い手 | +9 | +3 | +7 | +6 | +0 | +0 | +4 | +0 | +0 | Staff 3 (130%), Short Sword 2 (120%), Regeneration 3 (130%), Tactics 3 (130%), Casting 3 (130%), Marksman 3 (130%), Music 3 (130%) | Fire, Cold, Lightning |
| `alchemist` | **Alchemist** | 錬金術師 | +0 | +0 | +0 | +4 | +3 | +8 | +10 | +0 | +0 | Staff 3 (130%), Short Sword 2 (120%), Literacy 3 (130%), Casting 5 (150%), Magic Device 3 (130%), Memorization 3 (130%), Control Magic 4 (140%) | Fire, Cold, Lightning, Mind, Magic |
| `defender` | **Defender** | 防衛者 | +9 | +3 | +7 | +6 | +0 | +0 | +4 | +0 | +0 | Regeneration 3 (130%), Tactics 3 (130%), Casting 3 (130%), Marksman 3 (130%) | Fire, Cold, Lightning |
| `none` | **None** | なし | +2 | +2 | +2 | +2 | +2 | +2 | +2 | +2 | +0 | Regeneration 3 (130%), Tactics 3 (130%), Casting 3 (130%), Marksman 3 (130%) | Fire, Cold, Lightning |

---

## 4. Archetypal Build Combinations & Stat Synergies

Below is the verified Level 1 breakdown for prominent species-class synergies, illustrating aggregated base attributes, attribute potentials, and stacked skill potentials.

### 4.1 Frontline Heavy Melee: Hillfolk (`dwarf`) + Warrior (`warrior`)
- **Total Base Attributes**:
  - **STR**: $12 + 10 = \mathbf{22}$ (Potential: $80 + (22 - 8) \times 7 = \mathbf{178\%}$, Tier 4)
  - **END**: $11 + 10 = \mathbf{21}$ (Potential: $80 + (21 - 8) \times 7 = \mathbf{171\%}$, Tier 4)
  - **DEX**: $8 + 2 = \mathbf{10}$ (Potential: $110\%$, Tier 1)
  - **PER**: $6 + 0 = \mathbf{6}$ (Potential: $110\%$, Tier 1)
  - **LER**: $6 + 0 = \mathbf{6}$ (Potential: $110\%$, Tier 1)
  - **WIL**: $8 + 3 = \mathbf{11}$ (Potential: $110\%$, Tier 1)
  - **MAG**: $6 + 0 = \mathbf{6}$ (Potential: $110\%$, Tier 1)
  - **CHA**: $6 + 0 = \mathbf{6}$ (Potential: $110\%$, Tier 1)
- **Life / Mana Pools**: Life 120 (Top HP pool), Mana 80, Speed 100.
- **Key Stacked Skill**: Heavy Armor level $3 + 3 = \mathbf{6}$ (Potential: $100 + 60 = \mathbf{160\%}$).
- **Summary**: Maximum physical survivability and melee dice scaling; ideal for two-handed hammers and axes.

### 4.2 High-Speed Caster: Fairy (`fairy`) + Wizard (`wizard`)
- **Total Base Attributes**:
  - **STR**: $3 + 0 = \mathbf{3}$ (Potential: $110\%$, Tier 1)
  - **END**: $4 + 0 = \mathbf{4}$ (Potential: $110\%$, Tier 1)
  - **DEX**: $9 + 0 = \mathbf{9}$ (Potential: $110\%$, Tier 1)
  - **PER**: $10 + 4 = \mathbf{14}$ (Potential: $80 + (14 - 8) \times 7 = \mathbf{122\%}$, Tier 2)
  - **LER**: $8 + 3 = \mathbf{11}$ (Potential: $110\%$, Tier 1)
  - **WIL**: $7 + 8 = \mathbf{15}$ (Potential: $80 + (15 - 8) \times 7 = \mathbf{129\%}$, Tier 2)
  - **MAG**: $13 + 10 = \mathbf{23}$ (Potential: $80 + (23 - 8) \times 7 = \mathbf{185\%}$, Tier 5)
  - **CHA**: $12 + 0 = \mathbf{12}$ (Potential: $110\%$, Tier 1)
- **Life / Mana Pools**: Life 35 (Extremely fragile), Mana 130, Speed **180** (nearly double baseline action turns!).
- **Key Stacked Skill**: Casting level $4 + 5 = \mathbf{9}$ (Potential: $100 + 90 = \mathbf{190\%}$).
- **Summary**: Unrivaled speed and mana capacity. Permanent floating prevents trap triggers; massive DV bonus compensates for 35 Life pool.

### 4.3 High-Mobility Sniper: Centaur (`centaur`) + Archer (`archer`)
- **Total Base Attributes**:
  - **STR**: $11 + 6 = \mathbf{17}$ (Potential: $80 + (17 - 8) \times 7 = \mathbf{143\%}$, Tier 3)
  - **END**: $9 + 4 = \mathbf{13}$ (Potential: $80 + (13 - 8) \times 7 = \mathbf{115\%}$, Tier 1)
  - **DEX**: $12 + 8 = \mathbf{20}$ (Potential: $80 + (20 - 8) \times 7 = \mathbf{164\%}$, Tier 4)
  - **PER**: $9 + 5 = \mathbf{14}$ (Potential: $80 + (14 - 8) \times 7 = \mathbf{122\%}$, Tier 2)
  - **LER**: $11 + 2 = \mathbf{13}$ (Potential: $115\%$, Tier 1)
  - **WIL**: $7 + 0 = \mathbf{7}$ (Potential: $110\%$, Tier 1)
  - **MAG**: $4 + 0 = \mathbf{4}$ (Potential: $110\%$, Tier 1)
  - **CHA**: $6 + 0 = \mathbf{6}$ (Potential: $110\%$, Tier 1)
- **Life / Mana Pools**: Life 100, Mana 40, Speed **120**.
- **Key Stacked Skill**: Marksman level $4 + 5 = \mathbf{9}$ (Potential: $100 + 90 = \mathbf{190\%}$).
- **Summary**: Innate Sagittarius feat amplifies shooting multipliers; Seventh Sense guarantees hits against elusive targets.

### 4.4 Technical Gunner: Yerles (`yerles`) + Gunner (`gunner`)
- **Total Base Attributes**:
  - **STR**: $7 + 0 = \mathbf{7}$ (Potential: $110\%$, Tier 1)
  - **END**: $8 + 2 = \mathbf{10}$ (Potential: $110\%$, Tier 1)
  - **DEX**: $8 + 5 = \mathbf{13}$ (Potential: $115\%$, Tier 1)
  - **PER**: $8 + 8 = \mathbf{16}$ (Potential: $80 + (16 - 8) \times 7 = \mathbf{136\%}$, Tier 2)
  - **LER**: $12 + 5 = \mathbf{17}$ (Potential: $80 + (17 - 8) \times 7 = \mathbf{143\%}$, Tier 3)
  - **WIL**: $7 + 4 = \mathbf{11}$ (Potential: $110\%$, Tier 1)
  - **MAG**: $7 + 3 = \mathbf{10}$ (Potential: $110\%$, Tier 1)
  - **CHA**: $8 + 0 = \mathbf{8}$ (Potential: $110\%$, Tier 1)
- **Life / Mana Pools**: Life 110, Mana 90, Speed 100.
- **Key Stacked Skills**: Gun level $3 + 6 = \mathbf{9}$ (Potential: $100 + 90 = \mathbf{190\%}$); Marksman level $3 + 5 = \mathbf{8}$ (Potential: $100 + 80 = \mathbf{180\%}$).
- **Summary**: Rapid progression due to Fast Learner (+20 exp multiplier); immediate mastery of rifles and shotguns.

---

## 5. Architectural Takeaways for Applied Insanity

1. **Additive Modularity**:
   Elin completely decouples species from class. A character's attribute array is simply the element-wise sum of `SourceRace` and `SourceJob`.
2. **Formulaic Potential Growth**:
   Potential is not an arbitrary hand-authored table; it is an arithmetic function of the combined base attribute ($\max(30, (\text{Attr} - 8) \times 7)$). High starting attributes automatically yield superior learning rates.
3. **Anatomical Body Modularity**:
   Body slots are declared as delimited string tags (`figure`), allowing non-humanoid species (like Chaos Shape and Snail) to utilize the exact same equipment systems through variable slot arrays.
4. **Skill Stacking Synergy**:
   Choosing a class that overlaps with a race's innate skills (e.g., Dwarf Heavy Armor + Warrior Heavy Armor) adds both the skill rank and the potential multiplier ($+10\%$ per rank), creating focused specialization without artificial class restrictions.
