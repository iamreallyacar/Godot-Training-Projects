# Elin Skills and Related Attributes

Reference notes investigated and decompiled from Elin source code and game data (`SourceElement.asset`, `DramaCustomSequence.cs`, `TraitTrainer.cs`, `TraitBookSkill.cs`, `Chara.cs`, `DNA.cs`).

---

## 1. Complete Learnable Skills Table

The table below lists all **62 skills** learnable by the Player Character (PC) and Non-Player Characters (NPCs / Companions / Pets) in Elin, along with their related governing attribute.

| Skill | Related Attribute |
| :--- | :--- |
| **Martial Art** | Strength (STR) |
| **Long Sword** | Strength (STR) |
| **Axe** | Strength (STR) |
| **Staff** | Endurance (END) |
| **Bow** | Dexterity (DEX) |
| **Gun** | Perception (PER) |
| **Polearm** | Endurance (END) |
| **Short Sword** | Dexterity (DEX) |
| **Throwing** | Dexterity (DEX) |
| **Crossbow** | Perception (PER) |
| **Scythe** | Strength (STR) |
| **Mace** | Endurance (END) |
| **Light Armor** | Dexterity (DEX) |
| **Heavy Armor** | Endurance (END) |
| **Shield** | Endurance (END) |
| **Two Handed** | Strength (STR) |
| **Dual Wield** | Dexterity (DEX) |
| **Tactics** | Perception (PER) |
| **Marksman** | Perception (PER) |
| **Mind's Eye** | Perception (PER) |
| **Strategy** | Learning (LER) |
| **Evasion** | Perception (PER) |
| **Greater Evasion** | Perception (PER) |
| **Stealth** | Perception (PER) |
| **Swimming** | Endurance (END) |
| **Weightlifting** | Strength (STR) |
| **Spot Hidden** | Perception (PER) |
| **Mining** | Strength (STR) |
| **Lumberjacking** | Endurance (END) |
| **Riding** | Will (WIL) |
| **Symbiosis** | Charisma (CHA) |
| **Digging** | Strength (STR) |
| **Taming** | Endurance (END) |
| **Travel** | Will (WIL) |
| **Music** | Charisma (CHA) |
| **Fishing** | Will (WIL) |
| **Gathering** | Learning (LER) |
| **Carpentry** | Strength (STR) |
| **Blacksmith** | Strength (STR) |
| **Alchemy** | Learning (LER) |
| **Sculpting** | Endurance (END) |
| **Jewelry** | Dexterity (DEX) |
| **Weaving** | Dexterity (DEX) |
| **Crafting** | Dexterity (DEX) |
| **Lockpicking** | Dexterity (DEX) |
| **Pickpocket** | Dexterity (DEX) |
| **Literacy** | Learning (LER) |
| **Farming** | Endurance (END) |
| **Cooking** | Learning (LER) |
| **Appraising** | Learning (LER) |
| **Anatomy** | Learning (LER) |
| **Negotiation** | Charisma (CHA) |
| **Investing** | Charisma (CHA) |
| **Disarm Trap** | Dexterity (DEX) |
| **Regeneration** | Endurance (END) |
| **Meditation** | Will (WIL) |
| **Control Magic** | Magic (MAG) |
| **Magic Capacity** | Magic (MAG) |
| **Casting** | Magic (MAG) |
| **Magic Device** | Magic (MAG) |
| **Faith** | Will (WIL) |
| **Memorization** | Learning (LER) |

---

## 2. Skills Grouped by Related Attribute

### Strength (STR) — 10 Skills
* **Martial Art** (Melee Unarmed)
* **Long Sword** (Melee Weapon)
* **Axe** (Melee Weapon)
* **Scythe** (Melee Weapon)
* **Two Handed** (Melee Combat Style)
* **Weightlifting** (General / Carry Capacity)
* **Mining** (Labor / Gathering Ore)
* **Digging** (Labor / Terrain Modification)
* **Carpentry** (Crafting / Woodcraft)
* **Blacksmith** (Crafting / Smithing)

### Endurance (END) — 11 Skills
* **Staff** (Melee Weapon)
* **Polearm** (Melee Weapon)
* **Mace** (Melee Weapon)
* **Heavy Armor** (Combat / Armor Class)
* **Shield** (Combat / Defense)
* **Swimming** (General / Water Movement)
* **Lumberjacking** (Labor / Woodchopping)
* **Taming** (Labor / Animal Husbandry)
* **Sculpting** (Crafting / Stonework)
* **Farming** (Labor / Agriculture)
* **Regeneration** (General / HP Recovery)

### Dexterity (DEX) — 11 Skills
* **Bow** (Ranged Weapon)
* **Short Sword** (Melee Weapon)
* **Throwing** (Ranged Combat)
* **Light Armor** (Combat / Armor Class)
* **Dual Wield** (Combat Style)
* **Jewelry** (Crafting / Gemworking)
* **Weaving** (Crafting / Tailoring)
* **Crafting** (Crafting / Handicraft)
* **Lockpicking** (Stealth / Infiltration)
* **Pickpocket** (Stealth / Thievery)
* **Disarm Trap** (Stealth / Trap Handling)

### Perception (PER) — 9 Skills
* **Gun** (Ranged Weapon)
* **Crossbow** (Ranged Weapon)
* **Tactics** (Combat / Melee Accuracy & Damage)
* **Marksman** (Combat / Ranged Accuracy & Critical)
* **Mind's Eye** (Combat / Critical Hit Chance)
* **Evasion** (Combat / Defensive Dodge)
* **Greater Evasion** (Combat / Advanced Evasion)
* **Stealth** (General / Concealment)
* **Spot Hidden** (Stealth / Trap & Secret Detection)

### Learning (LER) — 8 Skills
* **Strategy** (Combat / Battle Orders)
* **Gathering** (Labor / Foraging)
* **Alchemy** (Crafting / Concoctions)
* **Literacy** (General / Reading Tomes & Scrolls)
* **Cooking** (Crafting / Food Preparation)
* **Appraising** (General / Item Identification)
* **Anatomy** (General / Butchery & Anatomical Knowledge)
* **Memorization** (Mind / Spell Stock & Memory)

### Will (WIL) — 5 Skills
* **Riding** (General / Mount Control)
* **Travel** (General / World Map Navigation)
* **Fishing** (Labor / Angling)
* **Meditation** (Mind / MP Recovery)
* **Faith** (Mind / Deity Devotion & Favor)

### Magic (MAG) — 4 Skills
* **Control Magic** (Mind / Friendly Fire Prevention)
* **Magic Capacity** (Mind / Mana Burn Resistance & Overcast)
* **Casting** (Mind / Spellcasting Success)
* **Magic Device** (Stealth / Rod, Wand & Tool Usage)

### Charisma (CHA) — 4 Skills
* **Symbiosis** (General / Parasite Mounting)
* **Music** (General / Performance)
* **Negotiation** (Mind / Trading & Commerce Prices)
* **Investing** (Mind / Shop & Town Development)

---

## 3. Unused / Unimplemented Skills in Game Data

The following 3 skills exist in `SourceElement.asset` but are tagged with `unused`. They cannot be learned by PC or NPC under normal gameplay (excluded from skill trainers and skill book generation):

| Skill | Related Attribute | Status / Tags |
| :--- | :--- | :--- |
| **Milking** (ID 235) | Will (WIL) | Unused (`unused`, `noPet`) |
| **Climbing** (ID 242) | Endurance (END) | Unused (`unused`, `noPet`) |
| **Construction** (ID 288) | Endurance (END) | Unused (`unused`, `noPet`) |

---

## 4. Technical Learning Mechanics (Decompiled Reference)

1. **Player Character (PC) Learning**:
   - **Skill Trainers (`TraitTrainer`)**: PC learns unlearned skills by paying Platinum Coins (`CalcPlat.Learn()`). Trainers teach by subcategory (`combat`, `weapon`, `general`, `craft`, `labor`, `mind`, `stealth`) or guild affiliation (`Fighter`, `Mage`, `Thief`, `Merchant`).
   - **Skill Manuals (`TraitBookSkill`)**: Reading a skill manual immediately teaches the skill (`c.elements.Learn(idEle)`) if not yet learned, or grants skill potential/experience if already owned.

2. **NPC / Companion / Pet Learning**:
   - **Skill Manuals (`TraitBookSkill`)**: Companions can read skill manuals to learn skills (`c.elements.Learn(idEle)`).
   - **Pet Growth / Upgrades (`Chara.UpgradePet`)**: When companions level up and spend feat/upgrade points, they can automatically learn any skill from the skill pool that lacks the `noPet` tag (`!a.tag.Contains("noPet")`).
   - **Gene Engineering (`DNA.Apply`)**: Skills can be grafted onto NPCs using DNA from other characters (`c.elements.Learn(row.id, num2)`), allowing NPCs to acquire any skill including those normally tagged `noPet`.
   - **Initial Race / Job Generation**: NPCs spawn with specific innate skills defined in `SourceRace.asset` and `SourceJob.asset`.
