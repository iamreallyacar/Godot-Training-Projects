# Elin Attributes, Derived Stats & Skills System Breakdown

Reference notes investigated and decompiled from Elin source code and game data (`SourceElement.asset`, `Chara.cs`, `Card.cs`, `StatsMana.cs`, `StatsStamina.cs`, `StatsBurden.cs`, `AttackProcess.cs`, `DNA.cs`, `TraitTrainer.cs`, `TraitBookSkill.cs`) located in `/home/amia/Dissect/elin/src/Elin/`.

---

## 1. Primary Attributes Catalog

Elin defines 10 primary character attributes in `SourceElement.asset` (`type: AttbMain`, `category: attribute`). Every attribute governs specific skills, scales secondary derived stats (HP, MP, Stamina, Carrying Capacity, Evasion), and directly impacts combat calculations.

| ID | Alias | English Name | Japanese Name | Primary Function & Scaling Roles | Related Skills Count |
| :---: | :--- | :--- | :--- | :--- | :---: |
| **70** | `STR` | **Strength** | 筋力 | Melee weapon damage (Swords, Axes, Scythes, Martial Arts), Two-Handed bonus, Carrying capacity, Throwing damage, Digging/Mining. | 10 |
| **71** | `END` | **Endurance** | 耐久 | Max HP scaling, Heavy Armor efficiency, Shield blocking, Staves, Polearms, Maces, Taming, Farming, Stamina resilience. | 11 |
| **72** | `DEX` | **Dexterity** | 器用 | Accuracy for melee, bows & throwing; Short swords, Dual wielding, Light armor efficiency, Crafting & Stealth skills, PV armor mitigation bonus. | 11 |
| **73** | `PER` | **Perception** | 感覚 | Accuracy for firearms & crossbows, base Evasion (`PER / 3`), Tactics, Marksman, Mind's Eye (critical hit rate), Stealth detection. | 9 |
| **74** | `LER` | **Learning** | 習得 | Max MP scaling, Strategy, Alchemy, Cooking, Anatomy, Item appraisal, Reading & Spell stock memorization. | 8 |
| **75** | `WIL` | **Will** | 意志 | Max HP & MP secondary scaling, Cane weapon accuracy, Riding, Travel, Fishing, MP recovery (Meditation), Deity piety (Faith). | 5 |
| **76** | `MAG` | **Magic** | 魔力 | Primary Max MP scaling, Spell damage & casting success, Magic capacity, Mana burn prevention (Control Magic), Magic devices. | 4 |
| **77** | `CHA` | **Charisma** | 魅力 | Max summoned minions (`sqrt(CHA)`), Symbiosis/parasite handling, Music performance, Negotiation, Shop investment & trade prices. | 4 |
| **78** | `LUC` | **Luck** | 運 | [Dice Advantage / Disadvantage](file:///data/data/com.termux/files/home/storage/shared/Godot-Training-Projects/Elin-Research/Luck.md) (weapon & ammo damage skewing, PV damage mitigation re-rolls), gamble chest jackpot chance, equipment curse resistance. | 0 |
| **79** | `SPD` | **Speed** | 速度 | Turn frequency & world simulation rate, movement rate, evasion from multi-attacks. | 0 |

> [!NOTE]
> **Legacy Attribute `INT` (ID 80 / Intelligence):**
> While `INT` exists in `Card.cs:2426` as a legacy link from *Elona*, all learning-based skill formulas, memory caps, and MP calculations in *Elin* utilize **LER (74)**. `INT` is only checked as an animal intelligence threshold in door opening checks (`INT < 5` cannot open closed doors unless in player faction).

---

## 2. Derived Stats & Core Formulas

All character secondary statistics are calculated deterministically in `Chara.cs`, `Card.cs`, and `Stats*.cs`.

### Core Stats Master Formula Table

| Derived Stat | Element ID / Source | Exact Decompiled Mathematical Formula | Key Modifiers & Behavior |
| :--- | :---: | :--- | :--- |
| **Max HP** | `Chara.MaxHP` | $$\text{MaxHP} = \left\lfloor\left( \frac{(2\text{END} + \text{STR} + \lfloor\frac{\text{WIL}}{2}\rfloor) \times \min(\text{LV}, 25)}{25} + \text{END} + 10 \right) \times \frac{\text{Life}(60)}{100} \times \frac{\text{FactionMult}}{100}\right\rfloor$$ | Clamped $[1, 10^9]$.<br>$\text{FactionMult} = 100$ (Player/Pets), or $100 + \text{Rarity} \times 300$ (Enemies).<br>Lonely Wolf Feat (`1646`) adds $+(\text{EmptySlots} \times \text{FeatLevel})\%$. |
| **Max MP** | `StatsMana.max` | $$\text{MaxMP} = \left\lfloor\left( \frac{(2\text{MAG} + \text{WIL} + \lfloor\frac{\text{LER}}{2}\rfloor) \times \min(\text{LV}, 25)}{25} + \text{MAG} + 10 \right) \times \frac{\text{Mana}(61) - \text{AntiMagic}(93)}{100} \times \frac{\text{FactionMult}}{100}\right\rfloor$$ | Clamped $[1, 10^8]$.<br>$\text{FactionMult} = 100$ (Player/Pets), or $100 + \text{Rarity} \times 250$ (Enemies).<br>Reduced directly by Anti-Magic (`93`). |
| **Max Stamina** | `StatsStamina.max` | $$\text{MaxStamina} = \left(\max\left(10, \text{Curve}\left(\sum \text{Skills}, 30, 10, 60\right)\right) + 15\right) \times \frac{\text{Vigor}(62)}{100}$$ | Sums all base skill levels (`vBase`). Baseline is $\sim 25\text{–}45$. Scaled by Vigor (`62`). |
| **Weight Limit** | `Chara.WeightLimit` | $$\text{Limit (mS)} = \left(500\text{STR} + 250\text{END} + 2000\text{Weightlifting}(207)\right) \times (\text{Feat}_{1411} ? 5 : 1) + 45{,}000$$ | Clamped $[1.0\text{s}, 1{,}073{,}741.8\text{s}]$.<br>Base weight allowance is $45.0\text{s}$. Titan Pack feat (`1411`) multiplies capacity by $5\times$. |
| **Defense Value (DV)** | `Chara.DV` (64) | **PC:** $\text{WeaknessMod}(\text{DV})$<br>**NPC:** $\text{WeaknessMod}\left(\text{effLV} + \text{DV} \times \frac{100 + \text{effLV} + \text{Race.DV} \times 5}{100}\right)$ | Where $\text{effLV} = \text{LV} \le 50 ? \text{LV} : 50 + \frac{\text{LV}-50}{10}$.<br>`ConWeakness` cuts positive DV in half or doubles negative DV. |
| **Protection Value (PV)** | `Chara.PV` (65) | **PC:** $\text{WeaknessMod}(\text{PV})$<br>**NPC:** $\text{WeaknessMod}\left(\text{effLV} + \text{PV} \times \frac{100 + \text{effLV} + \text{Race.PV} \times 5}{100}\right)$ | Directly reduces physical damage via 2-layer mitigation: hyperbolic percentage cut + flat armor dice roll. |
| **Max Summon** | `Chara.MaxSummon` | $$\text{MaxSummons} = \max\left(1, \lfloor\sqrt{\text{CHA}}\rfloor\right) + \text{Feat}_{1647} + (\text{IsEnemy} ? \text{Rarity} \times 5 : 0)$$ | Governs how many simultaneous allied minions can be maintained. |
| **Self Weight** | `Chara.SelfWeight` | $$\min(2{,}000{,}000, \text{bio.weight}) \times 1000\text{ mS}$$ | Scaled by character size, race, and feeding history. |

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

Character speed (`_Speed`) determines the action pace relative to the player character (`Chara.cs:2093`).

```
                    [ Base Speed: Evalue(79) + Evalue(407)/2 ]
                                       │
           ┌───────────────────────────┼───────────────────────────┐
           ▼                           ▼                           ▼
       [ Mounted ]               [ Parasited ]                [ Unmounted ]
   Riding formula vs mount      Symbiosis formula vs host     Use base speed
           │                           │                           │
           └───────────────────────────┼───────────────────────────┘
                                       │
                                       ▼
                       [ Minimum Speed Floor Check ]
                      _Speed = max(_Speed, BaseSpeed / 3)
                                       │
                                       ▼
                     [ Battlefield & Status Modifiers ]
               • Deep Water / Underwater (Mitigated by Swimming 200)
               • Encumbrance / Burden Level (-10% to -50% / -100%)
               • Stamina Exhaustion (-10% to -20%)
               • Sleep Deprivation (-10% to -20%)
```

### Speed Modifiers & Penalty Table

| Condition / Status | Trigger State | Speed Modifier | Mitigation Method |
| :--- | :--- | :---: | :--- |
| **Hard Minimum Floor** | Any combination of debuffs | Floor: $\ge \lfloor\frac{\text{BaseSpeed}}{3}\rfloor$ | Built-in game safety limit (`ValueWithoutLink(79) / 3`). |
| **Burden: Burdened** | Weight $> 100\%$ limit | **$-10\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Strained** | Weight $> 125\%$ limit | **$-20\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Overburdened**| Weight $> 150\%$ limit | **$-30\%$** | Raise STR/END or train Weightlifting (207). |
| **Burden: Crushed** | Weight $> 200\%$ limit | **PC: $-50\%$ \| NPC: $-100\%$** | Unload inventory or store in heavy containers. |
| **Stamina: Very Tired** | Stamina Phase 1 | **$-10\%$** (PC only) | Rest, sleep, or consume stamina potions. |
| **Stamina: Exhausted** | Stamina Phase 0 ($< 0$) | **$-20\%$** (PC only) | Rest immediately; actions at $<0$ deal HP recoil. |
| **Sleepiness: Tired** | Sleepiness Phase 2 | **$-10\%$** (PC only) | Sleep in a bed or take a nap. |
| **Sleepiness: Exhausted**| Sleepiness Phase 3 | **$-20\%$** (PC only) | Sleep in a bed immediately. |
| **Underwater / Deep Water**| Non-snow water tile without levitation | Down to **$-50\%$** | Levitation (spell/feat), Swimming skill (200), Water feat (1252). |
| **Heavy Armor Burden** | Armor weight $> 30.0\text{s}$ with Feat `1209` | **$-25$ flat speed** | Feather scrolls or lighten armor. |

---

## 4. Resource Depletion & Backfire Recoil

### A. Mana Overcasting & Backfire (`StatsMana.cs`)
When mana drops below zero ($\text{MP} < 0$), the character triggers **Mana Backfire**:
$$\text{Backfire Damage} = \frac{-\text{MP} \times 400}{100 + \text{MagicCapacity}(303) \times 10}$$
- **Mana Reaction Feat (`1201`)**: Reduces backfire damage to $\frac{1}{3}$ (`num /= 3`).
- **NPC Recoil**: NPCs take $\frac{1}{5}$ backfire damage (`num /= 5`).
- **Damage Type**: Dealt directly as pure internal damage (`DamageHP(num, 921, 100, AttackSource.ManaBackfire)`).
- **Skill Training**: Surviving mana backfire awards instant Magic Capacity experience:
  $$\text{Exp} = \text{clamp}(-\Delta\text{MP} \times 10,\; 10,\; 200)$$

### B. Stamina Exhaustion & Fatigue Recoil (`StatsStamina.cs`)
When stamina drops below zero ($\text{SP} < 0$):
- Every further stamina-consuming action deals direct HP damage equal to the negative deficit:
  $$\text{Fatigue Damage} = -\text{StaminaValue}$$
- Damage source is marked as `AttackSource.Fatigue`.

---

## 5. Resistances Catalog

Elin includes 20 elemental and condition resistances defined in `SourceElement.asset` (`category: resist` / `type: Resistance`, `group: SKILL`).

| ID | Alias | English Name | Japanese Name | Description & Mitigated Damage |
| :---: | :--- | :--- | :--- | :--- |
| **950** | `resFire` | **Fire Resistance** | 火炎耐性 | Mitigates fire breath, burning ground, and item incineration damage. |
| **951** | `resCold` | **Cold Resistance** | 冷気耐性 | Mitigates ice attacks, freezing status, and potion shattering. |
| **952** | `resLightning` | **Lightning Resistance** | 電撃耐性 | Mitigates electric shocks, lightning spells, and paralysis chance. |
| **953** | `resDarkness` | **Darkness Resistance** | 暗黒耐性 | Mitigates shadow damage and reduces blindness duration. |
| **954** | `resMind` | **Mind Resistance** | 精神耐性 | Mitigates mental attacks, insomnia, and sanity loss. |
| **955** | `resPoison` | **Poison Resistance** | 毒耐性 | Mitigates poison attacks, toxic puddles, and food poisoning. |
| **956** | `resNether` | **Nether Resistance** | 地獄耐性 | Mitigates nether damage and vampire life-drain attacks. |
| **957** | `resSound` | **Sound Resistance** | 音耐性 | Mitigates sonic booms, shrieks, and confusion/dim duration. |
| **958** | `resNerve` | **Nerve Resistance** | 神経耐性 | Mitigates nerve damage and paralysis duration. |
| **959** | `resChaos` | **Chaos Resistance** | 混沌耐性 | Mitigates random chaos afflictions, mutations, and debuffs. |
| **960** | `resHoly` | **Holy Resistance** | 聖なる耐性 | Mitigates holy smites, exorcism, and divine wrath damage. |
| **961** | `resMagic` | **Magic Resistance** | 魔法耐性 | Mitigates non-elemental pure arcane spells and magical explosions. |
| **962** | `resEther` | **Ether Resistance** | エーテル耐性 | Slows Ether Disease progression and etherwind exposure rate. |
| **963** | `resAcid` | **Acid Resistance** | 酸耐性 | Prevents equipment corrosion and mitigates acidic puddle damage. |
| **964** | `resCut` | **Cut Resistance** | 切断耐性 | Mitigates slashing wounds, cleaving, and bleeding status. |
| **965** | `resImpact` | **Impact Resistance** | 衝撃耐性 | Mitigates crushing blunt force and wall knockdown impact. |
| **970** | `resDecay` | **Rot Resistance** | 腐敗耐性 | Mitigates necrotic rot, spoiled food penalties, and festering debuffs. |
| **971** | `resDamage` | **Damage Resistance** | ダメージ耐性 | Universal flat damage mitigation across all incoming attack sources. |
| **972** | `resCurse` | **Curse Resistance** | 呪い耐性 | Protects against equipment cursing, hexes, and dark whisper procs. |
| **973** | `resCat` | **Cat Resistance** | 猫耐性 | Special playful resistance against feline charms and cat-based attacks. |

---

## 6. Complete 65-Skill Catalog

All skills in Elin belong to `category: skill` in `SourceElement.asset`. There are **62 active learnable skills** and **3 unused skills**.

| ID | Alias | English Name | Japanese Name | Parent Attr | Subcategory | Restrictions / Tags | In-Game Effect & Functional Role |
| :---: | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| **100** | `martial` | **Martial Art** | 格闘 | STR | weapon | — | Barehanded combat dice, kicks, punches, and innate armor penetration. |
| **101** | `weaponSword` | **Long Sword** | 長剣 | STR | weapon | — | Governs longswords, katanas, claymores, and lightsabers. |
| **102** | `weaponAxe` | **Axe** | 斧 | STR | weapon | — | Governs battleaxes and handaxes; innate lumberjacking boost (+4). |
| **103** | `weaponStaff` | **Staff** | 杖 | END | weapon | — | Governs staves, dualsabers, and spellcaster hybrid melee. |
| **104** | `weaponBow` | **Bow** | 弓 | DEX | weapon | `ranged` | Governs short bows and long bows; rapid sustained fire with arrows. |
| **105** | `weaponGun` | **Gun** | 銃 | PER | weapon | `ranged` | Governs pistols, rifles, shotguns, and heavy machine guns. |
| **106** | `weaponPolearm` | **Polearm** | 槍 | END | weapon | — | Governs spears, halberds, and lances; grants innate +1 melee attack range. |
| **107** | `weaponDagger` | **Short Sword** | 短剣 | DEX | weapon | — | Governs daggers and short swords; lightweight, high innate DV/HIT and parrying. |
| **108** | `throwing` | **Throwing** | 投擲 | DEX | combat | — | Governs throwing weapons, boomerangs, darts, shurikens, and slings. |
| **109** | `weaponCrossbow`| **Crossbow** | クロスボウ | PER | weapon | `ranged` | Governs crossbows and heavy arbalests; high single-shot armor penetration. |
| **110** | `weaponScythe` | **Scythe** | 鎌 | STR | weapon | — | Governs scythes and kusarigamas; innate neck hunt execution chance. |
| **111** | `weaponBlunt` | **Mace** | 鈍器 | END | weapon | — | Governs clubs, maces, hammers, and morningstars; innate mining boost (+3). |
| **120** | `armorLight` | **Light Armor** | 軽装備 | DEX | combat | — | PV and DV mitigation when total armor weight is $\le 30.0\text{s}$. |
| **122** | `armorHeavy` | **Heavy Armor** | 重装備 | END | combat | — | PV mitigation and damage reduction when total armor weight is $> 30.0\text{s}$. |
| **123** | `shield` | **Shield** | 盾 | END | combat | — | Shield block chance, bash procs, and $10\%$ physical/void mitigation at skill $\ge 5$. |
| **130** | `twohand` | **Two Handed** | 両手持ち | STR | combat | — | $+50\%$ damage multiplier boost, $+25$ flat accuracy, and enchantment amplification. |
| **131** | `twowield` | **Dual Wield** | 二刀流 | DEX | combat | `guild` | Mitigates off-hand accuracy penalties when wielding 2 or more melee weapons. |
| **132** | `tactics` | **Tactics** | 戦術 | PER | combat | `guild` | Boosts melee damage multiplier: adds directly to `(Parent + Skill/2 + Tactics) / 50`. |
| **133** | `marksman` | **Marksman** | 射撃 | PER | combat | `guild` | Boosts ranged damage multiplier and ranged critical hit chance. |
| **134** | `eyeofmind` | **Mind's Eye** | 心眼 | PER | combat | `guild` | Increases critical hit frequency in both melee and ranged combat. |
| **135** | `strategy` | **Strategy** | 戦略 | LER | combat | `noPet` | Tactical battle commands, party positioning, and formation efficiency. |
| **150** | `evasion` | **Evasion** | 回避 | PER | combat | — | Base defensive dodge chance against melee and ranged physical attacks. |
| **151** | `evasionPlus` | **Greater Evasion**| 見切り | PER | combat | `guild` | Guaranteed dodge against attacks where attacker accuracy is outmatched. |
| **152** | `stealth` | **Stealth** | 隠密 | PER | general | — | Decreases monster detection radius and enables stealth assassination strikes. |
| **200** | `swimming` | **Swimming** | 水泳 | END | general | `noRodwyn` | Eliminates movement penalties and drowning damage in water tiles. |
| **207** | `weightlifting`| **Weightlifting** | 重量上げ | STR | general | — | Directly expands carrying capacity: adds $+2.0\text{s}$ per skill level. |
| **210** | `spotting` | **Spot Hidden** | 探索 | PER | stealth | — | Reveals hidden traps, secret doors, burrows, and concealed floor items. |
| **220** | `mining` | **Mining** | 採掘 | STR | labor | `noPet` | Ore yield, mining speed, and quality of harvested minerals and gems. |
| **225** | `lumberjack` | **Lumberjacking** | 木こり | END | labor | `noPet` | Tree felling speed, log yield, and quality of wood harvested. |
| **226** | `riding` | **Riding** | 乗馬 | WIL | general | `noPet` | Reduces mounted speed and accuracy penalties when riding pets or steeds. |
| **227** | `parasite` | **Symbiosis** | 共生 | CHA | general | `noPet` | Enables mounting or being mounted by parasite entities without speed collapse. |
| **230** | `digging` | **Digging** | 穴掘り | STR | labor | `noPet` | Trench digging, terrain excavation, and shovel terraforming speed. |
| **235** | `milking` | **Milking** | 乳搾り | WIL | labor | `unused` | *Unimplemented in vanilla gameplay.* |
| **237** | `taming` | **Taming** | 調教 | END | labor | `noPet` | Animal pacification, livestock breeding efficiency, and pet capture rates. |
| **240** | `travel` | **Travel** | 旅歩き | WIL | general | `guild` | Decreases in-game minutes consumed per tile when traversing the overworld. |
| **241** | `music` | **Music** | 演奏 | CHA | general | `noPet` | Performance tip earnings, audience satisfaction, and avoiding thrown rocks. |
| **242** | `climbing` | **Climbing** | クライミング | END | general | `unused` | *Unimplemented in vanilla gameplay.* |
| **245** | `fishing` | **Fishing** | 釣り | WIL | labor | — | Fish bite frequency, rare catch chances, and fish weight scaling. |
| **250** | `gathering` | **Gathering** | 採取 | LER | labor | `noPet` | Foraging yield for wild herbs, mushrooms, seeds, and plants. |
| **255** | `carpentry` | **Carpentry** | 木工 | STR | craft | `noPet` | Wood crafting recipe success, furniture quality, and material conservation. |
| **256** | `blacksmith` | **Blacksmith** | 鍛冶 | STR | craft | `noPet` | Metal forging recipe success, equipment quality, and hammer crafting. |
| **257** | `alchemy` | **Alchemy** | 錬金 | LER | craft | `noPet` | Potion brewing, transmutations, dye crafting, and chemical compounding. |
| **258** | `sculpture` | **Sculpting** | 彫刻 | END | craft | `noPet` | Stone carving, statue craftsmanship, and masonry construction. |
| **259** | `jewelry` | **Jewelry** | 宝石細工 | DEX | craft | `noPet` | Gem cutting, ring/amulet crafting, and ornamental value enhancements. |
| **260** | `weaving` | **Weaving** | 裁縫 | DEX | craft | `noPet` | Cloth weaving, tailoring garments, bed crafting, and leatherwork. |
| **261** | `handicraft` | **Crafting** | 製作 | DEX | craft | `noPet` | General handicraft recipe completion, tool assembly, and workshop speed. |
| **280** | `lockpicking` | **Lockpicking** | 鍵開け | DEX | stealth | `noPet` | Lockpick success rate on chests and doors; reduces lockpick breakage. |
| **281** | `stealing` | **Pickpocket** | 窃盗 | DEX | stealth | `guild` | Pickpocketing success chance; reduces guard notice and karma penalties. |
| **285** | `reading` | **Literacy** | 読書 | LER | general | — | Ancient book deciphering success, spellbook reading, and scroll comprehension. |
| **286** | `farming` | **Farming** | 農業 | END | labor | `noPet` | Crop growth rate, harvest yield, seed reproduction, and blight resistance. |
| **287** | `cooking` | **Cooking** | 料理 | LER | craft | `noPet` | Dish quality, taste ratings, nutrient preservation, and preventing burnt food. |
| **288** | `building` | **Construction** | 建築 | END | craft | `unused` | *Unimplemented in vanilla gameplay.* |
| **289** | `appraising` | **Appraising** | 鑑定 | LER | general | `merchant` | Passive identification rate of unappraised gear, scrolls, and potions. |
| **290** | `anatomy` | **Anatomy** | 解剖学 | LER | general | — | Monster corpse drop rate, meat harvesting quality, and butchery yields. |
| **291** | `negotiation` | **Negotiation** | 交渉術 | CHA | mind | `guild` | Reduces merchant purchase prices and increases shop selling buy-back rates. |
| **292** | `investing` | **Investing** | 投資 | CHA | mind | `noPet` | Increases merchant investment returns, raising shop rank and item tier. |
| **293** | `disarmTrap` | **Disarm Trap** | 罠解体 | DEX | stealth | — | Disarming detected ground traps to collect components without triggering them. |
| **300** | `regeneration`| **Regeneration** | 自然治癒 | END | general | — | Passive HP recovery rate per turn tick. |
| **301** | `meditation` | **Meditation** | 瞑想 | WIL | mind | — | Passive MP recovery rate per turn tick. |
| **302** | `controlmana` | **Control Magic**| 魔力制御 | MAG | mind | `guild` | Prevents offensive area-of-effect spells from harming companions and allies. |
| **303** | `manaCapacity`| **Magic Capacity**| 魔力の限界 | MAG | mind | `guild` | Mitigates mana backfire damage when overcasting spells at $\text{MP} < 0$. |
| **304** | `casting` | **Casting** | 詠唱 | MAG | mind | — | Spellcasting success rate and lowers spell failure penalties. |
| **305** | `magicDevice` | **Magic Device** | 魔道具 | MAG | stealth | — | Wand, rod, and scroll charges power, damage, and success rate. |
| **306** | `faith` | **Faith** | 信仰 | WIL | mind | `noRodwyn` | Deity favor accumulation rate, piety cap, and divine blessing potency. |
| **307** | `memorization`| **Memorization** | 暗記 | LER | mind | `guild` | Increases spell stock gained per spellbook read and raises maximum stock. |

---

## 7. Skill Learning & Training Pipelines

### 1. Player Character (PC)
- **Trainers (`TraitTrainer.cs`)**: The player pays Platinum Coins to trainers in towns or guilds. Trainers teach unlearned skills (`CalcPlat.Learn()`) matching their specialty (Fighter, Mage, Thief, Merchant).
- **Skill Manuals (`TraitBookSkill.cs`)**: Reading a skill manual grants the skill immediately (`elements.Learn(idEle)`) if unlearned, or awards potential/EXP if already known.

### 2. Companions & Pets
- **Skill Manuals**: Companions can read skill manuals given to them.
- **Pet Growth Upgrades (`Chara.UpgradePet`)**: Upon leveling up, companions can select any skill that does **not** have the `noPet` tag (`!row.tag.Contains("noPet")`).
- **Gene Engineering (`DNA.Apply`)**: Splicing DNA from a donor character bypasses all `noPet` restrictions, allowing pets to acquire craft, labor, and guild skills.
