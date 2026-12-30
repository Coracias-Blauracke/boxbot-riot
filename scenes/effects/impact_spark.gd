class_name ImpactSpark
extends Node2D

## Where a kicking gun's shot hit something: a star and a few chips thrown back
## along the way it came. A round this fast is on screen for a handful of
## frames, so without this the player sees it leave and never sees it land.
##
## Script-only and self-freeing, as BlastFlash is, and it knows nothing about
## what was hit or for how much.

const DURATION := 0.14
const CHIPS := 3
## The size a shape of BrassArt is drawn at 1 for.
const FULL_SIZE := 12.0
## Half the fan the chips fly back in, radians.
const FAN := 0.9

var _tint: Color
var _size: float
var _elapsed: float = 0.0
## The way each chip flies.
var _chips: PackedVector2Array = []
var _turn: float = 0.0

## `size` is how hard it looks to have landed, in world units - see
## WeaponData.kick, which the barrel's own flash is sized by too.
func setup(at: Vector2, flight: Vector2, tint: Color, size: float) -> void:
	position = at
	z_index = 5
	_tint = tint
	_size = size
	# Not drawn from the run's streams: dressing must never shift a seeded run.
	_turn = randf_range(-0.5, 0.5)
	for i in CHIPS:
		_chips.append((-flight).rotated(randf_range(-FAN, FAN)))

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= DURATION:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var t := clampf(_elapsed / DURATION, 0.0, 1.0)
	var size := _size / FULL_SIZE
	modulate.a = minf(1.0, (1.0 - t) * 2.0)
	if t < 0.6:
		BrassArt.draw_star(self, _turn, size * (1.0 - t * 0.7), _tint)
	for way in _chips:
		var at := Transform2D(way.angle(), Vector2.ONE * size, 0.0, way * (8.0 + 18.0 * t) * size)
		BrassArt.draw_shape(self, at, BrassArt.CHIP, _tint.lightened(0.4))
