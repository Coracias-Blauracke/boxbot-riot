class_name FuseWarning
extends Node2D

## What a lit fuse looks like, and the clock that burns it down.
##
## The SWELLING is the warning: the body grows from its feet, pulsing larger
## and faster and flashing white, because white contrasts with any bug in the
## nest. A ring at the hurt radius was drawn with it and removed - the user did
## not like it, and it covered the explosion that followed.
##
## It advances the fuse itself, which is the whole of how a fused blast ever goes
## off in the running game. The explosion that follows is announced through
## blast_resolved like any other and drawn by BlastFlash, so this node only has
## to free itself. Pausing the tree pauses the fuse with it.
##
## Script-only, like BlastFlash: no node tree of its own to keep in step.

## How much bigger the body is at the moment it bursts.
const SWELL := 0.35

var _fuse: BlastFuse = null
var _picture: Dictionary = {}

func setup(fuse: BlastFuse, picture: Dictionary) -> void:
	# Over the floor and beside the bodies, under the projectiles - the same
	# layer as the flash it turns into.
	z_index = 2
	_fuse = fuse
	_picture = picture
	global_position = fuse.centre

func _process(delta: float) -> void:
	if _fuse == null:
		queue_free()
		return
	_fuse.advance(delta)
	if _fuse.gone_off:
		_fuse = null
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if _fuse == null:
		return
	var p := _fuse.progress()
	# Pulses quicken towards the end: three a second at the start of a fuse,
	# twelve by the end, so the rhythm alone says it is nearly time.
	var phase := TAU * (3.0 * p + 4.5 * p * p) * maxf(_fuse.duration, 0.01)
	var beat := pow(0.5 + 0.5 * sin(phase), 3.0)

	if _picture.is_empty():
		return
	var texture := _picture["texture"] as Texture2D
	var size: Vector2 = _picture["size"]
	var offset: Vector2 = _picture["offset"]
	var mirror: float = _picture["mirror"]
	var swell := 1.0 + SWELL * p * p + 0.06 * beat
	# Pivoted at the FEET, like the robot's squash: a body swelling about its
	# middle would look as if it were lifting off the floor.
	var floor_y := offset.y + size.y * 0.5
	draw_set_transform(Vector2(0.0, floor_y), 0.0, Vector2(mirror * swell, swell))
	var tint: Color = _picture["tint"]
	# Above 1.0 is brighter than the art - the white flash on each beat.
	var glow := 1.0 + 1.6 * beat * (0.4 + 0.6 * p)
	draw_texture_rect_region(
		texture,
		Rect2(Vector2(-size.x * 0.5, -size.y), size),
		_picture["region"],
		Color(tint.r * glow, tint.g * glow, tint.b * glow, tint.a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
