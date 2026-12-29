class_name DamageNumbers
extends Node2D

## How much every hit on a creature took off it, thrown up beside it in an arc.
##
## The COLOUR says what dealt it and the SIZE whether it was a crit, apart from
## each other: nothing makes a status crit today, and one that ever does is
## already drawn as a big number in its own colour.
##
## ONE node draws them all. A shotgun into a crowd puts up dozens a second, and
## a node each would be paid for in exactly the moments a frame is dearest.

const DURATION := 0.7
## Hits of one kind on one creature this close together are ONE number, so nine
## pellets read as what the blast did rather than as nine digits in a heap.
const MERGE_TIME := 0.08

const FONT_SIZE := 26
const OUTLINE := 8
const CRIT_SCALE := 1.45
const STATUS_SCALE := 0.82

## [light, shade]: two flat bands, the way everything else here is coloured.
const HIT := [Color("fff3cf"), Color("cdb48a")]
const CRIT := [Color("ffdc3a"), Color("e39a12")]
const STATUS := {
	StatTypes.DamageType.BLEED: [Color("ff5d6e"), Color("b3203f")],
	StatTypes.DamageType.POISON: [Color("b4e85a"), Color("5f9a28")],
	StatTypes.DamageType.BURN: [Color("ff9540"), Color("d2491c")],
}

class Entry:
	var target: int
	var amount: int
	var type: StatTypes.DamageType
	var crit: bool
	var at: Vector2
	var side: float
	var age: float = 0.0

## How many have been put up, for the capture state line.
var shown: int = 0

var _entries: Array[Entry] = []
var _side: float = 1.0
var _font := SystemFont.new()

func _init() -> void:
	# Over every body and shot, players included.
	z_index = 20
	_font.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Noto Sans", "sans-serif"])
	_font.font_weight = 800

## `target` is the creature's instance id and `above` how far over its centre the
## number starts. Neither is a reference: a creature is often gone by the frame
## after the hit that is being shown.
func add(at: Vector2, amount: float, type: StatTypes.DamageType, crit: bool,
		target: int, above: float) -> void:
	for i in range(_entries.size() - 1, -1, -1):
		var last := _entries[i]
		if last.age > MERGE_TIME:
			break
		if last.target == target and last.crit == crit and _colours(last) == _colours_of(type, crit):
			last.amount += roundi(amount)
			return
	_side = -_side
	var entry := Entry.new()
	entry.target = target
	entry.amount = roundi(amount)
	entry.type = type
	entry.crit = crit
	entry.side = _side
	entry.at = at + Vector2(_side * 8.0, -above)
	_entries.append(entry)
	shown += 1

func _process(delta: float) -> void:
	if _entries.is_empty():
		return
	for entry in _entries:
		entry.age += delta
	# Oldest first, and all of them live equally long.
	while not _entries.is_empty() and _entries[0].age >= DURATION:
		_entries.pop_front()
	queue_redraw()

func _draw() -> void:
	for entry in _entries:
		var t := entry.age / DURATION
		var size := _pop(entry.age) * (CRIT_SCALE if entry.crit else 1.0)
		if STATUS.has(entry.type):
			size *= STATUS_SCALE
		var arc := Vector2(entry.side * 62.0 * t, -150.0 * t + 190.0 * t * t)
		draw_set_transform(entry.at + arc, entry.side * lerpf(-0.18, 0.3, t), Vector2.ONE * size)
		var text := str(entry.amount)
		var width := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var spot := Vector2(-width * 0.5, 9.0)
		var colours := _colours(entry)
		draw_string_outline(_font, spot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, OUTLINE, BrassArt.LINE)
		draw_string(_font, spot, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, colours[1])
		draw_string(_font, spot + Vector2(0.0, -2.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, colours[0])
	draw_set_transform(Vector2.ZERO)

func _colours(entry: Entry) -> Array:
	return _colours_of(entry.type, entry.crit)

static func _colours_of(type: StatTypes.DamageType, crit: bool) -> Array:
	if STATUS.has(type):
		return STATUS[type]
	return CRIT if crit else HIT

## Bursts out past its size, settles, and shrinks away at the end.
static func _pop(age: float) -> float:
	if age < 0.07:
		return lerpf(0.4, 1.3, age / 0.07)
	if age < 0.16:
		return lerpf(1.3, 1.0, (age - 0.07) / 0.09)
	return clampf((DURATION - age) / 0.16, 0.01, 1.0)
