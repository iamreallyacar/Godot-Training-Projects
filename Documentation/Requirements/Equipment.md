# Equipment

- Every piece of equipment takes one slot
- Equipment slots depend on the species group (see [[Requirements/Species#Equipment Slots]])
- The equipment slots are hands, ranged, head, body, legs and feet

## Weapons

- Melee weapons are Sword, Mace, Spear and Dagger
- Ranged weapons are Bow, Crossbow and Gun
- Shield is a weapon-category item
- Each weapon except a Shield has a Dice Count, a Dice Sides and a Bonus
- A Shield has no dice and contributes Protection, Dodge or both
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

## Armor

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
- A character's Protection is the sum of the Protection of all worn armor pieces and shields
- A character's Dodge is the sum of the Dodge of all worn armor pieces and shields
- Armor Skill is Heavy Armor if at least one Heavy armor piece is worn, otherwise Light Armor
- Light and Heavy armor train the Light Armor and Heavy Armor skills (see [[Requirements/Skills#Skill Catalog]])

## Equipment Catalog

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
