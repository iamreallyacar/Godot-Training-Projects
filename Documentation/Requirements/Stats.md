# Stats

Each stat does one thing (e.g. Atk only affects physical damage), unlike Elin where one attribute affects many stats.

## Combat Stats

How Acc, Eva and Res apply to attacks is in [[Requirements/Hit Rules]].

| ID     | Requirements                                                                                                          | Priority    |
| ------ | --------------------------------------------------------------------------------------------------------------------- | ----------- |
| STA-1  | HP / Max HP: reaching 0 HP defeats the character                                                                      | Implemented |
| STA-2  | SP (spirit) / Max SP: spent to cast spells and mystical arts (see [[Requirements/Cultivation#Magic and Cultivation]]) | Medium      |
| STA-3  | Atk: physical damage                                                                                                  | Implemented |
| STA-4  | Def: physical defence                                                                                                 | Implemented |
| STA-5  | Acc: accuracy of physical attacks, melee and ranged (not magic)                                                       | Implemented |
| STA-6  | Eva: evasion against physical attacks, melee and ranged (not magic)                                                   | Implemented |
| STA-7  | Mys: mystic damage, the strength of spells and mystical arts                                                          | Medium      |
| STA-8  | Res: resistance, defence against spells and mystical arts                                                             | Medium      |
| STA-9  | Spd: how fast the character gains energy to act (see [[Requirements/World#Turn System]])                              | Implemented |
| STA-10 | Potential: an individual stat or skill's levelling speed multiplier (see `PRG-4`, raised by cultivation, see `TIR-2`) | Medium      |

## Survival Stats

| ID     | Requirements                                                                 | Priority |
| ------ | ---------------------------------------------------------------------------- | -------- |
| STA-11 | Stamina / Max Stamina: consumed when performing action, restored by sleeping | Medium   |
| STA-12 | Hunger / Max Hunger: drains over time, restored by eating food               | Medium   |
| STA-13 | Sleep / Max Sleep: drains over time, restored by sleeping                    | Medium   |

## Element Affinity

| ID     | Requirements                                   | Priority |
| ------ | ---------------------------------------------- | -------- |
| STA-14 | Five elements: Fire, Water, Earth, Metal, Wood | Medium   |

## General Stats

| ID     | Requirements                                                                     | Priority    |
| ------ | -------------------------------------------------------------------------------- | ----------- |
| STA-15 | Luk: luck                                                                        | Medium      |
| STA-16 | Cha: charisma                                                                    | Medium      |
| STA-17 | Luk, Spd, Acc, Eva, and Element affinities cannot be leveled up by skills or food | Implemented |

### Stat & Attribute Catalog

| Stat | Key | Category | Primary Function | Source / Depletion / Levelling | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Health** | HP / Max HP | Combat (Vital) | Life pool; reaching 0 defeats character | Restored by rest, food, items; leveled via associated skills/food; +10 per attribute level | Implemented |
| **Spirit** | SP / Max SP | Combat (Vital) | Consumed to cast spells and mystical arts | Restored by sleep, meditation; leveled via associated skills/food; +1 per attribute level | Medium |
| **Stamina** | STM / Max Stamina | Survival | Consumed by movement and harvesting | Restored by sleeping; leveled via associated skills/food; +1 per attribute level | Medium |
| **Hunger** | HNG / Max Hunger | Survival | Drains over time; causes starvation penalties | Restored by eating food | Medium |
| **Sleep** | SLP / Max Sleep | Survival | Drains over time; causes fatigue penalties | Restored by sleeping | Medium |
| **Attack** | Atk | Combat | Scales physical damage | Leveled via associated skills/food; +1 per attribute level | Implemented |
| **Defense**| Def | Combat | Reduces incoming physical damage | Leveled via associated skills/food; +1 per attribute level | Implemented |
| **Accuracy**| Acc | Combat | Determines physical hit chance against evasion | Breakthrough, traits, gear only (cannot level via skills or food) | Implemented |
| **Evasion** | Eva | Combat | Determines chance to dodge physical attacks | Breakthrough, traits, gear only (cannot level via skills or food) | Implemented |
| **Mystic** | Mys | Combat | Scales damage and strength of spells & mystical arts | Leveled via associated skills/food; +1 per attribute level | Medium |
| **Resistance**| Res | Combat | Defence against spells and mystical arts | Leveled via associated skills/food; +1 per attribute level | Medium |
| **Speed**  | Spd | Combat | Dictates energy accumulation per simulation tick | Breakthrough and cultivation only (cannot level via skills or food) | Implemented |
| **Potential**| Potential | Progression | Levelling speed multiplier for individual stats/skills | Default 100; raised by food and cultivation | Implemented |
| **Fire** | Fire | Element | Fire element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Water**| Water | Element | Water element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Earth**| Earth | Element | Earth element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Metal**| Metal | Element | Metal element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Wood** | Wood | Element | Wood element damage, technique scaling, and resistance | Cultivation tiers and breakthroughs only | Medium |
| **Luck** | Luk | General | Influences RNG rolls, rare drops, and critical chance | Breakthrough, traits, gear only (cannot level via skills or food) | Medium |
| **Charisma**| Cha | General | Influences NPC interactions, trade prices, and recruitment | Leveled via associated skills/food; +1 per attribute level | Medium |
