# Items

- An item is an object with the Item tag (see [[Requirements/Objects]])
- The Item tag requires the Material and Quality tags
- The stack limit is a property of the Item tag; each content entry sets it, from 1 (unstackable) to 999
- Objects stack only when every tag value is identical
- Objects with the Actor tag never stack (stack limit 1)
- Item value is a base value from the content entry, modified by material and quality; the formula is not defined yet
- Pasture is a farmable crop consumed by livestock for production (see [[Requirements/Settlement Jobs#Livestock]])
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

- Weapon: items that can be equipped to hand or ranged slots
  - Melee Weapon
  - Ranged Weapon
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

## Currency

- Moni is the main currency
- Moni is an item with the Currency tag
- Merchants trade using Moni
- Quest currencies are in [[Requirements/Quests#Rewards]]
