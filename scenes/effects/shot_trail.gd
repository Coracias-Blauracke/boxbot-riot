class_name ShotTrail
extends Node2D

## What a TRACER leaves in the air behind it: a thin brass streak, with two loose
## strokes beside it while it flies.
##
## A node of its own rather than part of the Projectile, because it OUTLIVES the
## shot: a round crosses the screen in four or five frames, and what the eye
## catches is the tail running up to where it ended. It follows the way actually
## flown, so a ricochet bends it.

## Half the widths of the dark edge, the brass and the bright line down the middle,
## for a shot of size 1. A bigger shot gets no wider a tail - the user's call:
## thick ones were previewed and withdrawn.
const EDGE_WIDTH := 3.9
const FILL_WIDTH := 2.6
const LINE_WIDTH := 1.5
const EDGE := Color("262123", 0.68)
const FILL := Color("dca552")
const BRIGHT := Color("ffe9b0")
const STROKES := [
	[Vector2(-40, -5), Vector2(-17, -5.7), Vector2(-22, -4.2)],
	[Vector2(-51, 5), Vector2(-21, 4), Vector2(-24, 5.5)],
]
const STROKE := Color("ffdea4", 0.8)
## How finely the tail is cut, in world units.
const STEP := 24.0

var _size: float
var _width: float
var _length: float
var _speed: float
## Where it has been, oldest first.
var _path: PackedVector2Array = []
## How far the tail has run on since the shot stopped, or -1 while it flies.
var _caught_up: float = -1.0

func setup(from: Vector2, size: float, length: float, speed: float) -> void:
	z_index = 4
	_size = size
	_width = minf(1.0, size)
	_length = length
	_speed = speed
	_path = [from, from]

func reach(to: Vector2) -> void:
	# A shot spent in a physics callback still takes its step that frame.
	if _caught_up >= 0.0:
		return
	_path.append(to)
	queue_redraw()

## The shot is spent at `at`, which for a fast one is a little behind its nose.
func finish(at: Vector2) -> void:
	if _caught_up >= 0.0:
		return
	_caught_up = 0.0
	queue_redraw()
	# A hit is reported a step or two after the nose went through it, so the tail
	# is cut back until the hit lies on it - and put on the line it flew, because
	# the arena wall stops a shot a little to one side of that.
	while _path.size() > 1:
		var last := _path.size() - 1
		var way := _path[last] - _path[last - 1]
		var share := way.dot(at - _path[last - 1]) / maxf(way.length_squared(), 0.001)
		if share > 0.0:
			_path[last] = _path[last - 1] + way * minf(share, 1.0)
			return
		_path.remove_at(last)

func _physics_process(delta: float) -> void:
	if _caught_up < 0.0:
		return
	_caught_up += _speed * delta
	if _caught_up >= _length:
		queue_free()
	queue_redraw()

func _draw() -> void:
	# Points back along the way it came, how far along the tail each one is - 0 at
	# the shot, 1 at the end - and which way is sideways there.
	var points := PackedVector2Array()
	var along := PackedFloat32Array()
	var aside := PackedVector2Array()
	var gone := maxf(0.0, _caught_up)
	for i in range(_path.size() - 1, 0, -1):
		var way := _path[i - 1] - _path[i]
		var distance := way.length()
		if distance < 0.01:
			continue
		var side := way.orthogonal() / distance
		var pieces := ceili(distance / STEP)
		for piece in pieces + 1:
			var share := minf(float(piece) / float(pieces), (_length - gone) / distance)
			points.append(_path[i] + way * share)
			along.append((gone + distance * share) / _length)
			aside.append(side)
			if share < float(piece) / float(pieces):
				break
		gone += distance
		if gone >= _length:
			break
	if points.size() < 2:
		return
	_ribbon(points, aside, along, EDGE_WIDTH * _width, 1.0, EDGE)
	_ribbon(points, aside, along, FILL_WIDTH * _width, 0.92, FILL)
	_ribbon(points, aside, along, LINE_WIDTH * _width, 0.8, BRIGHT)
	if _caught_up < 0.0:
		var at := Transform2D(aside[0].angle() - PI / 2.0, Vector2.ONE * _size, 0.0, points[0])
		for stroke: Array in STROKES:
			BrassArt.draw_shape(self, at, stroke, STROKE)

## A strip as wide as `half` at the shot and nothing at `ends` of the tail.
func _ribbon(
	points: PackedVector2Array, aside: PackedVector2Array, along: PackedFloat32Array,
	half: float, ends: float, colour: Color
) -> void:
	var corners := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in points.size():
		var wide := aside[i] * half * maxf(0.0, 1.0 - along[i] / ends)
		corners.append(points[i] - wide)
		corners.append(points[i] + wide)
		if i > 0:
			var k := i * 2
			indices.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, corners, PackedColorArray([colour]))
