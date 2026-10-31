# Stats

- Each stat in the Stat Catalog has one purpose
- A stat can have a current value and a max value
- HP, SP, Stamina, Hunger and Sleep have a current value and a max value
- Reaching 0 HP defeats the object
- Only objects with the Health tag can be attacked
- When a max value drops below its current value, the current value is set to the new max
- A current value that is within the new max is unchanged
- Which stats levelling by skills, food and cultivation can raise is in [[Requirements/Progression#Terminology]]
- The Humiliation debuff lowers the attributes (see [[Requirements/Humiliation#Humiliation Debuff]])
- Stat bonuses from traits, status effects, equipment and cultivation tiers add
- Percentage modifiers are applied as in [[Requirements/Arithmetic#Percentage Modifiers]]

## Stat Tags

- Each group of stats belongs to a tag: Health (HP), Spirit (SP), Stamina, Hunger, Sleep, Attributes, Skills, Progression and Cultivation
- The Attributes tag holds every attribute's level, exp and Potential
- The Skills tag holds every skill's level, exp and Potential
- The Progression tag holds the character level, character exp and trait points
- The Cultivation tag holds the cultivation tier and cultivation exp
- The Skills tag requires the Attributes tag
- A tag with a stat derived from attributes (such as Max HP, Max Stamina or Max Carry Weight) requires the Attributes tag
- An object with a derived stat has the Attributes tag, even if every attribute is 0

## Regeneration

- Each time a character takes a turn, it has a 1 in 20 chance to heal 1 HP: `rnd(20) == 0` (see [[Requirements/Arithmetic#rnd]])
- Each time a character takes a turn, it has a 1 in 10 chance to heal 1 SP: `rnd(10) == 0`
- The two chances are rolled separately
- HP and SP never rise above their max
- Sleeping restores all HP and SP
- Sleeping restores all Sleep and Stamina
- Sleeping passes 8 in-game hours

## Attributes

- The attributes are STR, END, DEX, PER, LER, WIL, CHA, MAG, SPD and LUK
- STR, END, DEX, PER, LER, WIL, CHA and MAG are levelled by skills and food (see [[Requirements/Progression#Attribute Exp]])
- SPD and LUK have Potential like every attribute, but skills and food do not raise them
- SPD never falls below 10, whatever lowers it
- Each attribute scales one or more stats in the Stat Catalog or is used directly in a formula
- Which skills train each attribute is in [[Requirements/Skills#Skill Catalog]]
- Each derived max is a flat value from content plus its formula
- Max HP is `flat value + 3 × END + STR + WIL / 2`
- Max Stamina is `flat value + curve(END + sum of all skill levels, 30, 10, 60) + 15` (see [[Requirements/Arithmetic#curve]])
- The sum of all skill levels counts every skill the character has; a skill the character does not have counts as 0
- Max SP is `flat value + 3 × MAG + WIL + LER / 2 + 10`
- Max Carry Weight is `flat value + 500 × STR + 250 × END + 50000`
- An inventory with 0 Max Carry Weight is limited only by its slots

| Attribute | Name       | Scales                                           | Raised By |
| :-------- | :--------- | :----------------------------------------------- | :--- |
| **STR**   | Strength   | Max Carry Weight, Max HP                         | Skills, food |
| **END**   | Endurance  | Max Stamina, Max HP, Max Carry Weight            | Skills, food |
| **DEX**   | Dexterity  | ToHit (see [[Requirements/Hit Rules#Hit Check]]) | Skills, food |
| **PER**   | Perception | ToEva (see [[Requirements/Hit Rules#Hit Check]]) | Skills, food |
| **LER**   | Learning   | Max SP                                           | Skills, food |
| **WIL**   | Will       | Max HP, Max SP                                   | Skills, food |
| **CHA**   | Charisma   | Merchant trade prices, such as at the Slave Merchant and the Pet Merchant | Trading skill, food (which foods is not defined yet) |
| **MAG**   | Magic      | Max SP                                           | Skills, food (which skills and foods is not defined yet) |
| **SPD**   | Speed      | How long the character's turns last (see [[Requirements/Turn Rules#Next Turn]]) | Breakthrough, cultivation |
| **LUK**   | Luck       | Luck-based events, such as loot drops            | Breakthrough, traits, gear |

## Stat Catalog

### Vitals

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Health** | HP / Max HP | Life pool; reaching 0 defeats the character | END, STR, WIL | Natural regeneration each turn, sleeping, food, items |
| **Spirit** | SP / Max SP | Consumed by cultivation breakthroughs (see [[Requirements/Cultivation]]) | MAG, WIL, LER | Natural regeneration each turn, sleeping, meditation |
| **Stamina** | Stamina / Max Stamina | Spent when performing actions | END, all skills | Restored by sleeping |
| **Hunger** | Hunger / Max Hunger | Drains over time | | Restored by eating food |
| **Sleep** | Sleep / Max Sleep | Drains over time | | Restored by sleeping |

### Carry Weight

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Carry Weight** | Max Carry Weight | Maximum weight the inventory can hold (see [[Requirements/Inventory]]) | STR, END | |

### Armor

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Protection** | Protection | Defence value that reduces physical damage (see [[Requirements/Hit Rules#Protection Reduction]]) | | Worn armor (see [[Requirements/Equipment#Armor]]) |
| **Dodge** | Dodge | Evade value used in the hit check (see [[Requirements/Hit Rules#Hit Check]]) | | Worn armor (see [[Requirements/Equipment#Armor]]) |

### Elements

| Stat | Key | Purpose | Scaled By | Restored / Raised By |
| :--- | :--- | :--- | :--- | :--- |
| **Fire, Water, Earth, Metal, Wood** | Elements | Element damage, technique scaling and resistance | | Cultivation tiers, breakthroughs |
