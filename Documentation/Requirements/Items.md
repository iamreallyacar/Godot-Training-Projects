# Items

- An item is an object with the Item tag (see [[Requirements/Objects]])
- There is one content entry per kind of item (a sword is one entry); its material and quality are tags set when the item is made, not separate entries
- The stack limit is a property of the Item tag; each content entry sets it, from 1 (unstackable) to 999
- The stack limit uses lowest wins
- Objects stack only when every tag value is identical
- The Actor tag sets a stack limit of 1, so objects with the Actor tag never stack
- Weight and base value are exclusive
- Item value is a base value from the content entry, modified by the item's material and quality if it has them; the formula is not defined yet

## Material and Quality

- The Item tag does not require the Material or Quality tags
- Each content entry lists the materials it can be made of; an entry that lists none has no Material or Quality tag
- Every item whose content entry lists materials has a Material tag and a Quality tag, whether it is crafted or not
- An item that is not crafted (for example spawned loot, a monster drop or merchant stock) rolls its material from the materials its content entry lists
- An item that is not crafted rolls its quality; Normal is the most likely result, and the odds of each tier are not defined yet
- A material adds a small flat amount to a weapon's Bonus, or to the Protection of armor or a shield
- A material does not change Dice Count, Dice Sides or Dodge
- A material changes the item's weight and value; how it changes the weight is not defined yet, and the value is in the item value formula
- Which materials exist, and their amounts, is content
- Quality is a tier; each tier adds a flat bonus to the same value the material changes

| Quality | Bonus |
| :--- | :--- |
| **Poor** | -1 |
| **Normal** | 0 |
| **Good** | +1 |
| **Excellent** | +2 |
| **Masterwork** | +3 |

- Pasture is a farmable crop consumed by livestock for production (deferred with livestock production, see [[Requirements/Settlement Jobs#Livestock]])
- Every item takes one slot

## Edible

- An object with the Edible tag can be eaten
- Eating applies only the Edible tag and the food tags that go with it (such as Nutrition or food stat bonuses)
- Eating gives exp to the food's related attribute (see [[Requirements/Progression#Attribute Exp]])
- The eaten object disappears, including an eaten character
- Nothing else happens when an object is eaten: no death, respawn or Karma rules apply

## Categorization

- Item categories are tags; the tags in this list are category tags
- Category tags appear in storage filters and as the item's type in tooltips
- Food and Drink require the Edible tag and add no other mechanic
- A sub-category tag requires its parent category tag (for example, a Shield item also has Weapon)
- The weapon type tags are category tags (see [[Requirements/Equipment]])
- The Character tag is also a category tag, so characters can be sorted into storage (see [[Requirements/Settlement#Storage]])

- Weapon: items that can be equipped to hand or ranged slots
  - Melee Weapon
    - Sword
    - Mace
    - Spear
    - Dagger
  - Ranged Weapon
    - Bow
    - Crossbow
    - Gun
  - Shield
- Armor: items that can be equipped to armor slots
  - Head Gear
  - Body Gear
  - Leg Gear
  - Feet Gear
- Tool: items that can be equipped to tool belt slots
  - Instrument
  - Tool
- Food: items that can be eaten
  - Ingredients
  - Meal
- Drink
- Utilities
  - Storage Containers
  - Production Stations
- Resource
- Currency
- Block
- Furniture
- Character

## Currency

- Moni is the main currency
- Moni is an item with the Currency tag
- Merchants trade using Moni
- Quest currencies are in [[Requirements/Quests#Rewards]]
