class_name ObjectBuilder
extends RefCounted
# Turns content entries into objects

var _catalog: TagCatalog
var _entries: Dictionary


# Makes a builder, teaching the catalog the tags that content declares
func _init(catalog: TagCatalog, content: Dictionary) -> void:
	_catalog = catalog
	_entries = content["objects"]
	var tag_data: Array = content["tags"]
	for data: Dictionary in tag_data:
		_catalog.add_content_tag(TagDefinition.from_data(data))


# Returns a new object from a content entry. Loading a save must not come through here: creating
# is what fills new values such as HP
func build(entry_name: String) -> GameObject:
	assert(_entries.has(entry_name), "No content entry is called %s" % entry_name)
	var entry: Dictionary = _entries[entry_name]
	var tag_entries: Array[Dictionary] = []
	var listed: Array = entry["tags"]
	tag_entries.assign(listed)

	# Every tag is on the object before any of them looks at what the others give
	var object: GameObject = GameObject.new()
	_catalog.give(object, tag_entries)
	for tag: ObjectTag in object.tags():
		tag.on_created(object)
	return object
