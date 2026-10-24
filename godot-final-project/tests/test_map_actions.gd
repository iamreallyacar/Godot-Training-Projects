extends GdUnitTestSuite

# The real actions on a real map: when they may start, whether they can go on, and what one turn of them does

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

var _world: World


# A generated 50 x 50 plains map with nothing on it, in the scene tree so its entities are ready
func before_test() -> void:
	_world = WORLD_SCENE.instantiate()
	_world.setup("test_plains", Maps.GENERATED_MAP_SCENE, "plains", Vector2i.ZERO)
	add_child(_world)


# Frees the map after each test
func after_test() -> void:
	_world.free()


# Adds a character on a tile. slot 0 makes an NPC, 1 to 4 a player
func _add_character(team: Character.Team, tile: Vector2i, slot: int = 0) -> Character:
	return _world.spawn_entity({"kind": Character.KIND, "team": team, "slot": slot, "grid_x": tile.x, "grid_y": tile.y}) as Character


# A move walks one tile per turn and finishes on arrival
func test_move_walks_one_step_per_turn() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var move: MoveAction = MoveAction.new(Vector2i(7, 5))
	assert_bool(move.is_valid(_world, player)).is_true()

	# Two tiles away: the first step isn't the end, the second is
	assert_bool(move.perform(_world, player)).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(6, 5))
	assert_bool(move.perform(_world, player)).is_true()
	assert_vector(player.grid_pos).is_equal(Vector2i(7, 5))


# A move to the tile the actor already stands on can't start
func test_move_to_own_tile_is_refused() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	assert_bool(MoveAction.new(Vector2i(5, 5)).is_valid(_world, player)).is_false()


# A move whose next tile becomes blocked finds a way around it
func test_move_goes_around_a_new_blocker() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var move: MoveAction = MoveAction.new(Vector2i(8, 5))
	move.perform(_world, player)

	# A hostile steps onto the next tile on the path, so the next step goes around it
	_add_character(Character.Team.HOSTILE, Vector2i(7, 5))
	assert_bool(move.can_progress(_world, player)).is_true()
	move.perform(_world, player)
	assert_vector(player.grid_pos).is_not_equal(Vector2i(7, 5))


# A single attack needs the target beside the actor; an auto attack doesn't
func test_attack_reach() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(8, 5))
	assert_bool(AttackAction.new(hostile.entity_id).is_valid(_world, player)).is_false()
	assert_bool(AttackAction.new(hostile.entity_id, true).is_valid(_world, player)).is_true()


# A single attack hits once and is finished
func test_single_attack_hits_once() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(6, 5))
	var hp_before: int = hostile.hp
	assert_bool(AttackAction.new(hostile.entity_id).perform(_world, player)).is_true()
	assert_int(hostile.hp).is_less(hp_before)


# A single attack that misses deals no damage and finishes
func test_single_attack_misses() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(6, 5))
	hostile.current_stats[Stats.EVA] = 100
	var hp_before: int = hostile.hp
	assert_bool(AttackAction.new(hostile.entity_id).perform(_world, player)).is_true()
	assert_int(hostile.hp).is_equal(hp_before)


# An auto attack that misses deals no damage and continues the attack
func test_auto_attack_misses_and_continues() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(6, 5))
	hostile.current_stats[Stats.EVA] = 100
	var hp_before: int = hostile.hp
	var attack: AttackAction = AttackAction.new(hostile.entity_id, true)
	assert_bool(attack.perform(_world, player)).is_false()
	assert_int(hostile.hp).is_equal(hp_before)


# Attacks log hits and misses with character names and damage to the world message log
func test_attack_logs_combat_events() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	player.character_name = "Hero"
	player.current_stats[Stats.ATK] = 10
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(6, 5))
	hostile.character_name = "Goblin"
	var logged_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: logged_messages.append(msg))

	# Successful hit logs attacker, target, and damage
	AttackAction.new(hostile.entity_id).perform(_world, player)
	assert_int(logged_messages.size()).is_equal(1)
	assert_str(logged_messages[0]).is_equal("Hero hits Goblin for 10 damage")

	# Missed attack logs miss
	hostile.current_stats[Stats.EVA] = 100
	AttackAction.new(hostile.entity_id).perform(_world, player)
	assert_int(logged_messages.size()).is_equal(2)
	assert_str(logged_messages[1]).is_equal("Hero misses Goblin")

	# Defeating attack logs both the hit and defeat
	hostile.current_stats[Stats.EVA] = 0
	hostile.set_hp(1)
	AttackAction.new(hostile.entity_id).perform(_world, player)
	assert_int(logged_messages.size()).is_equal(4)
	assert_str(logged_messages[2]).is_equal("Hero hits Goblin for 10 damage")
	assert_str(logged_messages[3]).is_equal("Goblin was defeated")


# An auto attack steps towards a target that is too far away, and keeps going
func test_auto_attack_chases() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(8, 5))
	var attack: AttackAction = AttackAction.new(hostile.entity_id, true)
	assert_bool(attack.perform(_world, player)).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(6, 5))


# Friends can't be attacked
func test_friends_cant_be_attacked() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var other_player: Character = _add_character(Character.Team.PLAYER, Vector2i(6, 5), 2)
	assert_bool(AttackAction.new(other_player.entity_id).is_valid(_world, player)).is_false()


# Players can target neutrals to attack them (TEM-12), but cannot attack friends (TEM-11)
func test_neutral_can_be_targeted_by_player() -> void:
	# Add player, neutral and friendly characters
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var neutral: Character = _add_character(Character.Team.NEUTRAL, Vector2i(6, 5))
	var friendly: Character = _add_character(Character.Team.FRIENDLY, Vector2i(5, 6))

	# Neutrals are valid targets for single and auto attacks
	assert_bool(AttackAction.new(neutral.entity_id).is_valid(_world, player)).is_true()
	assert_bool(AttackAction.new(neutral.entity_id, true).is_valid(_world, player)).is_true()

	# Friendlies and other players cannot be targeted
	assert_bool(AttackAction.new(friendly.entity_id).is_valid(_world, player)).is_false()


# Hostile NPCs cannot target neutrals; only the player side can (TEM-12)
func test_neutral_cant_be_targeted_by_hostile() -> void:
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(5, 5))
	var neutral: Character = _add_character(Character.Team.NEUTRAL, Vector2i(6, 5))
	assert_bool(AttackAction.new(neutral.entity_id).is_valid(_world, hostile)).is_false()
	assert_bool(AttackAction.new(neutral.entity_id, true).is_valid(_world, hostile)).is_false()


# A character cannot target itself
func test_self_cant_be_targeted() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	assert_bool(AttackAction.new(player.entity_id).is_valid(_world, player)).is_false()


# Attacking a neutral turns it hostile immediately and logs it, even when the attack hits
func test_attacking_neutral_turns_it_hostile_on_hit() -> void:
	# Add player and neutral characters
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	player.character_name = "Hero"
	player.current_stats[Stats.ATK] = 5
	var neutral: Character = _add_character(Character.Team.NEUTRAL, Vector2i(6, 5))
	neutral.character_name = "Villager"
	var logged_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: logged_messages.append(msg))

	# Player attacks neutral
	assert_int(neutral.team).is_equal(Character.Team.NEUTRAL)
	assert_bool(AttackAction.new(neutral.entity_id).perform(_world, player)).is_true()

	# Target became hostile immediately and both directions recognize hostility
	assert_int(neutral.team).is_equal(Character.Team.HOSTILE)
	assert_bool(neutral.is_hostile_to(player)).is_true()
	assert_bool(player.is_hostile_to(neutral)).is_true()

	# Log contains hostile announcement and hit damage
	assert_int(logged_messages.size()).is_equal(2)
	assert_str(logged_messages[0]).is_equal("Villager became hostile!")
	assert_str(logged_messages[1]).is_equal("Hero hits Villager for 5 damage")


# Attacking a neutral turns it hostile even when the attack misses (TEM-12)
func test_attacking_neutral_turns_it_hostile_on_miss() -> void:
	# Add player and high-evasion neutral character
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	player.character_name = "Hero"
	var neutral: Character = _add_character(Character.Team.NEUTRAL, Vector2i(6, 5))
	neutral.character_name = "Villager"
	neutral.current_stats[Stats.EVA] = 100
	var logged_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: logged_messages.append(msg))

	# Player attacks neutral and misses
	assert_bool(AttackAction.new(neutral.entity_id).perform(_world, player)).is_true()

	# Target still became hostile
	assert_int(neutral.team).is_equal(Character.Team.HOSTILE)
	assert_bool(neutral.is_hostile_to(player)).is_true()
	assert_bool(player.is_hostile_to(neutral)).is_true()

	# Log contains hostile announcement and miss message
	assert_int(logged_messages.size()).is_equal(2)
	assert_str(logged_messages[0]).is_equal("Villager became hostile!")
	assert_str(logged_messages[1]).is_equal("Hero misses Villager")


# An NPC hit down to 0 HP is removed from the map
func test_defeated_npc_is_removed() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(6, 5))
	hostile.set_hp(1)
	AttackAction.new(hostile.entity_id).perform(_world, player)
	assert_bool(_world.entities.has(hostile.entity_id)).is_false()


# When an NPC defeats the sole player on a map, the acting NPC is not deleted mid-turn
func test_npc_defeats_player_does_not_despawn_acting_npc_immediately() -> void:
	# Set up a real Maps system with home settlement and a player
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)
	var world: World = maps.load_map(Maps.HOME_MAP_ID)
	var player: Character = maps.spawn_player({"slot": 1, "kind": Character.KIND, "team": Character.Team.PLAYER, "grid_x": 5, "grid_y": 5})
	var npc: Character = world.spawn_entity({"kind": Character.KIND, "team": Character.Team.HOSTILE, "grid_x": 6, "grid_y": 5}) as Character

	# NPC attacks and defeats the player
	player.set_hp(1)
	AttackAction.new(player.entity_id).perform(world, npc)

	# Acting NPC must remain valid and not queued for deletion
	assert_bool(is_instance_valid(npc)).is_true()
	assert_bool(npc.is_queued_for_deletion()).is_false()


# A defeated player keeps all their items when waking up at home (DTH-3)
func test_defeated_player_keeps_items() -> void:
	# Set up Maps with home settlement and a player holding items
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)
	var world: World = maps.load_map(Maps.HOME_MAP_ID)
	var player: Character = maps.spawn_player({"slot": 1, "kind": Character.KIND, "team": Character.Team.PLAYER, "grid_x": 5, "grid_y": 5})
	player.inventory.add_item("wood", 10)
	player.inventory.add_item("sword", 1)
	var npc: Character = world.spawn_entity({"kind": Character.KIND, "team": Character.Team.HOSTILE, "grid_x": 6, "grid_y": 5}) as Character

	# NPC attacks and defeats the player
	player.set_hp(1)
	AttackAction.new(player.entity_id).perform(world, npc)

	# The player respawned at home and kept all items (DTH-3)
	var respawned_player: Character = maps.get_player(1)
	assert_object(respawned_player).is_not_null()
	assert_int(respawned_player.inventory.count_item("wood")).is_equal(10)
	assert_int(respawned_player.inventory.count_item("sword")).is_equal(1)


# Unload map cancels early if a player returned to the map before the deferred unload ran
func test_deferred_map_unload_guard_cancels_when_player_present() -> void:
	# Set up Maps with home settlement and a player
	var maps: Maps = auto_free(Maps.new())
	add_child(maps)
	var world: World = maps.load_map(Maps.HOME_MAP_ID)
	maps.spawn_player({"slot": 1, "kind": Character.KIND, "team": Character.Team.PLAYER, "grid_x": 5, "grid_y": 5})

	# Despawn the player so players list becomes empty
	maps.despawn_player(1)
	assert_bool(world.players.is_empty()).is_true()

	# Re-spawn a player on the world before unload executes
	maps.spawn_player({"slot": 1, "kind": Character.KIND, "team": Character.Team.PLAYER, "grid_x": 5, "grid_y": 5})
	assert_bool(world.players.is_empty()).is_false()

	# Invoking unload_map must detect the presence of players and abort unloading
	maps.unload_map(world)
	assert_bool(is_instance_valid(world)).is_true()
	assert_bool(world.is_inside_tree()).is_true()
	assert_bool(maps.get_worlds().has(world)).is_true()



# Dropping then picking up moves the items to the ground and back
func test_drop_then_pick_up() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	player.inventory.add_item("wood", 5)

	# Drop 3: they lie on the player's tile
	var drop: DropAction = DropAction.new(0, 3)
	assert_bool(drop.is_valid(_world, player)).is_true()
	drop.perform(_world, player)
	assert_int(player.inventory.count_item("wood")).is_equal(2)
	assert_int(_world.get_ground_items_at(Vector2i(5, 5))[0].count).is_equal(3)

	# Pick them back up: the pile is gone
	PickUpAction.new().perform(_world, player)
	assert_int(player.inventory.count_item("wood")).is_equal(5)
	assert_array(_world.get_ground_items_at(Vector2i(5, 5))).is_empty()


# A drop of more than the slot holds can't start
func test_drop_too_many_is_refused() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	player.inventory.add_item("wood", 2)
	assert_bool(DropAction.new(0, 3).is_valid(_world, player)).is_false()


# Dropping directly by item id places items on the actor's tile without touching inventory
func test_drop_by_item_id() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)

	# Direct drop of 2 wood: lies on the player's tile
	var drop: DropAction = DropAction.new(-1, 2, "wood")
	assert_bool(drop.is_valid(_world, player)).is_true()
	drop.perform(_world, player)
	assert_int(_world.get_ground_items_at(Vector2i(5, 5))[0].count).is_equal(2)
	assert_int(player.inventory.count_item("wood")).is_equal(0)


# Dropping the same item twice adds to one pile
func test_drops_share_a_pile() -> void:
	_world.drop_items_at("wood", 2, Vector2i(3, 3))
	_world.drop_items_at("wood", 4, Vector2i(3, 3))
	var piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(3, 3))
	assert_int(piles.size()).is_equal(1)
	assert_int(piles[0].count).is_equal(6)


# Dropping items onto a tile merges up to max_stack, spawning remainder as a new stack (GRD-6, ITM-2)
func test_drops_merge_up_to_max_stack_and_split_excess() -> void:
	# Drop near-full stack then drop more than fits
	_world.drop_items_at("wood", 995, Vector2i(3, 3))
	_world.drop_items_at("wood", 10, Vector2i(3, 3))

	# First stack should be capped at 999 and the remainder of 6 spawns as a second stack
	var piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(3, 3))
	assert_int(piles.size()).is_equal(2)
	assert_int(piles[0].count).is_equal(999)
	assert_int(piles[1].count).is_equal(6)


# Dropping items onto an already full ground stack creates a new stack (GRD-6)
func test_drops_on_already_full_pile_creates_new_pile() -> void:
	# Drop a full stack of 999 wood then drop 5 more
	_world.drop_items_at("wood", 999, Vector2i(4, 4))
	_world.drop_items_at("wood", 5, Vector2i(4, 4))

	# The full stack remains 999 and a new stack holds the 5
	var piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(4, 4))
	assert_int(piles.size()).is_equal(2)
	assert_int(piles[0].count).is_equal(999)
	assert_int(piles[1].count).is_equal(5)


# Dropping unstackable items creates separate piles of 1 (ITM-2, GRD-6)
func test_drops_unstackable_item_creates_separate_piles() -> void:
	# Dropping a sword twice creates two separate ground items since sword max_stack is 1
	_world.drop_items_at("sword", 1, Vector2i(6, 6))
	_world.drop_items_at("sword", 1, Vector2i(6, 6))

	# Each sword occupies its own ground item stack of 1
	var piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(6, 6))
	assert_int(piles.size()).is_equal(2)
	assert_int(piles[0].count).is_equal(1)
	assert_int(piles[1].count).is_equal(1)


# Dropping a count exceeding max_stack onto an empty tile splits across multiple piles (ITM-2, GRD-6)
func test_drop_count_exceeding_max_stack_splits_into_multiple_piles() -> void:
	# Dropping 2 swords at once splits into two stacks of 1
	_world.drop_items_at("sword", 2, Vector2i(7, 7))

	# Two distinct piles of count 1 should exist
	var piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(7, 7))
	assert_int(piles.size()).is_equal(2)
	assert_int(piles[0].count).is_equal(1)
	assert_int(piles[1].count).is_equal(1)


# Dropping items tops up multiple partially filled stacks before creating a new stack (GRD-6)
func test_drop_merges_across_multiple_partially_filled_stacks() -> void:
	# Set up two partial stacks on the same tile
	_world.drop_items_at("wood", 990, Vector2i(8, 8))
	_world.drop_items_at("wood", 995, Vector2i(8, 8))
	# Note: since 990 + 995 > 999, the second call already topped up stack 1 to 999 and created stack 2 with 986
	var initial_piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(8, 8))
	assert_int(initial_piles.size()).is_equal(2)
	assert_int(initial_piles[0].count).is_equal(999)
	assert_int(initial_piles[1].count).is_equal(986)

	# Drop 20 more wood: stack 2 needs 13 to reach 999, leaving 7 for a new 3rd stack
	_world.drop_items_at("wood", 20, Vector2i(8, 8))
	var final_piles: Array[GroundItem] = _world.get_ground_items_at(Vector2i(8, 8))
	assert_int(final_piles.size()).is_equal(3)
	assert_int(final_piles[0].count).is_equal(999)
	assert_int(final_piles[1].count).is_equal(999)
	assert_int(final_piles[2].count).is_equal(7)


# Entering a map only works on the world map, and picking up only off it
func test_world_map_only_actions() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	assert_bool(EnterAction.new().is_valid(_world, player)).is_false()
	assert_bool(PickUpAction.new().is_valid(_world, player)).is_true()

	# The same map marked as the world map flips both
	_world.is_world_map = true
	assert_bool(EnterAction.new().is_valid(_world, player)).is_true()
	assert_bool(PickUpAction.new().is_valid(_world, player)).is_false()


# Ranged attacks use the ranged slot to hit enemies at a distance without moving (EQP-11)
func test_ranged_attack_via_ranged_slot_at_distance() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(8, 5))
	var initial_hp: int = hostile.hp

	# Without a ranged weapon, attacking a non-adjacent enemy is invalid
	var melee_single: AttackAction = AttackAction.new(hostile.entity_id, false)
	assert_bool(melee_single.is_valid(_world, player)).is_false()

	# Equip a bow into the dedicated ranged slot
	player.equipment.equip(Equipment.SLOT_RANGED, "bow")

	# With bow equipped, attacking at distance 3 (<= 4) is valid
	var ranged_single: AttackAction = AttackAction.new(hostile.entity_id, false)
	assert_bool(ranged_single.is_valid(_world, player)).is_true()

	# Performing the attack shoots the enemy from afar without moving the player
	assert_bool(ranged_single.perform(_world, player)).is_true()
	assert_vector(player.grid_pos).is_equal(Vector2i(5, 5))
	assert_bool(hostile.hp < initial_hp).is_true()


# Adaptive combat uses melee when adjacent and ranged when at a distance (EQP-11, ACB-5)
func test_adaptive_attack_melee_when_adjacent_ranged_when_far() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(5, 5), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(7, 5))

	# Player equips sword in main hand (+5 Atk) and bow in ranged slot (+4 Atk)
	player.equipment.equip(Equipment.SLOT_MAIN_HAND, "sword")
	player.equipment.equip(Equipment.SLOT_RANGED, "bow")

	# Target at distance 2: auto attack shoots with ranged weapon without moving
	var attack: AttackAction = AttackAction.new(hostile.entity_id, true)
	var hp_before_shot: int = hostile.hp
	assert_bool(attack.perform(_world, player)).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(5, 5))
	var ranged_damage_dealt: int = hp_before_shot - hostile.hp
	assert_int(ranged_damage_dealt).is_equal(Combat.calculate_damage(player, hostile, true))

	# Move hostile to adjacent tile (6, 5)
	_world.step_to(hostile, Vector2i(6, 5))
	var hp_before_melee: int = hostile.hp
	assert_bool(attack.perform(_world, player)).is_false()
	var melee_damage_dealt: int = hp_before_melee - hostile.hp
	assert_int(melee_damage_dealt).is_equal(Combat.calculate_damage(player, hostile, false))


# Auto attack with ranged weapon beyond max range (4 tiles) steps closer before shooting
func test_ranged_attack_beyond_range_chases_until_in_range() -> void:
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(0, 0), 1)
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(6, 0))
	player.equipment.equip(Equipment.SLOT_RANGED, "bow")

	# Single attack beyond range 4 is invalid
	assert_bool(AttackAction.new(hostile.entity_id, false).is_valid(_world, player)).is_false()

	# Auto attack can chase
	var auto_attack: AttackAction = AttackAction.new(hostile.entity_id, true)
	assert_bool(auto_attack.is_valid(_world, player)).is_true()

	# First step moves from (0,0) to (1,0) (distance 5 > 4)
	assert_bool(auto_attack.perform(_world, player)).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(1, 0))

	# Second step moves from (1,0) to (2,0) (distance 4 <= 4)
	assert_bool(auto_attack.perform(_world, player)).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(2, 0))

	# At distance 4, next turn shoots instead of stepping closer
	var hp_before: int = hostile.hp
	assert_bool(auto_attack.perform(_world, player)).is_false()
	assert_vector(player.grid_pos).is_equal(Vector2i(2, 0))
	assert_bool(hostile.hp < hp_before).is_true()


# Ranged attack miss logs shoots-at-and-misses message (EQP-11)
func test_ranged_attack_miss_logs_message() -> void:
	# Add player with bow and high-evasion hostile at distance 3
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(2, 2), 1)
	player.character_name = "Archer"
	player.equipment.equip(Equipment.SLOT_RANGED, "bow")
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(5, 2))
	hostile.character_name = "Goblin"
	hostile.current_stats[Stats.EVA] = 100
	var logged_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: logged_messages.append(msg))

	# Single ranged attack shoots and misses
	var attack: AttackAction = AttackAction.new(hostile.entity_id, false)
	assert_bool(attack.perform(_world, player)).is_true()

	# Log contains ranged miss announcement
	assert_int(logged_messages.size()).is_equal(1)
	assert_str(logged_messages[0]).is_equal("Archer shoots at Goblin and misses")


# Shooting a neutral character turns it hostile even from afar (TEM-12, EQP-11)
func test_ranged_attack_neutral_turns_it_hostile() -> void:
	# Add player with bow and neutral character at distance 3
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(2, 2), 1)
	player.character_name = "Archer"
	player.equipment.equip(Equipment.SLOT_RANGED, "bow")
	var neutral: Character = _add_character(Character.Team.NEUTRAL, Vector2i(5, 2))
	neutral.character_name = "Villager"
	var logged_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: logged_messages.append(msg))

	# Player shoots neutral
	var attack: AttackAction = AttackAction.new(neutral.entity_id, false)
	assert_bool(attack.perform(_world, player)).is_true()

	# Neutral became hostile immediately
	assert_int(neutral.team).is_equal(Character.Team.HOSTILE)
	assert_bool(neutral.is_hostile_to(player)).is_true()
	assert_bool(player.is_hostile_to(neutral)).is_true()

	# Log contains hostile announcement and shoot damage message
	assert_int(logged_messages.size()).is_equal(2)
	assert_str(logged_messages[0]).is_equal("Villager became hostile!")
	assert_bool(logged_messages[1].begins_with("Archer shoots Villager for ")).is_true()


# Ranged attack defeating an enemy logs defeat and removes it from the world (EQP-11)
func test_ranged_attack_defeats_enemy_logs_message() -> void:
	# Add player with bow and weak hostile with 1 HP at distance 3
	var player: Character = _add_character(Character.Team.PLAYER, Vector2i(2, 2), 1)
	player.character_name = "Archer"
	player.equipment.equip(Equipment.SLOT_RANGED, "bow")
	var hostile: Character = _add_character(Character.Team.HOSTILE, Vector2i(5, 2))
	hostile.character_name = "Goblin"
	hostile.hp = 1
	var logged_messages: Array[String] = []
	_world.message_logged.connect(func(msg: String) -> void: logged_messages.append(msg))

	# Auto attack shoots and defeats target in one hit
	var attack: AttackAction = AttackAction.new(hostile.entity_id, true)
	assert_bool(attack.perform(_world, player)).is_true()

	# Target is defeated and removed from world
	assert_bool(hostile.is_defeated()).is_true()
	assert_bool(_world.entities.has(hostile.entity_id)).is_false()

	# Log contains shoot damage and defeat message
	assert_int(logged_messages.size()).is_equal(2)
	assert_bool(logged_messages[0].begins_with("Archer shoots Goblin for ")).is_true()
	assert_str(logged_messages[1]).is_equal("Goblin was defeated")
