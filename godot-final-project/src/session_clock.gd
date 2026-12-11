class_name SessionClock
extends RefCounted


func now_msec() -> int:
	return Time.get_ticks_msec()
