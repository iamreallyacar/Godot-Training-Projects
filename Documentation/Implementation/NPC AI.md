> Player-facing requirements: [[Features/NPC AI]]

Files: `scripts/characters/controllers/npc_controller.gd`, `scripts/game/game_scene.gd` (`_set_up_character`, `_take_step`)

# Current Behaviour

Placeholder AI: the NPC walks one tile left, then right, and turns around when blocked.

- [x] `NPCController` is a child node of an NPC character. It is only added on the host, because only the host runs NPCs
- [x] `choose_action()` returns an action (currently `Actions.move`), alternating left and right
- [x] On an NPC's turn, `_take_step` clears its path and runs the chosen action through `_perform_action`, the same function player actions use
- [x] NPC actions skip `submit_action` and its validation, since they never come from the network
- [x] An NPC's turn always ends, even if it couldn't move or has no controller
- [x] NPCs take their turns through the turn system (see [[Implementation/World#Turn Cycle]])

# Goals

Not started.

# Roles

Not started.

# Work

Not started.
