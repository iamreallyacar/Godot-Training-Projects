class_name MoveAction
extends Action
# One step in one of 8 directions (see [[Requirements/Controls]])

const TYPE: String = "move"
static var SHAPE: ValueShape = ValueShape.new({
	"type": ValueShape.text([TYPE]),
	"direction": ValueShape.vector2i().accepting(MoveAction._is_one_step, "one tile in one of 8 directions"),
})

var _direction: Vector2i


# Makes a step in a direction
func _init(direction: Vector2i) -> void:
	assert(_is_one_step(direction), "A move is one tile in one of 8 directions, got %s" % direction)
	_direction = direction


# Returns what is wrong with an action's shape. Actions come from clients, who are not trusted
static func problems(message: Dictionary) -> Array[String]:
	return SHAPE.problems("A move", message, false)


# Makes the action of a checked message
static func from_message(message: Dictionary) -> Action:
	var direction: Vector2i = SHAPE.read(message)["direction"]
	return MoveAction.new(direction)


# Returns whether the step would do anything
func can_apply(world: GameWorld, actor: GameObject) -> bool:
	return can_enter(world, actor, actor.tile + _direction)


# Returns whether the actor may stand on a tile of its map
static func can_enter(world: GameWorld, actor: GameObject, tile: Vector2i) -> bool:
	var map: GameMap = world.map_of(actor)
	if not can_stand_on(world, map, actor, tile):
		return false

	# An exit's far side counts as where the step ends
	var exit: MapExitTag = MapExits.exit_at(map, tile)
	return exit == null or can_stand_on(world, world.map_with_id(exit.map_id), actor, exit.tile)


# Returns whether the actor could stand on a tile of a map, whatever map it is on now
static func can_stand_on(world: GameWorld, map: GameMap, actor: GameObject, tile: Vector2i) -> bool:
	return map.is_inside(tile) and not _is_blocked(world, map, actor, tile)


# Takes the step; a step onto an exit ends on its far side, so this map only sees the actor leave
func step(context: ActionContext, actor: GameObject) -> bool:
	var tile: Vector2i = actor.tile + _direction
	var exit: MapExitTag = MapExits.exit_at(context.world.map_of(actor), tile)
	if exit != null:
		MapExits.take(context, actor, exit)
		return false
	context.world.move(actor, actor.place.at_tile(tile))
	context.tell({"type": "moved", "id": actor.id, "tile": actor.tile}, Audience.on_map(context.world, actor.map_id))
	return false


# Returns whether the tile's ground, an obstacle or an enemy character there keeps the actor off it (see
# [[Requirements/Teams#Tiles]])
static func _is_blocked(world: GameWorld, map: GameMap, actor: GameObject, tile: Vector2i) -> bool:
	if not Terrain.is_walkable(map.ground_at(tile)):
		return true
	if not map.has_objects_at(tile):
		return false
	for object: GameObject in map.objects_at(tile):
		if object.works(ObstacleTag.NAME):
			return true
		if object != actor and object.has_tag(CharacterTag.NAME) and _cannot_share(world, actor, object):
			return true
	return false


# Returns whether two characters are kept off each other's tile (see [[Requirements/Teams#Tiles]])
static func _cannot_share(world: GameWorld, actor: GameObject, other: GameObject) -> bool:
	if world.relations.is_enemy(actor, other):
		return true
	var actor_tag: ActorTag = actor.tag(ActorTag.NAME)
	var other_tag: ActorTag = other.tag(ActorTag.NAME)
	return actor_tag.group == Relations.DEFAULT_HOSTILE and other_tag.group == Relations.DEFAULT_HOSTILE


# Returns whether a direction is one tile in one of 8 directions
static func _is_one_step(value: Variant) -> bool:
	var direction: Vector2i = value
	return direction != Vector2i.ZERO and absi(direction.x) <= 1 and absi(direction.y) <= 1
