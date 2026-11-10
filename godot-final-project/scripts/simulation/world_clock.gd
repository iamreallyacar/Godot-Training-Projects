class_name WorldClock
extends WorldSystem
# The one clock every map shares, the calendar it reads as, and the effects scheduled against it (see
# [[Requirements/Time]]). Ticks count from 00:00 on the first day of FIRST_YEAR

const KEY: String = "clock"
const DATA_KEYS: Array[String] = ["schedule", "ticks"]
const ENTRY_KEYS: Array[String] = ["at", "data", "kind"]

const TICKS_PER_CLOCK_TURN: float = 100.0
const TICKS_PER_HOUR: float = TICKS_PER_CLOCK_TURN * 100.0
const TICKS_PER_DAY: float = TICKS_PER_HOUR * 24.0
const TICKS_PER_WEEK: float = TICKS_PER_DAY * 7.0
const TICKS_PER_MONTH: float = TICKS_PER_WEEK * 4.0
const TICKS_PER_YEAR: float = TICKS_PER_MONTH * 12.0

const DAY_NAMES: Array[String] = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
const CLOCK_TURNS_PER_HOUR: int = 100
const HOURS_PER_DAY: int = 24
const DAYS_PER_MONTH: int = 28
const MONTHS_PER_YEAR: int = 12
const FIRST_YEAR: int = 543
const NEW_WORLD_HOUR: float = 6.0

var ticks: float = NEW_WORLD_HOUR * TICKS_PER_HOUR

# What each kind of effect runs, called with an ActionContext and the entry's data. An effect is saved by
# kind, so it can only be code that exists when the save loads
var _effects: Dictionary[String, Callable] = {WeeklyCycle.KIND: WeeklyCycle.run}

# Entries of at, kind and data, soonest first; those due on one tick stay in the order they were scheduled
var _schedule: Array[Dictionary] = []


func _init() -> void:
	schedule_at(TICKS_PER_WEEK, WeeklyCycle.KIND, {})


func save_key() -> String:
	return KEY


func to_data() -> Dictionary:
	return {"ticks": ticks, "schedule": _schedule.duplicate(true)}


func data_problems(data: Variant) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("The clock", data, DATA_KEYS)
	if not found.is_empty():
		return found
	var clock: Dictionary = data
	if not clock["ticks"] is float or clock["ticks"] < 0.0:
		return ["The clock's ticks must be a number of at least 0"]
	if not clock["schedule"] is Array:
		return ["The schedule must be a list"]
	var saved_ticks: float = clock["ticks"]
	var entries: Array = clock["schedule"]
	return _schedule_problems(entries, saved_ticks)


func load_data(data: Dictionary) -> void:
	ticks = data["ticks"]
	var entries: Array = data["schedule"]
	_schedule.assign(entries)


func clock_turn() -> int:
	return floori(ticks / TICKS_PER_CLOCK_TURN) % CLOCK_TURNS_PER_HOUR


func hour() -> int:
	return floori(ticks / TICKS_PER_HOUR) % HOURS_PER_DAY


func day_name() -> String:
	return DAY_NAMES[floori(ticks / TICKS_PER_DAY) % DAY_NAMES.size()]


func day_of_month() -> int:
	return floori(ticks / TICKS_PER_DAY) % DAYS_PER_MONTH + 1


func month() -> int:
	return floori(ticks / TICKS_PER_MONTH) % MONTHS_PER_YEAR + 1


func year() -> int:
	return FIRST_YEAR + floori(ticks / TICKS_PER_YEAR)


func start_of_next_week() -> float:
	return (floori(ticks / TICKS_PER_WEEK) + 1) * TICKS_PER_WEEK


# Only the turn cycle moves the clock. A pass that stops for an effect lands exactly on it, as rounding could
# otherwise leave the clock just short of a tick that later rules read as a boundary
func advance(elapsed_ticks: float) -> void:
	ticks += elapsed_ticks
	if absf(next_due_tick() - ticks) < TurnCycle.READY_SNAP_TICKS:
		ticks = next_due_tick()


func add_effect(kind: String, effect: Callable) -> void:
	assert(not _effects.has(kind), "There already is a scheduled effect %s" % kind)
	_effects[kind] = effect


# Data is saved, so it must be plain data
func schedule_at(at: float, kind: String, data: Dictionary) -> void:
	assert(_effects.has(kind), "There is no scheduled effect %s" % kind)
	assert(at >= ticks, "A scheduled effect cannot be due before now")
	var index: int = _schedule.size()
	while index > 0 and _due_tick(_schedule[index - 1]) > at:
		index -= 1
	_schedule.insert(index, {"at": at, "kind": kind, "data": data})


# The weekly cycle always schedules its next round, so the schedule is never empty
func next_due_tick() -> float:
	return _due_tick(_schedule[0])


func ticks_until_next_effect() -> float:
	return next_due_tick() - ticks


# Removes what is due from the schedule and returns it as Callables taking an ActionContext, in order
func take_due_effects() -> Array[Callable]:
	var due: Array[Callable] = []
	while not _schedule.is_empty() and _due_tick(_schedule[0]) <= ticks:
		var entry: Dictionary = _schedule.pop_front()
		var kind: String = entry["kind"]
		var data: Dictionary = entry["data"]
		var effect: Callable = _effects[kind]
		due.append(effect.bind(data))
	return due


func _due_tick(entry: Dictionary) -> float:
	var at: float = entry["at"]
	return at


func _schedule_problems(entries: Array, saved_ticks: float) -> Array[String]:
	var found: Array[String] = []
	var last_due: float = saved_ticks
	var has_weekly_cycle: bool = false
	for value: Variant in entries:
		var entry_problems: Array[String] = _entry_problems(value, saved_ticks)
		found.append_array(entry_problems)
		if not entry_problems.is_empty():
			continue
		var entry: Dictionary = value
		var at: float = entry["at"]
		if at < last_due:
			found.append("The schedule must be in the order effects are due")
		last_due = at
		has_weekly_cycle = has_weekly_cycle or entry["kind"] == WeeklyCycle.KIND
	if found.is_empty() and not has_weekly_cycle:
		found.append("The schedule must hold the weekly cycle")
	return found


func _entry_problems(value: Variant, saved_ticks: float) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("A scheduled effect", value, ENTRY_KEYS)
	if not found.is_empty():
		return found
	var entry: Dictionary = value
	if not entry["at"] is float:
		found.append("A scheduled effect must say when it is due")
	elif entry["at"] <= saved_ticks:
		found.append("A scheduled effect was due before the save's time")
	if not entry["kind"] is String or not _effects.has(entry["kind"]):
		found.append("A scheduled effect has the unknown kind %s" % [entry["kind"]])
	if not entry["data"] is Dictionary:
		found.append("A scheduled effect's data must be a Dictionary")
	return found
