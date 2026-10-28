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
- Each attribute scales one or more stats in the Stat Catalog
- Which skills train each attribute is in [[Requirements/Skills#Skill Catalog]]

| Attribute | Name | Scales |
| :--- | :--- | :--- |
| **STR** | Strength | Max Carry Weight, Melee Damage |
| **END** | Endurance | Max Stamina, Max HP |
| **DEX** | Dexterity | Accuracy |
| **PER** | Perception | Evasion |
| **LER** | Learning | Max SP, spell and mystical art damage |
| **WIL** | Will | Max HP, Max SP |

## Stat Catalog

| Stat | Key | Category | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Health** | HP / Max HP | Combat | Life pool; reaching 0 defeats the character | END, WIL | Restored by rest, food, items |
| **Spirit** | SP / Max SP | Combat | Spent to cast spells and mystical arts (see [[Requirements/Magic]]) | LER, WIL | Restored by sleep, meditation |
| **Melee Damage** | Melee Damage | Combat | Physical damage of melee attacks | STR | |
| **Defense** | Def | Combat | Defence against physical damage | | Gear, traits, buffs |
| **Accuracy** | Acc | Combat | Accuracy of physical attacks, melee and ranged (not magic) | DEX | Breakthrough, traits, gear |
| **Evasion** | Eva | Combat | Evasion against physical attacks, melee and ranged (not magic) | PER | Breakthrough, traits, gear |
| **Resistance** | Res | Combat | Defence against spells and mystical arts | | Gear, traits, buffs |
| **Speed** | Spd | Combat | How fast the character gains energy to act (see [[Requirements/Turn Rules#Energy and Time]]) | | Breakthrough, cultivation |
| **Stamina** | Stamina / Max Stamina | Survival | Spent when performing actions | END | Restored by sleeping |
| **Hunger** | Hunger / Max Hunger | Survival | Drains over time | | Restored by eating food |
| **Sleep** | Sleep / Max Sleep | Survival | Drains over time | | Restored by sleeping |
| **Carry Weight** | Max Carry Weight | Survival | Maximum weight the inventory can hold (see [[Requirements/Inventory]]) | STR | |
| **Luck** | Luk | General | Affects luck-based events, such as loot drops | | Breakthrough, traits, gear |
| **Charisma** | Cha | General | Affects merchant trade prices, such as at the Slave Merchant and the Pet Merchant | | |
| **Fire, Water, Earth, Metal, Wood** | Elements | Element | Element damage, technique scaling and resistance | | Cultivation tiers, breakthroughs |
