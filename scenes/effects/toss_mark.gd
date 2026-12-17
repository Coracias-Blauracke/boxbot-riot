class_name TossMark
extends Node2D

## A creature in the air: its shadow sliding along the floor and its picture
## riding the arc above it, until it lands and the spawner builds it.
##
## It advances its TossArrival on the PHYSICS clock, as BurrowMark does, so
## pausing the tree pauses the throw and the creature is added from
## _physics_process rather than from inside a physics callback. On landing it
## emits `landed` and is freed the same frame, and the creature stands where its
## shadow was.
##
## Drawn the way Actor draws a flipbook - the same floor line, the same shadow -
## on the creature's first frame, which is the frame it is born on, so the hand
## from the picture in the air to the creature on the ground does not jump.
##
## Without a spawner listening nothing ever lands. The guard is `tossed=` in the
## capture state line. Script-only, like BurrowMark.

const GROUP := &"toss_marks"

signal landed(arrival: TossArrival)

var _arrival: TossArrival = null

func setup(arrival: TossArrival) -> void:
	# The enemies' layer, depth-sorted by the shadow among the bodies on the
	# floor - see Actors' y-sort.
	z_index = 1
	_arrival = arrival
	global_position = arrival.ground()
	add_to_group(GROUP)

## Still in the air: the creature does not exist yet.
func is_flying() -> bool:
	return _arrival != null and not _arrival.landed

func _physics_process(delta: float) -> void:
	if _arrival == null:
		queue_free()
		return
	if _arrival.advance(delta):
		landed.emit(_arrival)
		queue_free()
		return
	global_position = _arrival.ground()
	queue_redraw()

func _draw() -> void:
	var book := _arrival.enemy.flipbook if _arrival != null and _arrival.enemy != null else null
	if book == null or book.sheet == null:
		return
	var size := book.frame_size()
	var floor_y := book.offset.y + size.y * 0.42
	var lift := _arrival.lift()
	# The shadow stays on the floor and shrinks the higher the body is.
	var shrink := 1.0 - 0.5 * clampf(lift / maxf(1.0, _arrival.arc_height), 0.0, 1.0)
	draw_set_transform(Vector2(0.0, floor_y), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, size.x * book.shadow_scale * shrink, Color(0.0, 0.0, 0.0, 0.3))
	# Scaled about the feet, as Actor scales a body, so a touch-down flattens it
	# onto the floor rather than about its middle.
	var squash := _arrival.squash()
	var mirror := -1.0 if book.art_faces_left else 1.0
	draw_set_transform(Vector2(book.offset.x, floor_y - lift), 0.0, Vector2(mirror / squash, squash))
	draw_texture_rect_region(
		book.sheet, Rect2(Vector2(-size.x * 0.5, book.offset.y - size.y * 0.5 - floor_y), size),
		book.frame_region(0), book.tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
