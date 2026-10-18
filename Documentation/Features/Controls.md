> How this is built: [[Implementation/Controls]]

# Movement

- [x] Click a tile to walk there with automatic pathfinding
- [x] Clicking outside the map walks to the nearest tile on its edge
- [x] Clicking a new tile replaces the current destination
- [x] The path is recalculated when the next tile becomes blocked
- [x] Movement uses 4 directions (no diagonals)
- [x] Only the left mouse button is used
- [x] Clicking your own tile does nothing
- [x] If the destination can't be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile
- [x] A move that can't take a single step does nothing and doesn't pass time
- [x] If the path becomes blocked mid-walk with no way forward, the character stops without passing time
- [x] Each tile walked costs one turn
- [ ] Everything can be done with the mouse alone
- [ ] Optional keyboard shortcuts

# Combat

Combat is automatic: once a target is chosen, the character fights on its own using the preferences below.

- [ ] Auto combat
- [ ] The target the player clicked is always attacked first, then the targeting preference takes over
- [ ] Targeting preference
	- [ ] Lowest HP
	- [ ] Lowest HP percentage
	- [ ] Closest
- [ ] Chase preference, for when the target is out of range
	- [ ] Chase the target
	- [ ] Switch to another target
	- [ ] Stop
- [ ] Attack preference
	- [ ] Melee: always melee
	- [ ] Ranged: always ranged
	- [ ] Adaptive: melee when close, ranged when far
	- [ ] Spell: always use spells
