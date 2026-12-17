class_name LayeredFlipbookData
extends FlipbookData

## A creature drawn as a BODY and a HEAD, two sheets on one walk clock, and a
## third sheet the head swaps to while it attacks - so the legs keep walking
## through an attack instead of the whole picture stopping for a clip
## (Armament.clip), and the attack is drawn once rather than once per walk
## frame.
##
## `sheet` is the body's walk and `frames` its length; `head` holds the same
## number of frames and shows the same index. `head_attack` is a timed sheet,
## its first `release_frame` frames stretched over the charge of the shot the
## head fires (ProjectileData.charge_time) and the rest played at
## `frames_per_second` after it lets go.
##
## Where everything sits comes from `layout`, the JSON the species' generator
## writes beside the sheets (output/enemies/<species>/layers.cjs), in PIXELS of
## the sheets, right and down, for the creature facing the way its art does:
##
## - `actor`: the point that sits on the collider's centre.
## - `units_per_pixel`: world units per sheet pixel.
## - `body_origin`, `idle_origin`: the top-left corner of each walk cell.
## - `attack_mount_by_walk_frame`: per walk frame, where the attack cell's
##   top-left goes and how far it turns (x, y, angle in radians), so the
##   attacking head rides the walking neck.
## - `idle_orb`, `attack_orb`: per frame, the point between the horns where
##   the shot grows - already placed for an idle frame, in attack-cell pixels
##   for an attack frame.
## - `shadow`: the ground shadow's centre and radii.
##
## The generator owns these numbers and writes them with the art, so they
## cannot drift from what is drawn. They are read once and cached here - derived
## and immutable, so the global .tres cache is the right place for them.

@export var head: Texture2D
@export var head_attack: Texture2D
@export var layout: JSON

var _parsed: bool = false
var _scale: float = 1.0
var _actor: Vector2 = Vector2.ZERO
var _body_origin: Vector2 = Vector2.ZERO
var _head_origin: Vector2 = Vector2.ZERO
var _body_cell: Vector2 = Vector2.ONE
var _head_cell: Vector2 = Vector2.ONE
var _attack_cell: Vector2 = Vector2.ONE
var _attack_frames: int = 0
var _release_frame: int = 0
var _mounts: Array[Transform2D] = []
var _head_anchors: PackedVector2Array = PackedVector2Array()
var _attack_anchors: PackedVector2Array = PackedVector2Array()
var _shadow_centre: Vector2 = Vector2.ZERO
var _shadow_radii: Vector2 = Vector2.ZERO
var _problems: PackedStringArray = PackedStringArray()

## What is wrong with the layout, for the validator. Empty when it is usable.
func layout_problems() -> PackedStringArray:
	_parse()
	return _problems

## How many frames the attack sheet holds.
func attack_frames() -> int:
	_parse()
	return _attack_frames

## The attack frame on which the shot leaves the horns.
func release_frame() -> int:
	_parse()
	return _release_frame

## The head's attack frame `seconds` into an attack whose shot charges for
## `charge` seconds - both in clip seconds, at attack speed 1. The frames
## before the release are STRETCHED over the charge, so the horns let go on the
## frame the orb does whatever charge_time is authored; the rest play at
## frames_per_second. -1 once the sheet has run out, or before it starts.
func attack_frame(seconds: float, charge: float) -> int:
	_parse()
	if seconds < 0.0 or _attack_frames <= 0:
		return -1
	var frame: int
	if seconds < charge:
		frame = int(floor(seconds / charge * float(_release_frame)))
	else:
		frame = _release_frame + int(floor((seconds - charge) * frames_per_second))
	return frame if frame < _attack_frames else -1

## How long an attack lasts drawn, in clip seconds, for a charge of `charge`.
func attack_length(charge: float) -> float:
	_parse()
	return maxf(0.0, charge) + float(_attack_frames - _release_frame) / maxf(0.001, frames_per_second)

## Sheet pixels to world units relative to the collider's centre, for the
## creature facing the way its art does. Mirror the x to turn it round.
func to_body() -> Transform2D:
	_parse()
	return Transform2D(0.0, Vector2(_scale, _scale), 0.0, -_actor * _scale)

## Where the body's walk cell sits, in sheet pixels.
func body_rect() -> Rect2:
	_parse()
	return Rect2(_body_origin, _body_cell)

## Where the idle head's cell sits, in sheet pixels.
func head_rect() -> Rect2:
	_parse()
	return Rect2(_head_origin, _head_cell)

## The size of one attack cell, in sheet pixels. Placed by attack_mount().
func attack_cell() -> Vector2:
	_parse()
	return _attack_cell

## Sheet pixels of the attack cell to sheet pixels of the creature, for walk
## frame `walk`: the attacking head rides the neck where that frame put it.
func attack_mount(walk: int) -> Transform2D:
	_parse()
	if _mounts.is_empty():
		return Transform2D.IDENTITY
	return _mounts[posmod(walk, _mounts.size())]

## Where the shot grows, in world units off the collider's centre, facing the
## way the art does: on the idle head at walk frame `walk`, or on the attacking
## head when `attack` is an attack frame.
func anchor(walk: int, attack: int = -1) -> Vector2:
	_parse()
	var point := Vector2.ZERO
	if attack >= 0 and attack < _attack_anchors.size():
		point = attack_mount(walk) * _attack_anchors[attack]
	elif not _head_anchors.is_empty():
		point = _head_anchors[posmod(walk, _head_anchors.size())]
	else:
		return Vector2.ZERO
	return to_body() * point

## The ground shadow, in world units off the collider's centre, facing the way
## the art does: its centre and its radii.
func shadow_centre() -> Vector2:
	_parse()
	return to_body() * _shadow_centre

func shadow_radii() -> Vector2:
	_parse()
	return _shadow_radii * _scale

## The whole standing picture - body and idle head - in world units.
func picture() -> Rect2:
	var cells := body_rect().merge(head_rect())
	var placed := to_body()
	return Rect2(placed * cells.position, cells.size * _scale)

func frame_size() -> Vector2:
	return picture().size

func _parse() -> void:
	if _parsed:
		return
	_parsed = true
	if layout == null or typeof(layout.data) != TYPE_DICTIONARY:
		_problems.append("no layout")
		return
	var root: Dictionary = layout.data
	_scale = _number(root, "units_per_pixel", 1.0)
	_actor = _point(root, "actor")
	_body_origin = _point(root, "body_origin")
	_head_origin = _point(root, "idle_origin")
	_release_frame = int(_number(root, "release_frame", 0.0))
	var shadow: Dictionary = root.get("shadow", {})
	_shadow_centre = _point(root, "shadow")
	_shadow_radii = Vector2(float(shadow.get("rx", 0.0)), float(shadow.get("ry", 0.0)))

	var sheets: Dictionary = root.get("sheets", {})
	_body_cell = _cell(sheets, "body_walk", sheet, frames)
	_head_cell = _cell(sheets, "head_idle", head, frames)
	var attack: Dictionary = sheets.get("head_attack", {})
	_attack_frames = int(attack.get("frames", 0))
	_attack_cell = _cell(sheets, "head_attack", head_attack, _attack_frames)

	for mount: Dictionary in root.get("attack_mount_by_walk_frame", []):
		_mounts.append(Transform2D(float(mount.get("angle", 0.0)),
			Vector2(float(mount.get("x", 0.0)), float(mount.get("y", 0.0)))))
	for point: Dictionary in root.get("idle_orb", []):
		_head_anchors.append(Vector2(float(point.get("x", 0.0)), float(point.get("y", 0.0))))
	for point: Dictionary in root.get("attack_orb", []):
		_attack_anchors.append(Vector2(float(point.get("x", 0.0)), float(point.get("y", 0.0))))

	if bool(root.get("faces_left", art_faces_left)) != art_faces_left:
		_problems.append("faces_left disagrees with art_faces_left")
	if not is_equal_approx(_number(root, "attack_fps", frames_per_second), frames_per_second):
		_problems.append("attack_fps disagrees with frames_per_second")
	if _scale <= 0.0:
		_problems.append("units_per_pixel is not positive")
	if _mounts.size() != frames or _head_anchors.size() != frames:
		_problems.append("needs a mount and an idle orb point for each of the %d walk frames" % frames)
	if _attack_anchors.size() != _attack_frames:
		_problems.append("needs an orb point for each of the %d attack frames" % _attack_frames)
	if _release_frame <= 0 or _release_frame >= _attack_frames:
		_problems.append("release_frame %d is not inside the %d attack frames" % [_release_frame, _attack_frames])
	if _shadow_radii.x <= 0.0 or _shadow_radii.y <= 0.0:
		_problems.append("no shadow")

## A cell's size from the layout, checked against the texture it describes:
## a sheet re-exported at another size would otherwise be cut in the wrong place.
func _cell(sheets: Dictionary, key: String, texture: Texture2D, count: int) -> Vector2:
	var entry: Dictionary = sheets.get(key, {})
	var size := Vector2(float(entry.get("width", 0.0)), float(entry.get("height", 0.0)))
	if size.x <= 0.0 or size.y <= 0.0:
		_problems.append("%s has no cell size" % key)
		return Vector2.ONE
	if int(entry.get("frames", 0)) != count:
		_problems.append("%s holds %d frames, expected %d" % [key, int(entry.get("frames", 0)), count])
	if texture == null:
		_problems.append("%s has no texture" % key)
	elif texture.get_width() != int(size.x) * count or texture.get_height() != int(size.y):
		_problems.append("%s is %dx%d, the layout says %d cells of %dx%d"
			% [key, texture.get_width(), texture.get_height(), count, size.x, size.y])
	return size

func _number(root: Dictionary, key: String, fallback: float) -> float:
	return float(root.get(key, fallback))

func _point(root: Dictionary, key: String) -> Vector2:
	var entry: Dictionary = root.get(key, {})
	return Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0)))
