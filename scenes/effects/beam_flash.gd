class_name BeamFlash
extends Node2D

## A line of light that is already over: a laser, or lightning along its jumps.
## The damage landed before this existed. Script-only and self-freeing, as
## BlastFlash is.

## Longest straight piece of a jagged line, and how far a joint strays off it.
const JOINT := 34.0
const STRAY := 0.32

var _line: PackedVector2Array = []
var _width: float
var _tint: Color
var _duration: float
var _elapsed: float = 0.0

## `path` is in the parent's space.
func setup(path: PackedVector2Array, width: float, tint: Color, jagged: bool, duration: float) -> void:
	z_index = 5
	_width = width
	_tint = tint
	_duration = maxf(0.02, duration)
	_line = _crackle(path) if jagged else path

## Not drawn from the run's streams: dressing must never shift a seeded run.
static func _crackle(path: PackedVector2Array) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in range(1, path.size()):
		var from := path[i - 1]
		var to := path[i]
		var pieces := maxi(1, ceili(from.distance_to(to) / JOINT))
		var side := (to - from).orthogonal() / float(pieces)
		line.append(from)
		for k in range(1, pieces):
			line.append(from.lerp(to, float(k) / float(pieces)) + side * randf_range(-STRAY, STRAY) * 2.0)
	if not path.is_empty():
		line.append(path[path.size() - 1])
	return line

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= _duration:
		queue_free()
	queue_redraw()

func _draw() -> void:
	if _line.size() < 2:
		return
	var left := 1.0 - clampf(_elapsed / _duration, 0.0, 1.0)
	draw_polyline(_line, Color(_tint.darkened(0.35), 0.45 * left), _width * 1.8, true)
	draw_polyline(_line, Color(_tint, 0.95 * left), _width, true)
	draw_polyline(_line, Color(_tint.lightened(0.8), left), maxf(1.5, _width * 0.35), true)
