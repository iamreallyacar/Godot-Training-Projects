class_name MapExits
extends RefCounted
# How a character changes maps through an exit (see Requirements/World.md, Entering and Leaving Maps)


# Returns the exit on a tile, or null if there is none
static func exit_at(map: GameMap, tile: Vector2i) -> MapExitTag:
	for object: GameObject in map.objects_at(tile):
		if object.works(MapExitTag.NAME):
			var exit: MapExitTag = object.tag(MapExitTag.NAME)
			return exit
	return null


# Moves an object through an exit. The player is told the new map as it is now, so what is told after
# this in the same batch of results still fits it
static func take(context: ActionContext, object: GameObject, exit: MapExitTag) -> void:
	context.world.move_to_map(object, exit.map_id, exit.tile)
	context.tell({
		"type": "changed_map",
		"id": object.id,
		"to": exit.map_id,
		"snapshot": context.world.snapshot_for(object),
	})
