# Step 1 - Action Pipeline and Entity IDs

## Goal

By the end of this guide:

- Every character has an **entity ID** (a number) and every player-controlled character has a **player ID** (a string)
- Player input is turned into an **action**: a plain Dictionary such as `{"type": "move", "destination": Vector2i(3, 4)}`
- All actions enter the game through **one function**: `submit_action(player_id, action)`
- Game logic no longer uses the `player` variable directly. It looks players up by ID
- Saving and loading is keyed by entity ID instead of the hardcoded `"player"` / `"npc"` keys

Nothing will *look* different when you run the game. That is expected: this is a refactor, meaning the structure changes but the behaviour stays the same. The game should still work after every part, so run it after each one.

> [!tip] Type the code, don't paste it
> Every code block has an explanation under it. Read the explanation first, then type the code yourself. If a line doesn't make sense, stop and work out why it's there before moving on. Godot needs **tabs** for indentation; pasted code from a browser may arrive as spaces.

---

## The big idea (read this first)

Right now, a click travels like this:

```
PlayerController --move_requested(tile)--> GameScene --> moves `player`
```

The game scene *assumes* the click belongs to `player`. In multiplayer there will be several players, and most of them won't be on this computer. Their clicks arrive as network messages.

After this guide, a click travels like this:

```
PlayerController --action_requested(action)--> GameScene._on_..._action_requested
                                                   |
                                                   v
                                     submit_action("local", action)
                                                   |
                                     validate -> queue -> turn cycle
```

`submit_action` doesn't care where the action came from. In Step 2, a client's handler will send the action to the host over the network, and the host will call the **same** `submit_action` with that client's player ID. Inventory and placing will just be new action types (`"pick_up"`, `"place"`) going through the same pipe.

### Why IDs instead of node references?

`action_list` is currently keyed by the `Character` node itself (`action_list[player]`). That works locally, but:

1. **A node reference can't be sent over the network.** "That object in my memory" means nothing on another computer. A number like `2` means the same thing everywhere.
2. **A node reference can't be saved.** When you load a game, the nodes are new objects. An ID written to the save file still matches up.
3. **A freed node becomes an invalid key.** When a character dies and is freed, any dictionary still using it as a key holds a broken reference.

### Why two kinds of ID?

| ID | Type | Identifies | Example |
|---|---|---|---|
| `entity_id` | `int` | A *thing in the world* (any character, later items/objects) | `1`, `2`, `3` |
| `player_id` | `String` | A *person playing the game* | `"local"`, later a profile name |

In Step 2 you will also meet the network **peer ID**, an int that Godot assigns each time someone connects. It changes on every connection, so it can't be used to recognise "the same person" in a save file. That's the job of `player_id`.

---

## Part 1 - Create the action definitions

Create a new script: `scripts/actions.gd`

```gdscript
extends RefCounted
class_name Actions

# Action type names. Use these constants instead of typing the strings by hand
const MOVE: String = "move"


# Creates an action that moves the actor to the destination tile
static func move(destination: Vector2i) -> Dictionary:
	return {
		"type": MOVE,
		"destination": destination,
	}
```

**What each part does:**

- `extends RefCounted`: this script is never added to the scene tree, so it doesn't need to be a `Node`. `RefCounted` is the lightweight base for plain helper scripts.
- `class_name Actions`: lets you write `Actions.move(...)` and `Actions.MOVE` from any script without `preload`.
- `const MOVE`: if you mistype `"mvoe"` as a string, nothing warns you and the action silently does nothing. If you mistype `Actions.MVOE`, Godot shows an error immediately. That's the reason to use constants.
- `static func move(...)`: a *static* function belongs to the class rather than an instance, so you call it as `Actions.move(tile)` without creating an `Actions` object. It's a small "factory" that guarantees every move action has the same shape.

**Why a Dictionary and not a custom class?** Godot's networking (RPCs, which come in Step 2) can send Dictionaries, Strings, ints and Vector2i directly. It can't send instances of your own classes. Using Dictionaries now means actions can go over the network unchanged later.

**Notice:** the action does *not* say who is moving. That's deliberate; see Part 4.

✅ **Run the game.** Nothing uses this yet, so it should behave exactly as before.

---

## Part 2 - Give characters IDs

Open `scripts/character.gd`.

**Remove** this line:

```gdscript
@export var is_player: bool = false
```

**Add** these lines in its place:

```gdscript
# Unique number for this character in the current world, assigned by the Game Scene
var entity_id: int = -1
# The player controlling this character. Empty means it's an NPC
var player_id: String = ""
# A character is a player if someone is controlling it
var is_player: bool:
	get:
		return not player_id.is_empty()
```

**What changed and why:**

- `entity_id` starts at `-1`, which means "not assigned yet". Valid IDs will start at 1, so `-1` can never be mistaken for a real ID.
- `entity_id` and `player_id` are **not** `@export`. The game assigns them at runtime, so they shouldn't be set by hand in the Inspector.
- `is_player` is now a **property with a getter**. Every time code reads `is_player`, Godot runs the `get:` block and returns the result. It no longer stores its own value.
  - Before, `is_player` and "who controls this" were two separate facts that could disagree (e.g. `is_player = true` but nobody controlling it). Now there's one source of truth: `player_id`. This is a common pattern, so remember it.
  - `turn_manager.gd` and the rest of `game_scene.gd` still read `actor.is_player`, so they keep working without changes.

Now open `scripts/game_scene.gd`. In `_ready()`, replace:

```gdscript
	player.is_player = true
```

with:

```gdscript
	player.player_id = LOCAL_PLAYER_ID
```

And near the top of the file, under the `@onready` lines, add:

```gdscript
# The player ID for the person playing on this computer
const LOCAL_PLAYER_ID: String = "local"
```

> [!question]- Think about it: why not just assign `is_player = true` anymore?
> `is_player` has a getter but no setter. Assigning to it wouldn't do what you expect, because the getter always recalculates from `player_id`. Setting `player_id` is now the *only* way to make something a player.

✅ **Run the game.** You should still be able to move, and the NPC should still move. If you get an error about `is_player`, search the project (Ctrl+Shift+F) for any remaining assignments to it.

---

## Part 3 - Register characters with IDs

The game scene needs two lookup tables:

- `entities`: entity ID → Character (every character)
- `players`: player ID → Character (only player-controlled ones)

In `game_scene.gd`, **add** these lines below `var action_list: Dictionary = {}`:

```gdscript
# Every character in the world, looked up by entity ID
var entities: Dictionary[int, Character] = {}
# Every player-controlled character, looked up by player ID
var players: Dictionary[String, Character] = {}
# The ID the next registered entity will receive
var next_entity_id: int = 1
# The action each player is currently performing, looked up by player ID
var pending_actions: Dictionary[String, Dictionary] = {}
```

**About `Dictionary[int, Character]`:** this is a *typed dictionary* (available since Godot 4.4). It works like `Array[Character]`: Godot shows an error if you put the wrong type in, and autocomplete knows what `entities[id]` returns. Your old `action_list: Dictionary` accepted anything.

**About `pending_actions`:** this will replace `action_list`. The new name says what's in it (actions that haven't finished yet), and it's keyed by player ID instead of by node.

> [!warning] Keep `action_list` for now
> Don't delete `action_list` or replace any of its uses yet. The turn cycle still depends on it, and `pending_actions` can't be swapped in line by line: it's keyed by a `String` player ID, so `pending_actions[actor]` (a `Character` key) is a type error. Part 5 rewrites those functions and removes `action_list` in one go. Until then, `pending_actions` exists but nothing uses it.

Next, add a new section to `game_scene.gd`. Put it **after** the "Lifecycle & Initialization" section (your checking instructions ask for logical function ordering, and registration is part of setup):

```gdscript
# ==============================================================================
# Entity Registry
# ==============================================================================

# Gives a character an entity ID and adds it to all the lookup tables
func _register_character(character: Character) -> void:
	# Assign a new ID if the character doesn't have one yet
	if character.entity_id < 0:
		character.entity_id = next_entity_id
		next_entity_id += 1
	
	# Add to the lookup tables
	entities[character.entity_id] = character
	if character.is_player:
		players[character.player_id] = character
	
	# Let the character take turns
	turn_manager.register_character(character)
```

**Line by line:**

- `if character.entity_id < 0`: only assign an ID if the character doesn't already have one. This makes the function safe to call twice and lets you give a character a specific ID before registering it later on.
- `next_entity_id += 1`: IDs are never reused. If ID 2 dies, the next spawn gets 3, not 2. Reusing IDs leads to bugs where old references (in a save file, in a network message that arrives late) point at the wrong thing.
- `turn_manager.register_character(...)`: registering in the world and registering for turns now happen in one place, so you can't forget one of them.

Now in `_ready()`, **replace**:

```gdscript
	turn_manager.register_character(player)
	turn_manager.register_character(npc)
```

with:

```gdscript
	_register_character(player)
	_register_character(npc)
```

> [!warning] Order matters
> `player.player_id = LOCAL_PLAYER_ID` must come **before** `_register_character(player)`. Otherwise `is_player` is still false during registration, and the player never gets added to `players`.

> [!info] A known limitation
> The Player and NPC are placed in the scene by hand, and they're registered in the same order every time, so the player always gets ID 1 and the NPC ID 2. That's why loading by ID (Part 6) works for now. When characters are *spawned* at runtime, loading will need to re-create them from the save file instead. That comes later; it's not needed yet.

✅ **Run the game.** Everything should still work. You can temporarily add `print(entities)` at the end of `_ready()` to see the table, then remove it.

---

## Part 4 - The single entry point: `submit_action`

This is the core of Step 1. Add a new section after "Entity Registry":

```gdscript
# ==============================================================================
# Action Pipeline
# ==============================================================================

# The single entry point for all player actions, local or (later) from the network
func submit_action(player_id: String, action: Dictionary) -> void:
	# Find the character this player controls
	var actor: Character = players.get(player_id)
	if actor == null:
		push_warning("[Actions] Unknown player: %s" % player_id)
		return
	
	# Reject actions that aren't allowed right now
	if not _is_action_valid(actor, action):
		return
	
	# A new action replaces whatever the player was doing
	actor.clear_path()
	pending_actions[player_id] = action
	
	# Start the synchronized turn cycle (if not already running)
	_start_turn_cycle()


# Returns true if the actor is allowed to perform the action
func _is_action_valid(actor: Character, action: Dictionary) -> bool:
	match action.get("type", ""):
		Actions.MOVE:
			var destination = action.get("destination")
			
			# The destination must be a tile position
			if not (destination is Vector2i):
				return false
			
			# Ignore clicks on the actor's own tile
			if destination == actor.grid_pos:
				return false
			
			return true
	
	# Unknown action types are always rejected
	return false
```

**Why the actor comes from `player_id` and not from the action:**
Imagine the action said `{"actor_id": 2, ...}`. In multiplayer, a modified client could send `actor_id` of *someone else's* character and control it. Looking the actor up from the **sender's** player ID means a player can only ever control their own character. The rule is: **the host never trusts what a client says about who it is.**

**Why check the type at all?**
In Step 2, actions will arrive from other computers, and the host can't assume they're well-formed (bugs, version mismatches, cheating). A Dictionary can hold anything, so `destination is Vector2i` makes sure the value really is a tile position before any other code uses it. Validating at the entry point means you only write this check once, no matter how many places actions come from.

**Why there's no "is the tile reachable?" check:**
Clicking outside the map, or on a tile occupied by a hostile, is still a valid *request*: "walk as far towards there as you can". Whether the tile can actually be reached is decided by the move itself in Part 5, because it can change from step to step (the NPC moves; later, someone builds a wall). This gives you two separate questions, answered in two places:

| Question | Answered by | Example of "no" |
|---|---|---|
| Is this request allowed? | `_is_action_valid` | `destination` is a String, or the action type doesn't exist |
| How far can I get? | `_perform_move` | A hostile or a wall is in the way |

Out-of-map coordinates are still safe here, because Part 5 clamps them into the map before pathfinding.

**Why `actor.clear_path()`:** this also fixes an existing bug. Previously, if you clicked a new destination while walking, the old path was kept (the path was only recalculated when it was empty), so your character kept walking to the old spot. Now a new action wipes the old path, and the next step calculates a fresh one.

> [!question]- Think about it: why does `match` fall through to `return false`?
> If someone sends `{"type": "fly"}` (a type that doesn't exist), none of the `match` branches run, and the function reaches the final `return false`. Rejecting anything unrecognised is safer than accepting it.

Now replace the old signal handler. **Delete** `_on_player_controller_move_requested` entirely, and **add** in its place (in the "Signal Callbacks" section):

```gdscript
# Triggered when PlayerController requests an action for the local player
func _on_player_controller_action_requested(action: Dictionary) -> void:
	submit_action(LOCAL_PLAYER_ID, action)
```

This handler is deliberately tiny. In Step 2 it becomes "if I'm the host, call `submit_action`; otherwise send the action to the host". That's the only line that needs to change for networking.

> Don't run yet: the turn cycle still uses the old `action_list`. Part 5 fixes that.

---

## Part 5 - Make the turn cycle perform actions

The old `_take_step` mixed two jobs: *choosing who acts* and *doing a move*. You'll split them so that adding a new action type later means adding one function, not editing the turn loop.

### 5a. Replace the player branch of `_take_step`

Replace the whole `# 2. Player Turn` block (from `if actor.is_player:` down to just before `# 3. NPC Turn`) with:

```gdscript
	# 2. Player Turn
	if actor.is_player:
		var action: Dictionary = pending_actions.get(actor.player_id, {})
		
		# Player has no queued action while another actor acts; wait a full turn
		if action.is_empty():
			actor.consume_energy()
			return
		
		# Perform one step of the action, then remove it once it's finished
		var is_finished: bool = await _perform_action(actor, action)
		if is_finished and is_same(pending_actions.get(actor.player_id), action):
			pending_actions.erase(actor.player_id)
```

Also change `var actor = ready_characters[0]` to `var actor: Character = ready_characters[0]` so the type is explicit.

**Two things to understand here:**

1. **`await` on a function that returns a value.** `_perform_action` will wait for the step animation, so it's a *coroutine*. `var x = await some_function()` waits for it to finish and then gives you its return value. Here, that value is "is the action finished?".

2. **`is_same(...)`.** While this player is walking (during the `await`), they might click somewhere else. That calls `submit_action`, which puts a *new* action into `pending_actions`. When the old step finishes, we must not erase the new action by mistake.
   - `is_same(a, b)` checks whether `a` and `b` are *the very same Dictionary object*, not just equal-looking ones. So we only erase the action if it's still the one we just performed.
   - `==` wouldn't work here: two separate clicks on the same tile create two Dictionaries that are `==` but not `is_same`.

### 5b. Add the action functions

Add these to the "Turn System & Action Processing" section, below `_take_step`:

```gdscript
# Performs one step of an action. Returns true when the action is finished
func _perform_action(actor: Character, action: Dictionary) -> bool:
	match action["type"]:
		Actions.MOVE:
			return await _perform_move(actor, action)
	
	# Unknown actions finish immediately so they can't block the turn cycle
	push_warning("[Actions] No handler for action type: %s" % action["type"])
	return true


# Moves the actor one tile towards the destination. Returns true when the move is finished
func _perform_move(actor: Character, action: Dictionary) -> bool:
	# Clicks outside the map aim for the nearest tile on the map's edge
	var destination: Vector2i = _clamp_to_map(action["destination"])
	
	# Calculate a path if there is none yet, or if the next tile has become blocked
	if not actor.has_path() or is_tile_blocked_for(actor, actor.path[0]):
		_refresh_astar_obstacles(actor)
		# true = if the destination can't be reached, path to the closest reachable tile instead
		actor.set_path(astar.get_id_path(actor.grid_pos, destination, true))
	
	# No tiles left to walk: the actor has arrived, or is as close as it can get
	if not actor.has_path():
		return true
	
	# Consume energy and animate single-tile step
	actor.consume_energy()
	actor.continue_path()
	await actor.step_completed
	
	# The move is finished once the whole path has been walked
	return not actor.has_path()
```

**Compare this with your old code.** What changed is:

- **Partial paths.** The third argument of `get_id_path` is `allow_partial_path`. Without it, an unreachable destination (e.g. a hostile standing on it) returns an empty path, and the player doesn't move at all. With it, A* returns a path to the reachable tile *closest* to the destination. So the player walks up to the hostile, or up to the wall, and stops there.
- **One path calculation instead of two.** The old code had a "first calculation" and a separate "detour" calculation, each with its own failure check. With partial paths, a blocked next tile just means "recalculate". Recalculating can't produce a blocked step, because `_refresh_astar_obstacles` marks the blockers as solid first.
- **Why this can't loop forever:** if the closest reachable tile is the one the actor is standing on, the path is just `[current tile]`. `set_path` removes the first tile (the actor's own), the path is empty, and the move finishes.

- Every `action_list.erase(actor)` + `return` became `return true` ("finished"). `_perform_move` no longer manages the action list; it just reports back. `_take_step` decides what to do with the action. Each function now has one job.
- `action_list[actor].get("destination", ...)` became `action["destination"]`. The action is passed in, so the function doesn't need to know where actions are stored.
- `_perform_action` is a **dispatcher**: it looks at the `type` and calls the right handler. Adding inventory later looks like this:

  ```gdscript
  		Actions.PICK_UP:
  			return await _perform_pick_up(actor, action)
  ```

- The unknown-type fallback returns `true` on purpose. If it returned `false`, a bad action would never finish, and the `while has_active_player_actions()` loop would run forever.

### 5c. Update the helper functions

In `has_active_player_actions()`, replace the body with:

```gdscript
	# Check if any player has an action waiting
	if not pending_actions.is_empty():
		return true
	
	# Check if any player still has remaining path tiles to complete
	for character in players.values():
		if character.has_path():
			return true
	
	return false
```

Looping over `players.values()` instead of all characters with an `is_player` check is simpler, and it's what the `players` table is for.

Add this helper to the "Pathfinding & Collision Checks" section:

```gdscript
# Returns the tile inside the map that is closest to the given tile
func _clamp_to_map(tile: Vector2i) -> Vector2i:
	return tile.clamp(astar.region.position, astar.region.end - Vector2i.ONE)
```

`get_id_path` can't handle points outside the grid: it prints an error and returns an empty path, even with partial paths turned on. So out-of-map clicks are pulled onto the map first. `Vector2i.clamp(min, max)` limits x and y separately: clicking at `(50, -7)` on a 10×10 map becomes `(9, 0)`, the top-right corner. `region.end` is the first tile *past* the edge (`position + size`), which is why `Vector2i.ONE` is subtracted.

> [!question]- Think about it: why clamp in `_perform_move` and not in `_is_action_valid` or the controller?
> The action keeps the player's real intention ("go towards (50, -7)"). If the map grew, or a later version used the destination for something else (e.g. walking off the edge to the world map, from your World Map Screen idea), the original value would still be there. Clamping is a pathfinding detail, so it lives next to the pathfinding.

In `_refresh_astar_obstacles`, change the signature from:

```gdscript
func _refresh_astar_obstacles(for_actor: Character = player) -> void:
```

to:

```gdscript
func _refresh_astar_obstacles(for_actor: Character) -> void:
```

The default `= player` was a hidden assumption that "the actor is probably the local player". Every call already passes the actor, so the default isn't needed, and removing it means Godot will complain if a future call forgets to pass one.

Finally, **delete** `var action_list: Dictionary = {}`, then search the file for `action_list` (Ctrl+F). There should be no matches left (also update the comment in `_start_turn_cycle` that mentions it).

> [!important] The rule from now on
> The `player` and `npc` variables are only for **scene setup** in `_ready()`. Game logic must look characters up through `players`, `entities` or the turn manager. If you catch yourself typing `player.` outside of `_ready()`, that's code that will break in multiplayer.

> Still don't run: the PlayerController still emits the old signal. Part 6 fixes that.

---

## Part 6 - Make the PlayerController send actions

Open `scripts/player_controller.gd`. Change the signal:

```gdscript
# Signal to request an action for this controller's player
signal action_requested(action: Dictionary)
```

Then replace the body of `_unhandled_input` with:

```gdscript
	if not tile_map:
		return
	
	# If the left mouse button is pressed
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# Get the tile map location clicked, even if it's outside the map
		var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
		# Request a move towards the clicked tile
		action_requested.emit(Actions.move(tile_coord))
```

The `if tile_map.get_used_rect().has_point(tile_coord)` check is gone, so clicks outside the map are sent too. The game scene clamps them, as you set up in Part 5.

**Why the controller builds the action:** the controller's job is "turn input into intentions". It knows the player clicked a tile, so it creates a move action. Later, right-clicking an item in the inventory might create a `"use_item"` action. The controller still doesn't know *which* player it belongs to; the game scene adds that in the handler from Part 4.

### Reconnect the signal in the editor

> [!warning] This step is easy to miss
> Signal connections made in the editor are saved inside `game_scene.tscn`, referring to the signal **by name**. You renamed `move_requested` to `action_requested`, so the old connection is now broken.

1. Open `game_scene.tscn`
2. Select `Player/PlayerController`
3. Open the **Node** dock → **Signals** tab
4. If the old `move_requested` connection is still listed, right-click it → **Disconnect**
5. Double-click `action_requested(action: Dictionary)` → connect it to `GameScene` → method `_on_player_controller_action_requested`
6. Save the scene

✅ **Run the game now.** Test:

- Clicking moves the player like before
- The NPC still moves when you move
- **New:** clicking a new tile *while walking* changes direction straight away (the bug fix from Part 4)
- Clicking your own tile does nothing
- **New:** clicking the NPC's tile walks you up next to the NPC
- **New:** clicking outside the map walks you to the nearest edge tile

If clicks do nothing, the signal connection is the most likely cause. Check the Output panel for errors.

---

## Part 7 - Save and load by entity ID

Saves currently use hardcoded `"player"` and `"npc"` keys. You'll save every entity by ID instead, and remove the duplicate loading code. (Right now the same loading logic is written twice: in `_ready()` and in `_on_pause_menu_load_requested`.)

### 7a. Add a save version constant

Near the top of `game_scene.gd`:

```gdscript
# Increase this whenever the save format changes
const SAVE_VERSION: int = 2
```

Your saves already have `"version": 1`. This is exactly what that field is for: the format is changing, so the number goes up, and the loading code can recognise old saves.

### 7b. Add a "Save & Load" section

```gdscript
# ==============================================================================
# Save & Load
# ==============================================================================

# Collects the whole game state into a Dictionary that can be written to a save file
func _build_save_data() -> Dictionary:
	# Save every character under its entity ID
	var character_data: Dictionary = {}
	for entity_id in entities:
		character_data[str(entity_id)] = entities[entity_id].save()
	
	return {
		"version": SAVE_VERSION,
		"total_ticks": turn_manager.total_ticks,
		"next_entity_id": next_entity_id,
		"characters": character_data,
	}


# Restores the game state from a save Dictionary
func _apply_save_data(save_data: Dictionary) -> void:
	# Refuse saves written in an older format
	if int(save_data.get("version", 1)) < SAVE_VERSION:
		push_warning("[Save] Save file uses an old format and can't be loaded")
		return
	
	# Cancel anything players were doing before the load
	pending_actions.clear()
	for character in entities.values():
		character.clear_path()
	
	# Restore each character by its entity ID
	var character_data: Dictionary = save_data.get("characters", {})
	for id_text in character_data:
		var entity_id: int = int(id_text)
		if entities.has(entity_id):
			entities[entity_id].load_data(character_data[id_text])
	
	# Restore world counters
	turn_manager.total_ticks = int(save_data.get("total_ticks", 0))
	next_entity_id = max(next_entity_id, int(save_data.get("next_entity_id", next_entity_id)))
```

**Points worth understanding:**

- **`str(entity_id)` and `int(id_text)`:** JSON object keys are always strings. If you save `{1: ...}`, it comes back as `{"1": ...}`. So you convert to a string when saving and back to an int when loading. (This is also why your existing code does `int(data.get("grid_x", 0))`: JSON turns every number into a float.)
- **Clearing actions and paths before loading:** if you load while walking, the old path refers to the old position. Without clearing, your character would keep walking a path from the *previous* game state.
- **`max(next_entity_id, ...)`:** makes sure the counter never goes *backwards*. If it did, a newly spawned entity could get an ID that's already in use.
- **Rejecting old versions:** the simplest option for a hobby project. A real game would *migrate* old saves (convert `"player"` → `"characters"["1"]`). If you want practice, try writing that migration yourself as an extra exercise.

### 7c. Use the new functions

In `_ready()`, replace the whole `if not SaveManager.pending_save_data.is_empty():` block with:

```gdscript
	# If pending save data exists, restore game state
	if not SaveManager.pending_save_data.is_empty():
		_apply_save_data(SaveManager.pending_save_data)
		SaveManager.pending_save_data = {}
```

In `_on_pause_menu_save_requested()`, replace the `var save_data = {...}` block with:

```gdscript
	var save_data: Dictionary = _build_save_data()
```

In `_on_pause_menu_load_requested()`, replace everything between the empty-check and `$PauseMenu.visible = false` with:

```gdscript
	_apply_save_data(save_data)
```

Notice how short the callbacks have become. They now just connect the UI to `_build_save_data` / `_apply_save_data`.

✅ **Run the game and test:**

1. Start a **New Game**, move somewhere, open the pause menu, **Save**
2. Move somewhere else, then **Load** that save. You should jump back
3. Quit to desktop, start again, and use **Resume**. You should be where you saved
4. Load one of your **old** saves. You should see the "old format" warning in the Output panel, and nothing should crash

Your old saves are in Godot's user data folder (in Godot: **Project → Open User Data Folder** → `saves`). You can delete them once you've tested step 4.

---

## Part 8 - Review your work

Go through this checklist (it's based on your `Checking Instructions.md`):

- [ ] Searching the project for `action_list` and `move_requested` finds nothing
- [ ] `player.` and `npc.` only appear inside `_ready()` in `game_scene.gd`
- [ ] Every new function has a comment above it explaining what it does
- [ ] `game_scene.gd` sections are in a logical order: Lifecycle → Entity Registry → Action Pipeline → Turn System → Pathfinding → Save & Load → Signal Callbacks
- [ ] All tests from Parts 6 and 7 still pass

Then commit. A good message would be something like: `Route player input through action pipeline; add entity and player IDs`.

---

## What you've built, and what's next

You now have:

```
Input ──> Action (Dictionary) ──> submit_action(player_id, action)
                                       │  look up actor by player_id
                                       │  validate
                                       ▼
                                 pending_actions ──> turn cycle ──> _perform_action ──> _perform_move
```

**Deliberately left for later:**

- **Game logic still waits for animations** (`await actor.step_completed`). In multiplayer, the host shouldn't wait for animations. Instead, it should calculate the result and tell clients "entity 1 moved to (3, 4)", and each client animates by itself. You'll deal with this in Step 2, when there's a real reason to.
- **NPCs don't use actions yet.** They still call their own movement code. That's fine because only the host will run NPCs.

> [!question]- Think about it: should NPCs submit actions too?
> If `NPCController` produced `Actions.move(...)` and the turn cycle ran `_perform_action` for NPCs as well, there would be only *one* movement implementation for everyone. That makes bugs less likely (e.g. NPCs currently can walk off the map because their movement skips the clamping and pathfinding in `_perform_move`). It's a good optional exercise once Step 1 is working.

**Step 2** (multiplayer skeleton) will build directly on this: the client's version of `_on_player_controller_action_requested` will send the action to the host by RPC, and the host will call `submit_action` with that client's player ID.
