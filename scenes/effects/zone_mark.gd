class_name ZoneMark
extends Node2D

## A lingering blast on the floor: the patch that hurts, drawn exactly as wide as
## it hurts, and the clock that burns it down - see BlastZone.

const GROUP := &"zones"

## Seconds it takes to spread out, and to fade once it is nearly over.
const EASE := 0.25
const BLOBS := 7

var _zone: BlastZone
var _age: float = 0.0
## Darker clots inside it, as (share of the radius, angle, size share).
var _clots: Array[Vector3] = []

func setup(zone: BlastZone) -> void:
	# On the floor, under every body.
	z_index = 0
	_zone = zone
	global_position = zone.centre
	add_to_group(GROUP)
	for i in BLOBS:
		_clots.append(Vector3(randf_range(0.2, 0.75), randf() * TAU, randf_range(0.12, 0.24)))

func _physics_process(delta: float) -> void:
	if _zone == null or _zone.is_over():
		queue_free()
		return
	_age += delta
	_zone.advance(delta)
	queue_redraw()

func _draw() -> void:
	if _zone == null:
		return
	var tint := _zone.blast.flash_color
	var radius := _zone.radius * clampf(_age / EASE, 0.3, 1.0)
	var strength := clampf(_zone.left / EASE, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius, Color(tint, 0.26 * strength))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(tint.lightened(0.2), 0.6 * strength), 2.5, true)
	for clot in _clots:
		var at := Vector2.from_angle(clot.y + _age * 0.25) * radius * clot.x
		var swell := 1.0 + 0.18 * sin(_age * 3.0 + clot.y * 4.0)
		draw_circle(at, radius * clot.z * swell, Color(tint.darkened(0.25), 0.4 * strength))
