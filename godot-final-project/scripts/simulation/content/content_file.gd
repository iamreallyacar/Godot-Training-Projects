class_name ContentFile
extends RefCounted
# Reads a content data file (see Requirements/Objects.md, Content Entries)


# Returns what a JSON content file holds
static func read(path: String) -> Dictionary:
	var text: String = FileAccess.get_file_as_string(path)
	assert(not text.is_empty(), "Content file %s is missing or empty" % path)
	var parsed: Dictionary = JSON.parse_string(text)
	return parsed
