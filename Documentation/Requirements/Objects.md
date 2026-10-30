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
- Traits, status effects, species and classes are tags
- Players can see every tag an object has and its description in game

### Lifetime

- Every tag is permanent, temporary or removable
- A permanent tag is never removed and never expires
- A temporary tag expires after some time
- A removable tag does not expire; something in the game can remove it

## Content Entries

- A content entry is a named bundle of tags with values (for example Human, Warrior or "12 in 1 Body Wash")
- Content entries are content data, not requirements

## Combining Tags

- When two tags give the same property, the property's merge rule decides the result
- The merge rules are add, highest wins, combine lists and exclusive
- Each property states its merge rule where the property is defined

## Location

- Every object has a location, such as on a tile, in an inventory, equipped, held or in a container
- Only the tags that apply to the object's current location work (for example, a merchant worn as armor works only as armor; it cannot attack, act or sell)
- An object with turns that is in an inventory or a container does not take turns; nothing else about it changes

## Control

- Every object is controlled by a player or by the computer
- A tag can make what it contributes depend on who controls the object (for example, Store appears only when the object is controlled by the computer)
- Player control requires the Character tag
- Player control and computer control both sit above Auto Combat: either can act through Auto Combat, and computer control also has its own actions that Auto Combat does not cover (see [[Requirements/Auto Combat]])

## Click Resolution

- A click on an object is resolved in this order:
	1. The player's own state (carrying, grabbing, holding a tool)
	2. The relation (for example, an Enemy: left click attacks, right click starts Auto Combat)
	3. The object's primary interaction (left click) and secondary interaction (right click)
- Each content entry declares its primary and secondary interaction
- A primary or secondary interaction must be one that one of the object's tags contributes
- Middle click lists every interaction of every tag the object has

## Sprite

- An object has one sprite, used both on the map and as its inventory icon
- Every sprite is 48 x 48
- Every sprite and portrait is a placeholder until its art is made
- A missing sprite or portrait is an error; it is never replaced by another image
