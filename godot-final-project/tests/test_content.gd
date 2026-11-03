class_name TestContent
extends RefCounted
# The content data tests build worlds from: a folder of their own, so they do not depend on the shipped files


const FOLDER: String = "res://tests/fixtures/content"


# Returns the fixture content, loaded and checked
static func content() -> Dictionary:
	return ContentFile.load_folder(FOLDER)


# Returns a world from the fixture content, on open ground. Its first enemy is `start_map().objects[1]`, as
# `slime.json` sorts ahead of `trail.json`
static func world() -> GameWorld:
	return NewGame.from_content(content())


# Gives the real scene the fixture content, as it reads the shipped content when it opens
static func use_in(scene: Node) -> void:
	scene.set("content", content())
