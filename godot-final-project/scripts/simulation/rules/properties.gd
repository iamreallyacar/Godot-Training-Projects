class_name Properties
extends RefCounted
# Works out a property from an object's working tags (see Requirements/Objects.md, Combining Tags).
# Nothing here is stored, so adding or removing a tag cannot leave a value out of date


# Returns a number property of an object
static func int_value(object: GameObject, property: StringName) -> int:
	var value: int = merge(PropertyCatalog.rule(property), property, _given(object, property))
	return value


# Returns a text property of an object
static func string_value(object: GameObject, property: StringName) -> String:
	var value: String = merge(PropertyCatalog.rule(property), property, _given(object, property))
	return value


# Returns a list property of an object
static func list_value(object: GameObject, property: StringName) -> Array[StringName]:
	var value: Array[StringName] = merge(PropertyCatalog.rule(property), property, _given(object, property))
	return value


# Returns the result of a merge rule on what the working tags gave
static func merge(rule: PropertyCatalog.MergeRule, property: StringName, values: Array) -> Variant:
	match rule:
		PropertyCatalog.MergeRule.ADD:
			return _sum(values)
		PropertyCatalog.MergeRule.COMBINE:
			return _combine(values)
	assert(not values.is_empty(), "No working tag gives property %s" % property)

	# The remaining rules have a value to give
	match rule:
		PropertyCatalog.MergeRule.HIGHEST:
			return values.max()
		PropertyCatalog.MergeRule.LOWEST:
			return values.min()
	assert(values.size() == 1, "Two tags give exclusive property %s" % property)
	return values[0]


# Returns what each working tag gives for a property, then what the objects equipped on it give
static func _given(object: GameObject, property: StringName) -> Array:
	var given: Array = _given_by(object, property)
	if PropertyCatalog.WORN_PROPERTIES.has(property):
		for worn: GameObject in object.equipped():
			given.append_array(_given_by(worn, property))
	return given


# Returns what each of an object's own working tags gives for a property, in the order they were added
static func _given_by(object: GameObject, property: StringName) -> Array:
	var given: Array = []
	for tag: ObjectTag in object.working_tags():
		if tag.properties.has(property):
			given.append(tag.properties[property])
	return given


# Returns the sum of some numbers
static func _sum(values: Array) -> int:
	var total: int = 0
	for value: int in values:
		total += value
	return total


# Returns some lists joined, with each entry once
static func _combine(lists: Array) -> Array[StringName]:
	var combined: Array[StringName] = []
	for list: Array in lists:
		for entry: StringName in list:
			if not combined.has(entry):
				combined.append(entry)
	return combined
