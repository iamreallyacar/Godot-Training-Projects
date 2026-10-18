> Player-facing requirements: [[Features/Controls]]

Files: `scripts/characters/controllers/player_controller.gd`, `scripts/game/actions.gd`, `scripts/game/game_scene.gd` ("Action Pipeline" and "Pathfinding & Collision Checks" sections)

The step-by-step build of this is in [[Guides/Step 1 - Action Pipeline]].

# Movement

## From click to action

```
PlayerController --action_requested(action)--> GameScene._on_player_controller_action_requested
                                                  host: submit_action(local player ID, action)
                                                  client: sends the action to the host (see Multiplayer)
```

- [x] `PlayerController` is added to the local player's character at runtime (`_add_local_player_controls`), along with the `Camera2D`
- [x] It turns a left click into `Actions.move(tile)`. The tile comes from `local_to_map`, so clicks outside the map still produce a tile
- [x] `Actions` builds actions as plain Dictionaries (`{"type": "move", "destination": Vector2i}`) because Godot can send Dictionaries over the network but not instances of custom classes
- [x] Action type names are constants (`Actions.MOVE`), so a typo is an error instead of a silent no-op
- [x] Actions never say who is acting; the host looks the actor up from the sender's player ID

## Action pipeline

- [x] `submit_action(player_id, action)` is the single entry point for player actions
- [x] `_is_action_valid` rejects unknown types, a destination that isn't a `Vector2i`, and moves that can't take a single step
- [x] A new action replaces the player's current one (`pending_actions[player_id]`) and clears their walking path
- [x] `_perform_action` is a dispatcher on the action type; `_perform_move` handles `Actions.MOVE`. A new action type means one new match branch and one new function
- [x] Unknown action types finish immediately, so they can't block the turn cycle
- [x] `_can_progress` and `_end_stuck_player_actions` drop an action that can't make progress before any time passes
- [ ] More action types (pick up, place, attack)

## Pathfinding

- [x] `AStarGrid2D` built from the tile map's used rect, with `DIAGONAL_MODE_NEVER`
- [x] `_refresh_astar_obstacles(actor)` marks tiles of characters the actor can't share with as solid, using the team rules in [[Implementation/Characters#Teams]]
- [x] `_find_path` asks for a partial path, so an unreachable destination gives a path to the closest reachable tile
- [x] `_clamp_to_map` pulls out-of-map destinations onto the edge. It lives in pathfinding rather than validation so the action keeps the player's real intent
- [x] `_perform_move` recalculates the path when there is none or the next tile has become blocked, then takes one step: consumes energy, moves, and tells clients
- [x] A path of one tile (the actor's own) means no step is possible, which is what makes blocked moves free

## Input

- [ ] Mouse-only control for everything
- [ ] Keyboard shortcuts

# Combat

Not started. Auto combat will likely be a new action type that the turn cycle repeats until the target is gone, like a move that repeats until the path is empty.
