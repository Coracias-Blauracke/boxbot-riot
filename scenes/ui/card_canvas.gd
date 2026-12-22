class_name CardCanvas
extends Control

## What every screen made of cards draws with: one palette, one font, boxes,
## and lines of text with stat icons in them that shrink until they fit.
##
## The shop and the lobby both extend it, so a stat line looks the same where a
## player picks a chassis and where they buy for it.

const TIER_COLORS: Array[Color] = [
	Color("9aa3ad"), Color("4f9fe0"), Color("a566e8"), Color("ef5b5b"), Color("f7b733"),
]
const BACKGROUND := Color("15171c")
const SURFACE := Color("23262e")
const SUNKEN := Color("1a1c22")
const EDGE := Color("3a3f4a")
const PLAIN := Color("eef0f3")
const DIM := Color("98a0ab")
const PROSE := Color("cfd6df")
const GOOD := Color("7ed67a")
const BAD := Color("f07a6e")
const CAN_PAY := Color("3a6b3f")
const CANNOT_PAY := Color("4a2f31")

## Text on a card shrinks this far before it is allowed to run out of the card.
const SMALLEST_TEXT_SHARE := 0.62

## Supplies the name, the format and the icon of a stat.
var stat_sheet: StatSheet

## What money looks like, or null for the drawn one.
var currency_icon: Texture2D

static var _shared_font: Font = null
var _font: Font

func _init() -> void:
	if _shared_font == null:
		# Names, not a file: nothing to license or ship, and a machine with none
		# of them falls back to the engine's own font.
		var system := SystemFont.new()
		system.font_names = PackedStringArray(["Bahnschrift", "Segoe UI", "Noto Sans", "sans-serif"])
		system.font_weight = 600
		_shared_font = system
	_font = _shared_font
	# A robot on a tile is a fifth of its texture's size, and jagged without them.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

static func tier_color(entry: ShopEntryData) -> Color:
	if entry is CharacterData:
		return PLAIN
	return TIER_COLORS[clampi(entry.tier - 1, 0, TIER_COLORS.size() - 1)]

func _tone_color(tone: EntryLines.Tone) -> Color:
	match tone:
		EntryLines.Tone.DIM: return DIM
		EntryLines.Tone.GOOD: return GOOD
		EntryLines.Tone.BAD: return BAD
		_: return PLAIN

## The largest text, from TEXT down, at which LINES fit in HEIGHT. A card never
## scrolls: a long one is set smaller, so it can still be read at one glance.
func _fitting_size(lines: Array[EntryLines.Line], width: float, height: float, text: int) -> int:
	var smallest := maxi(9, int(float(text) * SMALLEST_TEXT_SHARE))
	var chosen := text
	while chosen > smallest and _flow(Vector2.ZERO, lines, width, chosen, false) > height:
		chosen -= 1
	return chosen

func _draw_fitted(area: Rect2, lines: Array[EntryLines.Line], text: int) -> void:
	_flow(area.position, lines, area.size.x, _fitting_size(lines, area.size.x, area.size.y, text), true)

## Lays LINES out from AT, and draws them unless this is only a measurement.
## Returns the height. One function for both, so they cannot disagree.
func _flow(at: Vector2, lines: Array[EntryLines.Line], width: float, text: int, drawn: bool) -> float:
	var pitch := float(text) * 1.6
	var y := at.y
	for line in lines:
		if not line.prose.is_empty():
			var height := _font.get_multiline_string_size(
				line.prose, HORIZONTAL_ALIGNMENT_LEFT, width, text
			).y
			if drawn:
				draw_multiline_string(
					_font, Vector2(at.x, y + _font.get_ascent(text)), line.prose,
					HORIZONTAL_ALIGNMENT_LEFT, width, text, -1, PROSE
				)
			y += height + float(text) * 0.4
			continue

		var x := at.x
		for part in line.parts:
			var needed := _part_width(part, text)
			if x > at.x and x + needed > at.x + width:
				x = at.x
				y += pitch
			if drawn:
				_draw_part(Vector2(x, y), part, text)
			x += needed + float(text) * 0.4
		y += pitch
	return y - at.y

func _part_width(part: EntryLines.Part, text: int) -> float:
	var width := _width(part.text, text)
	if part.stat >= 0:
		width += float(text) * 1.6
	return width + (float(text) * 0.5 if part.chip else 0.0)

func _draw_part(at: Vector2, part: EntryLines.Part, text: int) -> void:
	var baseline := at.y + float(text) * 1.12
	var middle := at.y + float(text) * 0.76
	var color := _tone_color(part.tone)
	if part.stat < 0:
		_text(Vector2(at.x, baseline), part.text, text, color)
	elif part.chip:
		# The number first and the icon after it: "50% of this".
		_box(Rect2(at.x, at.y, _part_width(part, text), float(text) * 1.5), SUNKEN, Color.TRANSPARENT, 0, 6)
		var used := _text(Vector2(at.x + float(text) * 0.35, baseline), part.text, text, color)
		_stat_icon(part.stat, Vector2(at.x + used + float(text) * 1.15, middle), float(text) * 0.55)
	else:
		_stat_icon(part.stat, Vector2(at.x + float(text) * 0.6, middle), float(text) * 0.58)
		_text(Vector2(at.x + float(text) * 1.6, baseline), part.text, text, color)

func _stat_icon(stat: int, at: Vector2, half: float) -> void:
	var texture: Texture2D = null
	if stat == StatIcons.CURRENCY:
		texture = currency_icon
	elif stat_sheet != null:
		var meta := stat_sheet.metadata_for(stat as StatTypes.Stat)
		texture = meta.icon if meta != null else null
	StatIcons.draw(self, stat, at, half, texture)

## Draws one line and returns how wide it is.
func _text(
	at: Vector2, content: String, text: int, color: Color,
	width: float = -1.0, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> float:
	draw_string(_font, at, content, alignment, width, text, color)
	return _width(content, text)

func _width(content: String, text: int) -> float:
	return _font.get_string_size(content, HORIZONTAL_ALIGNMENT_LEFT, -1, text).x

func _box(rect: Rect2, fill: Color, border: Color, border_width: int, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width if border.a > 0.0 else 0)
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)
