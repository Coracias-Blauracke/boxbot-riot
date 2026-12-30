class_name FuseWarning
extends Node2D

## What a lit fuse looks like, and the clock that burns it down.
##
## A CORPSE's fuse plays the creature's own death clips: EnemyData.fuse_clip,
## stretched over the fuse, and then EnemyData.burst_clip once, from the moment
## it goes off, at the clip's own rate - the explosion as the creature's art
## draws it. A swelling, white-flashing copy of the last walk frame came first,
## with a ring at the hurt radius before that; the user replaced both with the
## drawn clips.
##
## A STROKED blast - a slash mark - gets the other warning: its exact shape on
## the floor, flat and unlit. The whole boundary is there from the first frame,
## and the fill grows from the centreline out to it over the strike's own
## fuse_time, so where and when are both on the ground before it cuts. Its
## colour comes from the strike's own flash_color, so each strike of a weapon
## can be recoloured alone. BlastFlash draws the cut with the same recipe -
## draw_flat_mark() - so warning and cut can never disagree about the shape.
##
## It advances the fuse itself, which is the whole of how a fused blast ever goes
## off in the running game. The explosion that follows is announced through
## blast_resolved like any other and drawn by BlastFlash; this node stays only
## to play the burst clip, if there is one. Pausing the tree pauses the fuse with it.
##
## Script-only, like BlastFlash: no node tree of its own to keep in step.

var _fuse: BlastFuse = null
var _fuse_clip: FlipbookData = null
var _burst_clip: FlipbookData = null
## +1 or -1: the corpse's picture mirrored the way it faced when it died.
var _mirror: float = 1.0
## Seconds since the blast went off, or -1 while the fuse still burns.
var _since_burst: float = -1.0
## A stroked blast's shape, placed once in setup() and redrawn every frame.
var _mark: Array[Dictionary] = []

func setup(fuse: BlastFuse, fuse_clip: FlipbookData = null, burst_clip: FlipbookData = null,
		mirror: float = 1.0) -> void:
	# Over the floor and beside the bodies, under the projectiles - the same
	# layer as the flash it turns into.
	z_index = 2
	_fuse = fuse
	_fuse_clip = fuse_clip if fuse_clip != null and fuse_clip.sheet != null else null
	_burst_clip = burst_clip if burst_clip != null and burst_clip.sheet != null else null
	_mirror = mirror
	global_position = fuse.centre
	if fuse.blast != null and not fuse.blast.strokes.is_empty():
		_mark = FuseWarning.mark_geometry(fuse.blast, fuse.area_scale, fuse.aim)

func _process(delta: float) -> void:
	if _since_burst >= 0.0:
		_since_burst += delta
		if _burst_clip == null or _since_burst >= _burst_clip.clip_length():
			queue_free()
			return
		queue_redraw()
		return
	if _fuse == null:
		queue_free()
		return
	_fuse.advance(delta)
	if _fuse.gone_off:
		_fuse = null
		_since_burst = 0.0
		if _burst_clip == null:
			queue_free()
			return
	queue_redraw()

func _draw() -> void:
	if _since_burst >= 0.0:
		if _burst_clip != null:
			_draw_clip(_burst_clip, _burst_clip.clip_frame(_since_burst))
		return
	if _fuse == null:
		return
	var p := _fuse.progress()
	if not _mark.is_empty():
		_draw_mark(p)
	elif _fuse_clip == null:
		_draw_charge(p)
	if _fuse_clip != null:
		_draw_clip(_fuse_clip, _fuse_clip.frame_at_share(p))

## Whether the fuse is still burning - false once it has gone off and only the
## burst clip is left to play.
func is_burning() -> bool:
	return _fuse != null

## One frame of a clip where the corpse stood, at the clip's own height and
## offset from the collider's centre, mirrored the way the corpse faced.
func _draw_clip(clip: FlipbookData, frame: int) -> void:
	var size := clip.frame_size()
	draw_set_transform(clip.offset, 0.0, Vector2(_mirror, 1.0))
	draw_texture_rect_region(clip.sheet, Rect2(-size * 0.5, size), clip.frame_region(frame), clip.tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The shape that is about to be hurt: boundary at once, fill growing with p.
func _draw_mark(p: float) -> void:
	FuseWarning.draw_flat_mark(self, _mark, FuseWarning.pigment_of(_fuse.blast), p, 1.0, 0.0)

## A round charge with no clip of its own: a pip on the floor, blinking faster as
## it burns, inside the circle it is about to hurt.
func _draw_charge(p: float) -> void:
	var tint := _fuse.blast.flash_color
	draw_arc(Vector2.ZERO, _fuse.radius, 0.0, TAU, 40, Color(tint, 0.15 + 0.25 * p), 2.0, true)
	var lit := sin(p * p * 40.0) > 0.0
	draw_circle(Vector2.ZERO, 9.0, OUTLINE_COLOUR)
	draw_circle(Vector2.ZERO, 6.0, tint.lightened(0.4) if lit else tint.darkened(0.5))

## The flat mark, layer by layer, for the warning and for the cut alike.
## `charge` is how far the fill has grown from the centreline (0..1), `fade`
## multiplies every alpha, `core` is the bone-coloured centre's share of the
## width - 0 while charging, so it appears only at impact. Order matters: the
## dark outline goes under everything so the rim sits on top of it.
static func draw_flat_mark(
	canvas: CanvasItem, mark: Array[Dictionary], pigment: Color, charge: float, fade: float, core: float
) -> void:
	if fade <= 0.0:
		return
	var outline_colour := Color(OUTLINE_COLOUR, fade)
	var background := Color(pigment.darkened(0.52), 0.72 * fade)
	var fill := Color(pigment, 0.94 * fade)
	var rim := Color(pigment.lightened(0.32), fade)
	var bone := Color(CORE_COLOUR, fade)
	for piece in mark:
		var line: PackedVector2Array = piece["line"]
		var widths: PackedFloat32Array = piece["widths"]
		var closed: PackedVector2Array = piece["closed"]
		canvas.draw_polyline(closed, outline_colour, OUTLINE_WIDTH, true)
		FuseWarning.ribbon(canvas, line, widths, 1.0, background)
		FuseWarning.ribbon(canvas, line, widths, charge, fill)
		canvas.draw_polyline(closed, rim, RIM_WIDTH, true)
		if core > 0.0:
			FuseWarning.ribbon(canvas, line, widths, core, bone)

## The mark's own colour, pulled a quarter of the way to a dull grey so a
## saturated authored colour reads as paint on the floor rather than light.
static func pigment_of(blast: BlastData) -> Color:
	return blast.flash_color.lerp(PIGMENT_GREY, 0.26)

## The strokes as they land, each with its widths and its closed outline -
## built once per mark, because a crowd of marks redraws every frame.
static func mark_geometry(blast: BlastData, scale: float, aim: Vector2) -> Array[Dictionary]:
	var mark: Array[Dictionary] = []
	for line in blast.placed_strokes(scale, aim):
		if line.size() < 2:
			continue
		var widths := blast.widths_along(line, scale)
		var closed := FuseWarning.outline(line, widths, 1.0)
		closed.append(closed[0])
		mark.append({"line": line, "widths": widths, "closed": closed})
	return mark

## A stroke filled `share` of its width each side of the centreline, as a
## triangle strip: a long, narrow, concave blade is exactly what a polygon
## triangulator fails on. The heel is rounded, and BOTH vertices are kept all
## the way to the tapered tip - dropping the ones closer than a pixel put a
## stray triangle across the WAVE while it charged.
static func ribbon(
	canvas: CanvasItem, line: PackedVector2Array, widths: PackedFloat32Array, share: float, tint: Color
) -> void:
	if line.size() < 2 or share <= 0.0 or tint.a <= 0.0:
		return
	var points := PackedVector2Array()
	var forward := (line[1] - line[0]).normalized()
	var normal := forward.orthogonal()
	var heel := widths[0] * share * 0.5
	for i in HEEL_STEPS + 1:
		var a := PI * 0.5 * (1.0 - float(i) / (HEEL_STEPS + 1))
		var middle := line[0] - forward * heel * sin(a)
		points.append(middle + normal * heel * cos(a))
		points.append(middle - normal * heel * cos(a))
	for i in line.size():
		var tangent := line[mini(i + 1, line.size() - 1)] - line[maxi(0, i - 1)]
		var side := tangent.orthogonal().normalized() * widths[i] * share * 0.5
		points.append(line[i] + side)
		points.append(line[i] - side)
	var colours := PackedColorArray()
	colours.resize(points.size())
	colours.fill(tint)
	RenderingServer.canvas_item_add_triangle_array(
		canvas.get_canvas_item(), FuseWarning._strip_indices(points.size()), points, colours)

## Triangle-list indices for a strip of `count` vertices, cached by count:
## every mark of one shape has the same count, so a crowd shares one array.
static func _strip_indices(count: int) -> PackedInt32Array:
	if _indices_by_count.has(count):
		return _indices_by_count[count]
	var indices := PackedInt32Array()
	for k in count - 2:
		indices.append_array([k, k + 1, k + 2])
	_indices_by_count[count] = indices
	return indices

static var _indices_by_count: Dictionary = {}

## The outline of a stroke as one closed loop: down its left side, back up its
## right, and round its heel. Both sides are kept to the tip, so it closes on
## the point rather than cutting a corner off.
static func outline(stroke: PackedVector2Array, widths: PackedFloat32Array, share: float) -> PackedVector2Array:
	var shape := PackedVector2Array()
	if stroke.size() < 2 or share <= 0.0:
		return shape
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in stroke.size():
		var before := stroke[maxi(i - 1, 0)]
		var after := stroke[mini(i + 1, stroke.size() - 1)]
		var half := widths[i] * share * 0.5
		var side := (after - before).orthogonal().normalized() * half
		left.append(stroke[i] + side)
		right.append(stroke[i] - side)
	shape.append_array(left)
	for i in range(right.size() - 1, -1, -1):
		shape.append(right[i])
	# A round heel: half a circle from the right side, behind the first point,
	# to the left side. orthogonal() turns -90 degrees, so -side is the tangent
	# turned +90 and half a turn on from it lands on +side.
	var heel := widths[0] * share * 0.5
	var start := (-(stroke[1] - stroke[0]).orthogonal()).angle()
	for k in range(1, HEEL_STEPS):
		shape.append(stroke[0] + Vector2.from_angle(start + PI * k / HEEL_STEPS) * heel)
	return shape

const HEEL_STEPS := 8

## The flat mark's fixed parts. Only the pigment comes from content.
const OUTLINE_COLOUR := Color("181614")
const OUTLINE_WIDTH := 6.5
const RIM_WIDTH := 2.4
const CORE_COLOUR := Color("d8cbae")
const PIGMENT_GREY := Color("85827a")
