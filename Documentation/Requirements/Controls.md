# Controls

- The game is playable with the mouse alone
- WASD moves the character
- The character can move diagonally
- Holding two adjacent direction keys moves diagonally (for example W and D moves up-right)

## Mouse Buttons

- Left click performs the primary interaction
- Right click performs the secondary interaction or starts an automatic action
- Middle click opens a context menu listing the other interactions
- Middle click while carrying furniture rotates it instead (see [[Requirements/Settlement#Carrying Furniture]])
- Clicking an interaction in the context menu performs it
- Hovering the cursor over a tile, object or character shows a tooltip
- The tooltip shows the left click, right click and middle click interactions
- Inventory clicks are in [[Requirements/Inventory#Mouse Controls]]

## Terminology

- Pick: the item snaps to the cursor
- Grab as Item: the character holds the item to gift, throw or place it
- Grab as Furniture: the character carries the item to place it (see [[Requirements/Settlement#Carrying Furniture]])
- Grab as Character: the character holds another character
- Hold as Tool: the character holds a tool from the tool belt or inventory (see [[Requirements/Tools]])
- Any item that fits in the inventory can be grabbed as an item or as furniture
- Put Away: the grabbed item or furniture returns to the inventory

# Pathfinding

- Left-clicking a tile pathfinds to it
- If the destination is unreachable, pathfinding goes to the nearest reachable tile
- Pathfinding is recalculated when the next tile becomes blocked
- If the path is blocked mid-walk with no way forward, the character stops
- That stop spends no turn
- Performing another interaction interrupts pathfinding
- Performing another interaction interrupts Auto Combat
- Left-clicking outside the map from far away pathfinds to the nearest map edge
- Left-clicking outside the map exits to the world map when the player is standing 1 tile from the map edge
- Invalid moves cost no turn
- Most interactions cost one turn unless stated otherwise

# Field Interactions

- When several entities share a tile, the entity highest in the table below takes priority
- Scrolling the middle mouse wheel switches between the targets on that tile
- The middle-click menu lists the interactions of every target on that tile

| Entity | Left Click | Right Click | Middle Click |
| :--- | :--- | :--- | :--- |
| **Self while grabbing or carrying** | Put Away | None | |
| **Self with items on its tile** | Pick up the items | None | |
| **Self otherwise** | Wait | None | |
| **Tile while grabbing a character** | Pathfind | Throw the character | |
| **Tile while grabbing an item or furniture** | Pathfind | Place (within 1 tile), Throw (2 or more tiles away) | |
| **Tile while holding a tool** | Pathfind | Use the tool | |
| **Enemy** | Attack once | Auto Combat | |
| **Neutral character** | Talk | None | Attack |
| **Friendly character** | Talk | Grab as Character (within 1 tile) | Attack |
| **Ground item** | Pick | Grab as Item | |
| **Utility or furniture** | Use | Grab as Furniture | |
| **Natural resource** | None | Harvest | |
| **Building block** | None | Grab as Furniture | |
| **Tile** | Pathfind | None | |
| **Outside the map** | Exit to the world map (see [[Requirements/Controls#Pathfinding]]) | None | |

- Auto Combat and single attacks are in [[Requirements/Auto Combat]]
- Attacking a Neutral or Friendly character is in [[Requirements/Teams#Attacking]]

## Gifts

- Right-clicking a Friendly or Neutral character while grabbing an item gives it as a gift
- The target must be within 1 tile
- Gift rules are in [[Requirements/Inventory#Gifts]]

## Throwing

- Throwing an item grabbed as an item throws it as an item
- Throwing an item grabbed as furniture throws it as an item
- Throwing a grabbed character throws the character
- Throwing takes one turn
- Placing a grabbed item or furniture takes one turn
