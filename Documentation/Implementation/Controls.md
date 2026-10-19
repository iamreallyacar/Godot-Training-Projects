> Player-facing requirements: [[Features/Controls]]

Files: `scripts/characters/controllers/player_controller.gd`, `scripts/game/actions.gd`, `scripts/game/game_scene.gd` ("Action Pipeline" and "Pathfinding & Collision Checks" sections)

# Movement

## Controls

- [x] `MOV-1` Only the left mouse button is read (`PlayerController`)
- [ ] `MOV-2` Every action reachable by mouse alone
- [ ] `MOV-3` Keyboard shortcuts
- [x] `MOV-4` `AStarGrid2D` uses `DIAGONAL_MODE_NEVER`
- [x] `MOV-14` `PlayerController` turns a click on the character's own tile into `Actions.pick_up()` instead of a move, since `MOV-12` rejects a move that can't take a step. With nothing to pick up, the action just spends the turn, which is the wait (see [[Implementation/Objects#Ground Items]]). The host decides, since only it knows what's on the tile when the turn happens

## Pathfinding and Movement

- [x] `MOV-6` `AStarGrid2D` built from the tile map's used rect; `_perform_move` walks the path one tile at a time
- [x] `MOV-7` `_clamp_to_map` pulls out-of-map destinations onto the edge. It lives in pathfinding rather than validation so the action keeps the player's real intent
- [x] `MOV-8` A new action replaces the player's current one (`pending_actions[player_id]`) and clears their walking path
- [x] `MOV-9` `_perform_move` recalculates the path when there is none or the next tile has become blocked, then takes one step: consumes energy, moves, and tells clients
- [x] `MOV-10` `_find_path` asks for a partial path, so an unreachable destination gives a path to the closest reachable tile
- [x] `MOV-11` `_can_progress` and `_end_stuck_player_actions` drop an action that can't make progress before any time passes
- [x] `MOV-12` `_is_action_valid` rejects moves that can't take a single step. A path of one tile (the actor's own) means no step is possible, which is what makes blocked moves free
- [x] `MOV-13` Each step consumes one action's worth of energy (see [[Implementation/World#Turn System]])

### From click to action

```
PlayerController --action_requested(action)--> GameScene._on_player_controller_action_requested
                                                  host: submit_action(local player ID, action)
                                                  client: sends the action to the host (see Multiplayer)
```

- [x] `PlayerController` is added to the local player's character at runtime (`_add_local_player_controls`), along with the `Camera2D`
- [x] It turns a left click into `Actions.move(tile)`, or `Actions.pick_up()` on the character's own tile (`MOV-14`). The tile comes from `local_to_map`, so clicks outside the map still produce a tile
- [x] `Actions` builds actions as plain Dictionaries (`{"type": "move", "destination": Vector2i}`) because Godot can send Dictionaries over the network but not instances of custom classes
- [x] Action type names are constants (`Actions.MOVE`), so a typo is an error instead of a silent no-op
- [x] Actions never say who is acting; the host looks the actor up from the sender's player ID

### Action pipeline

- [x] `submit_action(player_id, action)` is the single entry point for player actions
- [x] `_is_action_valid` rejects unknown types and a destination that isn't a `Vector2i`
- [x] `_perform_action` is a dispatcher on the action type; `_perform_move` handles `Actions.MOVE`. A new action type means one new match branch and one new function
- [x] Unknown action types finish immediately, so they can't block the turn cycle
- [x] `Actions.PICK_UP` is always valid and finishes in one turn (see [[Implementation/Objects#Ground Items]])
- [x] `Actions.DROP` (`{"type": "drop", "slot": int, "count": int}`) checks that slot and count are ints, since they come from the network, then that the slot holds enough (see [[Implementation/Objects#Ground Items]])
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
