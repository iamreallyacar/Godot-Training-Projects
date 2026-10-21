extends RefCounted
class_name SaveReader

# Reads values from saved or network data safely. A missing value quietly uses the default, since older saves
# leave out newer fields. A value of the wrong type warns and uses the default, instead of being turned into
# something else without a word (int("abc") is 0, bool("false") is true)


# Returns a whole number. JSON stores every number as a float, so whole floats are accepted
static func read_int(data: Dictionary, key: String, default: int, source: String) -> int:
	if not data.has(key):
		return default

	# Accept whole floats too, since JSON stores every number as a float
	var value: Variant = data[key]
	if value is int:
		return value
	if value is float:
		var number: float = value
		if is_equal_approx(number, roundf(number)):
			return roundi(number)
	_warn(source, key, value)
	return default


# Returns a number, accepting whole numbers too
static func read_float(data: Dictionary, key: String, default: float, source: String) -> float:
	if not data.has(key):
		return default

	# Accept ints too, since a whole number may be saved without a decimal point
	var value: Variant = data[key]
	if value is int:
		var whole: int = value
		return float(whole)
	if value is float:
		return value
	_warn(source, key, value)
	return default


# Returns text
static func read_string(data: Dictionary, key: String, default: String, source: String) -> String:
	if not data.has(key):
		return default

	# Anything other than a string falls back to the default with a warning
	var value: Variant = data[key]
	if value is String:
		return value
	_warn(source, key, value)
	return default


# Returns true or false
static func read_bool(data: Dictionary, key: String, default: bool, source: String) -> bool:
	if not data.has(key):
		return default

	# Anything other than a bool falls back to the default with a warning
	var value: Variant = data[key]
	if value is bool:
		return value
	_warn(source, key, value)
	return default


# Returns a Dictionary, or an empty one
static func read_dict(data: Dictionary, key: String, source: String) -> Dictionary:
	if not data.has(key):
		return {}

	# Anything other than a dictionary falls back to empty with a warning
	var value: Variant = data[key]
	if value is Dictionary:
		return value
	_warn(source, key, value)
	return {}


# Returns an Array, or an empty one
static func read_array(data: Dictionary, key: String, source: String) -> Array:
	if not data.has(key):
		return []

	# Anything other than an array falls back to empty with a warning
	var value: Variant = data[key]
	if value is Array:
		return value
	_warn(source, key, value)
	return []


# Reports a value of the wrong type
static func _warn(source: String, key: String, value: Variant) -> void:
	push_warning("[Save] %s: \"%s\" has a bad value (%s), using the default" % [source, key, value])
