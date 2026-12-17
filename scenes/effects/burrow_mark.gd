class_name BurrowMark
extends Node2D

## A mound on the floor that something is digging out of, and the clock that
## lets it out.
##
## It advances its BurrowArrival on the PHYSICS clock, as a Grub's hatch is, so
## pausing the tree pauses the dig, and the creature is added from
## _physics_process rather than from inside a physics callback. On the release
## it emits `released` and the spawner builds the creature; the mound plays on in
## front of it, collapsing, and is freed once its clip has played out.
##
## Every frame it tells the clock whether a living player stands on it, which
## runs the mound backwards - see BurrowArrival. Players are found through their
## group, so the mound needs nothing handed to it.
##
## Without a spawner listening, nothing ever comes out of the mound. That is the
## same shape as the signals in the table in CLAUDE.md, and the guard is the
## same: `burrows=` in the capture state line.
##
## Script-only, like FuseWarning: no node tree of its own to keep in step.

const GROUP := &"burrow_marks"

signal released(arrival: BurrowArrival)
## Stood on until it sank back to nothing: nothing comes out.
signal smothered(arrival: BurrowArrival)

var _arrival: BurrowArrival = null

func setup(arrival: BurrowArrival) -> void:
	# In front of the creature it lets out, over the floor and the bodies,
	# under the projectiles - the layer fuse warnings and blast flashes use.
	z_index = 2
	_arrival = arrival
	global_position = arrival.floor_point()
	add_to_group(GROUP)

## Still digging: the creature is not out yet.
func is_digging() -> bool:
	return _arrival != null and not _arrival.released

func _physics_process(delta: float) -> void:
	if _arrival == null:
		queue_free()
		return
	if _arrival.advance(delta, _arrival.stamped_by(_living_players())):
		released.emit(_arrival)
	if _arrival.smothered:
		smothered.emit(_arrival)
		queue_free()
		return
	if _arrival.is_finished():
		queue_free()
		return
	queue_redraw()

## Where every living player stands. A downed player is a corpse on the floor
## and must not keep a mound down.
func _living_players() -> PackedVector2Array:
	var points := PackedVector2Array()
	if _arrival.released or _arrival.stamp_radius <= 0.0:
		return points
	for node in get_tree().get_nodes_in_group(&"players"):
		var actor := node as Actor
		if actor != null and actor.model != null and actor.model.is_alive:
			points.append(actor.global_position)
	return points

func _draw() -> void:
	var look := _arrival.look if _arrival != null else null
	if look == null or look.sheet == null:
		return
	var size := look.frame_size()
	draw_texture_rect_region(
		look.sheet, Rect2(look.offset - size * 0.5, size), look.frame_region(_arrival.frame()), look.tint)
