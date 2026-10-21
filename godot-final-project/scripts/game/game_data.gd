extends RefCounted
class_name GameData

# Finds species, classes and items by their id. Saves and network messages store ids rather than file paths,
# so a resource file can be renamed or moved without breaking anything. A new resource only needs a unique id

# Where each kind of resource is kept. Every .tres file in these folders is found automatically
const SPECIES_DIR: String = "res://data/species/"
const CLASS_DIR: String = "res://data/classes/"
const ITEM_DIR: String = "res://data/items/"

# Character names are trimmed and cut to this many characters
const MAX_NAME_LENGTH: int = 16

# The resources in each folder, by id. Filled the first time a folder is asked for
static var _by_dir: Dictionary[String, Dictionary] = {}


# ==============================================================================
# Lookups
# ==============================================================================

# Returns the species with an id, or null if there is none
static func get_species(id: String) -> SpeciesResource:
	var resource: Resource = _get_resources(SPECIES_DIR).get(id)
	return resource as SpeciesResource


# Returns the class with an id, or null if there is none
static func get_class_resource(id: String) -> ClassResource:
	var resource: Resource = _get_resources(CLASS_DIR).get(id)
	return resource as ClassResource


# Returns the item with an id, or null if there is none
static func get_item(id: String) -> ItemResource:
	var resource: Resource = _get_resources(ITEM_DIR).get(id)
	return resource as ItemResource


# Returns every species id, sorted, so every computer lists them in the same order
static func get_species_ids() -> Array[String]:
	return _sorted_ids(SPECIES_DIR)


# Returns every class id, sorted
static func get_class_ids() -> Array[String]:
	return _sorted_ids(CLASS_DIR)


# Returns the id of the resource at a path, or "" if it has none. Used to upgrade saves that stored paths
static func id_from_path(path: String) -> String:
	if path.is_empty() or not ResourceLoader.exists(path):
		return ""
	var resource: Resource = load(path)
	var id: Variant = resource.get("id") if resource else null
	return id if id is String else ""


# ==============================================================================
# New Characters
# ==============================================================================

# Trims a name and cuts it to the length limit
static func clean_name(raw_name: String) -> String:
	return raw_name.strip_edges().left(MAX_NAME_LENGTH).strip_edges()


# Returns true if Character Creation's choices are allowed: a name, and a species and class that exist.
# Choices from the network go through this
static func is_valid_choice(choices: Dictionary) -> bool:
	var character_name: String = SaveReader.read_string(choices, "name", "", "Character Creation")
	var species_id: String = SaveReader.read_string(choices, "species", "", "Character Creation")
	var class_id: String = SaveReader.read_string(choices, "class", "", "Character Creation")
	return not clean_name(character_name).is_empty() and get_species(species_id) != null and get_class_resource(class_id) != null


# ==============================================================================
# Loading
# ==============================================================================

# Returns the resources in a folder by id, loading them the first time
static func _get_resources(dir: String) -> Dictionary:
	if not _by_dir.has(dir):
		_by_dir[dir] = _load_dir(dir)
	return _by_dir[dir]


# Returns a folder's ids, sorted
static func _sorted_ids(dir: String) -> Array[String]:
	var ids: Array[String] = []
	ids.assign(_get_resources(dir).keys())
	ids.sort()
	return ids


# Loads every resource in a folder by id. A missing or repeated id is reported, since that resource couldn't be saved.
# ResourceLoader also finds them in exported builds
static func _load_dir(dir: String) -> Dictionary:
	var found: Dictionary = {}
	for file in ResourceLoader.list_directory(dir):
		if not file.ends_with(".tres"):
			continue
		var resource: Resource = load(dir + file)
		var id: Variant = resource.get("id") if resource else null
		if not (id is String and id != ""):
			push_error("[Data] %s has no id, so it can't be used" % (dir + file))
			continue
		if found.has(id):
			push_error("[Data] %s repeats the id \"%s\" of %s" % [dir + file, id, found[id].resource_path])
			continue
		found[id] = resource
	return found
