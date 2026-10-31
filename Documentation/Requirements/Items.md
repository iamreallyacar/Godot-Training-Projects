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
- A crafted item has a Material tag and a Quality tag
- Whether items that are not crafted (for example spawned loot) have a material and a quality is not defined yet
- A material gives the item small flat changes; which values it changes is not defined yet
- Quality is a tier; each tier gives a small flat bonus
- The quality tiers and their bonuses are not defined yet
- Which materials exist is not defined yet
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
