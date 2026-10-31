class_name ContentChecks
extends RefCounted
# The checks content data passes before the game uses it. They return problems instead of stopping
# at the first, so whoever edits content sees everything that is wrong at once; ContentFile stops


# Returns everything wrong with content files, given by path. Each stage relies on the one before
static func problems(files: Dictionary) -> Array[String]:
	var found: Array[String] = ContentShapeChecks.problems(files)
	if not found.is_empty():
		return found

	# The catalog starts with the mechanic tags, so content cannot take their names
	var catalog: TagCatalog = TagCatalog.new()
	found = ContentIdChecks.problems(files, catalog)
	if not found.is_empty():
		return found

	# The tags are known after this stage, so entries can be checked against them
	found = ContentTagChecks.problems(files, catalog)
	if not found.is_empty():
		return found
	return ContentEntryChecks.problems(files, catalog)
