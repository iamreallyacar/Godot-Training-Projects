class_name NewGame
extends RefCounted
# Builds the world a new game starts in

const CONTENT_PATH: String = "res://data/content/placeholder.json"
const PLAYER_ENTRY: String = "player_character"
const ENEMY_ENTRY: String = "slime"

# [Provisional] Close enough to walk to, and on neither of the player's lines
const ENEMY_OFFSET: Vector2i = Vector2i(3, -2)


# Returns a world holding the player and one enemy
static func start() -> GameWorld:
	var world: GameWorld = GameWorld.new()
	world.rng.randomize()
	var builder: ObjectBuilder = ObjectBuilder.new(world.catalog, ContentFile.read(CONTENT_PATH))
	var center: Vector2i = Vector2i(world.map.size / 2, world.map.size / 2)
	world.player = builder.build(PLAYER_ENTRY)
	world.map.place(world.player, center)
	world.map.place(builder.build(ENEMY_ENTRY), center + ENEMY_OFFSET)
	return world
