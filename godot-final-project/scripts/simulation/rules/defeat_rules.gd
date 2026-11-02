class_name DefeatRules
extends RefCounted
# What happens to a defeated object (see Requirements/Death.md, Defeat and Drops). Nothing has an
# inventory, equipment or a way to come back yet except players, so every other defeated object is simply gone


# Wakes a defeated player, or takes any other defeated object out of the game
static func defeat(object: GameObject, context: ActionContext) -> void:
	if context.world.is_player(object):
		PlayerDeath.wake(object, context)
		return
	var audience: Audience = Audience.on_map(context.world, object.map_id)
	context.world.remove(object)
	context.tell({"type": "removed", "id": object.id}, audience)
