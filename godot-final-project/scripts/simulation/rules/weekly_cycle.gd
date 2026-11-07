class_name WeeklyCycle
extends RefCounted
# What happens at the start of each week (see [[Requirements/Time#Weekly Cycle]]). Map resets and the other
# weekly events are not built; each joins run when its system exists

const KIND: String = "weekly_cycle"


static func run(context: ActionContext, _data: Dictionary) -> void:
	var clock: WorldClock = context.world.clock
	clock.schedule_at(clock.start_of_next_week(), KIND, {})
