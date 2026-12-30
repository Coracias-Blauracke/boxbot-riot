class_name StatusMarks
extends RefCounted

## What a creature's statuses look like on its body: flames on the back, bubbles
## rising off it, lightning running round it, and the whole body blue when it is
## slowed. Bleeding is on the floor instead - see BloodMarks.
##
## Only drawing, called from the creature's own _draw(). The pictures and the
## places on every back come from output/enemies/status_marks/draw.cjs, which
## measures them off the sheets.

enum { SLOW = 1, BURN = 2, POISON = 4, SHOCK = 8, BLEED = 16 }
## Those with something to draw over the body.
const ON_BODY := BURN | POISON | SHOCK

## Laid over the colours of the sheet. Above 1 on purpose: the light parts of a shell
## have to stay light, and a plain blue would only darken it.
const COLD := Color(0.72, 1.15, 1.7)

const PICTURES := preload("res://art/enemies/status_marks/marks.png")
const LAYOUT := preload("res://art/enemies/status_marks/marks.json")

## The body height that everything is drawn at its own size for, in world units.
const BODY := 50.0
const FLAME_SIZES: Array[float] = [15.0, 16.0, 21.0]
## Flames sit this deep in the back, so that none hangs over a gap.
const SUNK := 4.0
const FLAME_RATE := 25.0
const BUBBLE_TIME := 1.2
const BUBBLE_RISE := 21.0
## Turns a second of the lightning, how much of a turn one strike spans, and how
## often each changes its shape.
const RING_RATE := 1.04
const RING_SPAN := 1.25
const RING_FLICKER := 10.0

## One sheet's back, in shares of the height of its cell, facing the way the art
## does. One set of seats for the whole sheet, or one for each frame of it.
class Back:
	var middle: Vector2
	var half_width: float
	var feet: float
	var tall: float
	var flames: Array[PackedVector2Array] = []
	var bubbles: Array[PackedVector2Array] = []

static var _backs: Dictionary = {}  # Texture2D -> Back, or null for a sheet nobody measured
static var _pixels: float = float(LAYOUT.data["pixels_per_unit"])
static var _flame: Rect2 = _cell(LAYOUT.data["flame"]["cell"])
static var _flame_root: Vector2 = Vector2(LAYOUT.data["flame"]["root"][0], LAYOUT.data["flame"]["root"][1])
static var _flame_size: float = float(LAYOUT.data["flame"]["size"])
static var _flame_frames: int = int(LAYOUT.data["flame"]["frames"])
static var _bubble: Rect2 = _cell(LAYOUT.data["bubble"]["cell"])
static var _bubble_radius: float = float(LAYOUT.data["bubble"]["radius"])

## The marks of whatever sits on this creature now.
static func of(statuses: StatusManager) -> int:
	var marks := 0
	if statuses.is_empty():
		return marks
	if statuses.has(&"slow"):
		marks |= SLOW
	if statuses.has(&"burn"):
		marks |= BURN
	if statuses.has(&"poison"):
		marks |= POISON
	if statuses.has(&"shock"):
		marks |= SHOCK
	if statuses.has(&"bleed"):
		marks |= BLEED
	return marks

static func tinted(colour: Color, marks: int) -> Color:
	return colour * COLD if marks & SLOW else colour

## The measured back of this sheet, or null.
static func back_of(book: FlipbookData) -> Back:
	if not _backs.has(book.sheet):
		_backs[book.sheet] = _read(book.sheet)
	return _backs[book.sheet]

## Shares of the cell to the space of the creature's node.
static func place(book: FlipbookData, mirror: float) -> Transform2D:
	if book is LayeredFlipbookData:
		var layered := book as LayeredFlipbookData
		var cell := layered.body_rect()
		return Actor.layered_transform(layered, mirror) \
			* Transform2D(0.0, Vector2.ONE * cell.size.y, 0.0, cell.position)
	var size := book.frame_size()
	return Transform2D(0.0, Vector2(mirror, 1.0), 0.0, book.offset) \
		* Transform2D(0.0, Vector2.ONE * size.y, 0.0, -size * 0.5)

## How much bigger the marks of this creature are than on one of BODY height.
static func scale_of(back: Back, placed: Transform2D) -> float:
	return sqrt(back.tall * placed.y.length() / BODY)

## What goes round the far side of the body, before the body is drawn.
static func draw_behind(canvas: CanvasItem, book: FlipbookData, placed: Transform2D, marks: int, clock: float) -> void:
	if marks & SHOCK:
		_draw_ring(canvas, back_of(book), placed, clock, false)

## Everything else, on top of the body.
static func draw_on(canvas: CanvasItem, book: FlipbookData, placed: Transform2D, frame: int, marks: int,
		clock: float) -> void:
	var back := back_of(book)
	if back == null:
		return
	var size := scale_of(back, placed)
	if marks & BURN:
		var seats := back.flames[frame % back.flames.size()]
		for i in seats.size():
			var zoom := FLAME_SIZES[i] * size / _flame_size
			var from := _flame
			from.position.x += from.size.x * (int(clock * FLAME_RATE + i * 4) % _flame_frames)
			var root := placed * seats[i] + Vector2(0.0, SUNK * size)
			_stamp(canvas, Rect2(root - _flame_root * zoom, from.size * zoom), from)
	if marks & POISON:
		var seats := back.bubbles[frame % back.bubbles.size()]
		for i in seats.size():
			var way := fposmod(clock / BUBBLE_TIME + float(i) / seats.size(), 1.0)
			if way > 0.86:
				continue
			var at := placed * seats[i] + Vector2(sin(way * 7.0 + i) * 2.0, SUNK - way * BUBBLE_RISE * size)
			var zoom := (3.0 + 4.0 * minf(1.0, way * 2.0)) * sqrt(size) / _bubble_radius
			_stamp(canvas, Rect2(at - _bubble.size * zoom * 0.5, _bubble.size * zoom), _bubble)
	if marks & SHOCK:
		_draw_ring(canvas, back, placed, clock, true)

## Three strikes on a flat ring round the body, the half of it that is wanted.
static func _draw_ring(canvas: CanvasItem, back: Back, placed: Transform2D, clock: float, front: bool) -> void:
	if back == null:
		return
	var middle := placed * back.middle
	var radii := Vector2(1.0, 0.3) * back.half_width * placed.y.length()
	for i in 3:
		var from := clock * TAU * RING_RATE + i * TAU / 3.0
		if (sin(from + RING_SPAN * 0.5) > 0.0) != front:
			continue
		var start := middle + Vector2.from_angle(from) * radii
		var way := middle + Vector2.from_angle(from + RING_SPAN) * radii - start
		var strike := _strike_for(way.length(), int(clock * RING_FLICKER) * 7 + i * 5)
		var region: Rect2 = strike[1]
		canvas.draw_set_transform(start + way * 0.5, way.angle(), Vector2.ONE * way.length() / float(strike[0]))
		_stamp(canvas, Rect2(-region.size * 0.5, region.size), region)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The drawn strike closest to this length, so that its line is as thick on a small
## creature as on a big one: [its length, its cell].
static func _strike_for(length: float, turn: int) -> Array:
	var best: Dictionary = {}
	for strike: Dictionary in LAYOUT.data["strikes"]:
		if best.is_empty() or absf(log(length / float(strike["length"]))) < absf(log(length / float(best["length"]))):
			best = strike
	var cells: Array = best["cells"]
	return [best["length"], _cell(cells[posmod(turn, cells.size())])]

static func _stamp(canvas: CanvasItem, where: Rect2, cell: Rect2) -> void:
	canvas.draw_texture_rect_region(PICTURES, where, Rect2(cell.position * _pixels, cell.size * _pixels))

static func _cell(numbers: Array) -> Rect2:
	return Rect2(numbers[0], numbers[1], numbers[2], numbers[3])

static func _read(sheet: Texture2D) -> Back:
	if sheet == null:
		return null
	var key := sheet.resource_path.trim_prefix("res://art/enemies/").trim_suffix(".png")
	var found: Dictionary = LAYOUT.data["backs"].get(key, {})
	if found.is_empty():
		return null
	var back := Back.new()
	back.feet = found["feet"]
	back.tall = back.feet - float(found["top"])
	back.half_width = (float(found["right"]) - float(found["left"])) * 0.5
	back.middle = Vector2((float(found["right"]) + float(found["left"])) * 0.5, lerpf(found["top"], back.feet, 0.55))
	for set_of: Array in [[found["flames"], back.flames], [found["bubbles"], back.bubbles]]:
		for numbers: Array in set_of[0]:
			var seats := PackedVector2Array()
			for i in numbers.size() / 2:
				seats.append(Vector2(numbers[i * 2], numbers[i * 2 + 1]))
			set_of[1].append(seats)
	return back
