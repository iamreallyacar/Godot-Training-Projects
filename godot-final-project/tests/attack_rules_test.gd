extends GdUnitTestSuite
# Checks that an attack feeds its attacker's and target's real stats into the hit and damage checks
# Covers: Requirements/Hit Rules#Hit Check
# Covers: Requirements/Hit Rules#Damage Check

const SEEDS: int = 300

var _player: GameObject
var _enemy: GameObject


# Starts every test with the new game's player and enemy
func before_test() -> void:
	var world: GameWorld = TestContent.world()
	_player = world.player_in_slot(1)
	_enemy = world.start_map().objects[1]


# Returns what the checks give for the Human player attacking the Slime with these random numbers
func _expected(rng: RandomNumberGenerator) -> Dictionary:
	var to_hit: int = HitRules.to_hit(8, 7, 0, 0)
	var to_eva: int = HitRules.to_eva(6, 0, 0)
	if not HitRules.hits(to_hit, to_eva, HitRules.MELEE_EVA_MULTIPLIER, rng):
		return {"hit": false, "damage": 0}

	# A hit rolls the bare hands, then the target's protection
	var raw: int = DamageRules.raw_damage(DamageRules.barehanded_roll(0, rng), 7, 0)
	return {"hit": true, "damage": DamageRules.final_damage(raw, 0, rng)}


func test_an_attack_matches_the_checks_for_every_seed() -> void:
	for attack_seed: int in SEEDS:
		var attack_rng: RandomNumberGenerator = RandomNumberGenerator.new()
		var check_rng: RandomNumberGenerator = RandomNumberGenerator.new()
		attack_rng.seed = attack_seed
		check_rng.seed = attack_seed
		assert_dict(AttackRules.attack(_player, _enemy, attack_rng)).is_equal(_expected(check_rng))


func test_attacks_both_hit_and_miss() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = SEEDS
	var hits: int = 0
	for i: int in SEEDS:
		var attack: Dictionary = AttackRules.attack(_player, _enemy, rng)
		if attack["hit"]:
			hits += 1
	assert_int(hits).is_greater(0)
	assert_int(hits).is_less(SEEDS)
