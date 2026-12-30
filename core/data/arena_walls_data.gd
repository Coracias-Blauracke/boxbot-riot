class_name ArenaWallsData
extends Resource

## The wall round an arena floor, as an atlas of PIECES and the rules for laying
## them along a rectangle of any size.
##
## A band runs just outside the line nobody walks past, a corner sits on each
## corner, and a few big props stand in the band and reach into the arena. The
## generator (output/floors/desert/walls/) draws the pieces and writes `layout`
## beside them, so a number here cannot drift from what is drawn. Which piece goes
## where is rolled from one seed: the same seed lays the same wall.
##
## Bands meet at exactly their stride. Each is drawn 48 units longer at both ends, so
## neighbours interlock; any other spacing would leave a hole in the wall. So a course
## that does not add up is STRETCHED along the edge, never spread out.

## How far a band reaches outwards from the line, and how much of both edges a
## corner covers. The generator refuses art of any other size.
const DEPTH := 96.0
const CORNER := 160.0

## Bare wall between two big props.
const PROP_GAP_MIN := 90.0
const PROP_GAP_MAX := 280.0

const KINDS: Array[StringName] = [
	&"band_top", &"band_bottom", &"band_side",
	&"corner_top_left", &"corner_top_right", &"corner_bottom_left", &"corner_bottom_right",
	&"prop_top", &"prop_bottom", &"prop_side",
]

## How many courses are rolled before the one closest to the length is stretched.
const COURSE_TRIES := 200

@export var atlas: Texture2D
@export var layout: JSON

class Piece extends RefCounted:
	var id: String
	var rect: Rect2
	## In pixels of its own cell: the point that goes on the line.
	var pivot: Vector2
	## World units of edge a band takes up; 0 for anything else.
	var stride: float
	var mirror: bool

## One piece where it stands. `transform` takes pixels off the pivot to the world.
class Placement extends RefCounted:
	var piece: Piece
	var transform: Transform2D
	## Drawn over the creatures. The far edge's props are not: whoever stands
	## there stands in FRONT of them.
	var in_front: bool

var _parsed: bool = false
var _pieces: Dictionary = {}   # kind -> Array[Piece]
var _units: float = 1.0
var _ground: Color = Color.BLACK
var _backdrop: Color = Color.BLACK
var _problems: PackedStringArray = PackedStringArray()

## What is wrong with the layout, for the validator. Empty when it is usable.
func layout_problems() -> PackedStringArray:
	_parse()
	return _problems

## The flat colour under the band, which the floor fades into.
func ground() -> Color:
	_parse()
	return _ground

## The flat colour of everything past the band.
func backdrop() -> Color:
	_parse()
	return _backdrop

func pieces(kind: StringName) -> Array[Piece]:
	_parse()
	var found: Array[Piece] = []
	found.assign(_pieces.get(kind, []))
	return found

## The whole wall round a rectangle of these half-extents, in drawing order.
func arrange(extents: Vector2, wall_seed: int) -> Array[Placement]:
	_parse()
	var rng := RunRandom.new(wall_seed)
	var laid: Array[Placement] = []
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var kind := "corner_%s_%s" % ["top" if corner.y < 0.0 else "bottom", "left" if corner.x < 0.0 else "right"]
		for piece in pieces(StringName(kind)):
			laid.append(_place(piece, extents * corner, false, Vector2.ONE, false))
	var edges: Array[Array] = [
		["top", Vector2(0.0, -extents.y)], ["bottom", Vector2(0.0, extents.y)],
		["side", Vector2(-extents.x, 0.0)], ["side", Vector2(extents.x, 0.0)],
	]
	for edge in edges:
		_lay_band(laid, edge[0], edge[1], extents, rng)
	for edge in edges:
		_lay_props(laid, edge[0], edge[1], extents, rng)
	return laid

func _lay_band(laid: Array[Placement], edge: String, middle: Vector2, extents: Vector2, rng: RunRandom) -> void:
	var side := edge == "side"
	var length := 2.0 * ((extents.y if side else extents.x) - CORNER)
	var course := _course(pieces(StringName("band_" + edge)), length, rng)
	var total := 0.0
	for piece in course:
		total += piece.stride
	var stretch := length / total if total > 0.0 else 1.0
	var along := Vector2.DOWN if side else Vector2.RIGHT
	var at := -length * 0.5
	for piece in course:
		var step := piece.stride * stretch
		laid.append(_place(piece, middle + along * (at + step * 0.5), _flips(piece, side, middle, rng),
			Vector2.ONE + along * (stretch - 1.0), false))
		at += step

## Bands that add up to `length`, or as near to it as they come, no two alike side
## by side. Rolled until it fits: a handful of tries on the authored arena.
func _course(options: Array[Piece], length: float, rng: RunRandom) -> Array[Piece]:
	var best: Array[Piece] = []
	if options.is_empty() or length <= 0.0:
		return best
	var shortest := options[0].stride
	for piece in options:
		shortest = minf(shortest, piece.stride)
	var best_miss := INF
	for attempt in COURSE_TRIES:
		var course: Array[Piece] = []
		var total := 0.0
		while course.is_empty() or total < length - shortest * 0.5:
			var piece := rng.pick(RunRandom.Stream.VISUALS, options) as Piece
			if options.size() > 1 and not course.is_empty() and course[-1] == piece:
				continue
			course.append(piece)
			total += piece.stride
		var miss := absf(total - length)
		if miss < best_miss:
			best = course
			best_miss = miss
		if best_miss < 0.01:
			break
	return best

func _lay_props(laid: Array[Placement], edge: String, middle: Vector2, extents: Vector2, rng: RunRandom) -> void:
	var side := edge == "side"
	var options := pieces(StringName("prop_" + edge))
	if options.is_empty():
		return
	var along := Vector2.DOWN if side else Vector2.RIGHT
	# None beside a corner, or a player backed into one is hidden from two sides.
	var end := (extents.y if side else extents.x) - CORNER
	var at := -end + rng.randf_in(RunRandom.Stream.VISUALS, 0.0, PROP_GAP_MAX - PROP_GAP_MIN)
	# Dealt like cards, so every prop is seen before one comes round again.
	var deck: Array[Piece] = []
	var last: Piece = null
	while true:
		if deck.is_empty():
			deck = options.duplicate()
		var piece := rng.pick(RunRandom.Stream.VISUALS, deck) as Piece
		if piece == last and options.size() > 1:
			continue
		deck.erase(piece)
		last = piece
		var span := (piece.rect.size.y if side else piece.rect.size.x) * _units
		if at + span > end:
			return
		laid.append(_place(piece, middle + along * (at + span * 0.5), _flips(piece, side, middle, rng),
			Vector2.ONE, edge != "top"))
		at += span + rng.randf_in(RunRandom.Stream.VISUALS, PROP_GAP_MIN, PROP_GAP_MAX)

## Side pieces are drawn for the left edge and the right one is their mirror; the
## others turn over by chance.
func _flips(piece: Piece, side: bool, middle: Vector2, rng: RunRandom) -> bool:
	if side:
		return middle.x > 0.0
	return piece.mirror and rng.chance(RunRandom.Stream.VISUALS, 0.5)

func _place(piece: Piece, at: Vector2, flip: bool, stretch: Vector2, in_front: bool) -> Placement:
	var placed := Placement.new()
	placed.piece = piece
	placed.in_front = in_front
	placed.transform = Transform2D(0.0, stretch * _units * Vector2(-1.0 if flip else 1.0, 1.0), 0.0, at)
	return placed

func _parse() -> void:
	if _parsed:
		return
	_parsed = true
	if atlas == null:
		_problems.append("no atlas")
	if layout == null or typeof(layout.data) != TYPE_DICTIONARY:
		_problems.append("no layout")
		return
	var root: Dictionary = layout.data
	if int(root.get("version", 0)) != 1:
		_problems.append("layout version %s, expected 1" % root.get("version"))
	var pixels := float(root.get("pixels_per_unit", 0.0))
	if pixels <= 0.0:
		_problems.append("pixels_per_unit is not positive")
		return
	_units = 1.0 / pixels
	for key: String in ["ground", "backdrop"]:
		if not Color.html_is_valid(str(root.get(key, ""))):
			_problems.append("%s is not a colour" % key)
			return
	_ground = Color.html(root["ground"])
	_backdrop = Color.html(root["backdrop"])
	for entry: Dictionary in root.get("pieces", []):
		_read(entry)
	for kind in KINDS:
		if not _pieces.has(kind):
			_problems.append("no %s piece" % kind)

func _read(entry: Dictionary) -> void:
	var piece := Piece.new()
	piece.id = str(entry.get("id", ""))
	var rect: Array = entry.get("rect", [])
	var pivot: Array = entry.get("pivot", [])
	var kind := StringName(str(entry.get("kind", "")))
	if rect.size() != 4 or pivot.size() != 2 or not KINDS.has(kind):
		_problems.append("piece '%s' has no rect, no pivot or an unknown kind" % piece.id)
		return
	piece.rect = Rect2(rect[0], rect[1], rect[2], rect[3])
	piece.pivot = Vector2(pivot[0], pivot[1])
	piece.stride = float(entry.get("stride", 0.0)) * _units
	piece.mirror = bool(entry.get("mirror", false))
	if atlas != null and not Rect2(Vector2.ZERO, atlas.get_size()).encloses(piece.rect):
		_problems.append("piece '%s' lies outside the atlas" % piece.id)
	# Laying a band of no length would never reach the end of its edge.
	if String(kind).begins_with("band_") and piece.stride <= 0.0:
		_problems.append("band '%s' has no stride" % piece.id)
		return
	if not _pieces.has(kind):
		_pieces[kind] = []
	(_pieces[kind] as Array).append(piece)
