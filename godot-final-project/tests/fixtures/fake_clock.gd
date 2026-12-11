class_name FakeClock
extends SessionClock

var _now_msec: int = 0


func now_msec() -> int:
	return _now_msec


func advance_msec(delta_msec: int) -> void:
	_now_msec += maxi(delta_msec, 0)
