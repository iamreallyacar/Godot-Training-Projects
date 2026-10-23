extends GdUnitTestSuite

# Message log displays in-game combat and world messages (GSC-7)


# Adding messages records them in the message log
func test_add_message_and_get_messages() -> void:
	var message_log: MessageLog = auto_free(MessageLog.new())
	message_log.add_message("First line")
	message_log.add_message("Second line")
	var messages: Array[String] = message_log.get_messages()
	assert_int(messages.size()).is_equal(2)
	assert_str(messages[0]).is_equal("First line")
	assert_str(messages[1]).is_equal("Second line")


# Messages above MAX_MESSAGES discard the oldest entries
func test_message_capacity_limit() -> void:
	var message_log: MessageLog = auto_free(MessageLog.new())
	for i in MessageLog.MAX_MESSAGES + 5:
		message_log.add_message("Message %d" % i)
	var messages: Array[String] = message_log.get_messages()
	assert_int(messages.size()).is_equal(MessageLog.MAX_MESSAGES)
	assert_str(messages[0]).is_equal("Message 5")
	assert_str(messages[-1]).is_equal("Message %d" % (MessageLog.MAX_MESSAGES + 4))


# Clearing removes all messages from the log
func test_clear_messages() -> void:
	var message_log: MessageLog = auto_free(MessageLog.new())
	message_log.add_message("A line")
	message_log.clear()
	assert_bool(message_log.get_messages().is_empty()).is_true()


# Connecting a world sends its logged messages to the message log
func test_set_world_receives_logged_messages() -> void:
	var message_log: MessageLog = auto_free(MessageLog.new())
	var world: World = auto_free(World.new())
	message_log.set_world(world)
	world.log_message("Combat started")
	world.log_message("Hero hits Goblin for 5 damage")
	var messages: Array[String] = message_log.get_messages()
	assert_int(messages.size()).is_equal(2)
	assert_str(messages[0]).is_equal("Combat started")
	assert_str(messages[1]).is_equal("Hero hits Goblin for 5 damage")


# Switching to a new world stops receiving messages from the old world
func test_set_world_switches_cleanly() -> void:
	var message_log: MessageLog = auto_free(MessageLog.new())
	var world_a: World = auto_free(World.new())
	var world_b: World = auto_free(World.new())
	message_log.set_world(world_a)
	world_a.log_message("From map A")
	message_log.set_world(world_b)
	world_a.log_message("Ignored from map A")
	world_b.log_message("From map B")
	var messages: Array[String] = message_log.get_messages()
	assert_int(messages.size()).is_equal(2)
	assert_str(messages[0]).is_equal("From map A")
	assert_str(messages[1]).is_equal("From map B")


# Character display names use character_name, species, player slot, or NPC fallback
func test_character_display_name_fallbacks() -> void:
	var character: Character = auto_free(Character.new())
	character.slot = 1
	# Player with no name uses Player slot
	assert_str(character.get_display_name()).is_equal("Player 1")
	# Character with name uses character_name
	character.character_name = "Alice"
	assert_str(character.get_display_name()).is_equal("Alice")

	# NPC display name uses species or falls back to NPC
	var npc: Character = auto_free(Character.new())
	# Unnamed NPC without species uses NPC
	assert_str(npc.get_display_name()).is_equal("NPC")
	# Unnamed NPC with species uses species display name
	var species: SpeciesResource = SpeciesResource.new()
	species.display_name = "Wolf"
	npc.species = species
	assert_str(npc.get_display_name()).is_equal("Wolf")


# Escaping BBCode replaces opening square brackets with [lb] tag
func test_escape_bbcode_replaces_markup_brackets() -> void:
	# Raw text without brackets remains identical
	var plain_text: String = "Alice"
	assert_str(MessageLog.escape_bbcode(plain_text)).is_equal("Alice")

	# Text with BBCode markup brackets is escaped
	var malicious_name: String = "[color=red]Dragon[/color]"
	assert_str(MessageLog.escape_bbcode(malicious_name)).is_equal("[lb]color=red]Dragon[lb]/color]")

