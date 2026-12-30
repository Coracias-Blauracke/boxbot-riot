class_name RobotFigure

## A robot drawn from its AppearanceData: a disc on the floor saying whose it is,
## two feet and a torso nothing joins to them.
##
## One drawing for the arena and for every screen that shows a chassis, so what
## a player picks in the lobby is what walks out onto the floor.

## Where the floor is under the figure, in its own units.
static func floor_y(look: AppearanceData) -> float:
	return look.foot_y + look.foot_size().y * 0.35

## `place` carries the figure onto the canvas. FACING is 1 for right, -1 for left.
## CLOCKS is how long each AppearanceLayer.Plays has run; a figure given none has
## its moving layers stand still.
static func draw(
	canvas: CanvasItem, look: AppearanceData, place: Transform2D,
	facing: float = 1.0, phase: float = 0.0, motion: float = 0.0, clocks: Vector3 = Vector3.ZERO
) -> void:
	var foot_size := look.foot_size()
	var toe := -facing if look.foot_art_faces_left else facing
	for index in 2:
		var at := look.foot_offset(index, phase, motion)
		at.x *= facing
		# The foot has a mirror of its own, because its picture faces left.
		var limb := place * Transform2D(0.0, Vector2(facing, 1.0), 0.0, at)
		draw_on_limb(canvas, look, AppearanceLayer.Place.ON_LEG, limb, clocks)
		canvas.draw_set_transform_matrix(place * Transform2D(0.0, Vector2(toe, 1.0), 0.0, at))
		canvas.draw_texture_rect(look.foot, Rect2(-foot_size * 0.5, foot_size), false, look.foot_tint)
		draw_on_limb(canvas, look, AppearanceLayer.Place.ON_FOOT, limb, clocks)

	# Pivoted at the BOTTOM of the body, so a squash settles the torso onto its
	# base instead of shrinking it about its middle.
	var body_size := look.body_size()
	var base := look.body_offset + Vector2(0.0, body_size.y * 0.5 + look.body_bob(phase, motion))
	var squashed := look.body_scale(phase, motion)
	canvas.draw_set_transform_matrix(
		place * Transform2D(0.0, Vector2(facing * squashed.x, squashed.y), 0.0, base)
	)
	draw_body(canvas, look, Rect2(Vector2(-body_size.x * 0.5, -body_size.y), body_size), look.tint, clocks)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

static func draw_body(
	canvas: CanvasItem, look: AppearanceData, frame: Rect2, tint: Color, clocks: Vector3 = Vector3.ZERO
) -> void:
	var raised := Rect2(frame.position - Vector2(0.0, look.head_lift()), frame.size)
	_draw_layers(canvas, look, AppearanceLayer.Place.BEHIND, frame, tint, clocks)
	canvas.draw_texture_rect(look.body, frame, false, tint)
	_draw_layers(canvas, look, AppearanceLayer.Place.ON_TORSO, frame, tint, clocks)
	_draw_layers(canvas, look, AppearanceLayer.Place.BEHIND_HEAD, raised, tint, clocks)
	if look.head != null:
		canvas.draw_texture_rect(look.head, raised, false, tint)
	_draw_layers(canvas, look, AppearanceLayer.Place.ON_HEAD, raised, tint, clocks)
	_draw_layers(canvas, look, AppearanceLayer.Place.IN_FRONT, frame, tint, clocks)

static func _draw_layers(
	canvas: CanvasItem, look: AppearanceData, place: AppearanceLayer.Place, frame: Rect2, tint: Color,
	clocks: Vector3
) -> void:
	for layer in look.layers:
		if layer.place == place:
			var size := layer.size()
			var at := frame.get_center() + layer.offset - size * 0.5
			canvas.draw_texture_rect_region(
				layer.picture, Rect2(at, size), layer.frame_region(clocks[layer.plays]), tint
			)

## What is worn on one hand or foot, whose middle and mirror LIMB is.
static func draw_on_limb(
	canvas: CanvasItem, look: AppearanceData, place: AppearanceLayer.Place, limb: Transform2D,
	clocks: Vector3 = Vector3.ZERO
) -> void:
	canvas.draw_set_transform_matrix(limb)
	_draw_layers(canvas, look, place, Rect2(), Color.WHITE, clocks)

## The disc a player's robot stands on, in that player's colour.
static func draw_disc(
	canvas: CanvasItem, look: AppearanceData, place: Transform2D, radius: float, color: Color
) -> void:
	canvas.draw_set_transform_matrix(
		place * Transform2D(0.0, Vector2(1.0, 0.32), 0.0, Vector2(0.0, floor_y(look)))
	)
	canvas.draw_circle(Vector2.ZERO, radius, color)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

## Standing still and carrying nothing, as large as AREA allows - for a screen.
## Its fists hang beside it, because the weapons that hold them in the arena are
## not here. Returns where it was put, for whatever is drawn around it.
static func stand(
	canvas: CanvasItem, look: AppearanceData, area: Rect2,
	disc_radius: float = 0.0, disc: Color = Color.TRANSPARENT
) -> void:
	var hand := look.hand_size()
	var reach := look.body_size().x * 0.5 + hand.x * 0.6
	var top := look.top()
	var bottom := look.foot_y + look.foot_size().y * 0.5
	var scale := minf(area.size.y / (bottom - top), area.size.x / ((reach + hand.x * 0.5) * 2.0))
	var place := Transform2D(
		0.0, Vector2(scale, scale), 0.0, area.get_center() - Vector2(0.0, (top + bottom) * 0.5 * scale)
	)
	if disc_radius > 0.0:
		draw_disc(canvas, look, place, disc_radius, disc)
	draw(canvas, look, place)
	if look.hand == null:
		return
	for side: float in [-1.0, 1.0]:
		var at := Vector2(reach * side, look.body_offset.y + look.body_size().y * 0.22)
		var limb := place * Transform2D(0.0, Vector2(-side, 1.0), 0.0, at)
		canvas.draw_set_transform_matrix(limb)
		canvas.draw_texture_rect(look.hand, Rect2(-hand * 0.5, hand), false, look.hand_tint)
		draw_on_limb(canvas, look, AppearanceLayer.Place.ON_HAND, limb)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
