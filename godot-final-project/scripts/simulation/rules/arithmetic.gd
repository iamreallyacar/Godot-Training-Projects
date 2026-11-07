class_name Arithmetic
extends RefCounted
# The shared functions in [[Requirements/Arithmetic]]. GDScript integer division already drops the remainder


# Compresses values above start; see the curve rules in [[Requirements/Arithmetic]]
static func curve(a: int, start: int, step: int, rate: int = 75) -> int:
	if a <= start:
		return a

	# Each pass shrinks what is above a threshold that rises by step
	var num: int = a
	for i: int in 10:
		var threshold: int = start + i * step
		if num <= threshold:
			break
		num = threshold + (num - threshold) * rate / 100
	return num


# Returns a random whole number from 0 to n - 1
static func rnd(n: int, rng: RandomNumberGenerator) -> int:
	assert(n > 0, "rnd needs n above 0, got %d" % n)
	return rng.randi_range(0, n - 1)


# Returns the sum of count dice of the given sides, plus bonus
static func roll(count: int, sides: int, bonus: int, rng: RandomNumberGenerator) -> int:
	var total: int = bonus
	for i: int in count:
		total += 1 + rnd(sides, rng)
	return total
