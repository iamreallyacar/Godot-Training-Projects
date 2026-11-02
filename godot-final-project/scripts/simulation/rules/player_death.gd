class_name PlayerDeath
extends RefCounted
# What happens to a player who dies (see Requirements/Death.md, Player Death)


# Wakes a player on their fixed spot, whole and able to act. They are told they can act here, as no turn of
# theirs ends now that would tell them
static func wake(player: GameObject, context: ActionContext) -> void:
	var world: GameWorld = context.world
	var health: HealthTag = player.tag(HealthTag.NAME)
	health.hp = Stats.max_hp(player)
	var actor: ActorTag = player.tag(ActorTag.NAME)
	actor.next_turn = 0.0
	actor.controller.action = null
	var map: GameMap = world.start_map()
	MapExits.send_to(context, player, map.id, _wake_tile(world, map, player))
	context.tell_changed(player)
	context.tell({"type": "ready", "id": player.id}, Audience.player(player))


# Returns the player's fixed spot or, if something now keeps them off it, the nearest tile that is free.
# Rings grow outwards, so this ends on any map that has a free tile
static func _wake_tile(world: GameWorld, map: GameMap, player: GameObject) -> Vector2i:
	var spot: Vector2i = NewGame.start_tile(map, world.slot_of(player))
	for radius: int in map.size:
		for y: int in range(-radius, radius + 1):
			for x: int in range(-radius, radius + 1):
				var tile: Vector2i = spot + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == radius and _can_wake_on(world, map, player, tile):
					return tile
	assert(false, "Map %d has no free tile for player %d to wake on" % [map.id, player.id])
	return spot


# Returns whether a player can wake on a tile; a tile with an exit would take them away at once on stepping
static func _can_wake_on(world: GameWorld, map: GameMap, player: GameObject, tile: Vector2i) -> bool:
	return MoveAction.can_stand_on(world, map, player, tile) and MapExits.exit_at(map, tile) == null
