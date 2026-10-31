class_name ContentIdChecks
extends RefCounted
# Checks that every id names one thing, for good, across all content files. Tag names and object
# ids are separate lists; a retired id is out of both


# Returns every repeated or retired id
static func problems(files: Dictionary, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	var retired: Array = ContentFile.all(files, "retired_ids")
	var tag_names: Array[String] = []
	for tag: Dictionary in ContentFile.all(files, "tags"):
		var tag_name: String = tag["name"]
		if catalog.knows(tag_name):
			found.append("Tag name %s is already a mechanic tag" % tag_name)
		elif tag_names.has(tag_name):
			found.append("Tag name %s is used twice" % tag_name)
		if retired.has(tag_name):
			found.append(_retired(tag_name))
		tag_names.append(tag_name)

	# Objects are the same, apart from having no mechanic list to clash with
	var object_ids: Array[String] = []
	for object: Dictionary in ContentFile.all(files, "objects"):
		var id: String = object["id"]
		if object_ids.has(id):
			found.append("Object id %s is used twice" % id)
		if retired.has(id):
			found.append(_retired(id))
		object_ids.append(id)
	return found


# Returns the problem of a retired id in use
static func _retired(id: String) -> String:
	return "Id %s is retired and is never used again" % id
