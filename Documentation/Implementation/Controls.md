> Player-facing requirements: [[Features/Controls]]

Files: `scripts/characters/controllers/player_controller.gd`, `scripts/game/actions.gd`, `scripts/game/game_scene.gd` ("Action Pipeline" and "Pathfinding & Collision Checks" sections)

# Movement

## Controls

- [x] `MOV-1` `PlayerController` reads only the left mouse button
- [ ] `MOV-2` Every action reachable by mouse alone
- [ ] `MOV-3` Keyboard shortcuts
- [x] `MOV-4` Pathfinding forbids diagonals
- [x] `MOV-14` A click on the character's own tile becomes `Actions.pick_up()`, since `MOV-12` rejects a zero-step move. With nothing to pick up it just spends the turn, which is the wait. The host decides, since only it knows what's on the tile when the turn happens (see [[Implementation/Objects#Ground Items]])

## Pathfinding and Movement

- [x] `MOV-6` `AStarGrid2D` built from the tile map's used rect; `_perform_move` walks one tile per turn
- [x] `MOV-7` Out-of-map destinations are clamped in pathfinding rather than validation, so the action keeps the player's real intent
- [x] `MOV-8` A new action replaces the player's current one and clears their path
- [x] `MOV-9` `_perform_move` recalculates the path when none exists or the next tile is blocked
- [x] `MOV-10` Partial paths are allowed, so an unreachable destination gives a path to the closest reachable tile
- [x] `MOV-11` Actions that can't make progress are dropped before any time passes
- [x] `MOV-12` A move whose path is only the actor's own tile is rejected, which makes blocked moves free
- [x] `MOV-13` Each step costs one action's worth of energy (see [[Implementation/World#Turn System]])

### Action pipeline

- A click becomes an action Dictionary (`Actions.move`, `Actions.pick_up`, `Actions.drop`) because Godot can send Dictionaries over the network but not custom class instances
- Actions never say who is acting. The host looks the actor up from the sender's player ID
- `submit_action` is the single entry point; `_is_action_valid` checks types, since the data comes from the network; `_perform_action` dispatches on type, so a new action type is one new branch and one new function
- Unknown action types finish immediately, so they can't block the turn cycle
- [ ] More action types (attack)

### Pathfinding

- [x] `_refresh_astar_obstacles(actor)` marks tiles of characters the actor can't share with as solid, using the team rules in [[Implementation/Characters#Team Rules]]

# Combat

Not started. Auto combat will likely be a new action type that the turn cycle repeats until the target is gone, like a move that repeats until the path is empty.

- [ ] `ACB-1` Auto combat action that repeats each turn until the target is gone
- [ ] `ACB-2` The clicked target is attacked first
- [ ] `ACB-3` Targeting preference: Lowest HP, Lowest HP percentage, Closest
- [ ] `ACB-4` Chase preference: Chase, Switch target, Stop
- [ ] `ACB-5` Attack preference: Melee, Ranged (uses the ranged slot weapon), Adaptive, Spellsword with Spell (melee when close, spells when far), Spellsword with Mystical Arts (melee when close, mystical arts when far), Spell, Mystical Arts
