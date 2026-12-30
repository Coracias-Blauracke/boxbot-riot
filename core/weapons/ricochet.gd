class_name Ricochet

## Where a shot goes after a hit, as plain numbers: the shot is a node, the choice
## is not, so it can be tested without one.

## The spot it flies at next, as an index into `spots`, or -1 when there is nobody
## left. Random over the whole arena, because that is what a bounce is; `nearest`
## is measured from where it has just hit.
static func pick(spots: PackedVector2Array, from: Vector2, nearest: bool, rng: RunRandom) -> int:
	if spots.is_empty():
		return -1
	if not nearest:
		return rng.randi_in(RunRandom.Stream.COMBAT, 0, spots.size() - 1)
	var best := 0
	for i in spots.size():
		if spots[i].distance_squared_to(from) < spots[best].distance_squared_to(from):
			best = i
	return best

## How long a bounced shot may still live: long enough to cross the arena from
## corner to corner, whatever its first flight was allowed.
static func lifetime(authored: float, speed: float, arena: Vector2) -> float:
	if authored <= 0.0 or speed <= 0.0:
		return authored
	return maxf(authored, arena.length() * 1.1 / speed)
