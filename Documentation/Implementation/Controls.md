> Player-facing requirements: [[Features/Controls]]

Files: `scripts/characters/controllers/`, `scripts/game/actions/`, `scripts/game/game_scene.gd` ("Action Pipeline" and "Turn System" sections), `scripts/game/world/world.gd` ("Movement & Collision Checks"), `scripts/game/world/pathfinder.gd`

# Movement

## Controls

- [x] `MOV-1` `PlayerController` reads only the left mouse button
- [ ] `MOV-2` Every action reachable by mouse alone
- [ ] `MOV-3` Keyboard shortcuts
- [x] `MOV-4` Pathfinding forbids diagonals
- [x] `MOV-14` A click on the character's own tile becomes a `PickUpAction`, since `MOV-12` rejects a zero-step move. With nothing to pick up it just spends the turn, which is the wait. The host decides, since only it knows what's on the tile when the turn happens (see [[Implementation/Objects#Ground Items]])

## Pathfinding and Movement

- [x] `MOV-6` `AStarGrid2D` built from the tile map's used rect; `MoveAction` walks one tile per turn
- [x] `MOV-7` Out-of-map destinations are clamped in pathfinding rather than validation, so the action keeps the player's real intent
- [x] `MOV-8` A new action replaces the player's current one and clears their path
- [x] `MOV-9` `MoveAction` recalculates the path when none exists or the next tile is blocked
- [x] `MOV-10` Partial paths are allowed, so an unreachable destination gives a path to the closest reachable tile
- [x] `MOV-11` Actions that can't make progress are dropped before any time passes
- [x] `MOV-12` A move whose path is only the actor's own tile is rejected, which makes blocked moves free
- [x] `MOV-13` Each step costs one action's worth of energy (see [[Implementation/World#Turn System]])

### Action pipeline

- Each action type is one `Action` subclass in `scripts/game/actions/` that keeps all its rules: `is_valid` (on submit, and before an NPC acts), `can_progress` (before time passes, defaults to `is_valid`), `perform` (one turn, returns true when finished). A new action type is one new file plus one line in `Actions.types`
- Actions travel over the network as Dictionaries (`to_dict`) because Godot can't send custom class instances. The host rebuilds them with `Actions.from_dict`, which refuses unknown types and fields of the wrong type, so `load_data` is where network data is type-checked and `is_valid` only checks game rules
- `Actions.types` is a `static var`, not a `const`: a `const` fails to compile whenever an action script ends up referring back to `Actions` (it did when actions took `GameScene`)
- Actions never say who is acting. The host looks the actor up from the sender's player ID
- `submit_action` is the single entry point for players. Actions are given the `World` only (`find_path`, `is_tile_blocked_for`, `step_along_path`, `pick_up_items_at`, `drop_items_at`), so they never see saving, joining or the turn loop
- Controllers extend `CharacterController`, and the character keeps a typed `controller` reference (`set_controller`). The turn cycle asks NPC controllers for `choose_action()`; `PlayerController` pushes actions through `action_requested` instead, since remote players' actions arrive over the network
- [ ] More action types (attack)

### Pathfinding

- [x] `World.find_path` passes the tiles of characters the actor can't share with to `Pathfinder` as solid, using the team rules in [[Implementation/Characters#Team Rules]]
- `Pathfinder` is a RefCounted owned by `World`, not a node: it has nothing in the scene and no RPCs. It knows only tiles, never characters, so map walls can be added to it without touching team rules

# Combat

Not started. Auto combat will likely be a new action type that the turn cycle repeats until the target is gone, like a move that repeats until the path is empty.

- [ ] `ACB-1` Auto combat action that repeats each turn until the target is gone
- [ ] `ACB-2` The clicked target is attacked first
- [ ] `ACB-3` Targeting preference: Lowest HP, Lowest HP percentage, Closest
- [ ] `ACB-4` Chase preference: Chase, Switch target, Stop
- [ ] `ACB-5` Attack preference: Melee, Ranged (uses the ranged slot weapon), Adaptive, Spellsword with Spell (melee when close, spells when far), Spellsword with Mystical Arts (melee when close, mystical arts when far), Spell, Mystical Arts
