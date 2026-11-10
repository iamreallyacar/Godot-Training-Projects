
# Items

- An item is an object with the Item tag (see [[Requirements/Objects]])
- There is one content entry per kind of item (a sword is one entry); its material and quality are tags set when the item is made, not separate entries
- The stack limit is a property of the Item tag; each content entry sets it, from 1 (unstackable) to 999
- The stack limit uses lowest wins
- Objects stack only when every tag value is identical
- The Actor tag sets a stack limit of 1, so objects with the Actor tag never stack
- Weight and base value are exclusive
- Item value is a base value from the content entry, modified by the item's material and quality if it has them
- [Provisional] Item Value is `Base Value × Material Value Percent × (100 + 25 × Quality Bonus) / 10000`
- [Provisional] An item with a Base Value above 0 has an Item Value of at least 1
- [Provisional] Item Weight is `Base Weight × Material Weight Percent / 100`
- [Provisional] An item with no Material tag uses 100 for both percentages and 0 for its Quality Bonus

## Material and Quality

- The Item tag does not require the Material or Quality tags
- Each content entry lists the materials it can be made of; an entry that lists none has no Material or Quality tag
- Every item whose content entry lists materials has a Material tag and a Quality tag, whether it is crafted or not
- An item that is not crafted (for example spawned loot, a monster drop or merchant stock) rolls its material from the materials its content entry lists
- An item that is not crafted rolls its quality; Normal is the most likely result (see Rolling Quality)
- A material adds a small flat amount to a weapon's Bonus, or to the Protection of armor or a shield
- A material does not change Dice Count, Dice Sides or Dodge
- A material changes the item's weight and value (see Item Value and Item Weight above)
- Which materials exist, and their amounts, is content
- [Provisional] Each material's content entry gives a Material Value Percent and a Material Weight Percent
- Quality is a tier; each tier adds a flat bonus to the same value the material changes

| Quality | Bonus |
| :--- | :--- |
| **Poor** | -1 |
| **Normal** | 0 |
| **Good** | +1 |
| **Excellent** | +2 |
| **Masterwork** | +3 |

### Rolling Quality

- [Provisional] An item that is not crafted rolls `rnd(100)` and uses the Not Crafted column
- [Provisional] A crafted item's Production Power is `curve(floor(Parent Attribute / 3) + Production Skill, 50, 25)`
- [Provisional] Parent Attribute is the attribute that the production skill trains (see [[Requirements/Skills#Skill Catalog]])
- [Provisional] A crafted item rolls `rnd(100) + Production Power` and uses the Crafted column

| Quality | Not Crafted | Crafted |
| :--- | :--- | :--- |
| **Poor** | [Provisional] 0 to 19 | [Provisional] 0 to 19 |
| **Normal** | [Provisional] 20 to 79 | [Provisional] 20 to 79 |
| **Good** | [Provisional] 80 to 94 | [Provisional] 80 to 109 |
| **Excellent** | [Provisional] 95 to 98 | [Provisional] 110 to 139 |
| **Masterwork** | [Provisional] 99 | [Provisional] 140 or more |

- Pasture is a farmable crop consumed by livestock for production (deferred with livestock production, see [[Requirements/Settlement Jobs#Livestock]])
- Every item takes one slot

## Edible

- An object with the Edible tag can be eaten
- Eating applies only the Edible tag and the food tags that go with it (such as Nutrition or food stat bonuses)
- Eating gives exp to the food's related attribute (see [[Requirements/Progression#Attribute Exp]])
- [Provisional] Nutrition is a value of the food tags; it uses add as its merge rule
- [Provisional] Eating raises Hunger by Nutrition, up to Max Hunger
- [Provisional] Raw Attribute Exp from eating equals the Hunger actually restored, so eating near full Hunger gives little exp
- [Provisional] An object with Nutrition above 0 cannot be eaten at full Hunger; a refused object is not used up and no turn is spent
- [Provisional] Heal and Heal Percent are values of the food tags and other healing tags; they use add as their merge rule
- [Provisional] An object restores `Heal + Max HP × Heal Percent / 100` HP when eaten or used, up to Max HP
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
