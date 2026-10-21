extends Node
class_name WorldClock

# Emitted every time a clock turn passes
signal clock_turn_passed
# Emitted every time an hour passes, with the new hour of the day (0-23)
signal hour_passed(hour: int)
# Emitted every time a day passes, with the new day number (starting at 0)
signal day_passed(day: int)
# Emitted every time a new week starts (on Sunday), with the new week number (starting at 0)
signal week_passed(week: int)

# The clock gains energy like a Speed 100 character, so it takes one clock turn per action's worth of energy
const TICKS_PER_CLOCK_TURN: int = 100
const CLOCK_TURNS_PER_HOUR: int = 100
const HOURS_PER_DAY: int = 24
# Days are numbered 0 (Sunday) to 6 (Saturday), and a new world starts on a Sunday
const DAYS_PER_WEEK: int = 7
# Every month is exactly 4 weeks
const DAYS_PER_MONTH: int = 28

const TICKS_PER_HOUR: int = TICKS_PER_CLOCK_TURN * CLOCK_TURNS_PER_HOUR
const TICKS_PER_DAY: int = TICKS_PER_HOUR * HOURS_PER_DAY

# Ticks passed since the world started. Everything else is worked out from this
var total_ticks: int = 0


# ==============================================================================
# Time Keeping
# ==============================================================================

# Counts one tick, announcing any clock turn, hour or day it completes
func advance_tick() -> void:
	total_ticks += 1

	# Each larger unit only completes on a boundary of the smaller one, so stop at the first that does not
	if total_ticks % TICKS_PER_CLOCK_TURN != 0:
		return
	clock_turn_passed.emit()

	# An hour may have just passed too
	if total_ticks % TICKS_PER_HOUR != 0:
		return
	hour_passed.emit(get_hour())

	# A day may have just passed too
	if total_ticks % TICKS_PER_DAY != 0:
		return
	day_passed.emit(get_day())

	# A day may also start a new week
	if get_weekday() == 0:
		week_passed.emit(get_week())


# Sets the time directly, e.g. when loading a save. Announces nothing, since no time passed
func set_total_ticks(ticks: int) -> void:
	total_ticks = max(0, ticks)


# ==============================================================================
# Network Sync
# ==============================================================================

# Host: sends the time to every joined client. Clients don't run the turn cycle, so this is the only way their clock moves (BUG-4)
func send_to_clients() -> void:
	if not multiplayer.is_server():
		return
	for slot in Network.get_joined_slots():
		var peer_id: int = Network.get_peer_id(slot)
		if peer_id != 0 and peer_id != multiplayer.get_unique_id():
			_client_sync_ticks.rpc_id(peer_id, total_ticks)


# Client: catches up to the host's time one tick at a time, so the same clock turn, hour, day and week signals fire as on the host.
# Going back in time (a newly loaded save) is set directly instead, announcing nothing
@rpc("authority", "call_remote", "reliable")
func _client_sync_ticks(ticks: int) -> void:
	if ticks < total_ticks:
		set_total_ticks(ticks)
		return
	while total_ticks < ticks:
		advance_tick()


# ==============================================================================
# Queries
# ==============================================================================

# Returns the number of whole clock turns since the world started
func get_clock_turns() -> int:
	@warning_ignore("integer_division")
	return total_ticks / TICKS_PER_CLOCK_TURN


# Returns the hour of the current day (0-23)
func get_hour() -> int:
	@warning_ignore("integer_division")
	return (total_ticks / TICKS_PER_HOUR) % HOURS_PER_DAY


# Returns the current day, starting at 0
func get_day() -> int:
	@warning_ignore("integer_division")
	return total_ticks / TICKS_PER_DAY


# Returns the day of the week, from 0 (Sunday) to 6 (Saturday)
func get_weekday() -> int:
	return get_day() % DAYS_PER_WEEK


# Returns the current week, starting at 0
func get_week() -> int:
	@warning_ignore("integer_division")
	return get_day() / DAYS_PER_WEEK


# Returns the day of the month, starting at 0
func get_day_of_month() -> int:
	return get_day() % DAYS_PER_MONTH


# Returns the current month, starting at 0
func get_month() -> int:
	@warning_ignore("integer_division")
	return get_day() / DAYS_PER_MONTH


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns the clock's part of a save
func save() -> Dictionary:
	return {"total_ticks": total_ticks}


# Restores the time from a save. Announces nothing, since no time passed
func load_data(data: Dictionary) -> void:
	set_total_ticks(SaveReader.read_int(data, "total_ticks", 0, "Clock"))
