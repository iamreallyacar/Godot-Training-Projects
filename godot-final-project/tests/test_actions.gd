extends GdUnitTestSuite

# Actions sent over the network are rebuilt safely (TR-23)


# A move with a tile destination survives the trip
func test_move_round_trip() -> void:
	var action: Action = Actions.from_dict(MoveAction.new(Vector2i(3, 4)).to_dict())
	assert_object(action).is_instanceof(MoveAction)
	assert_vector((action as MoveAction).destination).is_equal(Vector2i(3, 4))


# Unknown or missing types are refused
func test_unknown_type_is_refused() -> void:
	assert_object(Actions.from_dict({"type": "fly"})).is_null()
	assert_object(Actions.from_dict({"type": 5})).is_null()
	assert_object(Actions.from_dict({})).is_null()


# Fields of the wrong type are refused
func test_bad_field_is_refused() -> void:
	assert_object(Actions.from_dict({"type": MoveAction.TYPE, "destination": "here"})).is_null()


# An attack with a target entity and auto flag survives the trip
func test_attack_round_trip() -> void:
	# Single attack round-trip
	var single_attack: Action = Actions.from_dict(AttackAction.new(42, false).to_dict())
	assert_object(single_attack).is_instanceof(AttackAction)
	assert_int((single_attack as AttackAction).target_id).is_equal(42)
	assert_bool((single_attack as AttackAction).auto).is_false()

	# Auto attack round-trip
	var auto_attack: Action = Actions.from_dict(AttackAction.new(99, true).to_dict())
	assert_object(auto_attack).is_instanceof(AttackAction)
	assert_int((auto_attack as AttackAction).target_id).is_equal(99)
	assert_bool((auto_attack as AttackAction).auto).is_true()


# Attack actions with malformed target_id or auto fields are refused
func test_attack_bad_fields_are_refused() -> void:
	# Target ID of wrong type is rejected
	assert_object(Actions.from_dict({"type": AttackAction.TYPE, "target_id": "goblin", "auto": false})).is_null()

	# Auto flag of wrong type is rejected
	assert_object(Actions.from_dict({"type": AttackAction.TYPE, "target_id": 42, "auto": "yes"})).is_null()


# A drop action with inventory slot or direct item ID survives the trip
func test_drop_round_trip() -> void:
	# Drop from inventory slot round-trip
	var slot_drop: Action = Actions.from_dict(DropAction.new(2, 5).to_dict())
	assert_object(slot_drop).is_instanceof(DropAction)
	assert_int((slot_drop as DropAction).slot_index).is_equal(2)
	assert_int((slot_drop as DropAction).count).is_equal(5)
	assert_str((slot_drop as DropAction).item_id).is_empty()

	# Drop direct item ID round-trip
	var direct_drop: Action = Actions.from_dict(DropAction.new(-1, 3, "wood").to_dict())
	assert_object(direct_drop).is_instanceof(DropAction)
	assert_int((direct_drop as DropAction).slot_index).is_equal(-1)
	assert_int((direct_drop as DropAction).count).is_equal(3)
	assert_str((direct_drop as DropAction).item_id).is_equal("wood")


# Drop actions with malformed slot or count fields are refused
func test_drop_bad_fields_are_refused() -> void:
	# Slot of wrong type is rejected
	assert_object(Actions.from_dict({"type": DropAction.TYPE, "slot": "first", "count": 1})).is_null()

	# Count of wrong type is rejected
	assert_object(Actions.from_dict({"type": DropAction.TYPE, "slot": 0, "count": "all"})).is_null()


# A wait action survives the trip
func test_wait_round_trip() -> void:
	# Wait action round-trip
	var wait_action: Action = Actions.from_dict(WaitAction.new().to_dict())
	assert_object(wait_action).is_instanceof(WaitAction)
	assert_str(wait_action.get_type()).is_equal(WaitAction.TYPE)


# An enter map action survives the trip
func test_enter_round_trip() -> void:
	# Enter action round-trip
	var enter_action: Action = Actions.from_dict(EnterAction.new().to_dict())
	assert_object(enter_action).is_instanceof(EnterAction)
	assert_str(enter_action.get_type()).is_equal(EnterAction.TYPE)


# A pick up action survives the trip
func test_pickup_round_trip() -> void:
	# Pick up action round-trip
	var pickup_action: Action = Actions.from_dict(PickUpAction.new().to_dict())
	assert_object(pickup_action).is_instanceof(PickUpAction)
	assert_str(pickup_action.get_type()).is_equal(PickUpAction.TYPE)
