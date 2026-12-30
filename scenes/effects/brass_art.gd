class_name BrassArt
extends RefCounted

## What a gun's shot LOOKS like, in one place: the round, the flash it leaves the
## barrel in and the star where it lands. Flat plates inside a dark outline, the
## way the creatures and the floors are drawn. Every shape points along +x.

const LINE := Color("19191d")
const LINE_WIDTH := 1.65
const GOLD := Color("efb854")
const SHINE := Color("fff1ba")

## The round, its nose at 0, and how far ahead of the shot's own point that is.
const NOSE := 11.0
const SHELL := [
	Vector2(-25, -4), Vector2(-22, -5), Vector2(-9, -5), Vector2(-4, -3.6),
	Vector2(0, 0), Vector2(-5, 3.8), Vector2(-10, 5), Vector2(-24, 5),
]
const SHELL_TOP := [
	Vector2(-23, -3.8), Vector2(-9, -4), Vector2(-4, -2.7), Vector2(-1, 0), Vector2(-8, 1), Vector2(-23, 1),
]
const SHELL_GLINT := [
	Vector2(-21, -3.8), Vector2(-9, -4), Vector2(-4, -2.5), Vector2(-14, -2), Vector2(-21, -2),
]
const SHELL_SHADE := [
	Vector2(-22, 2), Vector2(-9, 2), Vector2(-4, 1), Vector2(-9, 4), Vector2(-22, 4),
]
const COLLAR := [Vector2(-25, -4), Vector2(-21, -4.8), Vector2(-20, 4.8), Vector2(-25, 4.5)]
const COLLAR_GLINT := [Vector2(-24, -3), Vector2(-22, -3.6), Vector2(-22, -0.8), Vector2(-24, 0)]

const FLASH := [
	Vector2(0, -3), Vector2(9, -11), Vector2(8, -5), Vector2(21, -8), Vector2(16, -3), Vector2(34, 0),
	Vector2(15, 3), Vector2(20, 7), Vector2(9, 5), Vector2(11, 11), Vector2(0, 3),
]
const FLASH_HEART := [
	Vector2(1, 0), Vector2(6, -5), Vector2(6, -2), Vector2(23, 0), Vector2(6, 2), Vector2(7, 6),
]

const STAR := [
	Vector2(-15, 0), Vector2(-6, -3), Vector2(-9, -12), Vector2(0, -5), Vector2(7, -10), Vector2(5, -2),
	Vector2(11, 1), Vector2(3, 3), Vector2(4, 10), Vector2(-3, 4), Vector2(-12, 9), Vector2(-7, 3),
]
const STAR_HEART := [
	Vector2(-9, 0), Vector2(-2, -2), Vector2(-5, -7), Vector2(1, -2), Vector2(6, 1),
	Vector2(0, 2), Vector2(-2, 5), Vector2(-3, 2),
]
const CHIP := [Vector2(-4, 0), Vector2(2, -1.4), Vector2(6, 0), Vector2(1, 1)]

## How much bigger the round is drawn than authored above: at 1 it was too small
## to see in flight. It grows BACKWARDS, so its nose still ends where it hits.
const ROUND_SCALE := 2.0

static func draw_round(canvas: CanvasItem, size: float) -> void:
	var at := Transform2D(0.0, Vector2.ONE * size * ROUND_SCALE, 0.0, Vector2(NOSE * size, 0.0))
	_plate(canvas, at, SHELL, Color("a36337"))
	draw_shape(canvas, at, SHELL_TOP, GOLD)
	draw_shape(canvas, at, SHELL_GLINT, SHINE)
	draw_shape(canvas, at, SHELL_SHADE, Color("74412b"))
	_plate(canvas, at, COLLAR, Color("777680"))
	draw_shape(canvas, at, COLLAR_GLINT, Color("e3dec8"))

static func draw_flash(canvas: CanvasItem, at: Vector2, size: float) -> void:
	var from := Transform2D(0.0, Vector2.ONE * size, 0.0, at)
	_plate(canvas, from, FLASH, GOLD)
	draw_shape(canvas, from, FLASH_HEART, SHINE)

## In `tint`, because an icicle and a saw land with this star too.
static func draw_star(canvas: CanvasItem, turn: float, size: float, tint: Color) -> void:
	var at := Transform2D(turn, Vector2.ONE * size, 0.0, Vector2.ZERO)
	_plate(canvas, at, STAR, tint)
	draw_shape(canvas, at, STAR_HEART, tint.lightened(0.7))

static func draw_shape(canvas: CanvasItem, at: Transform2D, points: Array, fill: Color) -> void:
	canvas.draw_colored_polygon(at * PackedVector2Array(points), fill)

static func _plate(canvas: CanvasItem, at: Transform2D, points: Array, fill: Color) -> void:
	var outline := at * PackedVector2Array(points)
	canvas.draw_colored_polygon(outline, fill)
	# Two points past the start, or the corner it closes on is left open.
	outline.append(outline[0])
	outline.append(outline[1])
	canvas.draw_polyline(outline, LINE, LINE_WIDTH, true)
