extends Node2D

## Vertical slice: arena, one player, chasing enemies, contact damage, death.
##
## Also the only place that knows how a model is paired with a node: the spawner
## builds the model and injects it. Nodes never create their own.

const CHARACTER_SCENE := preload("res://scenes/actors/character.tscn")
const ENEMY_SCENE := preload("res://scenes/actors/enemy.tscn")

## How much of a floor's wall the camera shows past the line, in world units.
const WALL_VIEW := 64.0
## The wall's own rolls, so a floor with walls moves no other cosmetic one.
const WALL_SUB_STREAM := 1

## Asked of whoever owns this scene, so the lobby can rebuild the run with the
## SAME roster instead of reloading the tree and losing who was playing.
##
## Falls back to reload_current_scene() when nobody is listening, which keeps
## main.tscn independently launchable - every capture command in CLAUDE.md
## points straight at it, and none of them should need a lobby.
signal restart_requested

@export var world_data: WorldData

## The character everybody plays when the lobby has not said otherwise. Kept as
## a single export precisely so main.tscn stays launchable on its own - every
## capture command in CLAUDE.md points straight at it and none of them should
## need a select screen in front.
@export var character_data: CharacterData
@export var wave_table: WaveTable
@export var shop_data: ShopData
@export var stat_sheet: StatSheet

## Which weapon classes exist and what holding several is worth. Injected into
## every player model, because core/ may not load content itself.
@export var weapon_classes: WeaponClassSet

## Local co-op, up to four. Player 0 takes keyboard and the first gamepad;
## the rest take a gamepad each.
@export_range(1, 4) var player_count: int = 1

## Which device drives which player: -1 is the keyboard, 0 and up are gamepads,
## one entry per player in order.
##
## An ARRAY rather than a rule, because no rule survives contact with a real
## couch. Three pads and one keyboard is an ordinary case, and deriving the
## device from the player index cannot express it - the keyboard player and the
## first pad player collide on the same slot. Left empty, it falls back to the
## old behaviour so nothing has to be authored to launch.
##
## This is the placeholder for a join flow, which is still a known gap: the real
## version assigns a device when somebody presses a button to join.
@export var player_devices: Array[int] = []

## Which character each player is playing, index-aligned with player_devices and
## injected by the lobby's select screen.
##
## An ARRAY beside character_data rather than instead of it, exactly as
## player_devices sits beside its own fallback: a short or empty list means the
## run was not composed by a lobby, and every player it does not name keeps the
## authored character. A run is therefore never half-described - which is the
## whole reason the lobby owns the run and not the other way round.
@export var player_characters: Array[CharacterData] = []

## What happens to a player who runs out of health. A permadeath challenge is
## this dropdown and nothing else - see RunTypes.DeathRule.
@export var death_rule: RunTypes.DeathRule = RunTypes.DeathRule.REVIVE_NEXT_WAVE

## Share of max HP a revived player stands up on. Exposed alongside death_rule
## because the two are one decision: a rule that revives and a cost of being
## revived. Leaving this reachable only from core/ made half the knob authored
## and half of it welded shut.
@export_range(0.05, 1.0, 0.05) var revive_hp_fraction: float = 0.5

## 0 draws a fresh seed every run. A FIXED value makes a run reproducible, which
## is what every A/B capture in this repo depends on - the co-op scaling
## measurement and the camera framing comparison are both worthless without it.
## Keep it set while developing; ship with 0.
##
## RESTART OBEYS THIS AND DOES NOT WORK AROUND IT. Reloading the scene reads the
## export again, so a fixed seed replays the same run - which is what a fixed
## seed is for: dying on wave 4 and immediately trying that exact wave 4 again.
## A restart that quietly reseeded would take away the only tool for retrying
## one situation, and the way to get a different run is already the authored 0.
@export var run_seed: int = 0

var run: RunModel
var players: Array[Character] = []

## Player 0. Kept for the debug readout and the scripted capture runs.
var player: Character

## Players driven in a circle by the capture runs. One entry per player rather
## than a single flag, because the interesting co-op states need different
## players doing different things at once.
## Used when neither the WaveEntry nor the WaveTable names a pattern. Without
## it, a table authored before patterns existed would spawn nothing at all and
## never say why.
var _fallback_pattern: SpawnPattern = SpawnRing.new()

## Used when a SPAWN REQUEST names no pattern of its own. Scatter rather than
## ring, because a request has an anchor and a wave does not: something splitting
## belongs where it split, while a wave belongs off screen.
var _request_pattern: SpawnPattern = SpawnScatter.new()

## Capture only. 0 leaves RunModel's own value alone.
var _forced_intermission: float = 0.0
var _capture_shop_owned: bool = false
var _capture_shop_menu: bool = false
var _capture_shop_tile: int = 0

## Capture only, in seconds from startup.
##
## A LIST because each entry TOGGLES: repeating the flag is what makes resuming
## observable at all. One entry freezes the run and every shot after it reads
## the same numbers, which proves nothing about getting going again.
var _capture_pause_at: Array[float] = []

## Capture only, seconds from startup. 0 is off.
var _capture_restart_at: float = 0.0

## Capture only. Items handed to every player before the first wave, by res://
## path, so an item's behaviour can be observed at all. 1 is the ordinary start.
var _capture_items: PackedStringArray = []
var _capture_start_wave: int = 1
## Capture only. The floor to draw on, or empty for the one the seed picks.
var _capture_floor: String = ""
var _test_rack: Array[WeaponData] = []

## Running tallies for the capture state line: how many explosions have gone off
## and how many things they caught between them.
var _blasts: int = 0
var _blast_victims: int = 0
var _fuses_lit: int = 0
## Lingering patches laid, and times lightning jumped.
var _zones_laid: int = 0
var _arcs: int = 0

## And how many spawn REQUESTS were drained, against how many entities they put
## down. A hive is otherwise indistinguishable from an ordinary wave arrival:
## both just make the enemy count climb.
var _spawn_requests: int = 0
var _spawned: int = 0

## How many groups have been placed, handed to every pattern as SpawnContext.turn
## so SpawnBurrow can take the players in turn. Counted here because a pattern
## is a .tres the whole run shares.
var _spawn_turn: int = 0

## Mounds dug and creatures let out of them. A mound lasts a second, so a
## screenshot cannot tell one from a build that has none - and a mound nobody
## listens to lets nothing out, which only the second number shows.
## The floor this run is drawn on, its walls, and the mounds its enemies dig out of.
var _floor: FloorData = null
var _wall_seed: int = 1
var _burrows_dug: int = 0
var _burrows_released: int = 0
var _burrows_smothered: int = 0
## Creatures thrown along an arc (SpawnToss) and how many have landed - one in
## the air is a picture, and the count is what says it ever came down.
var _tossed: int = 0
var _tosses_landed: int = 0

## Larvae that HATCHED - lived long enough to turn into something else - against
## those that are still waiting. A hatch looks like any other arrival in the
## enemy count, and a larva killed in time looks the same as one that never
## hatched at all, so only this can say the clock ran out.
var _hatches: int = 0

## Pickups actually walked over. Against how many are lying about, it is the
## number that says whether the loop works: scrap nobody collects is currency
## the run silently never paid out.
var _collected: int = 0

## How many times this process has restarted. STATIC because the whole point of
## a restart is that everything else is thrown away - an instance variable would
## come back as 0 and --capture-restart would reload for ever.
static var _restarts: int = 0

var _circling: Array[Character] = []

## Players driven straight at the nearest enemy by --capture-chase. Kept apart
## from _circling because the two are different questions: one is "does the
## swarm hold together", the other is "can this be caught at all".
var _chasing: Array[Character] = []
var _elapsed: float = 0.0

## Radians per second the circling players turn at. Speed divided by this is the
## radius they trace, and the radius decides whether they kite or get eaten:
## at 1.6 it is ~137 units, tight enough to stay inside the swarm, which is what
## makes --capture-circle a separation test. --capture-downed needs the opposite
## and turns slower, so the survivors outrun the horde long enough for the wave
## to end and the revive to happen on camera.
var _circle_rate: float = 1.6

@onready var _arena: Arena = $Arena
@onready var _actors: Node2D = $Actors
## Under Actors in the tree: a mound is part of the ground, below whatever stands
## or lies on it.
@onready var _mounds: Node2D = $Mounds
## Between the two: blood lies on the ground, and under whatever lies there too.
@onready var _blood: BloodMarks = $Blood
var _numbers := DamageNumbers.new()
@onready var _camera: ArenaCamera = $Camera2D
@onready var _hud: Hud = $Hud
@onready var _shop_screen: ShopScreen = $ShopScreen
@onready var _pause_screen: PauseScreen = $PauseScreen

func _ready() -> void:
	DebugCapture.keep_windowed_when_capturing()
	if OS.get_cmdline_user_args().has("--balance-trace"):
		balance_probe = preload("res://scenes/balance_probe.gd").new()
		var path := "user://balance_%d_%d.jsonl" % [Time.get_unix_time_from_system(), Time.get_ticks_msec()]
		balance_probe.trace = FileAccess.open(path, FileAccess.WRITE)
		if balance_probe.trace == null:
			push_error("Cannot write balance trace: " + error_string(FileAccess.get_open_error()))
		else:
			print("Balance trace ", ProjectSettings.globalize_path(path))
	# Capture runs override the scene's player count, so a co-op state can be
	# photographed without editing main.tscn for every run and remembering to
	# put it back.
	for arg in OS.get_cmdline_user_args():
		if arg == "--balance-standard":
			character_data = load("res://content/old/characters/standard_unit.tres")
		elif arg.begins_with("--balance-rack="):
			for id in arg.trim_prefix("--balance-rack=").split(",", false):
				var path := ShopEntryData.path_of("weapons", id)
				if not id.is_valid_identifier() or not ResourceLoader.exists(path):
					push_error("Unknown test weapon " + id)
					continue
				_test_rack.append(load(path))
		elif arg.begins_with("--capture-players="):
			player_count = clampi(int(arg.substr("--capture-players=".length())), 1, 4)
		# Framing is a feel decision that cannot be settled from a table, so it
		# has to be A/B-able: same seed, same scripted motion, same shot timings,
		# one variable changed. Both knobs are needed because group_margin caps
		# how far default_zoom can actually go - see ArenaCamera.
		elif arg.begins_with("--capture-zoom="):
			_camera.default_zoom = float(arg.substr("--capture-zoom=".length()))
		elif arg.begins_with("--capture-margin="):
			_camera.group_margin = float(arg.substr("--capture-margin=".length()))
		elif arg == "--capture-shop-menu":
			# Parks the cursor AND opens the tile menu on it.
			_capture_shop_owned = true
			_capture_shop_menu = true
		elif arg.begins_with("--capture-shop-tile="):
			# Which tile in the owned strip to park on. Without it only the FIRST
			# one is ever photographed, and the first one is always a weapon - so
			# no item's derived description has ever been looked at on screen.
			_capture_shop_owned = true
			_capture_shop_tile = maxi(0, int(arg.substr("--capture-shop-tile=".length())))
		elif arg == "--capture-shop-owned":
			# A UI state that needs input cannot otherwise be photographed at
			# all, which is a real hole in how this repo verifies the scene
			# layer. This parks every shop cursor on the owned strip instead.
			_capture_shop_owned = true
		elif arg.begins_with("--capture-intermission="):
			# The shop phase is four seconds, which is not long enough to
			# reliably photograph. Holding it open is the only way to read the
			# panel at each player count.
			_forced_intermission = float(arg.substr("--capture-intermission=".length()))
		elif arg.begins_with("--capture-pause="):
			# Same hole as --capture-shop-owned: a screen that only opens when
			# somebody presses a button cannot be photographed by a run with
			# nobody at the controls.
			_capture_pause_at.append(float(arg.substr("--capture-pause=".length())))
		elif arg.begins_with("--capture-restart="):
			_capture_restart_at = float(arg.substr("--capture-restart=".length()))
		elif arg.begins_with("--capture-item="):
			# The same hole as --capture-shop-owned, one layer down: an item's
			# BEHAVIOUR cannot be photographed at all, because the only way to
			# hold one is to buy it and a scripted player never presses anything.
			# Twenty-six authored items and not one of them observable in a run.
			_capture_items.append(arg.substr("--capture-item=".length()))
		elif arg.begins_with("--capture-floor="):
			_capture_floor = "res://content/floors/%s.tres" % arg.trim_prefix("--capture-floor=")
		elif arg.begins_with("--capture-wave="):
			# Everything authored past wave 3 is unreachable in a capture: the
			# run would have to be played for minutes, by nobody. This starts it
			# at wave N with wave N's budget, curve and roster.
			_capture_start_wave = maxi(1, int(arg.substr("--capture-wave=".length())))

	run = RunModel.new(run_seed, world_data, wave_table)
	run.death_rule = death_rule
	run.revive_hp_fraction = revive_hp_fraction
	run.shop_data = shop_data
	# A capture run has nobody to press ready, so it would sit in the shop
	# forever. Any capture gets a default; --capture-intermission overrides it.
	if _forced_intermission > 0.0:
		run.auto_intermission = _forced_intermission
	elif OS.get_cmdline_user_args().has("--capture"):
		run.auto_intermission = 3.0
	run.wave_ended.connect(_on_wave_ended)
	run.run_ended.connect(_on_run_ended)
	_wall_seed = run.rng.randi_in(RunRandom.Stream.VISUALS, 1, 0x7fffffff, WALL_SUB_STREAM)
	var picked := world_data.pick_floor(run.rng) if world_data != null else null
	_camera.bind(run.world)
	use_floor(load(_capture_floor) as FloorData if not _capture_floor.is_empty() else picked)
	add_child(_numbers)

	for index in player_count:
		players.append(_spawn_player(index))
	player = players[0]

	# After the players exist, so every panel has a model to read from the
	# first frame instead of drawing an empty corner for one.
	var models: Array[EntityModel] = []
	for entry in players:
		models.append(entry.model)
	_hud.bind(run, models)
	_shop_screen.bind(run, players, stat_sheet)
	if _capture_shop_owned:
		_shop_screen.park_cursor_on_owned(_capture_shop_menu, _capture_shop_tile)

	# Every device, because the pause menu is one menu for the whole couch - see
	# PauseScreen for why it is not owned by whoever opened it.
	var inputs: Array[PlayerInput] = []
	for entry in players:
		inputs.append(entry.input)
	var names := PackedStringArray()
	for index in players.size():
		names.append(tr(_character_for(index).display_key))
	_pause_screen.bind(run, inputs, stat_sheet, names)
	_pause_screen.restart_requested.connect(_restart)
	_pause_screen.quit_requested.connect(_quit)

	# Straight onto the model, because start_wave() increments it: the run then
	# begins at wave N with wave N's budget, duration and entry list, rather than
	# playing four minutes of wave 1 to reach anything authored later.
	if _capture_start_wave > 1:
		run.wave_number = _capture_start_wave - 1

	if DebugMenu.is_available():
		var menu := DebugMenu.new()
		add_child(menu)
		menu.bind(self, run, _pause_screen, shop_data, stat_sheet)

	run.start_wave()
	print("wave %d started, boss=%s, duration=%.0fs, restarts=%d" % [
		run.wave_number, run.spawn_boss_this_wave, run.director.duration, _restarts
	])

	_schedule_capture_events()
	_maybe_start_capture()

## Draws the arena on this floor from now on. At the start of a run, and whenever
## the debug menu asks.
func use_floor(floor_data: FloorData) -> void:
	_floor = floor_data
	_arena.bind(run.world, _floor, _wall_seed)
	_camera.edge_margin = WALL_VIEW if _floor != null and _floor.walls != null else 0.0

func current_floor() -> FloorData:
	return _floor

# --- restart ---------------------------------------------------------------

## A scene reload, which is only honest because nothing outlives the scene:
## there are no autoloads and every model hangs off the RunModel built in
## _ready. The day something does outlive it, this starts leaking state into
## the next run silently, which is why it is worth writing down.
func _restart() -> void:
	print("restart requested on wave %d, phase=%s" % [run.wave_number, _phase_name()])
	_restarts += 1
	# Unpaused FIRST. The flag lives on the TREE, not on the scene, so it
	# survives a reload and the fresh run would come up frozen with nothing on
	# screen to say why.
	get_tree().paused = false

	# The lobby rebuilds this node with the roster it still holds. Reloading the
	# whole tree would take the lobby with it and every player would have to
	# join again after every death, which is the opposite of what a restart is
	# for during a play-test.
	if not restart_requested.get_connections().is_empty():
		restart_requested.emit()
		return

	get_tree().reload_current_scene()

func _quit() -> void:
	get_tree().paused = false
	get_tree().quit()

## Capture only. Both of these exist because a screen reached by pressing a
## button is invisible to a run with nobody pressing anything.
func _schedule_capture_events() -> void:
	# request_toggle rather than open: the capture has to go through the same
	# gate the button does, or it can photograph a state no player could reach.
	for at in _capture_pause_at:
		if at > 0.0:
			get_tree().create_timer(at).timeout.connect(_pause_screen.request_toggle)
	# Once per process. Without the guard the reloaded scene reads the same
	# command line and restarts again, for ever.
	if _capture_restart_at > 0.0 and _restarts == 0:
		get_tree().create_timer(_capture_restart_at).timeout.connect(_restart)

var balance_probe: RefCounted

func _physics_process(delta: float) -> void:
	if run == null:
		return
	if balance_probe != null:
		var size := _camera.visible_world_size()
		balance_probe.sample(self, Rect2(_camera.global_position - size * 0.5, size), _burrows_smothered, _burrows_released)
	for group in run.advance_wave(delta):
		_spawn_group(group)

## The wave ends on its timer, so whatever is still standing is cleared rather
## than left for the player to hunt down one straggler at a time.
func _on_wave_ended(_wave_number: int) -> void:
	_clear_field()
	print("wave %d ended, currency=%d" % [run.wave_number, player.model.get_currency() if is_instance_valid(player) else 0])

## The debug menu's way to any wave, or to the shop that follows it.
func debug_go_to(wave: int, to_shop: bool) -> void:
	_clear_field()
	run.debug_go_to(wave, to_shop)

func _clear_field() -> void:
	for node in get_tree().get_nodes_in_group(&"enemies"):
		(node as Node).queue_free()
	# And whatever is still digging: a creature let out after the wave ended
	# would stand in the shop phase with nothing clearing it.
	for node in get_tree().get_nodes_in_group(BurrowMark.GROUP):
		(node as Node).queue_free()
	# The players' own turrets and puddles go with the wave they were laid in.
	for group: StringName in [Summon.GROUP, ZoneMark.GROUP]:
		for node in get_tree().get_nodes_in_group(group):
			(node as Node).queue_free()
	# And whatever is still in the air, for the same reason.
	for node in get_tree().get_nodes_in_group(TossMark.GROUP):
		(node as Node).queue_free()
	# Whatever nobody walked out for is gone. That is the decision the drop
	# exists to pose, and sweeping it up here for free would remove it.
	for node in get_tree().get_nodes_in_group(Pickup.GROUP):
		(node as Node).queue_free()

## The corpses stay on the floor - clearing them would undo the whole point of
## not freeing a downed player. Only the horde is cleared.
func _on_run_ended(outcome: RunTypes.Outcome) -> void:
	for node in get_tree().get_nodes_in_group(&"enemies"):
		(node as Node).queue_free()
	print("run ended: %s on wave %d" % [
		"VICTORY" if outcome == RunTypes.Outcome.VICTORY else "DEFEAT", run.wave_number
	])

## Which chassis player `index` is in. The lobby's answer when it gave one, the
## authored fallback otherwise - see player_characters.
func _character_for(index: int) -> CharacterData:
	if index < player_characters.size() and player_characters[index] != null:
		return player_characters[index]
	return character_data

func _spawn_player(index: int) -> Character:
	var character := _character_for(index)
	var model := EntityModel.new(character)
	# Before any weapon arrives, so the starting loadout is counted too - though
	# the recompute is idempotent either way.
	model.weapon_classes = weapon_classes
	run.add_player(model)

	_watch(model)

	var node := CHARACTER_SCENE.instantiate() as Character
	# bind() before add_child(): _ready() sizes the colliders from the data.
	node.bind(model, character, run.world)
	node.player_index = index

	node.input = _device_for(index)
	node.motion = MotionSource.FromInput.new(node.input)

	# Spread them out so they do not start stacked on one another.
	node.position = (
		Vector2.ZERO
		if player_count == 1
		else Vector2.RIGHT.rotated(TAU * float(index) / float(player_count)) * 120.0
	)
	_actors.add_child(node)

	# Granted through the normal inventory path, so they show in the owned strip,
	# describe themselves like any purchase and can be sold.
	for item in character.starting_items:
		if item != null:
			model.add_item(item)

	# And whatever a capture run asked for, through the same door - so what is
	# photographed is an item being HELD, not a special case pretending to be one.
	for path in _capture_items:
		var granted := load(path) as ItemData
		if granted == null:
			push_error("--capture-item: %s is not an ItemData" % path)
			continue
		model.add_item(granted)

	# Same for the loadout, and from the CHARACTER rather than from an export on
	# this scene. The rack in the hands follows the model, so nothing here has to
	# tell the view about them.
	var rack := character.starting_weapons if _test_rack.is_empty() else _test_rack
	if index == 0 and DebugMenu.is_available() and not DebugMenu.remembered_rack().is_empty():
		rack = DebugMenu.remembered_rack()
	for weapon_data in rack:
		if weapon_data != null:
			model.add_weapon(weapon_data)

	return node

## Places a whole group at once, asking its SpawnPattern where.
##
## The pattern lives in core/ and takes plain numbers, so this stays the only
## place that knows a camera exists. It is also why the group survives as a
## group: one call, one anchor, the cluster arrives together.
## Authored assignment when there is one, otherwise the old rule: player 0 takes
## the keyboard AND the first pad, everyone after takes the pad matching their
## index.
##
## That fallback is exactly what player_devices exists to escape - it cannot
## express three pads and one keyboard, because the keyboard player is also
## holding pad 0. It stays only so the game launches with nothing authored.
func _device_for(index: int) -> PlayerInput:
	if index < player_devices.size():
		var id: int = player_devices[index]
		# Only the keyboard player also answers to the keyboard; giving it to a
		# second player would have two of them move on the same key.
		return PlayerInput.new(id, id == PlayerInput.KEYBOARD)

	if index == 0:
		return PlayerInput.new(0, true)
	return PlayerInput.new(index, false)

func _spawn_group(group: SpawnGroup) -> void:
	if group == null or group.enemy == null:
		return

	var pattern: SpawnPattern = group.pattern if group.pattern != null else _fallback_pattern
	var context := _spawn_context()
	context.turn = _spawn_turn
	_spawn_turn += 1
	var burrow := pattern as SpawnBurrow
	for spot in pattern.positions(context, group.count, run.rng):
		var point := run.world.clamp_body(spot, group.enemy.footprint())
		if burrow != null and _floor != null and not _floor.mounds.is_empty():
			_dig(group.enemy, point, burrow)
		else:
			_spawn_enemy(group.enemy, point)

## A creature that digs out of the ground: a mound now, the creature when the
## mound lets it out. Each one picks its own mound from the run's floor, so a group of three is three
## different heaps of earth rather than one picture stamped three times.
func _dig(enemy_data: EnemyData, at: Vector2, burrow: SpawnBurrow) -> void:
	var arrival := BurrowArrival.new(enemy_data, at, _floor.pick_mound(run.rng), burrow.release_frame,
		burrow.stamp_radius, burrow.rewind_speed, burrow.warning_time)
	var mark := BurrowMark.new()
	mark.setup(arrival)
	mark.released.connect(_on_burrow_released)
	mark.smothered.connect(func(_arrival: BurrowArrival) -> void:
		_burrows_smothered += 1)
	_mounds.add_child(mark)
	_burrows_dug += 1

func _on_burrow_released(arrival: BurrowArrival) -> void:
	_burrows_released += 1
	_spawn_enemy(arrival.enemy, arrival.point)

## A creature thrown out of whoever asked: a picture on an arc now, the creature
## when it lands where its shadow is.
func _toss(enemy_data: EnemyData, from: Vector2, to: Vector2, toss: SpawnToss) -> void:
	var mark := TossMark.new()
	mark.setup(TossArrival.new(enemy_data, from, to, toss))
	mark.landed.connect(_on_toss_landed)
	_actors.add_child(mark)
	_tossed += 1

func _on_toss_landed(arrival: TossArrival) -> void:
	_tosses_landed += 1
	_spawn_enemy(arrival.enemy, arrival.to)

## Rebuilt per spawn event rather than cached. A stale view rectangle would
## place a group against a frame the camera has already left, which at speed
## puts them on screen.
func _spawn_context() -> SpawnContext:
	var context := SpawnContext.new()
	context.view_centre = _camera.global_position
	context.view_size = _camera.visible_world_size()
	context.world = run.world

	# LIVING players only. An ambush aimed at a corpse would arrive nowhere
	# near the people still playing.
	var living := PackedVector2Array()
	for entry in players:
		if is_instance_valid(entry) and entry.model != null and entry.model.is_alive:
			living.append(entry.global_position)
			context.player_velocities.append(entry.velocity)
	context.player_positions = living

	return context

func _spawn_enemy(enemy_data: EnemyData, at: Vector2) -> Enemy:
	if enemy_data == null:
		return null

	var model := EntityModel.new(enemy_data)
	model.rng = run.rng
	if balance_probe != null:
		model.hit_observer = balance_probe.record_hit.bind(enemy_data.display_key)
	# Registered where it is created. There is no unregister and there cannot be
	# one forgotten: the census holds weakrefs and prunes itself.
	run.census.register(model)
	_watch(model, enemy_data)

	var node := ENEMY_SCENE.instantiate() as Enemy
	# No target assigned: the enemy picks the nearest living player itself, and
	# keeps re-picking as they move apart.
	node.bind(model, enemy_data, run.world)
	# Through the model, exactly as a character's loadout is, so the rack in the
	# mandibles follows the same path the rack in the hands does.
	for weapon_data in enemy_data.carried_weapons():
		model.add_weapon(weapon_data)
	node.position = at
	node.blood = _blood
	node.hatched.connect(func() -> void: _hatches += 1)
	_actors.add_child(node)
	return node

## THE ONE DOOR a model comes through to be seen and heard by this scene.
##
## Every path that builds a model hands it here - the player spawner, the enemy
## spawner, and whatever spawns things next - so "what the view has to know about
## a model" is stated once instead of remembered at each site.
##
## The failure this exists to prevent is not somebody unplugging a signal, which
## would be visible. It is a NEW way of putting something into the world - a
## second scene hosting a run, a save being restored, an enemy placed by hand -
## that quietly does not wire it. Everything still runs; enemies simply stop
## dropping anything and the run's income falls with no error anywhere.
##
## Wired HERE rather than inside Actor, because this file is already the only
## place that knows how a model is paired with a node, and an actor that has to
## know what an explosion looks like has to be taught again for every new kind of
## area effect. Both connections listen to the MODEL, so an explosion or a drop
## whose owner has already been freed still lands.
##
## (This replaces two separate helpers, one per signal. They were split because a
## blast has already happened while a spawn has not - which is a real difference
## and is still written down where each is handled. It is not a difference worth
## two things to remember at every call site.)
##
## CENSUS REGISTRATION IS DELIBERATELY NOT HERE. That is a model fact with its
## own homes - RunModel.add_player for players, _spawn_enemy for enemies - and
## doing it here as well would register a player TWICE, which puts them in the
## census twice and lets one explosion hit them twice.
func _watch(model: EntityModel, enemy_data: EnemyData = null) -> void:
	model.blast_resolved.connect(_on_blast_resolved)
	model.fuse_lit.connect(_on_fuse_lit)
	model.spawn_requested.connect(_on_spawn_requested.bind(enemy_data != null))
	model.zone_laid.connect(_on_zone_laid)
	model.arc_struck.connect(_on_arc_struck)
	# Only what is done TO the horde. The id and not the model: a model bound into
	# its own signal would never be freed.
	if enemy_data != null:
		model.damage_landed.connect(
			_numbers.add.bind(model.get_instance_id(), enemy_data.drawn_radius() + 14.0))

## Parented to the actor layer rather than to whoever set it off: a flash must
## outlive the bug that burst, and a bug that bursts is freed the same frame.
func _on_blast_resolved(event: BlastEvent) -> void:
	if event == null or event.radius <= 0.0:
		return

	# Counted for the capture state line. An explosion is over in a third of a
	# second, so a screenshot taken between two of them is indistinguishable from
	# a build where nothing explodes at all - and both look completely fine.
	_blasts += 1
	_blast_victims += event.victims.size()

	var flash := BlastFlash.new()
	flash.setup(event)
	_actors.add_child(flash)

## A blast that lingers: the patch on the floor, which also burns its clock down.
func _on_zone_laid(zone: BlastZone) -> void:
	_zones_laid += 1
	var mark := ZoneMark.new()
	mark.setup(zone)
	_actors.add_child(mark)

## Lightning that has already jumped.
func _on_arc_struck(path: PackedVector2Array, tint: Color) -> void:
	_arcs += 1
	var flash := BeamFlash.new()
	flash.setup(path, 6.0, tint, true, 0.14)
	_actors.add_child(flash)

## A blast with a fuse: the warning, which also burns the fuse down. Without
## this node the explosion never happens at all - see the table in CLAUDE.md.
##
## The corpse's death clips and the way it faced are read off its actor while
## it still exists: the usual source is a bug dying THIS frame, whose node is
## freed at the end of it.
func _on_fuse_lit(fuse: BlastFuse) -> void:
	_fuses_lit += 1
	var warning := FuseWarning.new()
	# Only a CORPSE plays its death clips. A living source - a creature laying a
	# strike under its prey - stays where it is, and its fuse draws the mark alone.
	var corpse: Actor = null
	for child in _actors.get_children() if not fuse.source.is_alive else []:
		var actor := child as Actor
		if actor != null and actor.model == fuse.source:
			corpse = actor
			break
	var creature := corpse.data as EnemyData if corpse != null else null
	if creature != null:
		var clip := creature.fuse_clip if creature.fuse_clip != null else creature.burst_clip
		warning.setup(fuse, creature.fuse_clip, creature.burst_clip,
			corpse.mirror_for(clip) if clip != null else 1.0)
	else:
		warning.setup(fuse)
	_actors.add_child(warning)

## Where a request stops being data and becomes nodes.
##
## THE ONLY PLACE that knows a SpawnRequest turns into a scene, which is what
## lets core/ ask for entities without ever naming one. The dispatch is on the
## DATA type rather than on anything the request carries, so a pickup or a turret
## arriving here later is a branch in this function and nothing else anywhere.
func _on_spawn_requested(request: SpawnRequest, enemy_source: bool) -> void:
	if request == null or request.data == null or request.count <= 0:
		return

	_spawn_requests += 1
	_spawned += request.count

	# Placed by the same axis a wave is - see SpawnPattern. The context is the
	# ordinary one with the requester's position filled in, so a request can be
	# authored to arrive on a ring or as an ambush instead with no code here.
	var context := _spawn_context()
	context.anchor = request.origin

	var pattern := request.pattern if request.pattern != null else _request_pattern
	var points := pattern.positions(context, request.count, run.rng)

	# THE ONE BRANCH the channel has, and it is on the DATA TYPE. Everything
	# above this line - the effect, the request, the placement - is the same code
	# for a splitter's children and for the scrap a corpse leaves behind.
	var enemy_data := request.data as EnemyData
	if enemy_data != null:
		# DEFERRED, because a death spawn usually arrives from inside a physics
		# callback - a bullet's area_entered kills the mother, her ON_DEATH asks
		# for young - and a body added then has its collision shape set while
		# the physics server is flushing queries, which it refuses (42 errors in
		# one Broodweaver capture). A hatch arrives from _physics_process and
		# would be safe either way; deferring both keeps one path.
		# A toss flies first and is built on landing, from _physics_process.
		var toss := pattern as SpawnToss
		for spot in points:
			var point := run.world.clamp_body(spot, enemy_data.footprint())
			if toss != null:
				_toss.call_deferred(enemy_data, request.origin, point, toss)
			else:
				_spawn_enemy.call_deferred(enemy_data, point)
		return

	var pickup_data := request.data as PickupData
	if pickup_data != null:
		for point in points:
			if not enemy_source:
				_spawn_pickup(pickup_data, point)
				continue
			# Above 1 it is a piece for certain and a chance of another beside it.
			var left := wave_table.scrap_chance(run.wave_number)
			while left > 0.0:
				if run.rng.chance(RunRandom.Stream.DROPS, minf(1.0, left), 71):
					_spawn_pickup(pickup_data, point + Vector2(18.0 * ceilf(left - 1.0), 0.0))
				left -= 1.0
		return

	push_error(
		"SpawnRequest for %s, which nothing here knows how to build"
		% request.data.display_key
	)

## Largest gap between where an actor IS and where its model says it is.
##
## The number that says whether core/ can do geometry at all. Everything spatial
## in core/ - the census, a status spreading off a corpse, an explosion - reads
## EntityModel.world_position, and nothing in the running game wrote it: every
## entity sat at the origin, so "within 90 units" was true of the whole arena and
## burn spread to three arbitrary enemies at any distance. A screenshot cannot
## show that and neither can a count, because both look exactly right.
##
## 0 means the view is publishing. Anything else is the old bug returning.
func _max_position_drift() -> float:
	var worst := 0.0
	for child in _actors.get_children():
		var actor := child as Actor
		if actor == null or actor.model == null:
			continue
		worst = maxf(worst, actor.global_position.distance_to(actor.model.world_position))
	return worst

## Scrap on the floor. Grouped so the end of a wave can sweep away what nobody
## collected - uncollected currency is LOST, which is the entire reason walking
## out to get it is a decision.
func _spawn_pickup(pickup_data: PickupData, at: Vector2) -> Pickup:
	var node := Pickup.new()
	node.setup(pickup_data)
	node.position = at
	node.collected.connect(_on_pickup_collected)
	_actors.add_child(node)
	return node

## Routed through the RUN, which owns the rule about whose it is. The pickup
## reports a value and nothing else; who gets paid is not a property of a thing
## lying on the floor.
func _on_pickup_collected(value: int) -> void:
	_collected += 1
	run.credit_pickup(value)

func _count_pickups() -> int:
	return get_tree().get_nodes_in_group(Pickup.GROUP).size()

## Every enemy turn so far, summed. The state line prints it per enemy per
## second over the last interval.
func _total_enemy_turns() -> int:
	var total := 0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy != null:
			total += enemy.turns
	return total

func _total_enemy_deflections() -> int:
	var total := 0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy != null:
			total += enemy.deflections
	return total

func _total_enemy_flickers() -> int:
	var total := 0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy != null:
			total += enemy.flickers
	return total

## Fuses burning right now. A fuse lasts well under a second, so a screenshot
## alone cannot say whether one caught a warning or a build that has none.
func _count_burning_fuses() -> int:
	var count := 0
	for child in _actors.get_children():
		if child is FuseWarning and (child as FuseWarning).is_burning():
			count += 1
	return count

## Attack clips: how many enemies are in one NOW, how many of each have been
## started by the enemies still alive, and the furthest any of them moved inside
## one. A clip lasts a second or two, so a screenshot can show one playing but
## not which, nor whether the body stood still through it - which is the spec.
func _attack_clips() -> String:
	var now := 0
	var started := {}
	var moved := 0.0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy == null or enemy.model == null or not enemy.model.is_alive:
			continue
		if not enemy.playing_clip().is_empty():
			now += 1
		for sheet: String in enemy.clips_started:
			started[sheet] = int(started.get(sheet, 0)) + int(enemy.clips_started[sheet])
		moved = maxf(moved, enemy.clip_moved)
	var tally := ""
	var names := started.keys()
	names.sort()
	for sheet: String in names:
		tally += "%s%s%d" % ["" if tally.is_empty() else ",", sheet, started[sheet]]
	return "%d[%s]moved%.0f" % [now, tally, moved]

## Skittish creatures on the field, how many are fleeing, and their average
## distance to their player, as "N/F/D". A chaser closes to nothing; these
## should keep their distance and run when it shrinks - which no single
## screenshot can tell from creatures that simply have not arrived yet.
func _skittish() -> String:
	var count := 0
	var fleeing := 0
	var total := 0.0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy == null or not (enemy.behavior is SkittishBehavior) or enemy.target == null \
				or enemy.model == null or not enemy.model.is_alive:
			continue
		count += 1
		if enemy.movement_state.zone == SkittishBehavior.FLEEING:
			fleeing += 1
		total += enemy.global_position.distance_to(enemy.target.global_position)
	return "%d/%d/%d" % [count, fleeing, roundi(total / count) if count > 0 else 0]

## Meanderers on the field, how many stand mid-pause, and their average
## distance to their player, as "N/P/D". The distance should fall over a run -
## slowly, since every leg veers off the line - and P says the pauses happen,
## which a still frame cannot tell from a creature that simply stopped.
func _meanderers() -> String:
	var count := 0
	var paused := 0
	var total := 0.0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy == null or not (enemy.behavior is MeanderBehavior) or enemy.target == null \
				or enemy.model == null or not enemy.model.is_alive:
			continue
		count += 1
		if enemy.movement_state.zone == MeanderBehavior.PAUSED:
			paused += 1
		total += enemy.global_position.distance_to(enemy.target.global_position)
	return "%d/%d/%d" % [count, paused, roundi(total / count) if count > 0 else 0]

## Wanderers on the field and their average distance to the player, as "N/D".
## A chaser's distance shrinks to nothing; a wanderer's should not, and that
## difference is the whole behaviour - invisible in any single screenshot.
func _wanderers() -> String:
	var count := 0
	var total := 0.0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy == null or not (enemy.behavior is WanderBehavior) or enemy.target == null:
			continue
		count += 1
		total += enemy.global_position.distance_to(enemy.target.global_position)
	return "%d/%d" % [count, roundi(total / count) if count > 0 else 0]

## Chargers on the field, those standing in their wind-up and those mid-dash,
## as "N/W/D". Both
## phases last under a second, so only a number taken on the same frame as the
## picture can say which one a screenshot caught.
func _charge_phases() -> String:
	var chargers := 0
	var winding := 0
	var dashing := 0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy == null or not (enemy.behavior is ChargeBehavior):
			continue
		chargers += 1
		if enemy.movement_state.zone == ChargeBehavior.Phase.WINDUP:
			winding += 1
		elif enemy.movement_state.zone == ChargeBehavior.Phase.DASH:
			dashing += 1
	return "%d/%d/%d" % [chargers, winding, dashing]

## Enemy pairs sitting more than halfway inside each other - their centres
## closer than half the sum of their radii. gap= says how bad the WORST pair is;
## this says how many pairs are that bad, which is what tells a crowd from a blob.
func _count_deep_overlaps() -> int:
	var enemies: Array[Enemy] = []
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy != null and enemy.data != null:
			enemies.append(enemy)
	var deep := 0
	for i in enemies.size():
		for j in range(i + 1, enemies.size()):
			var reach := (enemies[i].data.collider_radius + enemies[j].data.collider_radius) * 0.5
			if enemies[i].global_position.distance_to(enemies[j].global_position) < reach:
				deep += 1
	return deep

## Overlapping enemy pictures drawn in the WRONG depth order: the one further
## down the screen - nearer the viewer - drawn underneath one further up. Each
## such pair is a bug that looks as if it walks over the top of another.
func _count_misdrawn_pairs() -> int:
	var enemies: Array[Enemy] = []
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy != null and enemy.data != null:
			enemies.append(enemy)
	var wrong := 0
	for i in enemies.size():
		for j in range(i + 1, enemies.size()):
			var a := enemies[i]
			var b := enemies[j]
			var reach := a.data.drawn_radius() + b.data.drawn_radius()
			if a.global_position.distance_to(b.global_position) > reach:
				continue
			if _draws_after(a, b) == (a.global_position.y < b.global_position.y):
				wrong += 1
	return wrong

## Whether `a` is drawn on top of `b`, the way the renderer decides it.
func _draws_after(a: Node2D, b: Node2D) -> bool:
	if a.z_index != b.z_index:
		return a.z_index > b.z_index
	if a.get_parent() == b.get_parent() and a.get_parent() is Node2D \
			and (a.get_parent() as Node2D).y_sort_enabled and a.global_position.y != b.global_position.y:
		return a.global_position.y > b.global_position.y
	return a.get_index() > b.get_index()

var _turns_at_last_shot: int = 0
var _turns_clock: float = 0.0

## Turns per enemy per second since the previous state line. A figure that has
## to turn round now and then reads near 0; one flickering in a crowd, near the
## frame rate.
func _turns_per_enemy_second() -> float:
	var now := Time.get_ticks_msec() / 1000.0
	var total := _total_enemy_turns()
	var turned := total - _turns_at_last_shot
	var span := now - _turns_clock
	_turns_at_last_shot = total
	_turns_clock = now
	var enemies := _count_enemies()
	if enemies == 0 or span <= 0.0 or turned < 0:
		return 0.0
	return float(turned) / float(enemies) / span

func _count_enemies() -> int:
	var total := 0
	for child in _actors.get_children():
		if child is Enemy:
			total += 1
	return total

func _nearest_enemy_distance() -> float:
	var nearest := INF
	for child in _actors.get_children():
		if child is Enemy:
			nearest = minf(nearest, player.global_position.distance_to((child as Node2D).global_position))
	return nearest

## Smallest gap between any two enemies - the number that tells you whether
## separation is working. Without it a swarm collapses towards zero.
func _min_enemy_gap() -> float:
	var enemies: Array[Node2D] = []
	for child in _actors.get_children():
		if child is Enemy:
			enemies.append(child as Node2D)

	var smallest := INF
	for i in enemies.size():
		for j in range(i + 1, enemies.size()):
			smallest = minf(smallest, enemies[i].global_position.distance_to(enemies[j].global_position))
	return smallest if smallest < INF else 0.0

# --- debug capture ---------------------------------------------------------

func _maybe_start_capture() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.has("--capture"):
		return

	var output_dir := ""
	for arg in args:
		if arg.begins_with("--capture-dir="):
			output_dir = arg.substr("--capture-dir=".length())
	if output_dir.is_empty():
		push_error("--capture needs --capture-dir=<path>")
		return

	# A restarted pass writes beside the first one rather than over it. The two
	# sets of PNGs ARE the evidence that a restart produced a fresh run, so one
	# overwriting the other would destroy the measurement it was taken for.
	if _restarts > 0:
		output_dir = output_dir.path_join("after_restart")
		DirAccess.make_dir_recursive_absolute(output_dir)

	# Deterministic input, so a recorded run is reproducible.
	#   --capture-still  keeps the player put; the only way to observe contact
	#                    damage, since enemies never catch a running player.
	#   --capture-circle runs in circles, which is what makes a swarm without
	#                    separation collapse into a single dot.
	var direction := Vector2.ZERO if args.has("--capture-still") else Vector2(1.0, -0.35).normalized()
	if args.has("--capture-circle"):
		direction = Vector2.RIGHT

	# --capture-scatter drives every player towards a different corner, which is
	# how the co-op framing gets checked: if the camera only held one of them,
	# the others would leave the frame.
	if args.has("--capture-scatter"):
		for index in players.size():
			var away := Vector2.RIGHT.rotated(TAU * float(index) / float(players.size()) + 0.6)
			players[index].motion = MotionSource.Scripted.new(away)
	elif args.has("--capture-chase"):
		# Walks straight at whatever is nearest, which is the ONE thing a melee
		# player does and the one thing no scripted mode could express. Every
		# other mode runs a fixed shape, so a skirmisher that backs away is never
		# actually pursued and "melee cannot catch it" cannot be measured at all.
		for entry in players:
			entry.motion = MotionSource.Scripted.new(Vector2.RIGHT)
			_chasing.append(entry)
	elif args.has("--capture-downed"):
		# Player 0 stands still and is killed; everyone else circles nearby and
		# lives. The only way to photograph ONE player down while the run carries
		# on - which is the whole state the corner panels, the corpse rendering
		# and RunTypes.DeathRule exist for. --capture-still cannot produce it,
		# because it kills everybody at once and ends the run.
		players[0].motion = MotionSource.Scripted.new(Vector2.ZERO)
		_circle_rate = 0.55
		for index in range(1, players.size()):
			players[index].motion = MotionSource.Scripted.new(Vector2.RIGHT)
			_circling.append(players[index])
	else:
		player.motion = MotionSource.Scripted.new(direction)
		if args.has("--capture-circle"):
			_circling.append(player)

	var capture := DebugCapture.new()
	capture.output_dir = output_dir
	capture.interval = 0.6
	capture.shot_count = 5
	for arg in args:
		if arg.begins_with("--capture-shots="):
			capture.shot_count = int(arg.substr("--capture-shots=".length()))
		elif arg.begins_with("--capture-interval="):
			capture.interval = float(arg.substr("--capture-interval=".length()))
		elif arg.begins_with("--capture-delay="):
			capture.start_delay = float(arg.substr("--capture-delay=".length()))
	capture.state_provider = _describe_state
	# The pass BEFORE a scheduled restart must not close the window when it runs
	# out of shots, or it takes the restart down with it and the second half of
	# the comparison is never taken. Measured: the run quit at 11s and the
	# restart was scheduled for 12s.
	if _capture_restart_at <= 0.0 or _restarts > 0:
		capture.finished.connect(func() -> void: get_tree().quit())
	add_child(capture)
	capture.start()

func _process(delta: float) -> void:
	_drive_chasers()

	if _circling.is_empty():
		return
	_elapsed += delta
	# Spaced around the circle so two circling players do not overlap into one
	# blob and hide whichever bug the capture was taken to look for.
	for index in _circling.size():
		var scripted := _circling[index].motion as MotionSource.Scripted
		if scripted != null:
			scripted.direction = Vector2.RIGHT.rotated(
				_elapsed * _circle_rate + TAU * float(index) / float(_circling.size())
			)

## Re-aimed every frame rather than every quarter second like the enemy does its
## own retargeting: a pursuer that keeps walking at where something WAS is
## measuring its own lag, not whether the thing can be caught.
func _drive_chasers() -> void:
	for entry in _chasing:
		var scripted := entry.motion as MotionSource.Scripted
		if scripted == null or not is_instance_valid(entry):
			continue
		var prey := _nearest_enemy_node(entry.global_position, true)
		scripted.direction = (
			Vector2.ZERO
			if prey == null
			else (prey.global_position - entry.global_position).normalized()
		)

## `prefer_armed` goes for whatever is SHOOTING, falling back to the nearest
## thing when nothing is. That is what a player harassed by a skirmisher actually
## does, and a mode that simply walks at the closest small bug would measure that
## bug instead - which is not the enemy anybody is complaining about.
func _nearest_enemy_node(from: Vector2, prefer_armed: bool = false) -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	var best_armed: Node2D = null
	var best_armed_distance := INF

	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy == null or enemy.model == null or not enemy.model.is_alive:
			continue
		var distance := from.distance_squared_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
		if not enemy.model.weapons.is_empty() and distance < best_armed_distance:
			best_armed_distance = distance
			best_armed = enemy

	if prefer_armed and best_armed != null:
		return best_armed
	return best

## Distance to the nearest thing that SHOOTS, which is a different question from
## the nearest thing at all: a melee player standing in a crowd reads near=0
## while the skirmisher that is actually killing them sits 200 units away.
func _nearest_armed_distance() -> float:
	if player == null or not is_instance_valid(player):
		return INF
	var armed := _nearest_enemy_node(player.global_position, true)
	if armed == null or (armed as Enemy).model.weapons.is_empty():
		return INF
	return player.global_position.distance_to(armed.global_position)

func _count_projectiles() -> int:
	var total := 0
	for child in _actors.get_children():
		if child is Projectile:
			total += 1
	return total

## How many of them are INCOMING - the only half of the count that can be a
## bullet hell.
##
## One number for both was useless the first time somebody complained that the
## screen was full of acid: a player circling a horde with a fast weapon puts
## dozens of its own projectiles up, so the total says nothing about how much is
## being shot AT them. Told apart by the side the shot is hostile to, which is
## the same fact Actor.hostile_group answers for everything else.
func _count_incoming_projectiles() -> int:
	var total := 0
	for child in _actors.get_children():
		var shot := child as Projectile
		if shot != null and shot.hostile_group == &"players":
			total += 1
	return total

## How many incoming shots are still GROWING at a muzzle. A charge lasts a
## second and a screenshot between two of them shows an empty horn gap exactly
## like a build where nothing charges, so only the number can tell them apart.
func _count_charging_projectiles() -> int:
	var total := 0
	for child in _actors.get_children():
		var shot := child as Projectile
		if shot != null and shot.hostile_group == &"players" and shot.is_charging():
			total += 1
	return total

## How many of the things on screen are ranged, because a ranged enemy is the
## only kind whose COUNT decides whether the screen fills up.
func _count_armed_enemies() -> int:
	var total := 0
	for child in _actors.get_children():
		var enemy := child as Enemy
		if enemy != null and enemy.model != null and not enemy.model.weapons.is_empty():
			total += 1
	return total

func _describe_state() -> String:
	if player == null or not is_instance_valid(player):
		return "player node is gone, enemies=%d" % _count_enemies()

	# One entry per player: position, health and their own currency, so co-op
	# runs show whether anything is shared that should not be.
	var per_player := ""
	for index in players.size():
		var entry := players[index]
		if entry == null or not is_instance_valid(entry):
			per_player += " p%d=GONE" % index
			continue

		# DOWN rather than "hp0". The whole point of the change is that a player
		# model outlives its own death, so a capture has to be able to tell "at
		# zero health, still in the run" from "no longer here at all".
		# The rack as the MODEL sees it and as the mount actually built it, both.
		# They are the same number only if the view really is following the
		# model - which is the whole claim weapons in the shop rest on, and a
		# single count could not tell a working sync from a stale one.
		# The CHASSIS by name, because a capture of four players on four different
		# characters and one of four players on the same character four times are
		# the same picture: four boxes. Only the numbers can tell them apart.
		per_player += " p%d=%s(%.0f,%.0f)%s$%d wp%d/%d" % [
			index,
			"?" if entry.data == null else entry.data.display_key,
			entry.global_position.x,
			entry.global_position.y,
			"hp%.0f" % entry.model.current_hp if entry.model.is_alive else "DOWN",
			entry.model.get_currency(),
			entry.model.weapons.size(),
			entry.get_weapons().size(),
		]

	return (
		"w%d %s t-%.0fs alive=%d/%d enemies=%d/%d gun=%.0f drift=%.0f blasts=%d/%d fuses=%d/%d zones=%d/%d arcs=%d summons=%d numbers=%d"
		+ " gap=%.0f spawns=%d/%d scrap=%d/%d bleed=%d burn=%d blood=%d/%d shots=%d/%d/%d turns=%.2f/%d misdrawn=%d defl=%d deep=%d charge=%s wander=%s clips=%s hatched=%d/%d idles=%s shy=%s drift=%s burrows=%d/%d/%d/%d tossed=%d/%d/%d"
		+ " zoom=%.2f%s"
	) % [
		run.wave_number,
		_phase_name(),
		run.wave_time_remaining(),
		run.living_player_count(),
		players.size(),
		_count_enemies(),
		_count_armed_enemies(),
		_nearest_armed_distance(),
		_max_position_drift(),
		_blasts,
		_blast_victims,
		_fuses_lit,
		_count_burning_fuses(),
		_zones_laid,
		get_tree().get_nodes_in_group(ZoneMark.GROUP).size(),
		_arcs,
		get_tree().get_nodes_in_group(Summon.GROUP).size(),
		_numbers.shown,
		# The smallest distance between any two enemies. Without the crowd push a
		# crowd converges until this reads 0 and a swarm draws as one dark blob.
		_min_enemy_gap(),
		_spawn_requests,
		_spawned,
		_count_pickups(),
		_collected,
		# Straight off the census, so a status that is not landing is visible in
		# the numbers rather than only in a screenshot.
		run.census.count_with_status(&"bleed"),
		run.census.count_with_status(&"burn"),
		# Steps of smears laid and puddles, in all. Bleeding with neither is a floor
		# that nobody told.
		_blood.steps,
		_blood.puddles,
		_count_projectiles(),
		_count_incoming_projectiles(),
		_count_charging_projectiles(),
		_turns_per_enemy_second(),
		_total_enemy_flickers(),
		_count_misdrawn_pairs(),
		_total_enemy_deflections(),
		_count_deep_overlaps(),
		_charge_phases(),
		_wanderers(),
		_attack_clips(),
		_hatches,
		_count_larvae(),
		_idle_tally(),
		_skittish(),
		_meanderers(),
		# Digging now, dug in all, let out in all, smothered in all. Dug should
		# equal the other three plus what a wave end cut short.
		get_tree().get_nodes_in_group(BurrowMark.GROUP).filter(func(n: Node) -> bool: return (n as BurrowMark).is_digging()).size(),
		_burrows_dug,
		_burrows_released,
		_burrows_smothered,
		get_tree().get_nodes_in_group(TossMark.GROUP).filter(func(n: Node) -> bool: return (n as TossMark).is_flying()).size(),
		_tossed,
		_tosses_landed,
		_camera.zoom.x,
		per_player,
	]

## How many living enemies wear each of their kind's looks, as "[idle:1,idle2:4]" -
## counts - the only way to tell creatures born on different looks from ones
## that all drew the same.
func _idle_tally() -> String:
	var counts := {}
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null:
			continue
		var look := enemy.look_name()
		if not look.is_empty():
			counts[look] = int(counts.get(look, 0)) + 1
	var names := counts.keys()
	names.sort()
	var tally := ""
	for look: String in names:
		tally += "%s%s:%d" % ["" if tally.is_empty() else ",", look, counts[look]]
	return "[%s]" % tally

## Living enemies that will hatch if nobody kills them.
func _count_larvae() -> int:
	var count := 0
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy != null and enemy.data is EnemyData and (enemy.data as EnemyData).hatches():
			count += 1
	return count

func _phase_name() -> String:
	match run.phase:
		WorldTypes.Phase.COMBAT:
			return "combat"
		WorldTypes.Phase.SHOP:
			return "shop"
		WorldTypes.Phase.FINISHED:
			return "VICTORY" if run.outcome == RunTypes.Outcome.VICTORY else "DEFEAT"
		_:
			return "prep"
