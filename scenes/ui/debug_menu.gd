class_name DebugMenu
extends CanvasLayer

## Any weapon into any hand, and straight to any wave or shop. For play-testing
## only: main.gd adds it when is_available(), which a release build never is.
##
## The key left of 1, or F1, opens and closes it, in a wave and in the shop alike.
## Everything behind it is PAUSED meanwhile, so a search can be typed without a
## letter walking the robot or buying something.
##
## Built from the engine's own controls and driven by the mouse, unlike every
## screen a player sees: it is a tool, and a list with a scrollbar and a search box
## is exactly what those controls are for.

## The rack to start every run with, kept between launches.
const SAVE_PATH := "user://debug_rack.cfg"

const TIER_NAMES: Array[String] = ["I", "II", "III", "IV"]

## What the kind filter offers. A weapon may be several of them.
const KINDS: Array[String] = [
	"All weapons", "Firearms", "Melee", "Elemental", "Explosive", "Turrets and drones",
]

## Scrap handed over by one press.
const GRANT := 1000

## A card as the shop draws it, for whatever is picked in the list.
class Card extends CardCanvas:
	var weapon: WeaponData = null

	func _draw() -> void:
		if weapon == null:
			return
		var tint := tier_color(weapon)
		_box(Rect2(Vector2.ZERO, size), SURFACE.lerp(tint, 0.1), tint.darkened(0.35), 2, 12)
		_text(Vector2(18.0, 38.0), tr(weapon.display_key), 24, tint.lightened(0.25))
		_draw_fitted(Rect2(18.0, 56.0, size.x - 36.0, size.y - 70.0), EntryLines.build(weapon, stat_sheet), 20)

signal closed

var run: RunModel

var _game: Node
var _pause: PauseScreen
var _weapons: Array[WeaponData] = []
var _shown: Array[WeaponData] = []

var _player: OptionButton
var _kind: OptionButton
var _tier: OptionButton
var _search: LineEdit
var _list: ItemList
var _card: Card
var _rack: ItemList
var _rack_title: Label
var _keep: CheckBox
var _new_only: CheckBox
var _wave: SpinBox
var _floor: OptionButton

## Not in a release, and not in front of a simulation or a capture: a remembered
## rack would quietly be what those measured.
static func is_available() -> bool:
	return OS.is_debug_build() and DisplayServer.get_name() != "headless" \
		and not OS.get_cmdline_user_args().has("--capture")

## The rack kept for every run, or empty when none is.
static func remembered_rack() -> Array[WeaponData]:
	var rack: Array[WeaponData] = []
	var file := ConfigFile.new()
	if file.load(SAVE_PATH) != OK:
		return rack
	for path: String in file.get_value("rack", "weapons", PackedStringArray()):
		# A family can be cut between two sessions.
		if ResourceLoader.exists(path):
			rack.append(load(path) as WeaponData)
	return rack

func bind(game: Node, p_run: RunModel, pause: PauseScreen, shop: ShopData, sheet: StatSheet) -> void:
	_game = game
	run = p_run
	_pause = pause
	_weapons = shop.weapon_pool
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build(sheet)
	for index in run.players.size():
		_player.add_item("Player %d" % (index + 1))
		run.players[index].weapons_changed.connect(_refresh_rack)
	_player.visible = run.players.size() > 1
	_wave.max_value = run.total_waves
	for path: String in _game.world_data.floor_paths:
		_floor.add_item(path.get_file().get_basename().capitalize())
	_refresh_list()

func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var toggles := key.physical_keycode == KEY_QUOTELEFT or key.keycode == KEY_F1
	if toggles or (visible and key.keycode == KEY_ESCAPE):
		# Or the key would be typed into the search it has just opened.
		get_viewport().set_input_as_handled()
		if visible:
			close()
		elif toggles:
			open()

func open() -> void:
	# The run-over and pause menus own the paused tree while they are up.
	if visible or _pause.is_open() or run.is_run_over():
		return
	visible = true
	get_tree().paused = true
	_pause.blocked = true
	_wave.value = run.wave_number
	if _game.current_floor() != null:
		_floor.select(_game.world_data.floor_paths.find(_game.current_floor().resource_path))
	_refresh_rack()
	_search.grab_focus()
	_search.select_all()

func close() -> void:
	if not visible:
		return
	visible = false
	_remember()
	get_tree().paused = false
	closed.emit()
	# One frame late: the ESC that closed this is also the pause key.
	await get_tree().process_frame
	_pause.blocked = false

# --- what it does ----------------------------------------------------------

func _holder() -> EntityModel:
	return run.players[maxi(0, _player.selected)]

func _picked() -> WeaponData:
	var chosen := _list.get_selected_items()
	return _shown[chosen[0]] if not chosen.is_empty() else null

func _add(copies: int) -> void:
	for copy in copies:
		if not _holder().add_weapon(_picked()):
			return

func _remove(index: int) -> void:
	_holder().remove_weapon(_holder().weapons[index])

func _clear() -> void:
	for weapon in _holder().weapons.duplicate():
		_holder().remove_weapon(weapon)

func _go(to_shop: bool) -> void:
	var wave := int(_wave.value)
	close()
	_game.debug_go_to(wave, to_shop)

func _remember() -> void:
	var paths := PackedStringArray()
	if _keep.button_pressed:
		for weapon in run.players[0].weapons:
			paths.append(weapon.resource_path)
	var file := ConfigFile.new()
	file.set_value("rack", "weapons", paths)
	file.set_value("shop", "new_only", _new_only.button_pressed)
	file.save(SAVE_PATH)

static func is_kind(weapon: WeaponData, kind: int) -> bool:
	match kind:
		1:
			return not weapon.elemental and weapon.delivery in [
				WeaponData.DeliveryKind.PROJECTILE, WeaponData.DeliveryKind.BEAM]
		2:
			return weapon.delivery == WeaponData.DeliveryKind.MELEE_SWEEP
		3:
			return weapon.elemental
		4:
			if weapon.delivery == WeaponData.DeliveryKind.GROUND_STRIKE:
				return true
			return weapon.projectile != null and weapon.projectile.innate_effects.any(
				func(effect: DynamicEffect) -> bool: return effect is EffectBlast)
		5:
			return weapon.delivery == WeaponData.DeliveryKind.SUMMON
	return true

# --- what it shows ---------------------------------------------------------

func _refresh_list(_ignored: Variant = null) -> void:
	var wanted := _search.text.strip_edges().to_lower()
	_shown.clear()
	_list.clear()
	for weapon in _weapons:
		if weapon.tier != _tier.selected + 1 or not is_kind(weapon, _kind.selected):
			continue
		var title := tr(weapon.display_key)
		if not wanted.is_empty() and not title.to_lower().contains(wanted):
			continue
		_shown.append(weapon)
	_shown.sort_custom(func(a: WeaponData, b: WeaponData) -> bool:
		return tr(a.display_key) < tr(b.display_key))
	for weapon in _shown:
		_list.add_item(tr(weapon.display_key), weapon.icon)
	if not _shown.is_empty():
		_list.select(0)
	_show_card()

func _show_card(_ignored: Variant = null) -> void:
	_card.weapon = _picked()
	_card.queue_redraw()

func _refresh_rack(_ignored: Variant = null) -> void:
	_rack.clear()
	var holder := _holder()
	for weapon in holder.weapons:
		var row := _rack.add_item(tr(weapon.display_key), weapon.icon)
		_rack.set_item_custom_fg_color(row, CardCanvas.tier_color(weapon).lightened(0.25))
	_rack_title.text = "Carried %d/%d   (click to remove)" % [holder.weapons.size(), holder.weapon_slots()]

func _build(sheet: StatSheet) -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.05, 0.8)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var look := Theme.new()
	look.default_font_size = 22
	var columns := HBoxContainer.new()
	columns.theme = look
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 90)
	columns.add_theme_constant_override("separation", 30)
	add_child(columns)

	var left := _column(columns, 1.5)
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 12)
	left.add_child(filters)
	_search = LineEdit.new()
	_search.placeholder_text = "Search"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(_refresh_list)
	# Down from the search goes into the list, ENTER takes the first match.
	_search.text_submitted.connect(func(_text: String) -> void: _add(1))
	filters.add_child(_search)
	_kind = _options(filters, KINDS)
	var tiers: Array[String] = []
	for tier in TIER_NAMES:
		tiers.append("Tier " + tier)
	_tier = _options(filters, tiers)

	_list = _item_list(left)
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.max_columns = 3
	_list.fixed_column_width = 290
	_list.item_selected.connect(_show_card)
	_list.item_activated.connect(func(_index: int) -> void: _add(1))

	var right := _column(columns, 1.0)
	_player = _options(right, [])
	_player.item_selected.connect(_refresh_rack)
	_card = Card.new()
	_card.stat_sheet = sheet
	_card.custom_minimum_size = Vector2(0.0, 285.0)
	right.add_child(_card)
	var adding := _row(right)
	_button(adding, "Add", _add.bind(1))
	_button(adding, "Fill every free slot", _add.bind(64))

	_rack_title = Label.new()
	right.add_child(_rack_title)
	_rack = _item_list(right)
	_rack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rack.item_clicked.connect(func(index: int, _at: Vector2, _which: int) -> void: _remove(index))
	var carrying := _row(right)
	_keep = CheckBox.new()
	_keep.text = "Start every run with these"
	_keep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keep.button_pressed = not remembered_rack().is_empty()
	carrying.add_child(_keep)
	_button(carrying, "Drop all", _clear)

	var going := _row(right)
	var label := Label.new()
	label.text = "Wave"
	going.add_child(label)
	_wave = SpinBox.new()
	_wave.min_value = 1
	going.add_child(_wave)
	_button(going, "Fight it", _go.bind(false))
	_button(going, "Shop after it", _go.bind(true))
	_new_only = CheckBox.new()
	_new_only.text = "Shop sells only new content (nothing from content/old)"
	_new_only.toggled.connect(func(on: bool) -> void:
		for shop in run.shops:
			shop.new_only = on)
	right.add_child(_new_only)
	var saved := ConfigFile.new()
	if saved.load(SAVE_PATH) == OK:
		_new_only.button_pressed = saved.get_value("shop", "new_only", false)
	var ground := _row(right)
	var floor_label := Label.new()
	floor_label.text = "Floor"
	ground.add_child(floor_label)
	_floor = _options(ground, [])
	_floor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_floor.item_selected.connect(func(index: int) -> void:
		_game.use_floor(load(_game.world_data.floor_paths[index])))
	var money := _row(right)
	_button(money, "+%d scrap" % GRANT, func() -> void: _holder().add_currency(GRANT))
	_button(money, "Close", close)

func _column(parent: Control, share: float) -> VBoxContainer:
	var made := VBoxContainer.new()
	made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	made.size_flags_stretch_ratio = share
	made.add_theme_constant_override("separation", 14)
	parent.add_child(made)
	return made

func _row(parent: Control) -> HBoxContainer:
	var made := HBoxContainer.new()
	made.add_theme_constant_override("separation", 12)
	parent.add_child(made)
	return made

func _item_list(parent: Control) -> ItemList:
	var made := ItemList.new()
	made.fixed_icon_size = Vector2i(48, 48)
	made.allow_reselect = true
	parent.add_child(made)
	return made

func _options(parent: Control, names: Array[String]) -> OptionButton:
	var made := OptionButton.new()
	for one in names:
		made.add_item(one)
	made.item_selected.connect(_refresh_list)
	parent.add_child(made)
	return made

func _button(parent: Control, title: String, action: Callable) -> void:
	var made := Button.new()
	made.text = title
	made.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	made.pressed.connect(action)
	parent.add_child(made)
