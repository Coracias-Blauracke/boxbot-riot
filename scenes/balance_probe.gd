extends RefCounted

## Shared by the simulator and opt-in human play. No RNG or gameplay writes.
var rows: Array[Dictionary] = []
var trace: FileAccess
var _visible: Array[int] = []
var _next := 0.0
var _low := 0
var _base: Dictionary
var _near := 0
var _attacks := {}
var _damage := 0.0
var _excess := 0.0
var _first_hit := -1.0
var _clock := 0.0
var _targets := 0
var benchmark_count := 0
var _weapons := {}

var _first_contact := {}

func record_hit(event: DamageEvent, hp: float, amount: float, species: String) -> void:
	if rows.is_empty():
		return
	var row := rows[-1]
	if event.target != null:
		var target_id := event.target.get_instance_id()
		if not _first_contact.has(target_id):
			_first_contact[target_id] = _clock
		if amount >= hp:
			if not row.species.has(species):
				row.species[species] = {"kills": 0, "one_hit": 0, "within_200ms": 0}
			var sample: Dictionary = row.species[species]
			sample.kills += 1
			sample.one_hit += int(hp >= event.target.get_max_hp())
			sample.within_200ms += int(_clock - float(_first_contact[target_id]) <= 0.20001)
			_first_contact.erase(target_id)
	if amount >= hp:
		var source: String = _weapons.get(event.weapon, "other")
		row.finishers[source] = row.finishers.get(source, 0) + 1
		if event.target != null and hp >= event.target.get_max_hp():
			row.one_shots += 1
	if _first_hit < 0:
		_first_hit = _clock
	_damage += amount
	_excess += maxf(0.0, amount - hp)
	if event.attack_id != 0 and event.target != null:
		if not _attacks.has(event.attack_id):
			_attacks[event.attack_id] = {}
		var id := event.target.get_instance_id()
		if not _attacks[event.attack_id].has(id):
			_attacks[event.attack_id][id] = true
			_targets += 1

func damage_total(model: EntityModel) -> int:
	var total := model.counters.get_value(CounterTypes.Counter.DAMAGE_TAKEN)
	for i in maxi(0, rows.size() - 1):
		total += int(rows[i].hurt)
	return total

func sample(game: Node, view: Rect2, smothered: int, released: int) -> void:
	var run: RunModel = game.run
	if run.phase != WorldTypes.Phase.COMBAT:
		return
	var w := run.wave_number
	var t := run.director.elapsed
	_clock = t
	var body: Character = game.players[0]
	var model := body.model
	var totals := {
		"hurt": model.counters.get_value(CounterTypes.Counter.DAMAGE_TAKEN),
		"kills": model.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED),
		"earned": model.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED),
		"released": released, "cancelled": smothered,
	}
	if rows.is_empty() or rows[-1].wave != w:
		_visible.clear()
		_attacks.clear()
		_first_contact.clear()
		_damage = 0
		_excess = 0
		_first_hit = -1
		_targets = 0
		_low = 0
		_near = 0
		_next = 0.0
		_base = totals
		var rack: Array[String] = []
		_weapons.clear()
		for node in body.get_weapons():
			_weapons[node.model] = node.data.resource_path.get_file().get_basename()
		for weapon in model.weapons:
			rack.append(weapon.resource_path.get_file().get_basename())
		var inventory := {}
		for item in model.items.get_all():
			inventory[item.resource_path.get_file().get_basename()] = model.items.get_quantity(item)
		var stats := {}
		for stat in [StatTypes.Stat.RANGED_DAMAGE, StatTypes.Stat.ATTACK_SPEED, StatTypes.Stat.CRIT_CHANCE, StatTypes.Stat.RANGE, StatTypes.Stat.ARMOR, StatTypes.Stat.MOVEMENT_SPEED]:
			stats[StatTypes.Stat.keys()[stat]] = snappedf(model.stats.get_stat(stat), 0.001)
		rows.append({"wave": w, "weapons": rack, "items": model.items.count(), "inventory": inventory,
			"max_hp": model.get_max_hp(), "stats": stats, "one_shots": 0, "finishers": {}, "species": {}})
	var row := rows[-1]
	for key in totals:
		row[key] = totals[key] - _base[key]
	row.seconds = snappedf(t, 0.01)
	if benchmark_count > 0 and row.kills >= 0.8 * benchmark_count and not row.has("t80") and _first_hit >= 0:
		row.t80 = snappedf(t - _first_hit, 0.01)
	if t < _next:
		return
	_next += 0.1
	row.overkill_pct = snappedf(100 * _excess / maxf(1, _damage), 0.1)
	row.targets_per_connecting_shot = snappedf(float(_targets) / maxi(1, _attacks.size()), 0.01)
	var count := 0
	var near := 0
	var closest := INF
	var species := {}
	for node in game.get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or not enemy.model.is_alive:
			continue
		var gap := body.global_position.distance_to(enemy.global_position)
		closest = minf(closest, gap)
		if gap <= 300.0:
			near += 1
		if view.has_point(enemy.global_position):
			count += 1
			var key := enemy.data.display_key
			species[key] = species.get(key, 0) + 1
	if t >= 2.0 and t <= run.director.duration - 3.0:
		_visible.insert(_visible.bsearch(count), count)
		var floor_count := 4 if w == 1 else (7 if w <= 3 else (12 if w <= 6 else (18 if w <= 10 else (22 if w <= 15 else 30))))
		_low += int(count < floor_count)
		_near += near
		var n := _visible.size()
		row.p50 = _visible[floori((n - 1) * 0.5)]
		row.p90 = _visible[floori((n - 1) * 0.9)]
		row.low_pct = snappedf(100.0 * _low / n, 0.1)
		row.near = snappedf(float(_near) / n, 0.1)
	if trace != null:
		trace.store_line(JSON.stringify({"summary": row, "visible": species, "near": near,
			"dx": body.last_direction.x, "dy": body.last_direction.y,
			"closest": closest if closest < INF else null, "hp": model.current_hp,
			"x": body.global_position.x, "y": body.global_position.y,
			"vx": body.velocity.x, "vy": body.velocity.y, "seed": run.rng.run_seed}))
		if roundi(_next * 10) % 10 == 0:
			trace.flush()
