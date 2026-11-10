class_name MapExits
extends RefCounted
# How an object changes maps, and what players on each map are told (see
# [[Requirements/World#Entering and Leaving Maps]])


# Returns the exit on a tile, or null if there is none
static func exit_at(map: GameMap, tile: Vector2i) -> MapExitTag:
	if not map.has_objects_at(tile):
		return null
	for object: GameObject in map.objects_at(tile):
		if object.works(MapExitTag.NAME):
			var exit: MapExitTag = object.tag(MapExitTag.NAME)
			return exit
	return null


# Moves an object through an exit
static func take(context: ActionContext, object: GameObject, exit: MapExitTag) -> void:
	send_to(context, object, exit.map_id, exit.tile)


# Sends an object to a tile of a map. Players on the map left see it go and those on the map reached see it
# arrive. A player's own client is told the new map as it is now, so what is told after this in the same
# batch of results still fits it
static func send_to(context: ActionContext, object: GameObject, map_id: int, tile: Vector2i) -> void:
	var world: GameWorld = context.world
	if map_id == object.map_id:
		world.move(object, object.place.at_tile(tile))
		context.tell({"type": "moved", "id": object.id, "tile": tile}, Audience.on_map(world, map_id))
		return
	var left: int = object.map_id
	world.move(object, Place.on_map(map_id, tile, object.location))
	if world.is_player(object):
		var snapshot: Dictionary = world.snapshot_for(object)
		context.tell({"type": "changed_map", "id": object.id, "snapshot": snapshot}, Audience.player(object))
	context.tell({"type": "removed", "id": object.id}, Audience.on_map(world, left))
	context.tell_added(object)
