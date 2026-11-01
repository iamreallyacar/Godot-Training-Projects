class_name MapExits
extends RefCounted
# How an object changes maps through an exit (see Requirements/World.md, Entering and Leaving Maps)


# Returns the exit on a tile, or null if there is none
static func exit_at(map: GameMap, tile: Vector2i) -> MapExitTag:
	for object: GameObject in map.objects_at(tile):
		if object.works(MapExitTag.NAME):
			var exit: MapExitTag = object.tag(MapExitTag.NAME)
			return exit
	return null


# Moves an object through an exit. Players on the map left see it go and those on the map reached see it
# arrive. A player's own client is told the new map as it is now, so what is told after this in the same
# batch of results still fits it
static func take(context: ActionContext, object: GameObject, exit: MapExitTag) -> void:
	var world: GameWorld = context.world
	var left: int = object.map_id
	world.move(object, Place.on_map(exit.map_id, exit.tile, object.location))
	if world.is_player(object):
		var snapshot: Dictionary = world.snapshot_for(object)
		context.tell({"type": "changed_map", "id": object.id, "snapshot": snapshot}, Audience.player(object))
	context.tell({"type": "removed", "id": object.id}, Audience.on_map(world, left))
	context.tell_added(object)
