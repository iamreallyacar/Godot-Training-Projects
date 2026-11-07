# Equipment

- Every piece of equipment takes one slot
- Equipment slots come from the Body tag (see [[Requirements/Species#Equipment Slots]])
- Each equip tag declares the slot kinds it fits
- The equipment slots are hands, ranged, head, body, legs and feet

## Weapons

- A weapon has exactly one weapon type tag: Sword, Mace, Spear, Dagger, Bow, Crossbow or Gun; weapon type tags are exclusive
- Melee weapon types are Sword, Mace, Spear and Dagger
- Ranged weapon types are Bow, Crossbow and Gun
- Weapon type tags are also category tags (see [[Requirements/Items#Categorization]]), to help decide later which weapon categories fit which slots
- A weapon can have any tags other than weapon type tags (for example Character, a tool kind or Edible)
- The weapon type decides the weapon skill it trains
- Each weapon has a Dice Count, a Dice Sides and a Bonus; they belong to the weapon
- Shield is its own tag, not a weapon type; it fits hand slots and gives Protection, Dodge or both
- The Shield tag and the weapon type tags are exclusive: a hand item is either a weapon or a shield
- A weapon's roll is `roll(Dice Count, Dice Sides, Bonus)` (see [[Requirements/Arithmetic#roll]])
- A melee weapon goes in any hand slot
- A shield goes in any hand slot
- Any melee weapon can be dual wielded, including two spears
- A ranged weapon goes only in the ranged slot
- The ranged slot accepts only ranged weapons
- Ranged attacks use the ranged slot without swapping weapons
- Every ranged weapon has a range of 5 tiles
- Range is a circle around the attacker with a radius of the range in tiles, like sight range (see [[Requirements/NPC AI#Sight]])
- A ranged attack needs a clear line of sight to the target
- A melee weapon reaches only adjacent tiles
- Ranged weapons use no ammunition
- Wielding style is decided by the types and number of weapons wielded (see [[Requirements/Combat#Wielding Style]])
- Equipment gives no values beyond a weapon's dice and the Protection and Dodge of armor and shields; there are no affixes and no durability
- [Provisional] So of an equipped object's working tags, only what they give for Protection and Dodge reaches its wearer

## Armor

- Armor is a tag with a slot kind, Light or Heavy, a Protection value and a Dodge value
- The armor types below and their slots are content, to be moved to content data:
	- Armor types are Helmet, Chestplate, Leggings and Boots
	- A Helmet goes in the head slot
	- A Chestplate goes in the body slot
	- Leggings go in the legs slot
	- Boots go in the feet slot
- Each armor piece is either Light or Heavy
- Each armor piece has a Protection value and a Dodge value
- Protection is the armor's defence value
- Dodge is the armor's evade value, used in the hit check (see [[Requirements/Hit Rules#Hit Check]])
- Heavy armor has more Protection and less Dodge than Light armor
- Light armor has more Dodge and less Protection than Heavy armor
- An object's Protection is the sum of the Protection of all worn armor pieces and shields
- An object's Dodge is the sum of the Dodge of all worn armor pieces and shields
- An object without equipment has 0 Protection and 0 Dodge
- Armor Skill is Heavy Armor if at least one Heavy armor piece is worn, otherwise Light Armor
- Light and Heavy armor train the Light Armor and Heavy Armor skills (see [[Requirements/Skills#Skill Catalog]])

## Equipment Catalog

This table is content, to be moved to content data.

| Equipment | Category | Slot | Associated Skill |
| :--- | :--- | :--- | :--- |
| **Sword** | Melee weapon | Hand | Sword |
| **Mace** | Melee weapon | Hand | Mace |
| **Spear** | Melee weapon | Hand | Spear |
| **Dagger** | Melee weapon | Hand | Dagger |
| **Bow** | Ranged weapon | Ranged | Bow |
| **Crossbow** | Ranged weapon | Ranged | Crossbow |
| **Gun** | Ranged weapon | Ranged | Gun |
| **Shield** | Shield | Hand | Shield |
| **Helmet** | Armor | Head | Light Armor or Heavy Armor |
| **Chestplate** | Armor | Body | Light Armor or Heavy Armor |
| **Leggings** | Armor | Legs | Light Armor or Heavy Armor |
| **Boots** | Armor | Feet | Light Armor or Heavy Armor |
