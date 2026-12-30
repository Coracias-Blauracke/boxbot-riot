class_name DeathMark
extends Node2D

## A killed creature tipping over and shrinking to nothing, the user's pick of
## three previews. A PICTURE only: the creature died and its node is gone, so
## this is in no group, has no areas and nothing can aim at it or be hurt by it.
## A sibling of the creature, so it is depth-sorted where the body stood.

var _look: FlipbookData
## What the creature showed as it died - [FlipbookData, frame] - and the frame of
## its attacking head, or -1.
var _shown: Array = []
var _head_frame: int = -1
var _facing: float = 1.0
## The statuses it died with: it falls as blue and as much on fire as it stood.
var _marks: int = 0
var _marks_clock: float = 0.0
var _elapsed: float = 0.0

func setup(look: FlipbookData, shown: Array, head_frame: int, facing: float, marks: int = 0,
		marks_clock: float = 0.0) -> void:
	z_index = 1
	_look = look
	_shown = shown
	_head_frame = head_frame
	_facing = facing
	_marks = marks & (StatusMarks.SLOW | StatusMarks.BURN)
	_marks_clock = marks_clock

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= EnemyData.DEATH_TIME:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var size := EnemyData.death_size(_elapsed)
	var book: FlipbookData = _shown[0]
	var mirror := -_facing if book.art_faces_left else _facing
	Actor.draw_shadow(self, _look, mirror, size)

	# Turned and shrunk about the middle of the picture, nose first either way.
	var centre := book.picture().get_center()
	if book is LayeredFlipbookData:
		centre.x *= mirror
	var pose := Transform2D(EnemyData.death_turn(_elapsed) * _facing, Vector2.ONE * size, 0.0, centre) \
		* Transform2D(0.0, -centre)
	var colour := StatusMarks.tinted(book.tint, _marks)
	if book is LayeredFlipbookData:
		var layered := book as LayeredFlipbookData
		Actor.draw_layers(self, layered, pose * Actor.layered_transform(layered, mirror),
			_shown[1], _head_frame, colour)
	else:
		var frame := book.frame_size()
		draw_set_transform_matrix(pose * Transform2D(0.0, Vector2(mirror, 1.0), 0.0, book.offset))
		draw_texture_rect_region(book.sheet, Rect2(-frame * 0.5, frame), book.frame_region(_shown[1]), colour)
	if _marks != 0:
		draw_set_transform_matrix(pose)
		StatusMarks.draw_on(self, book, StatusMarks.place(book, mirror), _shown[1], _marks, _marks_clock + _elapsed)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
