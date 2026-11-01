class_name RequestCatalog
extends RefCounted
# Knows every question a client can ask the host, by the type in its message. A request spends no time and
# changes nothing, so it goes past the turn cycle. Requests come from clients, who are not trusted, so one is
# checked here before anything acts on it, as actions are in ActionChecks

# Says what is wrong with a message of each type
static var _checks: Dictionary[String, Callable] = {
	InteractionsRequest.TYPE: InteractionsRequest.problems,
}

# Answers a checked message of each type
static var _answers: Dictionary[String, Callable] = {
	InteractionsRequest.TYPE: InteractionsRequest.answer,
}


# Returns what is wrong with a request's shape; each request class knows its own
static func problems(request: Dictionary) -> Array[String]:
	if not request.has("type") or not request["type"] is String:
		return ["A request needs a type"]
	var request_type: String = request["type"]
	if not _checks.has(request_type):
		return ["Unknown request type %s" % request_type]
	var found: Array[String] = _checks[request_type].call(request)
	return found


# Returns the reply to a checked request from a character's player, which carries its number back
static func answer(world: GameWorld, asker: GameObject, request: Dictionary) -> Dictionary:
	var request_type: String = request["type"]
	var reply: Dictionary = _answers[request_type].call(world, asker, request)
	reply["number"] = request["number"]
	return reply
