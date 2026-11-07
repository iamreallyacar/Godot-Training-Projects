# Inventory

- The Inventory tag gives an object an inventory
- The Inventory tag is exclusive: an object has at most one
- The inventory's slot count is set in content
- Inventory weight can go over Max Carry Weight; a character over it is Overweight (see [[Requirements/Status Effects#Overweight]])
- 0 Max Carry Weight means only the slots limit the inventory (see [[Requirements/Stats#Attributes]])
- Picking up items merges into matching stacks before using empty slots
- Moving items between inventory slots costs 0 turns
- Moving items between equipment slots costs 0 turns

## Mouse Controls

- Left-clicking an inventory item picks it up with the cursor
- Right-clicking an inventory item follows the Inventory Right-Click Ranking (see [[Requirements/Objects#Inventory Right-Click Ranking]])
- Equip uses fast-equip
- Fast-equip tries slot kinds in the order hands, ranged, head, body, legs, feet
- Fast-equip uses the first empty slot that fits the item
- If no fitting slot is empty, fast-equip swaps with the lowest-numbered fitting slot
- Middle-clicking an inventory item opens a context menu with its outranked interactions and the actions not handled by left or right click
- Selecting Grab from the context menu makes the player character hold the item
- The context menu has a Drop action that drops the item on the player's tile
- Left-clicking an inventory item and then left-clicking the field outside the inventory drops the item on the tile the player is standing on

## Tool Belt

- Every character has a tool belt; it is used only while the character is controlled by a player
- The tool belt has 10 slots
- Keys 1 to 9 select tool belt slots 1 to 9, and key 0 selects slot 10
- Tools can be held from the tool belt or from the inventory
- Holding a tool does not use a hand slot

## Gifts

- Giving a gift is in [[Requirements/Controls#Gifts]]
- Enemy NPCs cannot be gifted (see [[Requirements/Affinity and Karma#Changing Affinity]])
- Gifting to an NPC is capped at once per in-game day per NPC
- Each 100 Moni of item value from a gift or master confiscation gives 1 Affinity

## Ground Items

- Items on the ground sit on a map tile with a stack count
- Walking onto a tile picks up the objects on it that have no Actor tag automatically
- Picking up an object with the Actor tag needs a Pick or Grab interaction (see [[Requirements/Controls]])
- Picking up this way costs no extra turn
- Clicking your own tile picks up items on that tile
- Picking up this way costs one turn
- If the inventory is full, as much as fits is picked up
- The rest stays on the ground
- Dropping an item puts it on the player's tile
- Dropping an item costs one turn
- Dropping an item onto matching items merges stacks up to the stack limit
