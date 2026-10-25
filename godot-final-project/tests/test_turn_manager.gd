extends GdUnitTestSuite

# Turn order and time passing (TR-1, TR-2, TR-11, TR-12)

var _manager: TurnManager


# A fresh turn manager for every test
func before_test() -> void:
	_manager = auto_free(TurnManager.new())


# Registers characters on one map and returns them
func _register(characters: Array[Character], map_id: String = "home") -> Array[Character]:
	for character in characters:
		auto_free(character)
		_manager.register_character(character, map_id)
	return characters


# Nobody is idle
func _never_idle(_character: Character) -> bool:
	return false


# TR-11: ready players come first in slot order, then NPCs by entity id, whatever order they were registered in
func test_ready_order_is_players_by_slot_then_npcs() -> void:
	var npc_b: Character = TestHelpers.make_character(100, 0, 7)
	var player_2: Character = TestHelpers.make_character(100, 2)
	var npc_a: Character = TestHelpers.make_character(100, 0, 3)
	var player_1: Character = TestHelpers.make_character(100, 1)
	_register([npc_b, player_2, npc_a, player_1])

	# Players by slot, then NPCs by id
	var ready_list: Array[Character] = _manager.get_ready_characters(_never_idle)
	assert_array(ready_list).contains_exactly([player_1, player_2, npc_a, npc_b])


# TR-11: NPCs on different maps are ordered by map first, since entity ids repeat across maps
func test_npcs_ordered_by_map_then_id() -> void:
	var cave_npc: Character = _register([TestHelpers.make_character(100, 0, 1)], "cave")[0]
	var bay_npc: Character = _register([TestHelpers.make_character(100, 0, 9)], "bay")[0]

	# Bay comes before cave
	assert_array(_manager.get_ready_characters(_never_idle)).contains_exactly([bay_npc, cave_npc])


# TR-12: idle characters are left out of the ready list
func test_idle_characters_are_left_out() -> void:
	var player: Character = TestHelpers.make_character(100, 1)
	var npc: Character = TestHelpers.make_character(100, 0, 1)
	_register([player, npc])

	# Players count as idle here, so only the NPC is ready
	var ready_list: Array[Character] = _manager.get_ready_characters(func(c: Character) -> bool: return c.is_player)
	assert_array(ready_list).contains_exactly([npc])


# Characters without a full turn of energy aren't ready
func test_spent_characters_are_not_ready() -> void:
	var npc: Character = _register([TestHelpers.make_character(100, 0, 1)])[0]
	npc.consume_energy()

	# Nobody is ready
	assert_array(_manager.get_ready_characters(_never_idle)).is_empty()
	assert_bool(_manager.has_ready_characters(_never_idle)).is_false()


# Checks whether any non-idle character has enough energy to act
func test_has_ready_characters() -> void:
	var player: Character = TestHelpers.make_character(100, 1)
	var npc: Character = TestHelpers.make_character(100, 0, 1)
	_register([player, npc])

	# Both characters are ready
	assert_bool(_manager.has_ready_characters(_never_idle)).is_true()

	# Idle characters are ignored
	player.consume_energy()
	assert_bool(_manager.has_ready_characters(func(c: Character) -> bool: return not c.is_player)).is_false()

	# When all ready characters spend energy, none remain ready
	npc.consume_energy()
	assert_bool(_manager.has_ready_characters(_never_idle)).is_false()


# The ticks until the next character is ready come from the fastest one
func test_ticks_until_next_ready_uses_fastest() -> void:
	var slow: Character = TestHelpers.make_character(50, 0, 1)
	var fast: Character = TestHelpers.make_character(200, 0, 2)
	_register([slow, fast])
	slow.consume_energy()
	fast.consume_energy()

	# Speed 200 refills in 50 ticks, before Speed 50
	assert_int(_manager.ticks_until_next_ready(_never_idle)).is_equal(50)


# Partial ticks round up, so the character is really ready once that time has passed
func test_ticks_until_energy_rounds_up() -> void:
	var character: Character = _register([TestHelpers.make_character(30, 0, 1)])[0]
	character.consume_energy()

	# 1000 / 3 rounds up, and the character can act after that many ticks
	var ticks: int = _manager.ticks_until_energy(character, Character.ENERGY_PER_TURN)
	assert_int(ticks).is_equal(334)
	_manager.advance_ticks(ticks)
	assert_bool(character.can_act()).is_true()


# Speed 0 characters never become ready, so they report -1
func test_speed_zero_never_ready() -> void:
	var character: Character = _register([TestHelpers.make_character(0, 0, 1)])[0]
	character.consume_energy()

	# No amount of ticks makes it ready
	assert_int(_manager.ticks_until_next_ready(_never_idle)).is_equal(-1)


# Advancing time gives everyone energy, counts the ticks and announces every single tick
func test_advance_ticks_emits_every_tick() -> void:
	var character: Character = _register([TestHelpers.make_character(100, 0, 1)])[0]
	character.consume_energy()
	var tick_count: Array[int] = [0]
	_manager.tick_advanced.connect(func() -> void: tick_count[0] += 1)

	# 40 ticks: 40 signals, 40 counted, 40 x 100 energy gained
	_manager.advance_ticks(40)
	assert_int(tick_count[0]).is_equal(40)
	assert_int(_manager.ticks_passed).is_equal(40)
	assert_int(character.current_energy).is_equal(4000)


# Unregistered characters no longer take turns
func test_unregister_removes_character() -> void:
	var npc: Character = _register([TestHelpers.make_character(100, 0, 1)])[0]
	_manager.unregister_character(npc)

	# Nobody is left to take a turn
	assert_array(_manager.get_ready_characters(_never_idle)).is_empty()
