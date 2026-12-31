class_name JoinView
extends CardCanvas

## The lobby screen: who is playing, and what they are playing.
##
## TWO regions, and the split is the whole design. Along the top sit the four
## player slots - one per seat, showing the chassis that seat is looking at
## standing on its own stage, with what it trades written under it. Below them
## is ONE shared grid of every character, carrying one cursor per joined player
## in that player's own colour.
##
## Shared rather than four private lists, because the interesting thing on a
## couch is seeing what everybody else is hovering. It is also the opposite of
## the shop, deliberately: there each player is spending their own money and
## gets their own panel, here everyone is choosing from the same rack.
##
## Godot's focus system cannot be used, for the same reason the shop cannot use
## it: focus is ONE per viewport and there are four cursors. Every cursor is a
## number in PlayerRoster and this class only draws them.

const MARGIN := 40.0

const SLOT_TOP := 84.0
const SLOT_HEIGHT := 460.0
const SLOT_GAP := 20.0
const STAGE_HEIGHT := 156.0
const SLOT_PAD := 16.0
const SLOT_TEXT := 18
const SLOT_FOOT := 40.0

const GRID_TOP := SLOT_TOP + SLOT_HEIGHT + 24.0
const FOOTER_HEIGHT := 60.0

const TILE_GAP := 9.0
const TILE_MAX_WIDTH := 180.0
## Height as a share of width. Fixed, so a tile keeps its shape whatever M and N
## the rack is authored at - a grid that changes proportions with its column
## count needs its portrait art authored twice.
const TILE_ASPECT := 1.0

## The rack, M x N. Authored on the lobby rather than fixed here, because how
## many characters fit on a screen is a layout decision and the roster is meant
## to grow to Brotato size and beyond.
##
## `columns` decides where "right" wraps and `visible_rows` decides when the
## rack starts scrolling. Neither reaches PlayerRoster, which stays a flat list
## - GridCursor turns the two into an index.
var columns: int = 4
var visible_rows: int = 2

## First row on screen. ONE number for the whole rack rather than one per
## player: the grid is shared, and four viewports would be four grids, which
## takes away the only reason it is shared at all - seeing what the others are
## looking at.
var grid_top: int = 0

var roster: PlayerRoster

## Which pads are plugged in, so an empty slot can say what to press. Refreshed
## by the lobby rather than polled here.
var pads_connected: int = 0

func _draw() -> void:
	if roster == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND)
	_text(Vector2(0.0, 56.0), "Who is playing", 36, PLAIN, size.x, HORIZONTAL_ALIGNMENT_CENTER)
	for index in PlayerRoster.MAX_PLAYERS:
		_draw_slot(slot_rect(index), index)
	_draw_grid()
	_draw_footer()

# --- the seats --------------------------------------------------------------

func slot_rect(index: int) -> Rect2:
	var total := float(PlayerRoster.MAX_PLAYERS)
	var width := (size.x - MARGIN * 2.0 - SLOT_GAP * (total - 1.0)) / total
	return Rect2(MARGIN + float(index) * (width + SLOT_GAP), SLOT_TOP, width, SLOT_HEIGHT)

## Where a seat writes what its chassis trades.
static func text_area(rect: Rect2) -> Rect2:
	var top := STAGE_HEIGHT + 56.0
	return Rect2(
		rect.position + Vector2(SLOT_PAD, top),
		Vector2(rect.size.x - SLOT_PAD * 2.0, rect.size.y - top - SLOT_FOOT - SLOT_PAD * 1.5)
	)

func trade_lines(character: CharacterData) -> Array[EntryLines.Line]:
	return EntryLines.build_trades(character, roster.catalogue.baseline_or_first(), stat_sheet)

func _draw_slot(rect: Rect2, index: int) -> void:
	if index >= roster.count():
		_draw_empty_slot(rect)
		return

	# The same table the disc on the floor and the HUD corner use, so the colour
	# somebody joins as is the colour they play as - and the colour their cursor
	# is down in the grid.
	var accent := PlayerPalette.color_for(index)
	var confirmed := roster.is_confirmed(index)
	var device: int = roster.devices[index]
	var character := roster.character_at(index)

	_box(rect, SURFACE, accent, 3, 14)
	var stage := Rect2(rect.position + Vector2(8.0, 8.0), Vector2(rect.size.x - 16.0, STAGE_HEIGHT))
	_box(stage, SUNKEN.lerp(accent, 0.1), Color.TRANSPARENT, 0, 9)
	_draw_tag(Rect2(stage.position + Vector2(10.0, 10.0), Vector2(46.0, 30.0)), index, true, 19)
	_text(stage.position + Vector2(66.0, 32.0), _device_name(device), 15, DIM)

	if character == null:
		# No catalogue: the run will use whatever it authored, and saying so
		# beats an empty panel that reads as a missing character.
		_text(
			Vector2(rect.position.x, rect.position.y + STAGE_HEIGHT + 44.0), "Default character",
			22, DIM, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER
		)
		return

	_draw_chassis(stage.grow_individual(0.0, -14.0, 0.0, -16.0), character, Color(accent, 0.55))
	_draw_starting_weapon(stage, character)
	_text(
		rect.position + Vector2(SLOT_PAD, STAGE_HEIGHT + 42.0), tr(character.display_key),
		25, PLAIN, rect.size.x - SLOT_PAD * 2.0
	)
	_draw_fitted(text_area(rect), trade_lines(character), SLOT_TEXT)
	_draw_slot_foot(rect, device, confirmed)

## Whether this seat is still choosing, and what its own device does about it.
func _draw_slot_foot(rect: Rect2, device: int, confirmed: bool) -> void:
	var foot := Rect2(
		rect.position.x + 8.0, rect.end.y - SLOT_FOOT - 8.0, rect.size.x - 16.0, SLOT_FOOT
	)
	_box(foot, CAN_PAY if confirmed else SUNKEN, Color.TRANSPARENT, 0, 9)
	var baseline := foot.get_center().y + 6.0
	if confirmed:
		_text(Vector2(foot.position.x + 12.0, baseline), "Ready", 18, PLAIN)
	else:
		_hint(Vector2(foot.position.x + 12.0, baseline), _confirm_label(device), "choose")

	var label := "change" if confirmed else "leave"
	var key := _cancel_label(device)
	_hint(Vector2(foot.end.x - 12.0 - _hint_width(key, label), baseline), key, label)

func _hint_width(key: String, label: String) -> float:
	return _width(key, 14) + 14.0 + 7.0 + _width(label, 15)

## A key drawn as a key, and what it does.
func _hint(at: Vector2, key: String, label: String) -> void:
	var cap := Rect2(at.x, at.y - 17.0, _width(key, 14) + 14.0, 23.0)
	_box(cap, EDGE, Color.TRANSPARENT, 0, 5)
	_text(Vector2(cap.position.x + 7.0, at.y - 0.5), key, 14, PLAIN)
	_text(Vector2(cap.end.x + 7.0, at.y), label, 15, DIM)

func _draw_empty_slot(rect: Rect2) -> void:
	_box(rect, SUNKEN, SURFACE, 2, 14)
	# An empty slot names what is actually available to press. With no pad
	# plugged in, "A to join" is an instruction nobody can follow.
	var prompt := "Press SPACE or A" if pads_connected > 0 else "Press SPACE"
	if roster.has(PlayerRoster.KEYBOARD_DEVICE):
		# Only one player on the keyboard, so once it is taken the only way to
		# fill another slot is a pad. Saying what to DO beats reporting that
		# nothing is available.
		prompt = "Press A" if pads_connected > 0 else "Connect a pad"

	var middle := rect.get_center().y
	_text(Vector2(rect.position.x, middle), prompt, 24, DIM, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_text(
		Vector2(rect.position.x, middle + 30.0), "to join", 17, DIM.darkened(0.3),
		rect.size.x, HORIZONTAL_ALIGNMENT_CENTER
	)

## What it starts holding, on the right of the stage.
func _draw_starting_weapon(stage: Rect2, character: CharacterData) -> void:
	if character.starting_weapons.is_empty() or character.starting_weapons[0] == null:
		return
	var weapon := character.starting_weapons[0]
	var width := 136.0
	var tile := Rect2(stage.end.x - width * 0.5 - 30.0, stage.end.y - 88.0, 56.0, 56.0)
	var tint := tier_color(weapon)
	_box(tile, tint.darkened(0.7), tint, 2, 8)
	if weapon.icon != null:
		StatIcons.draw(self, StatIcons.CURRENCY, tile.get_center(), tile.size.x * 0.5 - 6.0, weapon.icon)
	else:
		_stat_icon(StatIcons.kind_for(weapon), tile.get_center(), 17.0)
	_text(
		Vector2(tile.get_center().x - width * 0.5, tile.end.y + 19.0), tr(weapon.display_key),
		14, DIM, width, HORIZONTAL_ALIGNMENT_CENTER
	)

## The chassis as it stands before it has bought anything. Its own `icon` wins
## when it has one.
func _draw_chassis(area: Rect2, character: CharacterData, disc: Color = Color.TRANSPARENT) -> void:
	if character.icon != null:
		StatIcons.draw(self, StatIcons.CURRENCY, area.get_center(), minf(area.size.x, area.size.y) * 0.5, character.icon)
	elif character.appearance != null and character.appearance.body != null:
		RobotFigure.stand(self, character.appearance, area, character.drawn_radius() if disc.a > 0.0 else 0.0, disc)
	else:
		_stat_icon(StatTypes.Stat.ENGINEERING, area.get_center(), area.size.y * 0.3)

# --- the rack ---------------------------------------------------------------

## The tile size M and N imply, fitted to the space the rack actually has.
##
## Derived rather than authored, because M and N are the numbers somebody wants
## to change: at sixteen columns the tiles have to be smaller or the row runs
## off the screen, and asking an author to keep a width in step with a column
## count is asking them to get it wrong.
func tile_size(area: Vector2) -> Vector2:
	var wide := maxi(1, columns)
	var high := maxi(1, visible_rows)

	var by_width := (area.x - float(wide - 1) * TILE_GAP) / float(wide)
	var by_height := (area.y - float(high - 1) * TILE_GAP) / float(high) / TILE_ASPECT
	var width := minf(TILE_MAX_WIDTH, minf(by_width, by_height))
	return Vector2(width, width * TILE_ASPECT)

func _draw_grid() -> void:
	if roster.catalogue == null or roster.catalogue.is_empty():
		return

	var total := roster.catalogue.count()
	var area := Rect2(
		MARGIN, GRID_TOP, size.x - MARGIN * 2.0, maxf(80.0, size.y - FOOTER_HEIGHT - GRID_TOP)
	)
	var tile := tile_size(area.size)
	var wide := mini(maxi(1, columns), total)

	var row_width := float(wide) * tile.x + float(wide - 1) * TILE_GAP
	var left := (size.x - row_width) * 0.5
	var rows := GridCursor.row_count(total, columns)
	var first := clampi(grid_top, 0, maxi(0, rows - visible_rows))

	for row in range(first, mini(first + visible_rows, rows)):
		for column in maxi(1, columns):
			var entry := row * maxi(1, columns) + column
			if entry >= total:
				break
			_draw_tile(Rect2(
				Vector2(
					left + float(column) * (tile.x + TILE_GAP),
					area.position.y + float(row - first) * (tile.y + TILE_GAP)
				),
				tile
			), entry)

	_draw_grid_scrollbar(
		Vector2(left + row_width + 14.0, area.position.y), tile, rows, first
	)

## Drawn only when there is somewhere to scroll to. A track whose thumb fills it
## is a control that lies about being a control.
##
## Placed against the TILES rather than against the screen edge: the rack is
## centred and is usually narrower than the space it is given, so an edge-hugging
## bar reads as belonging to the window instead of to the thing it scrolls.
func _draw_grid_scrollbar(at: Vector2, tile: Vector2, rows: int, first: int) -> void:
	if rows <= visible_rows:
		return

	var height := float(visible_rows) * tile.y + float(visible_rows - 1) * TILE_GAP
	_box(Rect2(at, Vector2(6.0, height)), SUNKEN, Color.TRANSPARENT, 0, 3)

	var share := float(visible_rows) / float(rows)
	var thumb := maxf(24.0, height * share)
	var travel := (height - thumb) * float(first) / float(rows - visible_rows)
	_box(Rect2(at + Vector2(0.0, travel), Vector2(6.0, thumb)), DIM, Color.TRANSPARENT, 0, 3)

func _draw_tile(rect: Rect2, entry: int) -> void:
	var character := roster.catalogue.at(entry)
	if character == null:
		return

	var here: Array[int] = []
	for index in roster.count():
		if roster.pick_of(index) == entry:
			here.append(index)

	var fill := SURFACE
	if not here.is_empty():
		fill = SURFACE.lerp(PlayerPalette.color_for(here[0]), 0.22)
	_box(rect, fill, Color.TRANSPARENT, 0, 9)

	var text := clampi(roundi(rect.size.x * 0.13), 9, 17)
	var label := tr(character.display_key)
	while text > 9 and _width(label, text) > rect.size.x - 8.0:
		text -= 1
	var foot := rect.size.x * 0.24
	_draw_chassis(
		Rect2(rect.position, rect.size - Vector2(0.0, foot)).grow(-rect.size.x * 0.09), character
	)
	_text(
		Vector2(rect.position.x, rect.end.y - foot * 0.38), label, text,
		PLAIN if not here.is_empty() else PROSE, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER
	)
	_draw_cursors(rect, here)

## Every cursor sitting on this tile, NESTED one inside the other.
##
## Four players may hover the same chassis - duplicate picks are allowed on
## purpose - so the borders have to stack rather than overwrite, or three
## players are told they are somewhere they are not. Inwards, because the tiles
## stand close and a border growing outwards would run over its neighbours.
##
## The tags walk SIDEWAYS, since on one corner the last drawn would hide the
## rest. A filled tag is a player who has locked this chassis in and an outlined
## one is still looking: that difference is what START waits on.
func _draw_cursors(rect: Rect2, here: Array[int]) -> void:
	var tag := Vector2(minf(30.0, rect.size.x * 0.22), minf(20.0, rect.size.x * 0.17))
	for order in here.size():
		var index := here[order]
		_box(
			rect.grow(2.0 - float(order) * 4.0), Color.TRANSPARENT, PlayerPalette.color_for(index),
			3, 9
		)
	for order in here.size():
		_draw_tag(
			Rect2(rect.position + Vector2(5.0 + float(order) * (tag.x + 2.0), 5.0), tag),
			here[order], roster.is_confirmed(here[order]), maxi(8, roundi(tag.y * 0.68))
		)

func _draw_tag(rect: Rect2, index: int, filled: bool, text: int) -> void:
	var accent := PlayerPalette.color_for(index)
	_box(rect, accent if filled else BACKGROUND, accent, 2, 5)
	_text(
		Vector2(rect.position.x, rect.get_center().y + float(text) * 0.36), "P%d" % (index + 1),
		text, BACKGROUND if filled else accent, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER
	)

# --- the footer -------------------------------------------------------------

func _draw_footer() -> void:
	var text := "Waiting for a player"
	var color := DIM

	if roster.everyone_confirmed():
		text = "START or ENTER to begin"
		color = GOOD
	elif not roster.is_empty():
		# Names WHO the run is waiting on. "Not everybody is ready" leaves four
		# people looking at each other.
		var waiting: Array[String] = []
		for index in roster.count():
			if not roster.is_confirmed(index):
				waiting.append("P%d" % (index + 1))
		text = "Waiting for %s to choose" % ", ".join(waiting)

	_text(Vector2(0.0, size.y - 24.0), text, 25, color, size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _device_name(device_id: int) -> String:
	return "Keyboard" if device_id == PlayerRoster.KEYBOARD_DEVICE else "Pad %d" % (device_id + 1)

func _confirm_label(device_id: int) -> String:
	return "SPACE" if device_id == PlayerRoster.KEYBOARD_DEVICE else "A"

func _cancel_label(device_id: int) -> String:
	return "ESC" if device_id == PlayerRoster.KEYBOARD_DEVICE else "B"
