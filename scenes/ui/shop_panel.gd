class_name ShopPanel
extends CardCanvas

## ONE player's shop, in that player's share of the screen: a card per offer,
## what they carry underneath, and - where there is room - their stats beside it.
##
## Drives its own cursor from its own PlayerInput rather than from Godot's focus
## system, which holds ONE focus per viewport and therefore cannot serve four
## players at once. Everything here is per-panel state; nothing is global.
##
## This file is the cursor and the drawing. WHERE things go is ShopLayout, WHAT a
## card says is EntryLines and what a stat looks like is StatIcons - the first
## two touch no Node and are tested headless.

## Readiness has to go through RunModel, not straight to ShopManager: the run is
## what checks whether everyone is ready and starts the next wave. Setting it on
## the manager alone flipped a flag nobody was watching.
signal ready_requested(index: int, value: bool)

enum Tab { SHOP, STATS }

## What ACCEPT offers on a tile the player owns.
##
## A MENU rather than a direct action, and that is a fix as much as a feature:
## ACCEPT used to sell whatever the cursor was on, so the strip punished landing
## on it by accident. Now the destructive option has to be chosen from a list.
##
## MERGE never asks WHICH copy to combine with. Every duplicate is identical, so
## there is nothing to choose and a picker would be a question with one answer.
enum MenuAction { MERGE, SELL, CLOSE }

const MENU_LABELS: Dictionary = {
	MenuAction.MERGE: "Merge",
	MenuAction.SELL: "Sell",
	MenuAction.CLOSE: "Close",
}

## Which list the cursor indexes. OFFERS is the cards and then the reroll
## button; OWNED is every weapon, every item and the character, in that order.
enum Zone { OFFERS, OWNED }

## One owned tile. A row for the character too: "what am I carrying" and "what
## did I start with" are one question. That you cannot sell yourself is the
## entry's own answer, not a branch in the renderer.
class OwnedEntry extends RefCounted:
	var entry: ShopEntryData = null
	var quantity: int = 1

	func can_sell() -> bool:
		return entry != null and entry.can_be_sold()

const TIER_NAMES: Array[String] = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]

## Stats the wide panel always lists; the rest join once they do something.
const ALWAYS_LISTED := 14

## Where the character starts, not zero, is what these are compared against.
const STARTING_STATS: Array[StatTypes.Stat] = [
	StatTypes.Stat.MAX_HP, StatTypes.Stat.MOVEMENT_SPEED,
	StatTypes.Stat.WEAPON_SLOTS, StatTypes.Stat.SHOP_SLOTS,
]

var player_index: int = 0
var accent: Color = Color.WHITE

var model: EntityModel
var shop: ShopManager
var input: PlayerInput

## Shown as the last tile among the items.
var character: CharacterData

var tab: Tab = Tab.SHOP
var zone: Zone = Zone.OFFERS
var cursor: int = 0
var stat_cursor: int = 0

## Who this player is still waiting on, filled by ShopScreen each frame.
var waiting_text: String = "":
	set(value):
		if value != waiting_text:
			waiting_text = value
			queue_redraw()

var _owned: Array[OwnedEntry] = []

## How many of _owned, from the front, are weapons.
var _weapon_tiles: int = 0
var _stats: Array[StatMetadata] = []

## The tile menu. Empty means closed - one piece of state rather than a flag
## plus a list that can disagree with it.
var _menu: Array[MenuAction] = []
var _menu_cursor: int = 0

func bind(
	p_index: int, p_model: EntityModel, p_shop: ShopManager,
	p_input: PlayerInput, p_sheet: StatSheet, p_character: CharacterData = null
) -> void:
	character = p_character
	player_index = p_index
	model = p_model
	shop = p_shop
	input = p_input
	stat_sheet = p_sheet
	currency_icon = shop.data.currency_icon if shop != null and shop.data != null else null
	accent = PlayerPalette.color_for(p_index)

	if stat_sheet != null:
		_stats = stat_sheet.visible_sorted()
	if shop != null and not shop.offers_changed.is_connected(_on_offers_changed):
		shop.offers_changed.connect(_on_offers_changed)
	# The racks follow the MODEL, not just the till. A weapon can arrive from
	# somewhere other than a purchase - an effect granting one, a save being
	# loaded - and a rack that only listens to the shop would lie.
	if model != null and not model.weapons_changed.is_connected(_on_offers_changed):
		model.weapons_changed.connect(_on_offers_changed)

## Back to the first offer. Called on every entry into the shop: a cursor left
## on "reroll" from last time is not where anybody meant to resume.
func reset_cursor() -> void:
	zone = Zone.OFFERS
	cursor = 0
	tab = Tab.SHOP
	close_menu()
	queue_redraw()

func place(rect: Rect2) -> void:
	position = rect.position
	size = rect.size
	queue_redraw()

func _on_offers_changed() -> void:
	_refresh_owned()
	_clamp_cursor()
	queue_redraw()

## Rebuilt from the model rather than tracked incrementally, so selling an item
## or loading a save can never leave the racks out of step with what is owned.
func _refresh_owned() -> void:
	_owned.clear()
	_weapon_tiles = 0
	if model == null:
		return

	# One tile per COPY, unlike items: a weapon tile is a slot, and whether there
	# is a free one is what the rack is read for.
	for weapon in model.weapons:
		_owned.append(_make_entry(weapon, 1))
	_weapon_tiles = _owned.size()

	var quantities := model.items.get_all()
	for key in quantities:
		_owned.append(_make_entry(key as ShopEntryData, int(quantities[key])))
	if character != null:
		_owned.append(_make_entry(character, 1))

func _make_entry(source: ShopEntryData, count: int) -> OwnedEntry:
	var made := OwnedEntry.new()
	made.entry = source
	made.quantity = count
	return made

# --- input -----------------------------------------------------------------

func _process(delta: float) -> void:
	if input == null or shop == null or model == null or not visible:
		return

	input.poll(delta)

	if input.triggered(PlayerInput.Action.TAB):
		tab = Tab.STATS if tab == Tab.SHOP else Tab.SHOP
		queue_redraw()
		return

	if input.triggered(PlayerInput.Action.READY):
		# Toggling rather than latching, so a player who pressed it by mistake
		# is not stuck watching everyone else shop.
		ready_requested.emit(player_index, not shop.is_ready)
		queue_redraw()
		return

	# The menu takes every key while it is up, so nothing behind it moves.
	if not _menu.is_empty():
		_handle_menu()
		return

	if tab == Tab.STATS:
		_handle_stats()
	else:
		_handle_shop()

# --- the tile menu ---------------------------------------------------------

## Which actions this tile actually offers. CLOSE is always last so the cursor
## has somewhere harmless to sit.
func _menu_for(entry: OwnedEntry) -> Array[MenuAction]:
	var actions: Array[MenuAction] = []
	if entry == null:
		return actions

	var weapon := entry.entry as WeaponData
	if weapon != null and model.can_merge_weapon(weapon):
		actions.append(MenuAction.MERGE)
	if entry.can_sell():
		actions.append(MenuAction.SELL)
	if not actions.is_empty():
		actions.append(MenuAction.CLOSE)
	return actions

## Capture only: the same menu ACCEPT opens, through the same code, so a capture
## cannot photograph a menu the button would not have produced.
func open_tile_menu() -> void:
	_open_menu()

func _open_menu() -> void:
	if zone != Zone.OWNED or cursor >= _owned.size():
		return
	# A tile with nothing to offer - the character - opens nothing rather than a
	# menu whose only entry is CLOSE.
	_menu = _menu_for(_owned[cursor])
	_menu_cursor = 0
	queue_redraw()

func close_menu() -> void:
	if _menu.is_empty():
		return
	_menu.clear()
	_menu_cursor = 0
	queue_redraw()

func _handle_menu() -> void:
	if input.triggered(PlayerInput.Action.DOWN):
		_menu_cursor = wrapi(_menu_cursor + 1, 0, _menu.size())
		queue_redraw()
	elif input.triggered(PlayerInput.Action.UP):
		_menu_cursor = wrapi(_menu_cursor - 1, 0, _menu.size())
		queue_redraw()
	elif input.triggered(PlayerInput.Action.CANCEL):
		close_menu()
	elif input.triggered(PlayerInput.Action.ACCEPT):
		_choose(_menu[_menu_cursor])

func _choose(action: MenuAction) -> void:
	var entry := _owned[cursor] if cursor < _owned.size() else null
	close_menu()
	if entry == null:
		return

	match action:
		MenuAction.MERGE:
			# The model emits weapons_changed, which this panel is connected to,
			# so the strip rebuilds itself rather than being told to.
			model.merge_weapon(entry.entry as WeaponData)
		MenuAction.SELL:
			shop.sell(model, entry.entry)
			_on_offers_changed()

func _handle_stats() -> void:
	var direction := _nudge()
	if direction != Vector2.ZERO and not _stats.is_empty():
		stat_cursor = ShopLayout.step(_stat_cells(), stat_cursor, direction)
		queue_redraw()

func _handle_shop() -> void:
	var direction := _nudge()
	if direction != Vector2.ZERO:
		_focus(ShopLayout.step(_targets(), _focused(), direction))
		queue_redraw()
	elif input.triggered(PlayerInput.Action.REROLL):
		shop.reroll(model, model.rng)
	elif input.triggered(PlayerInput.Action.ACCEPT):
		_accept()

func _nudge() -> Vector2:
	if input.triggered(PlayerInput.Action.LEFT):
		return Vector2.LEFT
	if input.triggered(PlayerInput.Action.RIGHT):
		return Vector2.RIGHT
	if input.triggered(PlayerInput.Action.UP):
		return Vector2.UP
	if input.triggered(PlayerInput.Action.DOWN):
		return Vector2.DOWN
	return Vector2.ZERO

func _accept() -> void:
	if zone == Zone.OWNED:
		# Opens the menu rather than selling outright. The character tile offers
		# nothing and therefore opens nothing, with no branch for it here.
		_open_menu()
	elif cursor < shop.offers.size():
		if shop.buy(model, cursor):
			# Off the empty card: to the next one, or to the reroll button.
			var next := shop.next_unsold(cursor)
			cursor = next if next >= 0 else shop.offers.size()
			queue_redraw()
	else:
		shop.reroll(model, model.rng)

func _clamp_cursor() -> void:
	if zone == Zone.OWNED and _owned.is_empty():
		zone = Zone.OFFERS
		cursor = 0
	elif zone == Zone.OWNED:
		cursor = clampi(cursor, 0, _owned.size() - 1)
	else:
		cursor = clampi(cursor, 0, shop.offers.size())
	stat_cursor = clampi(stat_cursor, 0, maxi(0, _stats.size() - 1))

# --- where everything is ---------------------------------------------------
#
# The cursor and the drawing read the SAME rectangles, so what a nudge lands on
# is always what is drawn there.

func _regions() -> ShopLayout.Regions:
	return ShopLayout.regions(size, shop.offers.size())

func _reroll_rect(regions: ShopLayout.Regions) -> Rect2:
	var width := float(regions.text_size) * 10.5
	return Rect2(
		regions.header.end.x - width, regions.header.position.y, width, regions.header.size.y
	)

## The room inside a rack, under its title.
func _rack_area(rack: Rect2, regions: ShopLayout.Regions) -> Rect2:
	var pad := float(regions.text_size) * 0.8
	var title := float(regions.text_size) * 2.2
	return Rect2(
		rack.position + Vector2(pad, title), rack.size - Vector2(pad * 2.0, title + pad * 0.6)
	)

func _weapon_rects(regions: ShopLayout.Regions) -> Array[Rect2]:
	var slots := maxi(_weapon_tiles, roundi(model.stats.get_stat(StatTypes.Stat.WEAPON_SLOTS)))
	return ShopLayout.tiles(_rack_area(regions.weapons, regions), slots, regions.tile_size)

func _item_rects(regions: ShopLayout.Regions) -> Array[Rect2]:
	var area := _rack_area(regions.items, regions)
	var rects := ShopLayout.tiles(area, _owned.size() - _weapon_tiles, regions.tile_size)
	if rects.is_empty():
		return rects

	# More than fit even small: the row under the cursor is kept in view.
	var focus := cursor - _weapon_tiles if zone == Zone.OWNED else 0
	if focus > 0 and focus < rects.size() and rects[focus].end.y > area.end.y:
		var pitch := rects[0].size.y * 1.12
		var shift := ceilf((rects[focus].end.y - area.end.y) / pitch) * pitch
		for index in rects.size():
			rects[index].position.y -= shift
	return rects

## Every rectangle the cursor can stand on: the cards, reroll, what is owned.
func _targets() -> Array[Rect2]:
	var regions := _regions()
	var rects := ShopLayout.cells(regions.offers, shop.offers.size(), regions.offer_columns)
	rects.append(_reroll_rect(regions))
	rects.append_array(_weapon_rects(regions).slice(0, _weapon_tiles))
	rects.append_array(_item_rects(regions))
	return rects

func _focused() -> int:
	return cursor if zone == Zone.OFFERS else shop.offers.size() + 1 + cursor

func _focus(target: int) -> void:
	var owned_from := shop.offers.size() + 1
	zone = Zone.OWNED if target >= owned_from else Zone.OFFERS
	cursor = target - owned_from if zone == Zone.OWNED else target

func _stat_area(regions: ShopLayout.Regions) -> Rect2:
	return regions.offers.merge(regions.items).merge(regions.weapons)

func _stat_cells() -> Array[Rect2]:
	var regions := _regions()
	var area := _stat_area(regions)
	# Off the top edge, and clear of the description under the table.
	area.position.y += float(regions.text_size) * 0.5
	area.size.y -= float(regions.text_size) * 4.9
	return ShopLayout.cells(area, _stats.size(), 2 if size.y > size.x else 3)

# --- drawing ---------------------------------------------------------------

func _draw() -> void:
	if model == null or shop == null:
		return

	var regions := _regions()
	# Fully opaque: during this phase the shop IS the screen.
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND)
	if regions.stats.size == Vector2.ZERO:
		draw_rect(
			Rect2(Vector2.ONE * 3.0, size - Vector2.ONE * 6.0), accent.darkened(0.55), false, 2.0
		)

	_draw_header(regions)
	if tab == Tab.STATS:
		_draw_stat_table(regions)
	else:
		_draw_offers(regions)
		_draw_racks(regions)
		# Last, so it lies over the cards rather than under them.
		_draw_owned_card(regions)

	if regions.stats.size != Vector2.ZERO:
		_draw_stat_panel(regions)
		_draw_ready_button(regions)

func _draw_header(regions: ShopLayout.Regions) -> void:
	var text := regions.text_size
	var bar := regions.header
	var baseline := bar.get_center().y + float(text) * 0.42
	_box(Rect2(bar.position, Vector2(6.0, bar.size.y)), accent, Color.TRANSPARENT, 0, 3)

	var x := bar.position.x + 18.0
	x += _text(Vector2(x, baseline), "P%d" % (player_index + 1), text + 8, PLAIN) + float(text)
	x += _text(Vector2(x, baseline), "Wave %d next" % (shop.wave_number + 1), text, DIM) + float(text) * 1.4

	# The wide panel has a button for this; everybody else reads it here.
	if shop.is_ready and regions.ready.size == Vector2.ZERO:
		_text(Vector2(x, baseline), "Ready - %s" % waiting_text, text, GOOD)
	elif input != null:
		x += _hint(Vector2(x, baseline), PlayerInput.Action.TAB, "cards" if tab == Tab.STATS else "stats", text)
		if regions.ready.size == Vector2.ZERO:
			_hint(Vector2(x, baseline), PlayerInput.Action.READY, "ready", text)

	var button := _reroll_rect(regions)
	var selected := tab == Tab.SHOP and zone == Zone.OFFERS and cursor == shop.offers.size()
	_box(button, Color("353a45"), accent if selected else Color.TRANSPARENT, 3, 8)
	_text(Vector2(button.position.x + float(text) * 0.7, baseline), "Reroll", text, PLAIN)
	# The QUOTED price: a reroll goes through the pipeline a purchase does, so a
	# buyer who pays in blood pays for this in blood too.
	_price(
		Vector2(button.end.x - float(text) * 0.7, baseline), shop.reroll_price, text,
		shop.reroll_pay_with_stat if shop.reroll_uses_stat_payment else StatIcons.CURRENCY,
		shop.can_pay(model, shop.reroll_price, shop.reroll_uses_stat_payment, shop.reroll_pay_with_stat),
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	_price(
		Vector2(button.position.x - float(text), baseline), model.get_currency(), text + 6,
		StatIcons.CURRENCY, true, HORIZONTAL_ALIGNMENT_RIGHT, StatIcons.SCRAP
	)

## "[TAB] stats", labelled for the device in this player's hands: telling a pad
## player to press Space is worse than saying nothing. Returns the width used.
func _hint(at: Vector2, action: PlayerInput.Action, label: String, text: int) -> float:
	var small := text - 1
	var key := input.label_for(action)
	var key_width := _width(key, small) + float(small)
	_box(
		Rect2(at.x, at.y - float(small) * 1.15, key_width, float(small) * 1.6),
		SURFACE, EDGE, 1, 5
	)
	_text(at + Vector2(float(small) * 0.5, 0.0), key, small, PLAIN)
	return key_width + 6.0 + _text(at + Vector2(key_width + 6.0, 0.0), label, small, DIM) + float(text)

# --- cards -----------------------------------------------------------------

func _draw_offers(regions: ShopLayout.Regions) -> void:
	var rects := ShopLayout.cells(regions.offers, shop.offers.size(), regions.offer_columns)
	for index in rects.size():
		_draw_offer(
			rects[index], shop.offers[index],
			zone == Zone.OFFERS and cursor == index, regions.text_size
		)

func _draw_offer(card: Rect2, offer: ShopOffer, selected: bool, text: int) -> void:
	if offer.sold or offer.entry == null:
		_box(card, SUNKEN, accent if selected else EDGE, 4 if selected else 2, 12)
		_text(
			Vector2(card.position.x, card.get_center().y), "Sold", text, EDGE.lightened(0.2),
			card.size.x, HORIZONTAL_ALIGNMENT_CENTER
		)
		return

	var tint := tier_color(offer.entry)
	_box(card, SURFACE.lerp(tint, 0.1), accent if selected else tint.darkened(0.35), 4 if selected else 2, 12)

	var pad := float(text) * 0.85
	var button := Rect2(
		card.position.x + pad, card.end.y - pad - float(text) * 2.0,
		card.size.x - pad * 2.0, float(text) * 2.0
	)
	var top := _draw_title(card, offer.entry, text)
	_draw_fitted(
		Rect2(card.position.x + pad, top, card.size.x - pad * 2.0, button.position.y - top - 6.0),
		EntryLines.build(offer.entry, stat_sheet), text
	)

	# The panel asks the ENTRY whether there is room, so it never learns what a
	# weapon slot is.
	var fits := offer.entry.can_be_acquired_by(model)
	var affordable := shop.can_pay(model, offer.price, offer.uses_stat_payment, offer.pay_with_stat)
	_box(
		button, CAN_PAY if fits and affordable else CANNOT_PAY,
		PLAIN if selected else Color.TRANSPARENT, 2, 8
	)
	var baseline := button.get_center().y + float(text) * 0.4
	if not fits:
		_text(
			Vector2(button.position.x, baseline), "No free slot", text, BAD,
			button.size.x, HORIZONTAL_ALIGNMENT_CENTER
		)
		return
	_price(
		Vector2(button.get_center().x, baseline), offer.price, text + 2,
		offer.pay_with_stat if offer.uses_stat_payment else StatIcons.CURRENCY,
		affordable, HORIZONTAL_ALIGNMENT_CENTER
	)

## Tile, name and what kind of thing it is. Returns where the body may start.
func _draw_title(card: Rect2, entry: ShopEntryData, text: int) -> float:
	var pad := float(text) * 0.85
	var side := float(text) * 3.5
	_draw_tile(Rect2(card.position + Vector2.ONE * pad, Vector2.ONE * side), entry, 1, false)

	var x := card.position.x + pad * 1.8 + side
	var room := card.end.x - x - pad * 0.6
	var title := tr(entry.display_key)
	var title_size := text + 2
	while title_size > 9 and _width(title, title_size) > room:
		title_size -= 1
	_text(Vector2(x, card.position.y + pad + float(text) * 1.35), title, title_size, tier_color(entry).lightened(0.25))
	var kind_size := maxi(9, text - 2)
	var kind := _kind_of(entry)
	# The colour of the card says how rare it is, so that word is the one left out.
	if entry is ItemData and _width(kind, kind_size) > room and not (entry as ItemData).tags.is_empty():
		kind = _classes_text((entry as ItemData).tags)
	_text(Vector2(x, card.position.y + pad + float(text) * 2.85), kind, kind_size, DIM, room)
	return card.position.y + pad * 1.8 + side

## Which classes a weapon counts toward, because that is a reason to buy it over
## a stronger one. For anything else, how rare it is, and the classes of an item:
## it turns up more often for whoever holds weapons of them.
func _kind_of(entry: ShopEntryData) -> String:
	if entry is CharacterData:
		return "You"
	if entry is WeaponData:
		return _classes_text((entry as WeaponData).tags)
	var rarity := TIER_NAMES[clampi(entry.tier - 1, 0, TIER_NAMES.size() - 1)]
	var item := entry as ItemData
	return rarity if item == null or item.tags.is_empty() else "%s / %s" % [rarity, _classes_text(item.tags)]

func _classes_text(tags: Array[StringName]) -> String:
	var names := PackedStringArray()
	for tag in tags:
		names.append(tr("CLASS_%s" % String(tag).to_upper()))
	return " / ".join(names)

## What the tile under the cursor is, in a card laid over the offers right above
## it - with the menu inside it while that is open.
func _draw_owned_card(regions: ShopLayout.Regions) -> void:
	if zone != Zone.OWNED or cursor >= _owned.size():
		return

	var owned := _owned[cursor]
	var tile := _targets()[_focused()]
	var text := regions.text_size
	var pad := float(text) * 0.85
	var width := minf(float(text) * 19.0, size.x - 24.0)
	var lines := EntryLines.build(owned.entry, stat_sheet)
	var title_height := pad * 1.8 + float(text) * 3.5
	var row := float(text) * 1.9
	var rows := _menu.size() if not _menu.is_empty() else (1 if owned.can_sell() else 0)
	var foot := row * float(rows) + (pad if rows > 0 else 0.0)

	# Text gives way before the card leaves the screen.
	var room := size.y - 16.0 - title_height - foot - pad
	var body_size := _fitting_size(lines, width - pad * 2.0, room, text)
	var body := minf(_flow(Vector2.ZERO, lines, width - pad * 2.0, body_size, false), room)
	var height := title_height + body + foot + pad
	# Beside the stats and never under them, where there are any.
	var right := regions.stats.position.x if regions.stats.size != Vector2.ZERO else size.x
	var card := Rect2(
		clampf(tile.get_center().x - width * 0.5, 12.0, right - width - 12.0),
		maxf(8.0, tile.position.y - height - 8.0), width, height
	)

	# Two boxes, so the card is opaque over whatever it covers.
	_box(card.grow(3.0), BACKGROUND, Color.TRANSPARENT, 0, 14)
	_box(card, SURFACE.lerp(tier_color(owned.entry), 0.1), accent, 3, 12)
	var top := _draw_title(card, owned.entry, text)
	_flow(Vector2(card.position.x + pad, top), lines, width - pad * 2.0, body_size, true)

	var y := card.end.y - foot
	if _menu.is_empty():
		if owned.can_sell() and input != null:
			_hint(Vector2(card.position.x + pad, y + row * 0.7), PlayerInput.Action.ACCEPT, "options", text)
		return
	for index in _menu.size():
		var line := Rect2(card.position.x + pad * 0.6, y, width - pad * 1.2, row - 3.0)
		_box(
			line, accent.darkened(0.5) if index == _menu_cursor else SUNKEN,
			PLAIN if index == _menu_cursor else Color.TRANSPARENT, 2, 7
		)
		var baseline := line.get_center().y + float(text) * 0.38
		_text(Vector2(line.position.x + pad * 0.7, baseline), str(MENU_LABELS[_menu[index]]), text, PLAIN)
		if _menu[index] == MenuAction.SELL:
			_price(
				Vector2(line.end.x - pad * 0.7, baseline), shop.data.sell_price_for(owned.entry),
				text, StatIcons.CURRENCY, true, HORIZONTAL_ALIGNMENT_RIGHT
			)
		elif _menu[index] == MenuAction.MERGE:
			var next := (owned.entry as WeaponData).upgrades_into
			_text(
				Vector2(line.position.x + pad * 4.5, baseline), tr(next.display_key), text,
				tier_color(next).lightened(0.25), line.size.x - pad * 5.2, HORIZONTAL_ALIGNMENT_RIGHT
			)
		y += row

# --- racks -----------------------------------------------------------------

func _draw_racks(regions: ShopLayout.Regions) -> void:
	var text := regions.text_size
	for rack: Rect2 in [regions.items, regions.weapons]:
		_box(rack, SURFACE, Color.TRANSPARENT, 0, 10)
	var title := Vector2(float(text) * 0.8, float(text) * 1.5)
	_text(regions.items.position + title, "Items", text, PLAIN)

	var slots := _weapon_rects(regions)
	_text(regions.weapons.position + title, "Weapons %d/%d" % [_weapon_tiles, slots.size()], text, PLAIN)
	for index in slots.size():
		if index < _weapon_tiles:
			_draw_tile(slots[index], _owned[index].entry, 1, zone == Zone.OWNED and cursor == index)
		else:
			_box(slots[index], SUNKEN, EDGE, 2, 8)

	var area := _rack_area(regions.items, regions)
	var rects := _item_rects(regions)
	for index in rects.size():
		# Scrolled out of the rack: a row is inside it or it is not drawn.
		if rects[index].position.y < area.position.y - 1.0 or rects[index].end.y > area.end.y + 1.0:
			continue
		var owned := _weapon_tiles + index
		_draw_tile(
			rects[index], _owned[owned].entry, _owned[owned].quantity,
			zone == Zone.OWNED and cursor == owned
		)

func _draw_tile(tile: Rect2, entry: ShopEntryData, count: int, selected: bool) -> void:
	var tint := tier_color(entry)
	_box(tile, tint.darkened(0.7), accent if selected else tint, 4 if selected else 2, 8)

	var half := tile.size.x * 0.29
	var chassis := entry as CharacterData
	if entry.icon != null:
		StatIcons.draw(self, StatIcons.CURRENCY, tile.get_center(), half * 1.5, entry.icon)
	elif chassis != null and chassis.appearance != null and chassis.appearance.body != null:
		RobotFigure.stand(self, chassis.appearance.wearing(model.items), tile.grow(-tile.size.x * 0.12))
	else:
		_stat_icon(StatIcons.kind_for(entry), tile.get_center(), half)

	# Items stack, and a rack that hides the stack lies.
	if count > 1:
		var text := maxi(10, roundi(tile.size.x * 0.2))
		_text(
			Vector2(tile.position.x, tile.end.y - 5.0), "x%d" % count, text, PLAIN,
			tile.size.x - 5.0, HORIZONTAL_ALIGNMENT_RIGHT
		)

# --- stats -----------------------------------------------------------------

## The stats that matter now: the common ones always, any other once it differs
## from doing nothing. TAB shows all of them, with what each one means.
func _draw_stat_panel(regions: ShopLayout.Regions) -> void:
	var text := regions.text_size - 1
	var pad := float(text) * 0.9
	_box(regions.stats, SURFACE, Color.TRANSPARENT, 0, 10)
	_text(regions.stats.position + Vector2(pad, float(text) * 1.7), "Stats", text + 3, PLAIN)

	var listed: Array[StatMetadata] = []
	for index in _stats.size():
		if index < ALWAYS_LISTED or not is_equal_approx(_value(_stats[index]), _reference(_stats[index].stat)):
			listed.append(_stats[index])

	var room := regions.stats.size.y - float(text) * 3.2
	var pitch := minf(float(text) * 2.3, room / float(maxi(1, listed.size())))
	var y := regions.stats.position.y + float(text) * 2.6
	for meta in listed:
		_draw_stat(Rect2(regions.stats.position.x + pad, y, regions.stats.size.x - pad * 2.0, pitch), meta, mini(text, int(pitch * 0.8)))
		y += pitch

## Every stat at once, in place of the cards, and what the chosen one does.
func _draw_stat_table(regions: ShopLayout.Regions) -> void:
	var text := regions.text_size
	var rects := _stat_cells()
	_box(_stat_area(regions), SURFACE, Color.TRANSPARENT, 0, 10)
	for index in rects.size():
		if index == stat_cursor:
			_box(rects[index], accent.darkened(0.6), accent, 2, 6)
		_draw_stat(
			rects[index].grow_individual(-float(text) * 0.6, 0.0, -float(text) * 0.6, 0.0),
			_stats[index], mini(text - 1, int(rects[index].size.y * 0.8))
		)

	if stat_cursor < _stats.size():
		var area := _stat_area(regions)
		draw_multiline_string(
			_font, Vector2(area.position.x + float(text), area.end.y - float(text) * 2.9),
			tr(_stats[stat_cursor].description_key), HORIZONTAL_ALIGNMENT_LEFT,
			area.size.x - float(text) * 2.0, text, 3, PROSE
		)

func _draw_stat(row: Rect2, meta: StatMetadata, text: int) -> void:
	var value := _value(meta)
	var reference := _reference(meta.stat)
	var idle := is_equal_approx(value, reference)
	var baseline := row.get_center().y + float(text) * 0.36
	_stat_icon(meta.stat, Vector2(row.position.x + float(text) * 0.6, row.get_center().y), float(text) * 0.6)
	_text(
		Vector2(row.position.x + float(text) * 1.8, baseline), tr(meta.display_key), text,
		DIM if idle else PLAIN, row.size.x - float(text) * 5.0
	)
	var tone := GOOD if meta.is_improvement(value - reference) else BAD
	_text(
		Vector2(row.position.x, baseline), meta.format_value(value), text,
		DIM if idle else tone, row.size.x, HORIZONTAL_ALIGNMENT_RIGHT
	)

## The computed value, so every modifier-based effect is already in it.
func _value(meta: StatMetadata) -> float:
	return model.stats.get_stat(meta.stat)

## What the stat reads when nothing has been bought for it.
func _reference(stat: StatTypes.Stat) -> float:
	if character == null or not STARTING_STATS.has(stat):
		return StatTypes.neutral_of(stat)
	var total := 0.0
	for modifier in character.modifiers() + character.slot_modifiers():
		if modifier != null and modifier.stat == stat and modifier.modifier_type == StatTypes.Modifier.BASE:
			total += modifier.value
	return total

func _draw_ready_button(regions: ShopLayout.Regions) -> void:
	var text := regions.text_size
	_box(regions.ready, CAN_PAY if shop.is_ready else Color("2f5d8a"), Color.TRANSPARENT, 0, 10)
	var label := "Ready - %s" % waiting_text if shop.is_ready else "Ready"
	var baseline := regions.ready.get_center().y + float(text) * 0.4
	if input == null or shop.is_ready:
		_text(
			Vector2(regions.ready.position.x, baseline), label, text, PLAIN,
			regions.ready.size.x, HORIZONTAL_ALIGNMENT_CENTER
		)
		return
	var key_width := _width(input.label_for(PlayerInput.Action.READY), text - 1)
	var total := key_width + float(text) + 6.0 + _width("ready", text - 1)
	_hint(
		Vector2(regions.ready.get_center().x - total * 0.5, baseline),
		PlayerInput.Action.READY, "ready", text
	)

## What it is paid in, then how much of it. Every price on the screen goes
## through here, so money and a stat can never be mistaken for one another.
func _price(
	at: Vector2, amount: int, text: int, kind: int, affordable: bool,
	alignment: HorizontalAlignment, color: Color = PLAIN
) -> void:
	var label := str(amount)
	var total := _width(label, text) + float(text) * 1.4
	var x := at.x
	if alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= total
	elif alignment == HORIZONTAL_ALIGNMENT_CENTER:
		x -= total * 0.5
	_stat_icon(kind, Vector2(x + float(text) * 0.55, at.y - float(text) * 0.36), float(text) * 0.55)
	_text(Vector2(x + float(text) * 1.4, at.y), label, text, color if affordable else Color("ff9a90"))
