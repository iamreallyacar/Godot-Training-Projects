extends Action
class_name CancelCarryAction

# Cancels placement of carried furniture, returning the item to inventory or dropping excess (BLD-10).

const TYPE: String = "cancel_carry"


# Initializes a cancel carry action
func _init() -> void:
	pass


# Cancel carry actions are sent as "cancel_carry"
func get_type() -> String:
	return TYPE


# Checks whether the actor can cancel carried furniture
func is_valid(_world: World, actor: Character) -> bool:
	# Actor must not be defeated and must be carrying furniture
	return actor != null and not actor.is_defeated() and actor.has_carried_furniture()


# Canceling carried furniture consumes 1 turn (TR-15)
func get_step_cost(_world: World, _actor: Character) -> int:
	return 1


# Performs the cancellation: returns item to inventory or drops on ground if full
func perform(world: World, actor: Character) -> bool:
	# Verify actor is still carrying furniture
	if not actor.has_carried_furniture():
		return true

	# Retrieve carried item ID and clear overhead visual
	var item_id: String = actor.get_carried_furniture_id()
	actor.clear_carried_furniture()

	# Add back to actor's inventory
	var excess: int = actor.inventory.add_item(item_id, 1)

	# If inventory is full, drop excess items authoritatively on the actor's tile
	if excess > 0:
		world.drop_items_at(item_id, excess, actor.grid_pos)

	world.log_message("[World] Returned %s to inventory" % item_id.capitalize())
	return true


# Returns action data as a Dictionary for network serialization
func to_dict() -> Dictionary:
	return super.to_dict()


# Restores action data from a network Dictionary
func load_data(_data: Dictionary) -> bool:
	return true
