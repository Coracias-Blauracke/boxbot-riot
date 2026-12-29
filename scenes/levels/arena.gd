class_name Arena
extends Node2D

## Draws the arena straight from WorldModel - floor, and the wall round it - and
## redraws whenever the model says the bounds changed, which is what happens when
## a character effect grows the map mid-run.
##
## The view derives from the model; it never stores its own copy of the size.

## Over players (10) and what they carry, under damage numbers (20).
const FRONT_Z := 15
## How far past the wall the backdrop is painted. The camera never shows this much.
const BACKDROP_REACH := 4096.0
## The floor runs on under the wall and darkens there between these two depths, so
## that no gap between the rocks shows a straight edge.
const SHADE_FROM := 16.0
const SHADE_TO := 72.0

var world: WorldModel
## The run's floor, stretched over the arena's rectangle, and its walls. Null keeps
## the flat colour and the plain line, and so does a round arena: both the image
## and the walls are made for a rectangle.
var floor_data: FloorData = null

var _wall_seed: int = 1
var _placements: Array[ArenaWallsData.Placement] = []
## The props of the near and side edges, which may hide whoever walks behind them.
var _front := Node2D.new()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# What lies past the edge of the floor's image is its mirror.
	texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR
	_front.z_index = FRONT_Z
	_front.draw.connect(_draw_pieces.bind(_front, true))
	add_child(_front)

func bind(p_world: WorldModel, p_floor: FloorData = null, wall_seed: int = 1) -> void:
	world = p_world
	floor_data = p_floor
	_wall_seed = wall_seed
	if not world.bounds_changed.is_connected(_lay_walls):
		world.bounds_changed.connect(_lay_walls)
	_lay_walls()

## The same seed every time, so an arena that grows keeps the wall of its run.
func _lay_walls() -> void:
	_placements.clear()
	if _has_walls():
		_placements = floor_data.walls.arrange(world.get_extents(), _wall_seed)
	queue_redraw()
	_front.queue_redraw()

func _has_walls() -> bool:
	return floor_data != null and floor_data.walls != null \
		and world.shape == WorldTypes.MapShape.RECTANGLE

func _draw() -> void:
	if world == null:
		return

	var extents := world.get_extents()
	var floor_color := Color(0.11, 0.12, 0.16)
	var wall_color := Color(0.45, 0.5, 0.62)

	match world.shape:
		WorldTypes.MapShape.CIRCLE:
			var radius := minf(extents.x, extents.y)
			draw_circle(Vector2.ZERO, radius, floor_color)
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, wall_color, 6.0)
		_:
			var rect := Rect2(-extents, extents * 2.0)
			if _has_walls():
				draw_rect(rect.grow(BACKDROP_REACH), floor_data.walls.backdrop())
				draw_rect(rect.grow(ArenaWallsData.DEPTH), floor_data.walls.ground())
			draw_rect(rect, floor_color)
			_draw_floor(rect)
			if _has_walls():
				_draw_shade(rect)
				_draw_pieces(self, false)
			else:
				draw_rect(rect, wall_color, false, 6.0)

func _draw_floor(rect: Rect2) -> void:
	if floor_data == null or floor_data.texture == null:
		return
	var reach := SHADE_TO if _has_walls() else 0.0
	var image := floor_data.texture.get_size()
	var margin := image * reach / rect.size
	draw_texture_rect_region(floor_data.texture, rect.grow(reach),
		Rect2(-margin, image + margin * 2.0), Color.WHITE, false, false)

## The floor fading into the wall's ground, one strip an edge.
func _draw_shade(rect: Rect2) -> void:
	var inner := _corners(rect.grow(SHADE_FROM))
	var outer := _corners(rect.grow(SHADE_TO))
	var dark := floor_data.walls.ground()
	var clear := Color(dark, 0.0)
	for i in 4:
		var next := (i + 1) % 4
		draw_polygon(PackedVector2Array([inner[i], inner[next], outer[next], outer[i]]),
			PackedColorArray([clear, clear, dark, dark]))

static func _corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])

func _draw_pieces(canvas: Node2D, in_front: bool) -> void:
	for placed in _placements:
		if placed.in_front != in_front:
			continue
		canvas.draw_set_transform_matrix(placed.transform)
		canvas.draw_texture_rect_region(floor_data.walls.atlas,
			Rect2(-placed.piece.pivot, placed.piece.rect.size), placed.piece.rect)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
