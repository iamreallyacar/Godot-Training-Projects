class_name ContentSection
extends RefCounted
# One kind of content a file can hold, such as tags or objects: its key, how an item reads in problems,
# how its items are checked for shape, and how the files' items merge. ContentSections lists them all

# The key of the list in a content file
var key: String

# Names an item in problems: "tag 0"
var item_name: String

# Whether the merged content holds this section's items by their id, in place of a list
var by_id: bool

# Takes where an item is and the item, and returns what is wrong with its shape
var item_problems: Callable


func _init(new_key: String, new_item_name: String, new_by_id: bool, new_item_problems: Callable) -> void:
	key = new_key
	item_name = new_item_name
	by_id = new_by_id
	item_problems = new_item_problems
