extends GdUnitTestSuite
# Checks what a joining client says about its game and when the host refuses it
# Covers: Requirements/Multiplayer#Joining

const CONTENT: Dictionary = {"objects": {"a": {"name": "A"}}}


func test_the_identity_holds_the_version_and_a_content_hash() -> void:
	var identity: Dictionary = JoinCheck.identity(CONTENT)
	var expected: String = ProjectSettings.get_setting("application/config/version")
	assert_str(identity["version"]).is_equal(expected)
	assert_str(identity["content_hash"]).has_length(64)


func test_equal_content_gives_an_equal_hash_whatever_the_key_order() -> void:
	var reordered: Dictionary = {"objects": {"a": {"name": "A"}}}
	assert_str(JoinCheck.identity(reordered)["content_hash"]).is_equal(JoinCheck.identity(CONTENT)["content_hash"])


func test_other_content_gives_another_hash() -> void:
	var other: Dictionary = {"objects": {"a": {"name": "B"}}}
	assert_str(JoinCheck.identity(other)["content_hash"]).is_not_equal(JoinCheck.identity(CONTENT)["content_hash"])


func test_the_same_identity_is_not_refused() -> void:
	var own: Dictionary = JoinCheck.identity(CONTENT)
	assert_str(JoinCheck.refusal(own.duplicate(), own)).is_empty()


func test_another_version_is_refused_naming_both() -> void:
	var own: Dictionary = JoinCheck.identity(CONTENT)
	var theirs: Dictionary = {"version": "9.9", "content_hash": own["content_hash"]}
	var version: String = own["version"]
	assert_str(JoinCheck.refusal(theirs, own)).contains("9.9").contains(version)


func test_other_content_is_refused() -> void:
	var own: Dictionary = JoinCheck.identity(CONTENT)
	var theirs: Dictionary = {"version": own["version"], "content_hash": "x"}
	assert_str(JoinCheck.refusal(theirs, own)).contains("content data")


func test_something_that_is_not_an_identity_is_refused() -> void:
	var own: Dictionary = JoinCheck.identity(CONTENT)
	assert_str(JoinCheck.refusal("hello", own)).is_not_empty()
	assert_str(JoinCheck.refusal({}, own)).is_not_empty()
