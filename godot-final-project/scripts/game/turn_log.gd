extends RefCounted
class_name TurnLog

# Records every decision the turn cycle makes, and reports broken turn rules (see Documentation/Requirements/Turn Rules.md).
# The last lines are always kept, even when printing is off, so a broken rule is reported with the turns that led to it

# How many recent lines are kept for reports
const HISTORY_SIZE: int = 50

# True to print every line as it happens
var print_lines: bool = false

# The most recent lines, oldest first
var _history: Array[String] = []


# Records one decision, printing it if printing is on
func add(tick: int, text: String) -> void:
	var line: String = "[Turn] %d %s" % [tick, text]

	# Keep only the most recent lines
	_history.append(line)
	if _history.size() > HISTORY_SIZE:
		_history.pop_front()

	# Also show the line in the Output panel when turn logging is on
	if print_lines:
		print(line)


# Reports a broken turn rule if the condition is false, with the recent history.
# Returns the condition in every build, so callers can stop the turn cycle instead of looping or freezing on a broken rule.
# Checks that scan every character are skipped in release builds by their callers
func check(condition: bool, rule: String, message: String) -> bool:
	if condition:
		return true

	# Report the broken rule with the recent turns that led up to it
	push_error("[Turn] Rule %s broken: %s\nRecent turns:\n%s" % [rule, message, "\n".join(_history)])
	return false


# Returns energy debt as shown in log lines, where ready is 0 and 1 turn debt is -100, e.g. "0" or "-500"
static func energy_text(energy: int) -> String:
	return "%d" % roundi(energy / Character.SAVED_ENERGY_SCALE)


# Returns a short name for a character for log lines, e.g. "Mei (P1)" or "Goblin #12"
static func describe(character: Character) -> String:
	var shown_name: String = character.character_name if not character.character_name.is_empty() else "NPC"
	if character.is_player:
		return "%s (P%d)" % [shown_name, character.slot]
	return "%s #%d" % [shown_name, character.entity_id]
