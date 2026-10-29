# Stats

- Each stat in the Stat Catalog has one purpose
- A stat can have a current value and a max value
- HP, SP, Stamina, Hunger and Sleep have a current value and a max value
- Reaching 0 HP defeats the character
- Which stats levelling by skills, food and cultivation can raise is in [[Requirements/Progression#Terminology]]
- The Humiliation debuff lowers stats (see [[Requirements/Humiliation#Humiliation Debuff]])

## Attributes

- The attributes are STR, END, DEX, PER, LER and WIL
- Attributes are levelled by skills and food (see [[Requirements/Progression#Attribute Exp]])
- Each attribute scales one or more stats in the Stat Catalog or is used directly in a formula
- Which skills train each attribute is in [[Requirements/Skills#Skill Catalog]]

| Attribute | Name       | Scales                                           |
| :-------- | :--------- | :----------------------------------------------- |
| **STR**   | Strength   | Max Carry Weight                                 |
| **END**   | Endurance  | Max Stamina, Max HP                              |
| **DEX**   | Dexterity  | ToHit (see [[Requirements/Hit Rules#Hit Check]]) |
| **PER**   | Perception | ToEva (see [[Requirements/Hit Rules#Hit Check]]) |
| **LER**   | Learning   | Max SP                                         |
| **WIL**   | Will       | Max HP, Max SP                                   |

## Stat Catalog

### Vitals

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Health** | HP / Max HP | Life pool; reaching 0 defeats the character | END, WIL | Restored by rest, food, items |
| **Spirit** | SP / Max SP | Consumed by cultivation breakthroughs (see [[Requirements/Cultivation]]) | LER, WIL | Restored by sleep, meditation |
| **Stamina** | Stamina / Max Stamina | Spent when performing actions | END | Restored by sleeping |
| **Hunger** | Hunger / Max Hunger | Drains over time | | Restored by eating food |
| **Sleep** | Sleep / Max Sleep | Drains over time | | Restored by sleeping |

### Carry Weight

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Carry Weight** | Max Carry Weight | Maximum weight the inventory can hold (see [[Requirements/Inventory]]) | STR | |

### Armor

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Protection** | Protection | Defence value that reduces physical damage (see [[Requirements/Hit Rules#Protection Reduction]]) | | Worn armor (see [[Requirements/Equipment#Armor]]) |
| **Dodge** | Dodge | Evade value used in the hit check (see [[Requirements/Hit Rules#Hit Check]]) | | Worn armor (see [[Requirements/Equipment#Armor]]) |

### General

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Speed** | Spd | How fast the character gains energy to act (see [[Requirements/Turn Rules#Energy and Time]]) | | Breakthrough, cultivation |
| **Luck** | Luk | Affects luck-based events, such as loot drops | | Breakthrough, traits, gear |
| **Charisma** | Cha | Affects merchant trade prices, such as at the Slave Merchant and the Pet Merchant | | |

### Elements

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Fire, Water, Earth, Metal, Wood** | Elements | Element damage, technique scaling and resistance | | Cultivation tiers, breakthroughs |
