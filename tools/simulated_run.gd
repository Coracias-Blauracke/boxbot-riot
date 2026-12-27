extends SceneTree

## Plays ONE whole run with nobody at the controls and writes how it went as a
## line of JSON. tools/simulate.gd starts hundreds of these; on its own:
##
##   Godot --headless --fixed-fps 30 --path . --script res://tools/simulated_run.gd -- \
##     --character=standard_unit --family=bolt_driver --seed=3 --result=<abs path>
##
## It drives the real main.tscn through the real shop, so what it measures is the
## game and not a model of it.
##
##   --family=X / --class=X   the shop sells only that weapon family / class, and
##                            the run starts with one of them
##   --bonuses=off            weapon classes grant nothing
##   --style=play             kite, collect, shop (the default)
##   --shopping=first         buy affordable offers left to right, no rerolls
##   --shopping=spend         same order with the ranked bot's reroll budget
##   --style=hunt             walk INTO the bugs and shop. The careful player keeps
##                            away from what a blade has to touch, so it makes
##                            every melee weapon look weak
##   --style=no_shop          keep only the real starter
##   --style=still            stand with the real starter
##   --style=no_weapon / three_weapons   unarmed / old three-weapon control
##   --style=orbit / collector   prefer the edge of melee range / scrap
##   --unkillable=N           cannot die, and stops after wave N: how fast the
##                            waves are CLEARED, whatever the bot walks into

const TICKS := 30
const CHARACTERS := "res://content/characters/%s.tres"
const WEAPONS := "res://content/weapons/%s_1.tres"
const WAVES := "res://content/waves/default_waves.tres"
const SHOP := "res://content/shop/default_shop.tres"
## What a player who stops shopping after the first visit is holding.
const IDLE_WEAPONS: Array[String] = ["scatter_vent", "circular_saw"]

## A body steering with a human's reaction delay: it scores seventeen moves by
## what they would bring it close to and acts on what it saw a moment ago.
class Pilot extends MotionSource:
	const HALF_ARENA := Vector2(1024.0, 768.0)
	const SPEED := 440.0
	## Physics ticks between seeing and doing, about a quarter of a second.
	const LAG := 7

	var body: Character
	var stands_still := false
	var hunts := false
	var style := ""
	var replay: Array[Dictionary] = []
	var cursor := 0
	var director: WaveDirector
	var _heading := Vector2.ZERO
	var _seen: Array[Vector2] = []

	func get_direction() -> Vector2:
		if not replay.is_empty():
			while cursor + 1 < replay.size() and replay[cursor + 1].summary.seconds <= director.elapsed:
				cursor += 1
			return Vector2(replay[cursor].dx, replay[cursor].dy)
		if stands_still:
			return Vector2.ZERO
		_seen.append(_decide() if _seen.size() % 3 == 0 else _seen.back())
		if _seen.size() > 60:
			_seen = _seen.slice(-LAG - 3)
		return _seen[maxi(0, _seen.size() - 1 - LAG)]

	## Straight at the nearest bug, to where the weapon bites, then round it.
	func _chase() -> Vector2:
		var here := body.global_position
		var prey: Enemy = null
		for node in body.get_tree().get_nodes_in_group(&"enemies"):
			var enemy := node as Enemy
			if enemy != null and (prey == null or enemy.global_position.distance_to(here) < prey.global_position.distance_to(here)):
				prey = enemy
		if prey == null:
			return Vector2.ZERO
		var towards := prey.global_position - here
		if towards.length() > minf(_weapon_reach() * 0.7, 260.0):
			return towards.normalized()
		return towards.orthogonal().normalized() * 0.5

	func _decide() -> Vector2:
		if hunts:
			return _chase()
		var here := body.global_position
		var threats: Array[Dictionary] = []
		var nearest := INF
		for node in body.get_tree().get_nodes_in_group(&"enemies"):
			var enemy := node as Enemy
			if enemy == null:
				continue
			var gap := enemy.global_position.distance_to(here)
			nearest = minf(nearest, gap)
			if gap < 420.0:
				threats.append({"at": enemy.global_position, "moves": enemy.velocity, "size": enemy.data.collider_radius})
		for node in body.get_parent().get_children():
			var shot := node as Projectile
			if shot != null and shot.hostile_group == &"players" and shot.global_position.distance_to(here) < 380.0:
				threats.append({"at": shot.global_position, "moves": shot.direction * shot.speed, "size": 14.0})
		var scraps: Array[Vector2] = []
		for node in body.get_tree().get_nodes_in_group(Pickup.GROUP):
			var scrap := node as Node2D
			if scrap.global_position.distance_to(here) < 700.0:
				scraps.append(scrap.global_position)

		var reach := _weapon_reach()
		var best := Vector2.ZERO
		var best_score := -INF
		for i in 17:
			var way := Vector2.ZERO if i == 16 else Vector2.RIGHT.rotated(TAU * float(i) / 16.0)
			var score := _danger(here, way, threats)
			var soon := here + way * SPEED * 0.35
			var closest := INF
			for scrap in scraps:
				closest = minf(closest, soon.distance_to(scrap))
			if closest < INF:
				score += (14.0 - closest * 0.03) * (2.5 if style == "collector" else 1.0)
			# A weapon that reaches nobody kills nobody. Without this a blade
			# is carried away from everything it could cut, and every melee
			# build is measured as useless.
			if nearest < INF:
				var distance := _nearest_enemy(soon)
				if style == "orbit":
					score -= absf(distance - clampf(reach * 0.75, 110.0, 260.0)) * 0.16
				else:
					score -= maxf(0.0, distance - reach * 0.85) * 0.05
			if way.dot(_heading) > 0.9:
				score += 2.0
			if score > best_score:
				best_score = score
				best = way
		_heading = best
		return best

	func _danger(here: Vector2, way: Vector2, threats: Array[Dictionary]) -> float:
		var score := 0.0
		for seconds: float in [0.12, 0.35, 0.6]:
			var at := here + way * SPEED * seconds
			var edge := minf(HALF_ARENA.x - absf(at.x), HALF_ARENA.y - absf(at.y))
			if edge < 40.0:
				score -= 60.0
			score -= maxf(0.0, 220.0 - edge) * 0.05
			for threat in threats:
				var there: Vector2 = threat["at"] + threat["moves"] * seconds
				var gap := there.distance_to(at) - float(threat["size"]) - 30.0
				score -= 120.0 if gap < 0.0 else 900.0 / (gap + 25.0)
		return score

	func _nearest_enemy(from: Vector2) -> float:
		var nearest := INF
		for node in body.get_tree().get_nodes_in_group(&"enemies"):
			nearest = minf(nearest, (node as Node2D).global_position.distance_to(from))
		return nearest

	## How close most of the rack needs it to be: the middle weapon's reach.
	func _weapon_reach() -> float:
		var reaches: Array[float] = []
		for node in body.find_children("*", "Weapon", true, false):
			reaches.append((node as Weapon).targeting_range())
		if reaches.is_empty():
			return INF
		reaches.sort()
		return reaches[floori(reaches.size() * 0.5)]

var _options := {
	"shopping": "ranked",
	"attack-speed-bonus": "0",
	"stop-after": "0", "rack": "", "bench": "", "rate": "4", "replay": "",
	"character": "standard_unit", "family": "", "class": "", "style": "play", "bonuses": "on", "seed": "1", "result": "", "unkillable": "0",
}
var _main: Node
var _shopped := 0
var _lowest := 1.0
var _finished := false
var _benchmark_count := 0
var _replay_end := -1.0
var _start_wave := 1
## Living enemies summed over the combat frames of each wave, and those frames.
var _crowd: Array[float] = []
var _frames: Array[int] = []

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		var pair := argument.trim_prefix("--").split("=")
		if pair.size() == 2 and _options.has(pair[0]):
			_options[pair[0]] = pair[1]

	Engine.physics_ticks_per_second = TICKS
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.character_data = load(CHARACTERS % _options["character"])
	_main.wave_table = load(WAVES)
	if _options["bench"] != "":
		if not _benchmark():
			quit(2)
			return
	_main.shop_data = _stocked_shop()
	_main.run_seed = int(_options["seed"])
	if _options["bonuses"] == "off":
		_main.weapon_classes = null
	root.add_child(_main)
	_take_controls.call_deferred()

func _benchmark() -> bool:
	var name := String(_options["bench"])
	var rate := float(_options["rate"])
	var rosters := {
		"swarm": {"scuttleback": 60}, "mixed": {"archback": 30, "vaultshell": 15},
		"armor": {"shinglehide": 20, "ironbloom": 10}, "boss": {"stiltfang": 1},
		"surround": {"archback": 40}, "flow": {"scuttleback": roundi(rate * 25)},
	}
	if not rosters.has(name) or rate < 0.1 or rate > 50:
		push_error("Unknown benchmark or rate outside 0.1..50")
		return false
	var table := WaveTable.new()
	table.use_schedule = true
	table.timing = WaveTable.Timing.STEADY if name == "flow" else WaveTable.Timing.OPENING
	table.base_duration = 30.0
	table.default_pattern = _main.wave_table.default_pattern
	var pattern := table.default_pattern.duplicate() as SpawnBurrow
	pattern.stamp_radius = 0.0
	pattern.fixed_quadrants = name == "surround"
	table.default_pattern = pattern
	for id in rosters[name]:
		var entry := WaveEntry.new()
		entry.enemy = load("res://content/enemies/%s.tres" % id)
		entry.group_size = 1 if name == "flow" else (10 if name == "surround" else 4)
		entry.wave_counts = PackedInt32Array([rosters[name][id]])
		_benchmark_count += int(rosters[name][id])
		entry.end_margin = 5.0
		table.entries.append(entry)
	_main.wave_table = table
	_options["unkillable"] = "1"
	return true

## The real shop, selling only the weapons under test when some are.
func _stocked_shop() -> ShopData:
	var shop := load(SHOP) as ShopData
	var stock := _weapons_under_test(shop)
	if stock.is_empty():
		return shop
	var filtered := shop.duplicate() as ShopData
	filtered.weapon_pool = stock
	return filtered

func _weapons_under_test(shop: ShopData) -> Array[WeaponData]:
	var stock: Array[WeaponData] = []
	var family: WeaponData = null
	if _options["family"] != "":
		family = load(WEAPONS % _options["family"])
	for weapon in shop.weapon_pool:
		if family != null and weapon.shares_family_with(family):
			stock.append(weapon)
		elif _options["class"] != "" and weapon.tags.has(StringName(_options["class"])):
			stock.append(weapon)
	return stock

func _take_controls() -> void:
	_start_wave = _main.run.wave_number
	if _main.balance_probe == null:
		_main.balance_probe = preload("res://scenes/balance_probe.gd").new()
	_main.balance_probe.benchmark_count = _benchmark_count
	var model := _player()
	var speed_bonus := float(_options["attack-speed-bonus"])
	if speed_bonus != 0.0:
		model.stats.add_modifier(StatTypes.Stat.ATTACK_SPEED, StatTypes.Modifier.PERCENT, speed_bonus)
	var pilot := Pilot.new()
	pilot.style = _options["style"]
	pilot.body = _main.players[0]
	if _options["replay"] != "":
		var file := FileAccess.open(_options["replay"], FileAccess.READ)
		pilot.director = _main.run.director
		while file != null and not file.eof_reached():
			var line := file.get_line()
			if line.is_empty():
				continue
			var sample: Variant = JSON.parse_string(line)
			if sample is Dictionary and sample.has("dx") and sample.summary.wave == _main.run.wave_number:
				pilot.replay.append(sample)
		if pilot.replay.is_empty():
			push_error("No input trace for this wave")
			quit(2)
			return
		_replay_end = float(pilot.replay[-1].summary.seconds) + 0.1
		_options["stop-after"] = str(_main.run.wave_number)
	pilot.stands_still = _options["style"] == "still"
	pilot.hunts = _options["style"] == "hunt"
	_main.players[0].motion = pilot

	var starters: Array[WeaponData] = []
	for weapon in _weapons_under_test(_main.shop_data):
		if weapon.tier == 1:
			starters.append(weapon)
	if not starters.is_empty():
		for weapon in model.weapons.duplicate():
			model.remove_weapon(weapon)
		# A class starts on each of its families in turn, one per seed.
		model.add_weapon(starters[int(_options["seed"]) % starters.size()])

	if pilot.style == "no_weapon" or _options["rack"] != "":
		for weapon in model.weapons.duplicate():
			model.remove_weapon(weapon)
		for id in String(_options["rack"]).split(",", false):
			var path := "res://content/weapons/%s.tres" % id
			if not id.is_valid_identifier() or not ResourceLoader.exists(path) or not model.add_weapon(load(path)):
				push_error("Invalid benchmark weapon: " + id)
				quit(2)
				return
	_main.run.run_ended.connect(_report)
	if int(_options["unkillable"]) > 0:
		model.hp_changed.connect(_restore_health)

func _restore_health(now: float, most: float) -> void:
	if now < most:
		_player().current_hp = most

func _player() -> EntityModel:
	return _main.players[0].model

func _process(_delta: float) -> bool:
	if _finished:
		return true
	if _main == null or _main.run == null:
		return false
	var model := _player()
	if _main.run.phase == WorldTypes.Phase.COMBAT:
		if _replay_end >= 0.0 and _main.run.director.elapsed >= _replay_end:
			_report(RunTypes.Outcome.DEFEAT)
			_main.queue_free()
			return false
		_lowest = minf(_lowest, model.current_hp / maxf(1.0, model.get_max_hp()))
		_count_the_crowd()
	elif _main.run.phase == WorldTypes.Phase.SHOP and _shopped != _main.run.wave_number:
		_shopped = _main.run.wave_number
		if _shopped == int(_options["unkillable"]) or _shopped == int(_options["stop-after"]):
			_report(RunTypes.Outcome.VICTORY)
			_main.queue_free()
			return false
		if _options["style"] in ["play", "hunt", "orbit", "collector"]:
			_shop(model)
		elif _options["style"] == "three_weapons" and _shopped == 1:
			for weapon in IDLE_WEAPONS:
				model.add_weapon(load(WEAPONS % weapon))
		_main.run.set_player_ready(0, true)
	return false

func _count_the_crowd() -> void:
	while _crowd.size() < _main.balance_probe.rows.size():
		_crowd.append(0.0)
		_frames.append(0)
	if _crowd.is_empty():
		return
	_crowd[-1] += get_nodes_in_group(&"enemies").size()
	_frames[-1] += 1

## The mean over waves of each one's own mean, so a long wave weighs no more.
func _average_crowd() -> float:
	var total := 0.0
	for i in _crowd.size():
		total += _crowd[i] / float(maxi(1, _frames[i]))
	return total / float(maxi(1, _crowd.size()))

## Weapons until the rack is full, then whatever is the best tier on offer,
## rerolling while there is money left over. Copies are merged only once there
## is no room, so a rack of six is what a run is fought with.
func _shop(model: EntityModel) -> void:
	var shop: ShopManager = _main.run.shop_for(0)
	for visit in 12:
		if _options["shopping"] in ["first", "spend"]:
			for i in shop.offers.size():
				# The shop enforces payment, slots and automatic merges on purchase.
				shop.buy(model, i)
			if _options["shopping"] == "first":
				return
		else:
			while _buy_best(shop, model):
				_merge_when_full(model)
			_merge_when_full(model)
		var spare := 25 + int(_main.run.wave_number) * 4
		if shop.reroll_uses_stat_payment or model.get_currency() < shop.reroll_price + spare:
			return
		if not shop.reroll(model, _main.run.rng):
			return

func _merge_when_full(model: EntityModel) -> void:
	if model.weapons.size() < model.weapon_slots():
		return
	for weapon in model.weapons.duplicate():
		if model.can_merge_weapon(weapon):
			model.merge_weapon(weapon)
			return

func _buy_best(shop: ShopManager, model: EntityModel) -> bool:
	var best := -1
	var best_worth := 0.0
	for i in shop.offers.size():
		var offer := shop.offers[i]
		if offer.sold or offer.entry == null or not offer.entry.can_be_acquired_by(model):
			continue
		if not shop.can_pay(model, offer.price, offer.uses_stat_payment, offer.pay_with_stat):
			continue
		# Paying in health is fine until there is little of it.
		if offer.uses_stat_payment and model.get_max_hp() < 80.0:
			continue
		var worth := 1.0 + float(offer.entry.tier)
		if offer.entry is WeaponData:
			worth += 4.0 if model.weapons.size() < model.weapon_slots() else 2.0
		if worth > best_worth:
			best_worth = worth
			best = i
	return best >= 0 and shop.buy(model, best)

func _report(outcome: int) -> void:
	var model := _player()
	if not _main.balance_probe.rows.is_empty():
		_main.balance_probe.rows[-1].hurt = model.counters.get_value(CounterTypes.Counter.DAMAGE_TAKEN)
	var won := outcome == RunTypes.Outcome.VICTORY
	var weapons: Array[String] = []
	for weapon in model.weapons:
		weapons.append(weapon.resource_path.get_file().get_basename())
	var result := {
		"shopping": _options["shopping"],
		"scenario": "%s/%s/%s/%s" % [_options["character"], _options["family"], _options["class"], _options["rack"]],
		"start_wave": _start_wave, "replay": _replay_end >= 0.0,
		"complete": _replay_end < 0 and _start_wave == 1 and int(_options["unkillable"]) == 0 and (not won or _main.run.wave_number == _main.wave_table.total_waves),
		"seed": _main.run_seed, "style": _options["style"], "bench": _options["bench"],
		"planned": _benchmark_count,
		"won": won and _start_wave == 1 and _replay_end < 0 and int(_options["unkillable"]) == 0 and _main.run.wave_number == _main.wave_table.total_waves,
		"per_wave": _main.balance_probe.rows,
		"waves": _main.run.wave_number if won else _main.run.wave_number - 1,
		"alive": snappedf(_average_crowd(), 0.01),
		"lowest_hp": snappedf(_lowest, 0.01),
		"damage_taken": _main.balance_probe.damage_total(model),
		"dealt": model.counters.get_value(CounterTypes.Counter.DAMAGE_DEALT),
		"kills": model.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED),
		"earned": model.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED),
		"items": model.items.count(),
		"weapons": weapons,
	}
	var line := JSON.stringify(result)
	print("SIM " + line)
	if _options["result"] != "":
		var file := FileAccess.open(_options["result"], FileAccess.WRITE)
		if file != null:
			file.store_string(line)
			file.close()
	_finished = true
