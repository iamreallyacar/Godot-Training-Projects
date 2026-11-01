class_name DefeatRules
extends RefCounted
# What happens to a defeated object (see Requirements/Death.md, Defeat and Drops). Nothing has an
# inventory, equipment or a way to come back yet, so every defeated object is simply gone


# Takes a defeated object out of the game
static func defeat(object: GameObject, context: ActionContext) -> void:
	assert(not context.world.is_player(object), "Player defeat is not built, and nothing can defeat a player yet")
	var audience: Audience = Audience.on_map(context.world, object.map_id)
	context.world.remove(object)
	context.tell({"type": "removed", "id": object.id}, audience)
