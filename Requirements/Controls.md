# Controls

- The game is playable with the mouse alone
- WASD moves the character
- The character can move diagonally
- Holding two adjacent direction keys moves diagonally (for example W and D moves up-right)
- [Provisional] Keeping direction keys pressed repeats the step each time the player's turn comes (see [[Requirements/Turn Rules#Pacing]])
- [Provisional] Pressing a direction key before the player's turn comes queues the step; releasing a key never queues one
- [Provisional] A diagonal step into the map edge is blocked; it does not slide along the edge
- Keeping H pressed holds time (see [[Requirements/Turn Rules#Hold]])

## Mouse Buttons

- Left click and right click perform the interaction chosen by click resolution (see [[Requirements/Objects#Click Resolution]])
- Middle click opens a context menu listing every interaction of the object in focus that left click and right click do not perform, outranked interactions included (see [[Requirements/Objects#Click Resolution]])
- Middle click while carrying furniture rotates it instead (see [[Requirements/Settlement#Carrying Furniture]])
- Clicking an interaction in the context menu performs it
- Hovering the cursor over a tile shows a tooltip for the object in focus (see [[Requirements/Controls#Focus]]), or for the tile when no object is in focus
- The tooltip shows the left click, right click and middle click interactions
- [Provisional] The tooltip's last lines name each button that has something to do, in the order left, right, middle, and a button with nothing to do has no line
- Inventory clicks are in [[Requirements/Inventory#Mouse Controls]]

## Terminology

- Pick: in the inventory, the item snaps to the cursor; on the map, the object moves into the inventory and Pick takes one turn
- Use: the character uses an object; the tag that contributes Use states what using does
- Grab as Item: the character holds the item to gift, throw or place it
- Grab as Furniture: the character carries the item to place it (see [[Requirements/Settlement#Carrying Furniture]])
- Grab as Character: the character holds another character
- Hold as Tool: the character holds a tool from the tool belt or inventory (see [[Requirements/Tools]])
- Any item that fits in the inventory can be grabbed as an item or as furniture
- These interactions are contributed by tags: Pick and Grab as Item by Item, Grab as Furniture by Item and Placeable, Grab as Character by Character, and Hold as Tool by the tool kind tags
- Put Away: the grabbed item or furniture returns to the inventory
- A character cannot hold a tool and grab at the same time

## Pathfinding

- Left-clicking a tile pathfinds to it
- If the destination is unreachable, pathfinding goes to the nearest reachable tile
- Pathfinding is recalculated when the next tile becomes blocked
- If the path is blocked mid-walk with no way forward, the character stops
- That stop spends no turn
- Performing another interaction interrupts pathfinding
- Performing another interaction interrupts Auto Combat
- Left-clicking outside the map from far away pathfinds to the nearest map edge
- Left-clicking outside the map exits to the world map when the player is standing 1 tile from the map edge
- [Provisional] The nearest reachable tile is the one fewest steps from the destination, as if nothing stood between them; of several, the one the character reaches in the fewest turns
- [Provisional] A walk steps onto a map exit only if that exit's tile is its destination; otherwise it goes around
- Invalid moves cost no turn
- Most interactions cost one turn unless stated otherwise

## Field Interactions

- Clicks on tiles and objects follow click resolution (see [[Requirements/Objects#Click Resolution]])
- Left-clicking outside the map follows [[Requirements/Controls#Pathfinding]]

- Auto Combat and single attacks are in [[Requirements/Auto Combat]]
- Attacking a Neutral or Friendly character is in [[Requirements/Teams#Attacking]]

### Gifts

- Right-clicking a Friendly or Neutral character while grabbing an item gives it as a gift
- The target must be within 1 tile
- Gift rules are in [[Requirements/Inventory#Gifts]]

### Throwing

- Throwing an item grabbed as an item throws it as an item
- Throwing an item grabbed as furniture throws it as an item
- Throwing a grabbed character throws the character
- Throwing takes one turn
- How far an object can be thrown depends on STR
- [Provisional] Throw Range is `2 + STR / 4` tiles, a circle around the thrower like weapon range (see [[Requirements/Equipment#Weapons]])
- [Provisional] A thrown object lands on the clicked tile if it is in range; otherwise it lands on the last tile in range on the line to the clicked tile
- [Provisional] A thrown object stops on the last tile before anything that blocks movement
- [Provisional] A thrown character lands on that tile, or on the nearest tile it can stand on, and takes no damage
- [Provisional] A thrown item makes a ranged hit check against a character on its landing tile, with Weapon Skill 0, Parent Attribute STR and ToHitFix 0 (see [[Requirements/Hit Rules#Hit Check]])
- A thrown item that hits a character deals damage to it
- [Provisional] The damage uses the Damage Check with a base roll of `roll(1, curve(Item Weight / 1000, 10, 5) + 2, 0)`, Weapon Skill 0 and Parent Attribute STR (see [[Requirements/Hit Rules#Damage Check]])
- A thrown item that hits a character drops on that character's tile
- Placing a grabbed item or furniture takes one turn

## Focus

- Each tile has one object in focus
- The tooltip, the Info Hub, left click, right click and middle click apply to the object in focus
- The objects on a tile are ordered by the viewing player's relation to them: Enemy, then Neutral, then Friendly, then the player's own group, then objects with no group
- Within each of these, objects are ordered by the rank of their highest-ranked left-click interaction (see [[Requirements/Objects#Left-Click Ranking]])
- An object with no left-click interaction comes after every object that has one
- Ties are broken by the rank of the objects' highest-ranked right-click interaction (see [[Requirements/Objects#Right-Click Ranking]])
- Remaining ties go to the object that arrived on the tile most recently
- The order uses every interaction an object has, active or not, so it changes only when objects arrive on or leave the tile
- The map draws the objects of a tile in this order; the first object is drawn on top
- When the cursor enters a tile, the first object is in focus
- Scrolling the mouse wheel down moves the focus to the next object
- Scrolling the mouse wheel up moves the focus to the previous object
- The focus wraps from the last object to the first and from the first to the last
- The object in focus stays in focus while it and the cursor stay on the tile
- When the object in focus leaves the tile, the first object is in focus
- Objects the player cannot see are skipped
- The player's own character is never in focus; clicking the player's own tile uses the player's own interactions (see [[Requirements/Objects#Click Resolution]])

### Edge Placed Objects

- An 8-pixel border runs along each tile edge that has an Edge Placed object (see [[Requirements/Buildings]])
- The cursor in that border puts the Edge Placed object in focus
- The two tiles sharing the edge each have a border, so the target is 16 pixels wide
- A border along an edge with no Edge Placed object counts as the rest of the tile
- In a corner where two borders overlap, the edge nearer the cursor wins
- The border size is a tuning number to adjust after playtesting; it scales with the tile size
- Edge Placed objects are not in the mouse-wheel cycle
