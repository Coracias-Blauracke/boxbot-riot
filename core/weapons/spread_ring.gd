class_name SpreadRing
extends SpreadPattern

## Shots all the way round, the first along the aim: two is one forwards and one
## backwards, eight is a sprinkler.

@export var count: int = 8

func projectile_count() -> int:
	return count

func directions(aim: Vector2, spread_degrees: float, rng: RunRandom) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in maxi(1, count):
		result.append(aim.rotated(TAU * float(i) / float(maxi(1, count)) + _jitter(spread_degrees, rng)))
	return result
