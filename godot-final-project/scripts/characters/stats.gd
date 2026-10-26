extends RefCounted
class_name Stats

# The names of every stat, so code refers to them by a checked name instead of typed-out text.
# Species and class resources still store them as text keys, which recalculate_stats checks against this list

const MAX_HP: String = "max_hp"
const MAX_SP: String = "max_sp"
const MAX_STAMINA: String = "max_stamina"
const ATK: String = "atk"
const DEF: String = "def"
const SPEED: String = "speed"
const ACC: String = "acc"
const EVA: String = "eva"
const MYS: String = "mys"
const RES: String = "res"
const CHA: String = "cha"

# Each stat's value when neither species nor class sets it
const DEFAULTS: Dictionary[String, int] = {
	MAX_HP: 100,
	MAX_SP: 0,
	MAX_STAMINA: 100,
	ATK: 0,
	DEF: 0,
	SPEED: 100,
	ACC: 100,
	EVA: 0,
	MYS: 0,
	RES: 0,
	CHA: 0,
}

# A stat's Potential (levelling speed multiplier) is stored under the stat's name plus this, e.g. "atk_potential"
const POTENTIAL_SUFFIX: String = "_potential"
# A Potential's value when unset: normal levelling speed
const DEFAULT_POTENTIAL: int = 100


# Returns true if a key names a known stat or a known stat's Potential
static func is_known(key: String) -> bool:
	if DEFAULTS.has(key):
		return true
	return key.ends_with(POTENTIAL_SUFFIX) and DEFAULTS.has(key.trim_suffix(POTENTIAL_SUFFIX))
