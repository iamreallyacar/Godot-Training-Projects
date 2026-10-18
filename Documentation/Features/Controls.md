> How this is built: [[Implementation/Controls]]

# Movement

- Click a tile to walk there with automatic pathfinding
- Clicking outside the map walks to the nearest tile on its edge
- Clicking a new tile replaces the current destination
- The path is recalculated when the next tile becomes blocked
- Movement uses 4 directions (no diagonals)
- Only the left mouse button is used
- Clicking your own tile does nothing
- If the destination can't be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile
- A move that can't take a single step does nothing and doesn't pass time
- If the path becomes blocked mid-walk with no way forward, the character stops without passing time
- Each tile walked costs one turn
- Everything can be done with the mouse alone
- Optional keyboard shortcuts

- Does the character stop walking when a hostile comes into view, or keep going?
- Can the player cancel a walk halfway? How, since clicking your own tile does nothing?
- Is walking always one click, or is there also a one-step-at-a-time mode with the keyboard?
- Which keys do you want: WASD, arrow keys, both? Is one key press one tile, and does holding repeat?
- Why only the left mouse button? What would the right button have been used for, and how are context actions (talk, inspect, use) reached instead?
- What does clicking an NPC, an enemy, an item or an object do? Walk next to it, interact, attack?
- Do you want controller or touch support, or is it keyboard and mouse only?
- How is the camera controlled beyond following the player: zoom, free look, edge scroll?
- How fast should walking look? Can the player speed it up or slow it down?
- Is there a way to travel to a far away spot you've already visited, like auto-travel?

# Combat

Combat is automatic: once a target is chosen, the character fights on its own using the preferences below.

- Auto combat
- The target the player clicked is always attacked first, then the targeting preference takes over
- Targeting preference
	- Lowest HP
	- Lowest HP percentage
	- Closest
- Chase preference, for when the target is out of range
	- Chase the target
	- Switch to another target
	- Stop
- Attack preference
	- Melee: always melee
	- Ranged: always ranged
	- Adaptive: melee when close, ranged when far
	- Spell: always use spells

- How does the player start a fight: clicking an enemy, pressing a key, walking into it?
- Does the fight stop when the target dies, or does the character keep going until no enemy is left?
- Can the player take over at any moment and do a single manual attack or move?
- What interrupts auto combat: low HP, a new enemy appearing, the player clicking elsewhere?
- Does auto combat have a "flee when HP is below X%" option?
- Can it use consumables automatically, such as drinking a potion below a certain HP?
- Where are the preferences set: one global setting, per character, per party member, per fight?
- Do party members use their own preferences? Can the player give them orders like focus fire or hold position?
- What are "close" and "far" for the Adaptive preference? Is there a distance number?
- For the Spell preference, which spell is cast? Is there a spell list or a priority order the player sets?
- Do ranged attacks need line of sight, ammunition or a ranged weapon?
- In multiplayer, a long automatic fight takes many turns. Do the other players watch it happen, and can they act in between?
- Is there a real-time element anywhere in combat, or is it entirely turn based?
