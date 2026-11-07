# Objects

- Every thing in the game is an object: characters, items, NPCs, furniture, trees and so on
- What an object is and does comes from its tags, not from a fixed type
- Any combination of tags is possible, even when no gameplay produces it (for example an NPC that is an armor piece when worn)

## Terminology

- NPC means a computer-controlled character
- Player character (PC) means a player-controlled character

## Tags

- A mechanic tag is defined in the requirements
- A mechanic tag declares its properties, the tags it requires, the interactions it contributes, the stat modifiers it contributes and the events it reacts to
- When an object gets a tag, it also gets every tag that tag requires that it does not already have
- A sub-tag is a tag that requires another tag and plugs into it (for example, the General Merchant class requires Dialogue and adds a Store option to it)
- An exclusive tag belongs to an exclusive group; an object has at most one tag from each exclusive group
- Species and class are exclusive groups: an object has at most one species tag and at most one class tag
- Traits, status effects, species and classes are tags
- Players can see every tag an object has and its description in game
- [Provisional] An event names the object that caused it, or none when nothing did
- [Provisional] Before an event takes effect, each tag that reacts to it and each system subscribed to it can stop it; a stopped event has no effect

### Lifetime

- Every tag is permanent, temporary or removable
- A permanent tag is never removed and never expires
- A temporary tag expires after some time
- A removable tag does not expire; something in the game can remove it

### Adding a Tag Again

- Each tag states what happens when it is added to an object that already has it: nothing, its duration resets, or it adds a stack
- A stacking tag states its maximum number of stacks
- Each stack adds the tag's effect again (for example, a bleed deals more damage per turn with each stack)
- Each stack of a temporary tag keeps its own duration (for example, a 7-turn bleed added on turn 0 and again on turn 3 loses one stack on turn 7 and the other on turn 10)

## Content Entries

- A content entry is a named bundle of tags with values (for example Human, Warrior or "12 in 1 Body Wash")
- Content entries are content data, not requirements
- Content data is written in JSON
- Read-only Markdown tables are generated from content data for reviewing and balancing; they are never edited by hand
- [Provisional] Content data is every JSON file in one folder, read as one
- [Provisional] A tag name or object id names one thing for good: it is used once across all files, and a removed id is listed as retired and never used again
- [Provisional] Content data lists what a new game places, by map and offset from the center of that map
- [Provisional] Content data is checked when it loads, and any problem stops the load; nothing is skipped or corrected
- [Provisional] Bad content shows a dialog listing every problem, then closes the game, in exported games too
- [Provisional] A content entry cannot set state that creating an object fills, such as HP
- [Provisional] Only a mechanic tag reacts to events; a content tag has no behaviour of its own to react with

## Combining Tags

Behaviour that no requirement plans is an error; it never produces a silent result.

- When two tags give the same property, the property's merge rule decides the result
- The merge rules are add, highest wins, lowest wins, combine lists and exclusive
- Each property states its merge rule where the property is defined
- The name and the sprite are exclusive
- Interactions combine lists
- Two tags giving the same exclusive property is an error, both when content loads and when it happens during play
- [Provisional] When content loads, this counts only tags that work in the same location, as during play, so one tag can name an object on the ground and another when it is worn
- A tag is added to an exclusive group only by a rule that says what happens to the tag the object already has in that group (for example, paying off a master swaps Master for Pet); any other addition is an error

## Location

- Every object has a location, such as on a tile, in an inventory, equipped, held or in a container
- Only the tags that apply to the object's current location work (for example, a merchant worn as armor works only as armor; it cannot attack, act or sell)
- An object with turns that is in an inventory or a container does not take turns; nothing else about it changes
- An object on a tile is there as an item, as furniture, standing or fixed
- An object dropped or thrown as an item is on its tile as an item
- An object placed as furniture is on its tile as furniture
- A character that is not on its tile as an item or as furniture is standing
- An object generated with the map is on its tile by its tags, in this order:
	1. A character is standing
	2. Otherwise, an object with the Placeable tag is furniture
	3. Otherwise, an object with the Item tag is an item
	4. Otherwise, the object is fixed
- A map generator may place a generated object on its tile in another of these ways
- A content entry can make its object fixed when generated, even if the object has the Item tag
- A fixed object is part of the map (for example a tree, a rock or an ore deposit)
- Only harvesting actions work on a fixed object: Harvest, and the tool actions that harvest it (see [[Requirements/Tools]])
- A fixed object cannot be picked, grabbed or placed
- An object with turns that is on its tile as an item or as furniture does not take turns

## Control

- Every object is controlled by a player or by the computer
- A tag can make what it contributes depend on who controls the object (for example, Store appears only when the object is controlled by the computer)
- Player control requires the Character tag
- Player control and computer control both sit above Auto Combat: either can act through Auto Combat, and computer control also has its own actions that Auto Combat does not cover (see [[Requirements/Auto Combat]])

## Click Resolution

- A click applies to the clicked tile and to the object in focus on it (see [[Requirements/Controls#Focus]])
- Every interaction is a left-click or a right-click interaction
- Right-click interactions are not paired with left-click ones: right click depends on the player's state (holding a tool, grabbing) and on how the object is on its tile, so pairs would need exceptions
- Left click performs the highest-ranked active left-click interaction
- Right click performs the highest-ranked active right-click interaction
- An interaction is active when the conditions in its ranking row are met and the tag that contributes it works in the object's current location (see Location and Control)
- A content entry may override its left click or right click with one of its own interactions
- While the overriding interaction is not active, the ranking decides
- Active interactions that are outranked appear only in the middle-click menu
- Middle click lists the outranked active interactions of the object in focus
- On an object with the Health tag that is not an Enemy, Attack appears in the middle-click menu (see [[Requirements/Auto Combat#Single Attacks]])
- A click with no active interaction does nothing and spends no turn

### Left-Click Ranking

Highest first. "The player" means the clicking player's character.

| Rank | Interaction | Contributed by | Active when |
| :---: | :--- | :--- | :--- |
| 1 | Talk | Dialogue | The object is not an Enemy and is within 1 tile |
| 2 | Use | The tag of the used object (such as Station, Settlement Management Board or Storage) | The object is not an Enemy and is within 1 tile |
| 3 | Pick | Item | The object is not an Enemy, is not fixed and is within 1 tile; on the player's own tile, Pick picks up every object on the tile that has the Item tag |
| 4 | Put Away | The player | The player clicks their own tile while grabbing or carrying |
| 5 | Wait | The player | The player clicks their own tile |
| 6 | Attack | Health | The object is an Enemy |
| 7 | Walk | The player | Always; the player walks to the clicked tile (see [[Requirements/Controls#Pathfinding]]) |

### Right-Click Ranking

Highest first. The player never holds a tool and grabs at the same time, so ranks 1 to 4 never compete.

| Rank | Interaction | Contributed by | Active when |
| :---: | :--- | :--- | :--- |
| 1 | Tool action | The held tool's tool kind tag (see [[Requirements/Tools]]) | The player holds a tool, and the tool has a use on the clicked tile (the tile itself or an object on it) |
| 2 | Gift | The player | The player grabs an item, and the object is a Friendly or Neutral character (see [[Requirements/Controls#Gifts]]) |
| 3 | Place | Item (as an item), Placeable (as furniture) | The player grabs an item or carries furniture, and the clicked tile is within 1 tile |
| 4 | Throw | The player | The player grabs a character, or grabs an item or carries furniture and the clicked tile is 2 or more tiles away (see [[Requirements/Controls#Throwing]]) |
| 5 | Auto Combat | Health | The object is an Enemy (see [[Requirements/Auto Combat]]) |
| 6 | Grab | Item (as an item), Placeable (as furniture), Character (as a character) | The object is not an Enemy and is not fixed; how the object is on its tile decides the grab: an item is grabbed as an item, furniture as furniture, and a standing character as a character |
| 7 | Harvest | Harvestable | The player holds no tool, and the object is a crop (see [[Requirements/Tools]]) |

### Inventory Right-Click Ranking

Right-clicking an item in the player's inventory follows the same rules as the rankings above: the highest-ranked active interaction is performed, a content entry may override it, and outranked active interactions appear only in the middle-click menu. Left-clicking an inventory item moves it with the cursor and is not an interaction (see [[Requirements/User Interface#Inventory]]).

| Rank | Interaction | Contributed by | Active when |
| :---: | :--- | :--- | :--- |
| 1 | Equip | The item's equip tag (see [[Requirements/Equipment]]) | The item fits a slot kind the player has; the slot is chosen by fast-equip (see [[Requirements/Inventory#Mouse Controls]]) |
| 2 | Hold Tool | The item's tool kind tag (see [[Requirements/Tools]]) | Always |
| 3 | Eat | Edible (see [[Requirements/Items#Edible]]) | Always |
| 4 | Carry as furniture | Placeable | Always; the player grabs the object as carried furniture |

## Sprite

- Every object has a 48 x 48 sprite
- The 48 x 48 sprite is the object's inventory icon
- The 48 x 48 sprite is the object's map sprite when the object fits one tile
- An object that does not fit one tile also has a map sprite of its own size (for example Edge Placed walls and doors, or a tree taller than a tile)
- Every sprite and portrait is a placeholder until its art is made
- A missing sprite or portrait is an error; it is never replaced by another image
- [Provisional] When content loads, an object with no working name or sprite in any location it can be is an error
