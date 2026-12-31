class_name TargetByPlace
extends TargetSelector

## Picks a target by where it STANDS: the farthest one in range, or the one with
## the most others round it - what a rocket or a dropped charge wants.

enum Mode { FARTHEST, CROWDED }

@export var mode: Mode = Mode.CROWDED

## How near another must be to count as standing round it.
@export var crowd_radius: float = 130.0

## Candidates looked at per pick. Every one is measured against the whole horde,
## every frame, for every such weapon.
const CANDIDATES := 14

func describe() -> String:
	return "Aims at the farthest enemy" if mode == Mode.FARTHEST else "Aims at the thickest crowd"

func select(origin: Vector2, positions: PackedVector2Array, _models: Array, max_range: float) -> int:
	var best := -1
	var best_score := -INF
	var in_range: Array[int] = []
	for i in positions.size():
		if _in_range(origin, positions[i], max_range):
			in_range.append(i)
	var step := maxi(1, ceili(float(in_range.size()) / float(CANDIDATES))) if mode == Mode.CROWDED else 1
	for k in range(0, in_range.size(), step):
		var i := in_range[k]
		var score := origin.distance_to(positions[i])
		if mode == Mode.CROWDED:
			# The nearer of two equal crowds.
			score = -score * 0.001
			for other in positions:
				if other.distance_squared_to(positions[i]) <= crowd_radius * crowd_radius:
					score += 1.0
		if score > best_score:
			best_score = score
			best = i
	return best
