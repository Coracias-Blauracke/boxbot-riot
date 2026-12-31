class_name TargetWithoutStatus
extends TargetNearest

## The nearest enemy that does not carry a status yet, and simply the nearest once
## all of them do.

@export var status_id: StringName = &"burn"

func describe() -> String:
	return "Aims at enemies without %s first" % status_id

func select(origin: Vector2, positions: PackedVector2Array, models: Array, max_range: float) -> int:
	var clean := PackedVector2Array()
	var indices: Array[int] = []
	for i in positions.size():
		if not (models[i] as EntityModel).statuses.has(status_id):
			clean.append(positions[i])
			indices.append(i)
	var found := super(origin, clean, models, max_range)
	return indices[found] if found >= 0 else super(origin, positions, models, max_range)
