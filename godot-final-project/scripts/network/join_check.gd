class_name JoinCheck
extends RefCounted
# What a joining client tells the host about its game, and the host's refusal if it differs (see
# [[Requirements/Multiplayer#Joining]])


# Returns what this game says about itself when joining: its version and a hash of its content data. The hash
# is of the parsed content, so line endings in the files do not change it. Raising the project's
# application/config/version is what makes older builds refuse each other
static func identity(content: Dictionary) -> Dictionary:
	var version: Variant = ProjectSettings.get_setting("application/config/version")
	assert(version is String, "The project has no application/config/version")
	return {"version": version, "content_hash": JSON.stringify(content, "", true, true).sha256_text()}


# Returns why the host refuses what a client sent as its identity, or nothing if it matches the host's own.
# A peer can send anything
static func refusal(sent: Variant, own: Dictionary) -> String:
	if not sent is Dictionary:
		return "Your game did not say which version it is."
	var theirs: Dictionary = sent
	if theirs.get("version") != own["version"]:
		return "Your game is version %s, and the host's is version %s." % [theirs.get("version"), own["version"]]
	if theirs.get("content_hash") != own["content_hash"]:
		return "Your game's content data is not the same as the host's."
	return ""
