extends CardCanvas

## A frozen build per player. All pages are included in the clipboard text.
const PAGE_SIZE := 20
const CYAN := Color("58cced")
var _players: Array[Dictionary] = []
var _index := 0
var _page := 0
var _won := false
var _wave := 0
var _seed := 0
var _copy_status := "R / X   Copy build"

func bind(run: RunModel, sheet: StatSheet, names: PackedStringArray) -> void:
	stat_sheet = sheet
	_seed = run.rng.run_seed
	_wave = run.wave_number
	_won = run.outcome == RunTypes.Outcome.VICTORY
	for i in run.players.size():
		var model := run.players[i]
		var stats := {}
		for meta in sheet.visible_sorted():
			stats[tr(meta.display_key)] = meta.format_value(model.stats.get_stat(meta.stat))
		_players.append({"name": names[i], "rack": model.weapons.duplicate(),
			"sales": run.shops[i].sales.duplicate(),
			"items": model.items.get_all(), "count": model.items.count(), "stats": stats,
			"kills": model.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED),
			"earned": model.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED)})
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _pages() -> int:
	var player := _players[_index]
	return maxi(1, maxi(ceili(player.items.size() / float(PAGE_SIZE)), ceili(player.rack.size() / 8.0)))

func turn(direction: int, change_player: bool) -> void:
	if change_player:
		_index = wrapi(_index + 1, 0, _players.size())
		_page = 0
	else:
		_page = wrapi(_page + direction, 0, _pages())
	_copy_status = "R / X   Copy build"
	queue_redraw()

func build_text() -> String:
	var p := _players[_index]
	var lines := PackedStringArray([
		"Boxbot Riot | %s | Wave %d | Seed %d" % ["Victory" if _won else "Defeat", _wave, _seed],
		"P%d %s | %d kills | %d scrap earned" % [_index + 1, p.name, p.kills, p.earned],
		"Weapons"])
	for weapon in p.rack:
		lines.append("%s (%s)" % [tr(weapon.display_key), weapon.resource_path.get_file().get_basename()])
	lines.append("Items")
	for item in p.items:
		lines.append("%dx %s (%s)" % [p.items[item], tr(item.display_key), item.resource_path.get_file().get_basename()])
	if not p.sales.is_empty():
		lines.append("Sold during the run")
		for sale in p.sales:
			lines.append("Wave %d - %s (%s)" % [sale.wave, tr(sale.entry.display_key), sale.entry.resource_path.get_file().get_basename()])
	lines.append("Stats")
	for key in p.stats:
		lines.append("%s %s" % [key, p.stats[key]])
	return "\n".join(lines)

func copy_build() -> void:
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(build_text())
		_copy_status = "Build copied"
	else:
		_copy_status = "Clipboard unavailable"
	queue_redraw()

func _draw() -> void:
	if _players.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.045, 0.07, 0.94))
	var scale_factor := minf(size.x / 1920.0, size.y / 1080.0)
	draw_set_transform((size - Vector2(1920, 1080) * scale_factor) * 0.5, 0.0, Vector2.ONE * scale_factor)
	var p := _players[_index]
	var accent := GOOD if _won else BAD
	_text(Vector2(102, 98), "RUN COMPLETE" if _won else "WIPED OUT", 60, accent)
	_text(Vector2(105, 144), "WAVE %02d    /    P%d   %s" % [_wave, _index + 1, p.name], 27, PLAIN)
	_text(Vector2(770, 91), "%d kills      %d scrap earned" % [p.kills, p.earned], 32, PLAIN, 1040, HORIZONTAL_ALIGNMENT_RIGHT)
	_text(Vector2(770, 142), "SEED  %d" % _seed, 22, DIM, 1040, HORIZONTAL_ALIGNMENT_RIGHT)
	_column(100, 435, "WEAPONS    %d" % p.rack.size())
	_column(555, 830, "ITEMS    %d" % p.count)
	_column(1405, 415, "FINAL STATS")
	var start := _page * 8 if p.rack.size() > 8 else 0
	for i in range(start, mini(start + 8, p.rack.size())):
		_slot(p.rack[i], Vector2(121, 278 + (i - start) * 65), 390, 1, true)
	var keys: Array = p.items.keys()
	for i in range(_page * PAGE_SIZE, mini(keys.size(), (_page + 1) * PAGE_SIZE)):
		var pos := i % PAGE_SIZE
		_slot(keys[i], Vector2(576 + floori(pos / 10.0) * 400, 273 + pos % 10 * 52), 386, p.items[keys[i]], false)
	if keys.is_empty():
		_text(Vector2(580, 284), "No items", 25, DIM)
	if p.rack.is_empty():
		_text(Vector2(125, 284), "Unarmed", 25, DIM)
	var line := 0
	for meta in stat_sheet.visible_sorted():
		if line >= 16:
			break
		var y := 272 + line * 31
		_stat_icon(meta.stat, Vector2(1442, y - 7), 12)
		var key := tr(meta.display_key)
		_text(Vector2(1468, y), key, 21, PROSE, 222)
		_text(Vector2(1690, y), p.stats[key], 22, PLAIN, 105, HORIZONTAL_ALIGNMENT_RIGHT)
		line += 1
	_text(Vector2(105, 824), _copy_status, 25, CYAN)
	if _players.size() > 1:
		_text(Vector2(560, 824), "TAB / RB   Switch player", 24, PLAIN)
	if _pages() > 1:
		_text(Vector2(1280, 824), "LEFT / RIGHT   Page %d of %d" % [_page + 1, _pages()], 24, PLAIN, 535, HORIZONTAL_ALIGNMENT_RIGHT)

func _column(x: float, width: float, title: String) -> void:
	_box(Rect2(x, 178, width, 595), SURFACE, EDGE, 2, 14)
	_text(Vector2(x + 24, 222), title, 25, CYAN)
	draw_line(Vector2(x + 22, 240), Vector2(x + width - 22, 240), EDGE, 2)

func _slot(entry: ShopEntryData, pos: Vector2, width: float, amount: int, weapon: bool) -> void:
	var color := tier_color(entry)
	var edge := 54.0 if weapon else 42.0
	var tile := Rect2(pos + Vector2(0, -edge * 0.5), Vector2.ONE * edge)
	_box(tile, SUNKEN, color, 2, 7)
	if entry.icon != null:
		StatIcons.draw(self, StatIcons.CURRENCY, tile.get_center(), edge * 0.45, entry.icon)
	else:
		_stat_icon(StatIcons.kind_for(entry), tile.get_center(), edge * 0.35)
	var available := width - edge - 12.0 - (55.0 if amount > 1 else 0.0)
	var label := tr(entry.display_key)
	var font_size := 25 if weapon else 23
	while font_size > 16 and _width(label, font_size) > available:
		font_size -= 1
	_text(pos + Vector2(edge + 12, 8), label, font_size, PLAIN, available)
	if amount > 1:
		_text(pos + Vector2(width - 55, 8), "x%d" % amount, 23, CYAN, 50, HORIZONTAL_ALIGNMENT_RIGHT)
