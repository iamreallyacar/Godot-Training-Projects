class_name ValueShape
extends RefCounted
# Declares the values of a tag or of a client message once: each key, its kind and its limits. Checking
# plain data and reading it into typed values both come from this, so the two cannot disagree

enum Kind { WHOLE, INT, NUMBER, TEXT, VECTOR2I, TILE, WHOLE_BY_NAME }

# BOTH is in content data and in saves. OPTIONAL_IN_CONTENT may be left out of content data, but a save has
# it. SAVED_ONLY is state a new object makes itself, so content data must not give it
enum Use { BOTH, SAVED_ONLY, OPTIONAL_IN_CONTENT }

var _fields: Dictionary[String, Field] = {}


# One key of a shape: build it with ValueShape's whole, text and the other makers, then add limits
class Field:
	extends RefCounted

	var kind: ValueShape.Kind
	var use: ValueShape.Use = ValueShape.Use.BOTH
	var minimum: float = -INF
	var maximum: float = INF

	# For TEXT: the only texts allowed, or empty for any. For WHOLE_BY_NAME: the names allowed
	var choices: Array[String] = []
	var accepts: Callable = Callable()
	var meaning: String = ""

	func _init(new_kind: ValueShape.Kind) -> void:
		kind = new_kind

	func saved_only() -> Field:
		use = ValueShape.Use.SAVED_ONLY
		return self

	func optional_in_content() -> Field:
		use = ValueShape.Use.OPTIONAL_IN_CONTENT
		return self

	func at_least(new_minimum: float) -> Field:
		minimum = new_minimum
		return self

	func at_most(new_maximum: float) -> Field:
		maximum = new_maximum
		return self

	# Adds a check on a value that already has the right kind, with how to say what it must be
	func accepting(check: Callable, new_meaning: String) -> Field:
		accepts = check
		meaning = new_meaning
		return self

	# Returns what is wrong with a value, or nothing, starting with the owner's key
	func problem(owner: String, key: String, value: Variant) -> String:
		if kind == ValueShape.Kind.WHOLE_BY_NAME:
			return _named_problem(owner, key, value)
		if not _has_kind(value) or not _in_range(value) or not _is_accepted(value):
			return "%s's %s must be %s" % [owner, key, _describe()]
		return ""

	# Returns the value as the type the code uses: JSON gives every number as a float. Godot writes a float
	# exactly but parses it up to a few 1e-12 away, far below TurnCycle.READY_SNAP_TICKS
	func read(value: Variant) -> Variant:
		match kind:
			ValueShape.Kind.WHOLE:
				return _whole(value)
			ValueShape.Kind.NUMBER:
				var number: float = value
				return number
			ValueShape.Kind.TILE:
				var pair: Array = value
				return Vector2i(_whole(pair[0]), _whole(pair[1]))
			ValueShape.Kind.WHOLE_BY_NAME:
				var by_name: Dictionary = value
				var read_levels: Dictionary[StringName, int] = {}
				for name_key: Variant in by_name:
					read_levels[StringName(str(name_key))] = _whole(by_name[name_key])
				return read_levels
		return value

	func _has_kind(value: Variant) -> bool:
		match kind:
			ValueShape.Kind.WHOLE:
				return PropertyCatalog.is_whole(value)
			ValueShape.Kind.INT:
				return value is int
			ValueShape.Kind.NUMBER:
				return value is float or value is int
			ValueShape.Kind.TEXT:
				return value is String and (choices.is_empty() or choices.has(value))
			ValueShape.Kind.VECTOR2I:
				return value is Vector2i
			ValueShape.Kind.TILE:
				return _is_tile(value)
		return false

	# Returns whether a value is two whole numbers within the limits
	func _is_tile(value: Variant) -> bool:
		if not value is Array:
			return false
		var pair: Array = value
		if pair.size() != 2:
			return false
		for coordinate: Variant in pair:
			if not PropertyCatalog.is_whole(coordinate) or not _in_range(coordinate):
				return false
		return true

	func _in_range(value: Variant) -> bool:
		if value is Vector2i or value is String or value is Array:
			return true
		var number: float = value
		return number >= minimum and number <= maximum

	func _is_accepted(value: Variant) -> bool:
		if not accepts.is_valid():
			return true
		var accepted: bool = accepts.call(value)
		return accepted

	func _named_problem(owner: String, key: String, value: Variant) -> String:
		if not value is Dictionary:
			return "%s's %s must be %s" % [owner, key, _describe()]
		var by_name: Dictionary = value
		for name_key: Variant in by_name:
			if not (name_key is String or name_key is StringName) or not choices.has(str(name_key)):
				return "%s's %s has no entry %s" % [owner, key, name_key]
			if not PropertyCatalog.is_whole(by_name[name_key]):
				return "%s's %s entry %s must be a whole number" % [owner, key, name_key]
		return ""

	# Returns the limits as one phrase with a space before it, or nothing for no limits
	func _describe_limits() -> String:
		if minimum > -INF and maximum < INF:
			return " from %d to %d" % [int(minimum), int(maximum)]
		if minimum > -INF:
			return " of at least %d" % int(minimum)
		if maximum < INF:
			return " of at most %d" % int(maximum)
		return ""

	func _describe() -> String:
		if not meaning.is_empty():
			return meaning
		var limits: String = _describe_limits()
		match kind:
			ValueShape.Kind.WHOLE, ValueShape.Kind.INT:
				return "a whole number" + limits
			ValueShape.Kind.NUMBER:
				return "a number" + limits
			ValueShape.Kind.TEXT:
				return "text" if choices.is_empty() else "one of %s" % [choices]
			ValueShape.Kind.VECTOR2I:
				return "a Vector2i"
			ValueShape.Kind.TILE:
				return "two whole numbers" + limits
		return "a dictionary of whole numbers by name"

	func _whole(value: Variant) -> int:
		var number: float = value
		return int(number)


# Makes a shape from its fields, by key
func _init(fields: Dictionary[String, Field] = {}) -> void:
	_fields = fields


# A whole number, as plain data holds one: a float with nothing after the point
static func whole() -> Field:
	return Field.new(Kind.WHOLE)


# An int exactly, for a message that never goes through JSON
static func integer() -> Field:
	return Field.new(Kind.INT)


static func number() -> Field:
	return Field.new(Kind.NUMBER)


# Text, either of any kind or one of some choices
static func text(choices: Array[String] = []) -> Field:
	var field: Field = Field.new(Kind.TEXT)
	field.choices = choices
	return field


static func vector2i() -> Field:
	return Field.new(Kind.VECTOR2I)


# A tile as two whole numbers in a list, read as a Vector2i
static func tile() -> Field:
	return Field.new(Kind.TILE)


# Whole numbers by name, for the names given, read as a Dictionary[StringName, int]
static func whole_by_name(names: Array[StringName]) -> Field:
	var field: Field = Field.new(Kind.WHOLE_BY_NAME)
	for entry: StringName in names:
		field.choices.append(String(entry))
	return field


# Returns what is wrong with values in content data, or in a save when saved is true. Owner starts each problem
func problems(owner: String, values: Dictionary, saved: bool) -> Array[String]:
	var found: Array[String] = _key_problems(owner, values, saved)
	if not found.is_empty():
		return found
	for key: String in _fields:
		if values.has(key):
			var problem: String = _fields[key].problem(owner, key, values[key])
			if not problem.is_empty():
				found.append(problem)
	return found


# Reads values that passed problems into typed values, by key; a key left out stays out
func read(values: Dictionary) -> Dictionary:
	var read_values: Dictionary = {}
	for key: String in _fields:
		if values.has(key):
			read_values[key] = _fields[key].read(values[key])
	return read_values


# Returns the keys that are missing or not allowed
func _key_problems(owner: String, values: Dictionary, saved: bool) -> Array[String]:
	var found: Array[String] = []
	for key: Variant in values:
		var key_name: String = str(key)
		if not _fields.has(key_name):
			found.append("%s has no value %s" % [owner, key_name])
		elif _fields[key_name].use == Use.SAVED_ONLY and not saved:
			found.append("%s keeps %s in a save only" % [owner, key_name])
	for key: String in _fields:
		var needed: bool = _fields[key].use == Use.BOTH or saved
		if needed and not values.has(key):
			found.append("%s needs the value %s" % [owner, key])
	return found
