# Elin Attributes, Derived Stats & Skills System Breakdown

Reverse-engineered and decompiled from Elin source code (`SourceElement.cs`, `Chara.cs`, `Card.cs`, `StatsMana.cs`, `StatsStamina.cs`, `StatsBurden.cs`, `AttackProcess.cs`, `DNA.cs`, `TraitTrainer.cs`, `TraitBookSkill.cs`, `SKILL.cs`) located in `Elin/src/Elin/`.

For related systems, see:
- [Species & Classes](./Species%20%26%20Classes.md) — Base race/job attribute aggregation and Level 1 potential formulas.
- [Combat & Weapons](./Combat%20%26%20Weapons.md) — Damage calculation, weapon accuracy, and armor mitigation.
- [Magic & Spellcasting](./Magic%20%26%20Spellcasting.md) — Spell success rates, casting encumbrance, and mana backfire.
- [Resistances & Status Conditions](./Resistances%20%26%20Status%20Conditions.md) — 20 Resistances and debuff saving throws.

---

## 1. Primary Attributes Catalog

Elin defines 10 primary character attributes in `SourceElement.asset` (`type: AttbMain`, `category: attribute`). Every attribute governs specific skills, scales secondary derived pools (HP, MP, Stamina, Carrying Capacity, Evasion), and directly impacts combat calculations:

|   ID   | Alias | English Name   | Japanese Name | Primary Function & Scaling Roles                                                                                                                                   | Related Skills Count |
| :----: | :---- | :------------- | :------------ | :----------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------: |
| **70** | `STR` | **Strength**   | 筋力            | Melee weapon damage (Swords, Axes, Scythes, Martial Arts), Two-Handed bonus, Carrying capacity, Throwing damage, Digging/Mining.                                   |          10          |
| **71** | `END` | **Endurance**  | 耐久            | Max HP scaling, Heavy Armor efficiency, Shield blocking, Staves, Polearms, Maces, Taming, Farming, Stamina resilience, debuff resistance.                          |          11          |
| **72** | `DEX` | **Dexterity**  | 器用            | Accuracy baseline for all weapons, Short swords, Bows, Dual wielding, Light armor efficiency, Crafting & Stealth skills, PV armor mitigation bonus.                |          11          |
| **73** | `PER` | **Perception** | 感覚            | Accuracy for firearms & crossbows, base Evasion (`PER / 3`), Tactics, Marksman, Mind's Eye (critical hit rate), Stealth detection, wand zap power.                 |          9           |
| **74** | `LER` | **Learning**   | 習得            | Max MP scaling, Strategy, Alchemy, Cooking, Anatomy, Item appraisal, Literacy & Spell stock memorization, mental debuff resistance.                                |          8           |
| **75** | `WIL` | **Will**       | 意志            | Max HP & MP secondary scaling, Cane weapon accuracy, Riding, Travel, Fishing, MP recovery (Meditation), Deity piety (Faith), spirit debuff resistance.             |          5           |
| **76** | `MAG` | **Magic**      | 魔力            | Primary Max MP scaling, Spell damage & casting success, Magic capacity, Mana burn prevention (Control Magic), Magic devices.                                       |          4           |
| **77** | `CHA` | **Charisma**   | 魅力            | Max summoned minions ($\lfloor\sqrt{\text{CHA}}\rfloor$), Symbiosis/parasite handling, Music performance, Negotiation, Shop investment & trade prices.             |          4           |
| **78** | `LUC` | **Luck**       | 運             | [Dice Advantage / Disadvantage](./Luck.md) (weapon & ammo damage skewing, PV damage mitigation re-rolls), gamble chest jackpot chance, equipment curse resistance. |          0           |
| **79** | `SPD` | **Speed**      | 速度            | Turn frequency & world simulation rate, movement rate, evasion from multi-attacks.                                                                                 |          0           |

> [!NOTE]
> **Legacy Attribute `INT` (ID 80 / Intelligence):**
> While `INT` exists in `Card.cs` as a legacy link from *Elona*, all learning-based skill formulas, memory caps, and MP calculations in *Elin* utilize **LER (74)**. `INT` is only checked as an animal intelligence threshold in door opening checks (`INT < 5` cannot open closed doors unless in player faction).

---

## 2. Derived Stats & Core Formulas

All character secondary statistics are calculated deterministically in `Chara.cs`, `Card.cs`, and `Stats*.cs`.

### Core Stats Master Formula Table

| Derived Stat              |   Source Property   | Exact Decompiled Mathematical Formula                                                                                                                                                                                                                                              | Key Modifiers & Behavior                                                                                                                                                                           |
| :------------------------ | :-----------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Max HP**                |    `Chara.MaxHP`    | $$\text{MaxHP} = \left\lfloor\left( \frac{(2\text{END} + \text{STR} + \lfloor\frac{\text{WIL}}{2}\rfloor) \times \min(\text{LV}, 25)}{25} + \text{END} + 10 \right) \times \frac{\text{Life}(60)}{100} \times \frac{\text{FactionMult}}{100}\right\rfloor$$                        | Clamped $[1, 10^9]$.<br>$\text{FactionMult} = 100$ (Player/Pets), or $100 + \text{Rarity} \times 300$ (Enemies).<br>Lone Wolf Feat (`1646`) adds $+(\text{EmptySlots} \times \text{FeatLevel})\%$. |
| **Max MP**                |   `StatsMana.max`   | $$\text{MaxMP} = \left\lfloor\left( \frac{(2\text{MAG} + \text{WIL} + \lfloor\frac{\text{LER}}{2}\rfloor) \times \min(\text{LV}, 25)}{25} + \text{MAG} + 10 \right) \times \frac{\text{Mana}(61) - \text{AntiMagic}(93)}{100} \times \frac{\text{FactionMult}}{100}\right\rfloor$$ | Clamped $[1, 10^8]$.<br>$\text{FactionMult} = 100$ (Player/Pets), or $100 + \text{Rarity} \times 250$ (Enemies).<br>Reduced directly by Anti-Magic (`93`).                                         |
| **Max Stamina**           | `StatsStamina.max`  | $$\text{BaseInput} = \text{END} + \sum_{\text{skills}} \text{SkillRank}$$<br>$$\text{MaxStamina} = \left(\max\left(10, \text{curve}(\text{BaseInput}, 30, 10, 60)\right) + 15\right) \times \frac{\text{Vigor}(62)}{100}$$                                                         | Decompiled from `Chara.cs:2249-2263`. Sums base `END` plus total skill base ranks (`vBase` for PC, `ValueWithoutLink` for NPC). Scaled by Vigor (`62`).                                            |
| **Weight Limit**          | `Chara.WeightLimit` | $$\text{Limit (mS)} = \left(500\text{STR} + 250\text{END} + 2000\text{Weightlifting}(207)\right) \times (\text{Feat}_{1411} ? 5 : 1) + 45{,}000$$                                                                                                                                  | Clamped $[1.0\text{s}, 1{,}073{,}741.8\text{s}]$.<br>Base weight allowance is $45.0\text{s}$. Titan Pack feat (`1411`) multiplies capacity by $5\times$.                                           |
| **Defense Value (DV)**    |   `Chara.DV` (64)   | **PC:** $\text{WeaknessMod}(\text{DV})$<br>**NPC:** $\text{WeaknessMod}\left(\text{effLV} + \text{DV} \times \frac{100 + \text{effLV} + \text{Race.DV} \times 5}{100}\right)$                                                                                                      | Where $\text{effLV} = \text{LV} \le 50 ? \text{LV} : 50 + \frac{\text{LV}-50}{10}$.<br>`ConWeakness` cuts positive DV in half or doubles negative DV.                                              |
| **Protection Value (PV)** |   `Chara.PV` (65)   | **PC:** $\text{WeaknessMod}(\text{PV})$<br>**NPC:** $\text{WeaknessMod}\left(\text{effLV} + \text{PV} \times \frac{100 + \text{effLV} + \text{Race.PV} \times 5}{100}\right)$                                                                                                      | Directly reduces physical damage via 2-layer mitigation: hyperbolic percentage cut + flat armor dice roll.                                                                                         |
| **Max Summon**            |  `Chara.MaxSummon`  | $$\text{MaxSummons} = \max\left(1, \lfloor\sqrt{\text{CHA}}\rfloor\right) + \text{Feat}_{1647} + (\text{IsEnemy} ? \text{Rarity} \times 5 : 0)$$                                                                                                                                   | Governs how many simultaneous allied minions can be maintained.                                                                                                                                    |
| **Self Weight**           | `Chara.SelfWeight`  | $$\min(2{,}000{,}000, \text{bio.weight}) \times 1000\text{ mS}$$                                                                                                                                                                                                                   | Scaled by character size, race, and feeding history.                                                                                                                                               |

---

### Special Defensive & Combat Attributes

| ID | Alias | English Name | Type | Effect in Combat |
| :---: | :--- | :--- | :--- | :--- |
| **55** | `PDR` | **Physical Damage Reduction** | Skill / Attr | Percentage reduction against raw incoming physical damage. |
| **56** | `EDR` | **Elemental Damage Reduction** | Skill / Attr | Percentage reduction against elemental damage (Fire, Cold, Lightning, etc.). |
| **57** | `evasionPerfect` | **Perfect Evasion** | Skill / Attr | Flat percentage chance to completely dodge an attack regardless of enemy accuracy. |
| **60** | `life` | **Life** | AttbSpecial | Base HP scaling multiplier (Standard human = 100). |
| **61** | `mana` | **Mana** | AttbSpecial | Base MP scaling multiplier (Standard human = 100). |
| **62** | `vigor` | **Vigor** | AttbSpecial | Stamina capacity multiplier (Standard human = 100). |
| **66** | `HIT` | **Hit Modifier** | AttbWeapon | Flat additive bonus to weapon accuracy (`toHitFix`). |
| **67** | `DMG` | **Damage Modifier** | AttbWeapon | Flat additive bonus to weapon damage roll. |
| **68** | `FPV` | **Fatal PV** | Skill / Attr | Protection against fatal strikes and execution attacks. |
| **92** | `penetration` | **Penetration** | Skill / Attr | Percentage of weapon damage ($0\%\text{–}100\%$) that completely bypasses enemy PV and armor dice. |
| **93** | `antiMagic` | **Anti Magic** | Skill / Attr | Directly subtracts from enemy or self Mana attribute ($61 - 93$). |
| **94** | `dmgDealt` | **All Damage** | Skill / Attr | Percentage multiplier applied to all outgoing damage. |

---

## 3. Speed Mechanics & Action Frequency (`RefreshSpeed`)

Character speed (`_Speed`) determines action pace relative to the player character (`Chara.cs:2093`).

```mermaid
graph TD
    A["Base Speed: Evalue(79) + Evalue(407)/2"] --> B{"Riding / Parasite State?"}
    B -- "Mounted" --> C["Riding Formula vs Mount Speed"]
    B -- "Parasited" --> D["Symbiosis Formula vs Host Speed"]
    B -- "Unmounted" --> E["Use Base Speed"]
    C --> F["Minimum Speed Floor Check:<br>_Speed = max(_Speed, BaseSpeed / 3)"]
    D --> F
    E --> F
    F --> G["Apply Environmental & Status Penalties:<br>• Deep Water (Swimming 200)<br>• Burden (-10% to -100%)<br>• Stamina Exhaustion (-10% to -20%)<br>• Sleep Deprivation (-10% to -20%)"]
```

### Speed Modifiers & Penalty Table

| Condition / Status | Trigger State | Speed Modifier | Mitigation Method |
| :--- | :--- | :---: | :--- |
| **Hard Minimum Floor** | Any combination of debuffs | Floor: $\ge \lfloor\frac{\text{BaseSpeed}}{3}\rfloor$ | Built-in game safety limit (`ValueWithoutLink(79) / 3`). |
| **Burden: Burdened** | Weight $> 100\%$ limit | **$-10\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Strained** | Weight $> 125\%$ limit | **$-20\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Overburdened**| Weight $> 150\%$ limit | **$-30\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Crushed** | Weight $> 200\%$ limit | **$-50\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Immobile** | Weight $> 300\%$ limit | **$-100\%$** | Immediate drop required; cannot move. |
| **Stamina: Tired** | Stamina $\le 0$ | **$-10\%$** | Rest, consume food, or sleep. |
| **Stamina: Exhausted** | Stamina $< -25$ | **$-20\%$** | Rest immediately; actions damage HP. |
| **Sleep: Sleepy** | Sleepiness index $\ge 15$ | **$-10\%$** | Sleep in a bed. |
| **Sleep: Exhausted** | Sleepiness index $\ge 30$ | **$-20\%$** | Sleep in a bed immediately. |
| **Terrain: Deep Water** | Stepping into water | **$-50\%$** | Train Swimming (200) or acquire Levitation. |

---

## 4. Master 65-Skill Catalog

All skills in Elin belong to `category: skill` in `SourceElement.asset`. There are **62 active learnable skills** and **3 unused skills**:

|   ID    | Alias            | English Name        | Japanese Name | Parent Attr | Category | Restrictions / Tags | In-Game Effect & Functional Role                                                       |
| :-----: | :--------------- | :------------------ | :------------ | :---------: | :------: | :------------------ | :------------------------------------------------------------------------------------- |
| **100** | `martial`        | **Martial Art**     | 格闘            |     STR     |  weapon  | —                   | Barehanded combat dice, kicks, punches, and innate armor penetration.                  |
| **101** | `weaponSword`    | **Long Sword**      | 長剣            |     STR     |  weapon  | —                   | Governs longswords, katanas, claymores, and lightsabers.                               |
| **102** | `weaponAxe`      | **Axe**             | 斧             |     STR     |  weapon  | —                   | Governs battleaxes and handaxes; innate lumberjacking boost (+4).                      |
| **103** | `weaponStaff`    | **Staff**           | 杖             |     END     |  weapon  | —                   | Governs staves, dualsabers, and spellcaster hybrid melee.                              |
| **104** | `weaponBow`      | **Bow**             | 弓             |     DEX     |  weapon  | `ranged`            | Governs short bows and long bows; rapid sustained fire with arrows.                    |
| **105** | `weaponGun`      | **Gun**             | 銃             |     PER     |  weapon  | `ranged`            | Governs pistols, rifles, shotguns, and heavy machine guns.                             |
| **106** | `weaponPolearm`  | **Polearm**         | 槍             |     END     |  weapon  | —                   | Governs spears, halberds, and lances; grants innate +1 melee attack range.             |
| **107** | `weaponDagger`   | **Short Sword**     | 短剣            |     DEX     |  weapon  | —                   | Governs daggers and short swords; lightweight, high innate DV/HIT and parrying.        |
| **108** | `throwing`       | **Throwing**        | 投擲            |     DEX     |  combat  | —                   | Governs throwing weapons, boomerangs, darts, shurikens, and slings.                    |
| **109** | `weaponCrossbow` | **Crossbow**        | クロスボウ         |     PER     |  weapon  | `ranged`            | Governs crossbows and heavy arbalests; high single-shot armor penetration.             |
| **110** | `weaponScythe`   | **Scythe**          | 鎌             |     STR     |  weapon  | —                   | Governs scythes and kusarigamas; innate neck hunt execution chance.                    |
| **111** | `weaponBlunt`    | **Mace**            | 鈍器            |     END     |  weapon  | —                   | Governs clubs, maces, hammers, and morningstars; innate mining boost (+3).             |
| **120** | `armorLight`     | **Light Armor**     | 軽装備           |     DEX     |  combat  | —                   | PV and DV mitigation when total armor weight is $\le 30.0\text{s}$.                    |
| **122** | `armorHeavy`     | **Heavy Armor**     | 重装備           |     END     |  combat  | —                   | PV mitigation and damage reduction when total armor weight is $> 30.0\text{s}$.        |
| **123** | `shield`         | **Shield**          | 盾             |     END     |  combat  | —                   | Shield block chance, bash procs, and $10\%$ physical/void mitigation at skill $\ge 5$. |
| **130** | `twohand`        | **Two Handed**      | 両手持ち          |     STR     |  combat  | —                   | $+50\%$ damage multiplier boost, $+25$ flat accuracy, and enchantment amplification.   |
| **131** | `twowield`       | **Dual Wield**      | 二刀流           |     DEX     |  combat  | `guild`             | Mitigates off-hand accuracy penalties when wielding 2 or more melee weapons.           |
| **132** | `tactics`        | **Tactics**         | 戦術            |     PER     |  combat  | `guild`             | Boosts melee damage multiplier: adds directly to `(Parent + Skill/2 + Tactics) / 50`.  |
| **133** | `marksman`       | **Marksman**        | 射撃            |     PER     |  combat  | `guild`             | Boosts ranged damage multiplier and ranged critical hit chance.                        |
| **134** | `eyeofmind`      | **Mind's Eye**      | 心眼            |     PER     |  combat  | `guild`             | Increases critical hit frequency in both melee and ranged combat.                      |
| **135** | `strategy`       | **Strategy**        | 戦略            |     LER     |  combat  | `noPet`             | Tactical battle commands, party positioning, and formation efficiency.                 |
| **150** | `evasion`        | **Evasion**         | 回避            |     PER     |  combat  | —                   | Base defensive dodge chance against melee and ranged physical attacks.                 |
| **151** | `evasionPlus`    | **Greater Evasion** | 見切り           |     PER     |  combat  | `guild`             | Guaranteed dodge against attacks where attacker accuracy is outmatched.                |
| **152** | `stealth`        | **Stealth**         | 隠密            |     PER     | general  | —                   | Decreases monster detection radius and enables stealth assassination strikes.          |
| **200** | `swimming`       | **Swimming**        | 水泳            |     END     | general  | `noRodwyn`          | Eliminates movement penalties and drowning damage in water tiles.                      |
| **207** | `weightlifting`  | **Weightlifting**   | 重量上げ          |     STR     | general  | —                   | Directly expands carrying capacity: adds $+2.0\text{s}$ per skill level.               |
| **210** | `spotting`       | **Spot Hidden**     | 探索            |     PER     | stealth  | —                   | Reveals hidden traps, secret doors, burrows, and concealed floor items.                |
| **220** | `mining`         | **Mining**          | 採掘            |     STR     |  labor   | `noPet`             | Ore yield, mining speed, and quality of harvested minerals and gems.                   |
| **225** | `lumberjack`     | **Lumberjacking**   | 木こり           |     END     |  labor   | `noPet`             | Tree felling speed, log yield, and quality of wood harvested.                          |
| **226** | `riding`         | **Riding**          | 乗馬            |     WIL     | general  | `noPet`             | Reduces mounted speed and accuracy penalties when riding pets or steeds.               |
| **227** | `parasite`       | **Symbiosis**       | 共生            |     CHA     | general  | `noPet`             | Enables mounting or being mounted by parasite entities without speed collapse.         |
| **230** | `digging`        | **Digging**         | 穴掘り           |     STR     |  labor   | `noPet`             | Trench digging, terrain excavation, and shovel terraforming speed.                     |
| **235** | `milking`        | **Milking**         | 乳搾り           |     WIL     |  labor   | `unused`            | *Unimplemented in vanilla gameplay.*                                                   |
| **237** | `taming`         | **Taming**          | 調教            |     END     |  labor   | `noPet`             | Animal pacification, livestock breeding efficiency, and pet capture rates.             |
| **240** | `travel`         | **Travel**          | 旅歩き           |     WIL     | general  | `guild`             | Decreases in-game minutes consumed per tile when traversing the overworld.             |
| **241** | `music`          | **Music**           | 演奏            |     CHA     | general  | `noPet`             | Performance tip earnings, audience satisfaction, and avoiding thrown rocks.            |
| **242** | `climbing`       | **Climbing**        | クライミング        |     END     | general  | `unused`            | *Unimplemented in vanilla gameplay.*                                                   |
| **245** | `fishing`        | **Fishing**         | 釣り            |     WIL     |  labor   | —                   | Fish bite frequency, rare catch chances, and fish weight scaling.                      |
| **250** | `gathering`      | **Gathering**       | 採取            |     LER     |  labor   | `noPet`             | Foraging yield for wild herbs, mushrooms, seeds, and plants.                           |
| **255** | `carpentry`      | **Carpentry**       | 木工            |     STR     |  craft   | `noPet`             | Wood crafting recipe success, furniture quality, and material conservation.            |
| **256** | `blacksmith`     | **Blacksmith**      | 鍛冶            |     STR     |  craft   | `noPet`             | Metal forging recipe success, equipment quality, and hammer crafting.                  |
| **257** | `alchemy`        | **Alchemy**         | 錬金            |     LER     |  craft   | `noPet`             | Potion brewing, transmutations, dye crafting, and chemical compounding.                |
| **258** | `sculpture`      | **Sculpting**       | 彫刻            |     END     |  craft   | `noPet`             | Stone carving, statue craftsmanship, and masonry construction.                         |
| **259** | `jewelry`        | **Jewelry**         | 宝石細工          |     DEX     |  craft   | `noPet`             | Gem cutting, ring/amulet crafting, and ornamental value enhancements.                  |
| **260** | `weaving`        | **Weaving**         | 裁縫            |     DEX     |  craft   | `noPet`             | Cloth weaving, tailoring garments, bed crafting, and leatherwork.                      |
| **261** | `handicraft`     | **Crafting**        | 製作            |     DEX     |  craft   | `noPet`             | General handicraft recipe completion, tool assembly, and workshop speed.               |
| **280** | `lockpicking`    | **Lockpicking**     | 鍵開け           |     DEX     | stealth  | `noPet`             | Lockpick success rate on chests and doors; reduces lockpick breakage.                  |
| **281** | `stealing`       | **Pickpocket**      | 窃盗            |     DEX     | stealth  | `guild`             | Pickpocketing success chance; reduces guard notice and karma penalties.                |
| **285** | `reading`        | **Literacy**        | 読書            |     LER     | general  | —                   | Ancient book deciphering success, spellbook reading, and scroll comprehension.         |
| **286** | `farming`        | **Farming**         | 農業            |     END     |  labor   | `noPet`             | Crop growth rate, harvest yield, seed reproduction, and blight resistance.             |
| **287** | `cooking`        | **Cooking**         | 料理            |     LER     |  craft   | `noPet`             | Dish quality, taste ratings, nutrient preservation, and preventing burnt food.         |
| **288** | `building`       | **Construction**    | 建築            |     END     |  craft   | `unused`            | *Unimplemented in vanilla gameplay.*                                                   |
| **289** | `appraising`     | **Appraising**      | 鑑定            |     LER     | general  | `merchant`          | Passive identification rate of unappraised gear, scrolls, and potions.                 |
| **290** | `anatomy`        | **Anatomy**         | 解剖学           |     LER     | general  | —                   | Monster corpse drop rate, meat harvesting quality, and butchery yields.                |
| **291** | `negotiation`    | **Negotiation**     | 交渉術           |     CHA     |   mind   | `guild`             | Reduces merchant purchase prices and increases shop selling buy-back rates.            |
| **292** | `investing`      | **Investing**       | 投資            |     CHA     |   mind   | `noPet`             | Increases merchant investment returns, raising shop rank and item tier.                |
| **293** | `disarmTrap`     | **Disarm Trap**     | 罠解体           |     DEX     | stealth  | —                   | Disarming detected ground traps to collect components without triggering them.         |
| **300** | `regeneration`   | **Regeneration**    | 自然治癒          |     END     | general  | —                   | Passive HP recovery rate per turn tick.                                                |
| **301** | `meditation`     | **Meditation**      | 瞑想            |     WIL     |   mind   | —                   | Passive MP recovery rate per turn tick.                                                |
| **302** | `controlmana`    | **Control Magic**   | 魔力制御          |     MAG     |   mind   | `guild`             | Prevents offensive area-of-effect spells from harming companions and allies.           |
| **303** | `manaCapacity`   | **Magic Capacity**  | 魔力の限界         |     MAG     |   mind   | `guild`             | Mitigates mana backfire damage when overcasting spells at $\text{MP} < 0$.             |
| **304** | `casting`        | **Casting**         | 詠唱            |     MAG     |   mind   | —                   | Spellcasting success rate and lowers spell failure penalties.                          |
| **305** | `magicDevice`    | **Magic Device**    | 魔道具           |     MAG     | stealth  | —                   | Wand, rod, and scroll charges power, damage, and success rate.                         |
| **306** | `faith`          | **Faith**           | 信仰            |     WIL     |   mind   | `noRodwyn`          | Deity favor accumulation rate, piety cap, and divine blessing potency.                 |
| **307** | `memorization`   | **Memorization**    | 暗記            |     LER     |   mind   | `guild`             | Increases spell stock gained per spellbook read and raises maximum stock.              |

---

## 5. Skill Learning & Training Pipelines

### 1. Player Character (PC)
- **Trainers (`TraitTrainer.cs`)**: The player pays Platinum Coins to guild/town trainers. Trainers teach unlearned skills (`CalcPlat.Learn()`) matching their specialty (Fighter, Mage, Thief, Merchant).
- **Skill Manuals (`TraitBookSkill.cs`)**: Reading a skill manual grants the skill immediately (`elements.Learn(idEle)`) if unlearned, or awards potential and EXP if already known.
- **Skill Potential**: Governs experience absorption rate. Potential decays upon skill level-up and is refreshed via Platinum Coin training at trainers.

### 2. Companions & Pets
- Pets cannot visit guild trainers independently; their skill acquisition is achieved via gene engineering (`DNA.cs`), food consumption nutrient profiles, or training orders issued by the player.
