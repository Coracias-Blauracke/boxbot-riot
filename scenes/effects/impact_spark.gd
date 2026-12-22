class_name ImpactSpark
extends Node2D

## Where a tracer hit something: a white core and a few splinters thrown back
## along the way it came. A round this fast is on screen for a handful of
## frames, so without this the player sees it leave and never sees it land.
##
## Script-only and self-freeing, as BlastFlash is, and it knows nothing about
## what was hit or for how much.

const DURATION := 0.14
const SPLINTERS := 5
## Half the fan the splinters fly back in, radians.
const FAN := 0.9

var _tint: Color
var _size: float
var _elapsed: float = 0.0
## Each splinter as direction * reach, in world units.
var _splinters: PackedVector2Array = []

## `size` is how hard it looks to have landed, in world units - see
## WeaponData.kick, which the barrel's own flash is sized by too.
func setup(at: Vector2, flight: Vector2, tint: Color, size: float) -> void:
	position = at
	z_index = 5
	_tint = tint
	_size = size
	# Not drawn from the run's streams: dressing must never shift a seeded run.
	for i in SPLINTERS:
		_splinters.append((-flight).rotated(randf_range(-FAN, FAN)) * randf_range(0.6, 1.0) * size * 2.4)

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= DURATION:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var t := clampf(_elapsed / DURATION, 0.0, 1.0)
	var out := 1.0 - (1.0 - t) * (1.0 - t)
	for splinter in _splinters:
		draw_line(splinter * out * 0.6, splinter * out, Color(_tint, 1.0 - t), 3.0 * (1.0 - t) + 1.0)
	if t < 0.5:
		draw_circle(Vector2.ZERO, _size * 0.6 * (1.0 - t), Color(_tint.lightened(0.7), 1.0 - t))
