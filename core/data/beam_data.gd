class_name BeamData
extends Resource

## What a BEAM weapon's line looks like and how it wears down. How FAR it reaches
## is RANGE and how many it passes through is PIERCING, as for any gun: a beam
## lands the instant it is fired and everything else about it is a shot.

## World units across. The hit is as wide as the drawing.
@export var width: float = 10.0

## A crooked line redrawn at random - electricity - rather than a straight one.
@export var jagged: bool = false

@export var tint: Color = Color(1.0, 0.35, 0.3)

## Seconds the line stays drawn. A beam firing faster than this reads as one
## continuous line.
@export var show_time: float = 0.12

## Share of the damage kept through each creature it passes.
@export var damage_retained: float = 1.0

## The creatures a beam from `from` along `direction` passes through, nearest
## first and no more than `limit`. Positions and radii are index-aligned; the
## answer is indices into them.
func hits(
	from: Vector2, direction: Vector2, reach: float,
	positions: PackedVector2Array, radii: PackedFloat32Array, limit: int
) -> Array[int]:
	var found: Array[int] = []
	for i in positions.size():
		var offset := positions[i] - from
		var along := offset.dot(direction)
		if along < -radii[i] or along > reach + radii[i]:
			continue
		if absf(offset.cross(direction)) <= radii[i] + width * 0.5:
			found.append(i)
	found.sort_custom(func(a: int, b: int) -> bool:
		return (positions[a] - from).dot(direction) < (positions[b] - from).dot(direction))
	return found.slice(0, maxi(1, limit))
