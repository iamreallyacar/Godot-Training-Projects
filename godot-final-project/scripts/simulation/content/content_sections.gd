class_name ContentSections
extends RefCounted
# Every kind of content a file can hold. A file may hold any of them, and a key not listed here is a problem.
# A new kind is a row here, a shape check in ContentShapeChecks, and whatever checks its meaning

# Built on first use, as static initializers can run before the scripts they name are ready
static var _all: Array[ContentSection] = []


# Returns every section, in the order their problems are reported
static func all() -> Array[ContentSection]:
	if _all.is_empty():
		_all = [
			ContentSection.new("tags", "tag", false, ContentShapeChecks.tag_problems),
			ContentSection.new("objects", "object", true, ContentShapeChecks.object_problems),
			ContentSection.new("new_game", "placement", false, ContentShapeChecks.placement_problems),
			ContentSection.new("retired_ids", "retired id", false, ContentShapeChecks.retired_problems),
		]
	return _all


# Returns whether a key is a section
static func has(key: String) -> bool:
	return keys().has(key)


# Returns every section's key
static func keys() -> Array[String]:
	var found: Array[String] = []
	for section: ContentSection in all():
		found.append(section.key)
	return found
