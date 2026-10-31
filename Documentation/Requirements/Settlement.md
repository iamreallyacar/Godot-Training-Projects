# Terminology

- A settlement is any map claimed by a faction
- A player settlement is a settlement claimed by the player faction
- An NPC settlement is a settlement claimed by an NPC faction
- NPC settlements are pre-built towns and villages with NPC residents
- All players belong to the same faction
- All player settlements are shared by all players
- A Settlement Management Board is an object with the Settlement Management Board tag (see [[Requirements/Buildings#Production Stations]]); it lets players manage their settlements
- A Settlement Management Board can only be used in player settlements
- Using a Settlement Management Board opens its window

# Starting Settlement

- A new world starts with one player settlement
- All players start in that settlement
- Each player's Home Settlement is that settlement until they change it
- The starting settlement is not related to any NPC settlement
- Where the starting settlement sits on the world map is not defined yet

# Claiming a Settlement

- Any wild map can be claimed
- A dungeon cannot be claimed
- A claim is made by using an item with the Land Deed tag
- Any player can claim a map with a Land Deed on behalf of all players
- Claiming a map makes it a player settlement
- Claiming a map sets its Danger rating to 0 (see [[Requirements/World#Danger]])
- Claiming a map places a Settlement Management Board at the center of the map
- NPC settlements cannot be claimed
- Player settlements cannot be claimed again
- Settlements cannot be abandoned
- Settlements do not reset on the weekly cycle (see [[Requirements/Time#Weekly Cycle]])

## Land Deeds

- Land Deed and Relocation Deed are use-effect tags on items, like Edible and Readable (see [[Requirements/Items]])
- Land Deeds can be bought from officials in NPC settlements
- The first Land Deed costs 500,000 Moni
- The price of Land Deeds doubles after every Land Deed purchase
- The Land Deed price is shared by all players

## Relocation Deeds

- Deferred: not in the first version (see [[README#First-Version Scope]])
- Relocation Deeds can be bought from officials in NPC settlements
- A Relocation Deed costs 100,000 Moni
- The Relocation Deed price does not change
- Using an item with the Relocation Deed tag moves a whole player settlement to another tile on the world map
- The destination tile must have no map yet, or have a wild map
- The destination tile cannot be an NPC settlement, a dungeon or another player settlement
- A Land Deed claims a new map with the contents it already has; a Relocation Deed instead moves a chosen settlement's whole map
- The settlement's whole map, with everything on it, moves to the destination tile
- The moved settlement fully replaces the destination tile's map
- The old tile becomes an unclaimed wild map and resets like other wild maps (see [[Requirements/Time#Weekly Cycle]])

# Home Settlement

- Each player has exactly one Home Settlement
- Each player chooses their own Home Settlement
- A player changes their Home Settlement using the Settlement Management Board
- Any player settlement can be chosen as a Home Settlement
- Several players can have the same Home Settlement
- Players who die wake up at their Home Settlement (see [[Requirements/Death#Player Death]])

# Settlement Attributes

- Player settlements have a Danger rating of 0
- NPC settlements have a Danger rating of 0
- Settlements track current Population
- Settlements track max Population
- [Provisional] A player settlement's max Population is `Map Width / 5`, so 10 at 50 x 50 tiles and 20 at 100 x 100 tiles
- [Provisional] A settlement at max Population cannot gain residents by buying or by recruiting; a master becoming a resident ignores the limit
- Population counts objects with the Resident tag
- Livestock do not count towards Population
- NPC factions do not attack player settlements

# Building

- Players can build on any map
- Players can build in player settlements
- Players can build in NPC settlements
- All players can build in player settlements
- Structures built on wild maps are deleted on the weekly reset (see [[Requirements/Time#Weekly Cycle]])
- Structures built in settlements are kept permanently

## Carrying Furniture

- Carrying, placing and retrieving furniture, walls and doors are mechanics of the Placeable tag
- Grabbing a building part or furniture makes the character carry it
- Carried furniture is displayed above the character's head
- While carrying furniture, hovering the cursor over the map shows a placement silhouette on the tile boundary edges
- Middle-clicking while carrying furniture rotates the silhouette between horizontal and vertical
- Right-clicking a placement edge within 1 tile places the furniture
- Right-clicking a tile 2 or more tiles away throws the furniture as an item (see [[Requirements/Controls#Throwing]])
- Left-clicking the map while carrying furniture moves the character to that tile
- Moving this way does not place the furniture
- Moving this way does not cancel the carried furniture
- Left-clicking the player character while carrying furniture puts it away (see [[Requirements/Controls#Terminology]])

## Retrieving Structures

- Right-clicking placed furniture with empty hands grabs it as carried furniture
- Right-clicking placed walls with empty hands grabs them as carried furniture
- Right-clicking placed doors with empty hands grabs them as carried furniture
- Mining placed furniture with an active pickaxe returns it whole to the inventory
- Mining placed walls with an active pickaxe returns them whole to the inventory
- Mining placed doors with an active pickaxe returns them whole to the inventory
- Dismantling placed furniture into component materials requires a hammer
- Dismantling placed walls into component materials requires a hammer
- Dismantling placed doors into component materials requires a hammer
- What dismantling returns is content
- Retrieving structures works the same in wild maps, player settlements and NPC settlements
- Retrieving structures in an NPC settlement lowers the player's Karma (see [[Requirements/Affinity and Karma#Karma]])

# Ladders

- Ladders can be bought
- Ladders can be crafted
- Buildings have up to 2 floors
- The 2 floors are the Ground Floor and the First Floor
- Enclosing a ground-floor room with walls and doors generates a flat roof platform
- The roof platform is the foundation of the First Floor
- The roof platform uses the map biome's base floor tile
- Entering an enclosed ground-floor room hides that room's roof
- Hiding the roof reveals the entities and furniture inside
- The edges of a roof platform are impassable
- Characters cannot walk off the edge of a roof platform
- First Floor elements share the grid coordinates of the Ground Floor
- First Floor elements are drawn above Ground Floor elements
- Ladders can only be placed against the visible side of a horizontal inside wall
- An enclosed room has at most one ladder
- The walls of a room with a ladder cannot be mined
- The walls of a room with a ladder cannot be dismantled
- A ladder cannot be removed until the First Floor above it is completely empty
- Stepping onto a ladder tile moves the character to the matching ladder tile on the other floor
- Clicking a ladder tile while standing on it toggles between the Ground Floor and the First Floor
- Pathfinding between floors routes characters through the ladder

# Production Queue

- The Settlement Management Board has a production queue for crafting orders
- A player can assign an NPC resident to a production station through the Settlement Management Board
- An assigned NPC resident crafts the station's queued orders (see [[Requirements/NPC AI]])
- Crafting orders consume materials from settlement storage
- Finished items are deposited into settlement storage

# Storage

- Storage is a tag that requires the Inventory tag; any object can have it
- The Storage tag holds a shared toggle, a filter and a priority slider
- Settlement storage is the shared Storage objects placed in the settlement
- Storage objects that are not shared are not settlement storage
- There is no limit on the number of Storage objects in a settlement
- The shared toggle sets whether the Storage object is shared or private
- Using a Storage object opens its inventory window
- Any player can open any Storage object, private ones included
- The filter limits which objects the Storage object accepts
- The filter has a checkbox for each category tag (see [[Requirements/Items#Categorization]])
- The filter shows the checkboxes as a tree; each category's sub-categories are in a dropdown under it
- Each checkbox is empty, ticked or crossed out
- Left-clicking a checkbox changes it from empty to ticked, from ticked to crossed out, and from crossed out to empty
- Right-clicking an empty or ticked checkbox crosses it out
- Right-clicking a crossed-out checkbox empties it
- Changing a checkbox does not change the checkboxes of its sub-categories
- Changing the filter spends no turn
- A Storage object accepts an object that has at least one ticked category tag and no crossed-out category tag
- When no checkbox is ticked, a Storage object accepts every object that has no crossed-out category tag
- Any object can be dumped into storage, characters included
- Objects are dumped only into settlement storage
- The priority slider ranges from 1 to 5
- When items are dumped into storage, Storage objects with a higher priority are filled first
- Among Storage objects with the same priority, the one nearest to the dumping character is filled first
- The chest below is content, to be moved to content data:
	- A chest has 100 slots
	- A chest is 10 slots wide and 10 slots tall

# Shipping

- Shipping is a tag that requires the Inventory tag; a shipping chest is an object with the Shipping tag
- The Shipping tag has a filter that works like the Storage filter
- Every day at 06:00, every shipping chest sells all the objects in it and empties
- If time skips past 06:00 (for example by sleeping), the sale happens when it skips past, once per day
- The Moni from a sale is split among all online player characters
- [Provisional] Each online player character gets `Total Moni / online player characters`
- [Provisional] The remainder is given 1 Moni at a time to the online player characters in slot order
- [Provisional] Each object sells for `Item Value × 25 / 100`, which is the Sell Price with no CHA Discount or Tier Penalty (see Trade Prices)

# NPC Classes

NPC settlement sizes are in [[Requirements/World#Map Sizes]]. Weekly replacement of dead Fixed-class NPCs is in [[Requirements/Time#Weekly Cycle]].

- The classes below give an NPC dialogue options (see [[Requirements/Class]])
- Every NPC settlement has at least one NPC of each class below
- A Healer revives dead party members and residents (see [[Requirements/Death#Resident and Party Member Death]])
- A Healer charges Moni based on the level of the characters revived
- [Provisional] The cost per revived character is `10 × (50 + 30 × Level)`
- A General Merchant buys general goods
- A General Merchant sells general goods
- A Slave Merchant sells slaves
- A Blacksmith sells equipment
- A Tavern Keeper sells food
- A Tavern Keeper sells drink
- A Pet Merchant sells pets
- A Therapist treats Humiliation for Moni (see [[Requirements/Humiliation#Therapy]]); deferred with the Humiliation value
- An Official sells Land Deeds (see [[Requirements/Settlement#Land Deeds]])
- An Official sells Relocation Deeds (see [[Requirements/Settlement#Relocation Deeds]])

# Trade Prices

- [Provisional] CHA Discount is `CHA × 50 / (100 + CHA)`, using the CHA of the player character trading
- [Provisional] Tier Penalty is 50 from a Disliked NPC, 15 from a Distrustful NPC and otherwise 0 (see [[Requirements/Affinity and Karma#Tier Effects]])
- [Provisional] Buy Price is `max(1, Item Value × (100 - CHA Discount + Tier Penalty) / 100)`
- [Provisional] Sell Price is `Item Value × (25 + CHA Discount / 2 - Tier Penalty / 4) / 100`
- [Provisional] A price is per object, so a stack costs its price times its count
- [Provisional] A slave or pet is priced from the base value of its content entry
- [Provisional] Prices stated in other rules (Land Deeds, Relocation Deeds, Therapy, Healers) do not use these formulas
