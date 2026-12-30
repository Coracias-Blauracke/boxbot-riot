class_name CrowdSolver
extends RefCounted

## Who in a crowd is close enough to matter, and how hard each is parted from
## them.
##
## Every enemy used to ask a physics area for its neighbours, and three quarters
## of what came back was too far apart to do anything. In a pile of 300 that
## took the game to 5 frames a second. Here the floor is cut into cells once a
## frame and a body is only ever shown the ones it could reach.
##
## BODIES ARE STILL PARTED ONE AFTER ANOTHER, each from where the others stand
## by then (`place`). Working everybody out at once from one snapshot is faster
## still and was tried: a whole pile then steps aside together, overshoots and
## comes back - the same spacing, but moving half as fast again, which is a
## crowd that shakes.
##
## Plain numbers in, plain numbers out. A body is its index in `gather`.

const CELL := 64.0
## How far two bodies may close in on each other within the frame the
## neighbours were gathered for.
const MARGIN := 24.0

var _positions := PackedVector2Array()
var _radii := PackedFloat32Array()
var _reaches := PackedFloat32Array()
var _shoves := PackedByteArray()
var _near: Array[PackedInt32Array] = []

## The push away from everybody within the parted body's own reach, fading to
## nothing at its edge. Steering: a direction with a weight, not a speed.
var separation := Vector2.ZERO
## Straight apart from every body it overlaps, as long as the overlap is deep.
var overlap := Vector2.ZERO

## `reaches` is how far each body's separation goes; 0 opts out of steering.
## `shoves` says who takes part in the overlap push, in both directions.
func gather(positions: PackedVector2Array, radii: PackedFloat32Array,
		reaches: PackedFloat32Array, shoves: PackedByteArray) -> void:
	_positions = positions
	_radii = radii
	_reaches = reaches
	_shoves = shoves
	_near.clear()

	# From the shortest span to the longest, each looking only among those
	# already laid down: a pair is met once, by whichever reaches further, and
	# one huge body does not widen everybody's search.
	var by_span: Dictionary = {}
	for i in positions.size():
		_near.append(PackedInt32Array())
		var span := maxf(reaches[i], radii[i] * 2.0) + MARGIN
		if not by_span.has(span):
			by_span[span] = []
		by_span[span].append(i)
	var spans := by_span.keys()
	spans.sort()

	var cells: Dictionary = {}
	for span: float in spans:
		var span_squared := span * span
		for i: int in by_span[span]:
			var here := positions[i]
			var from := Vector2i(((here - Vector2(span, span)) / CELL).floor())
			var to := Vector2i(((here + Vector2(span, span)) / CELL).floor())
			for x in range(from.x, to.x + 1):
				for y in range(from.y, to.y + 1):
					var cell := Vector2i(x, y)
					if not cells.has(cell):
						continue
					for j: int in cells[cell]:
						if here.distance_squared_to(positions[j]) < span_squared:
							_near[i].append(j)
							_near[j].append(i)
			var own := Vector2i((here / CELL).floor())
			if not cells.has(own):
				cells[own] = []
			cells[own].append(i)

## A body has moved. Those parted after it answer to where it is now.
func place(body: int, at: Vector2) -> void:
	_positions[body] = at

## Fills `separation` and `overlap` for one body.
func part(body: int) -> void:
	separation = Vector2.ZERO
	overlap = Vector2.ZERO
	var here := _positions[body]
	var radius := _radii[body]
	var reach := _reaches[body]
	var shoves := _shoves[body] != 0
	for other in _near[body]:
		var offset := here - _positions[other]
		var distance := offset.length()
		var contact := radius + _radii[other]
		if distance >= reach and distance >= contact:
			continue
		# Exactly coincident bodies have no direction between them and would stay
		# welded together, so the pair is given one, opposite for the two.
		var away := offset / distance if distance > 0.001 \
			else (Vector2.RIGHT if body < other else Vector2.LEFT)
		if distance < reach:
			separation += away * (1.0 - distance / reach)
		if shoves and distance < contact and _shoves[other] != 0:
			overlap += away * (contact - distance)
