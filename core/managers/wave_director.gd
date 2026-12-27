class_name WaveDirector
extends RefCounted

## Decides WHAT spawns and WHEN during a wave. Pure logic - it returns groups to
## place, each carrying the pattern that says where.
##
## It does NOT compute positions. That stays in SpawnPattern, which the scene
## layer feeds a SpawnContext because only the scene knows where the camera is
## looking. The director's job ends at "three of these, arriving like that".
##
## Waves end on a TIMER, not on clearing the arena. That is the pacing the genre
## wants: pressure that builds and then releases, rather than a hunt for the one
## enemy hiding in a corner.

signal wave_finished

var table: WaveTable

var wave_number: int = 0
var player_count: int = 1
var elapsed: float = 0.0
var duration: float = 0.0

## Modifiers in force this wave, for whoever wants to announce them.
var active_modifiers: Array[WaveModifier] = []

var _max_entry_cost: float = 0.0

var _budget: float = 0.0
var _spent: float = 0.0
var _events_left: int = 0
var _planned_events: int = 0
var _next_event_at: float = 0.0
var _finished: bool = false

## Resolve the boss roll once. Scheduled waves space out the members of a pack.
var _boss_pending: bool = false
var _schedule: Array[SpawnGroup] = []
var _cursor := 0
var _limits := {}
var _major := {}
var _active := {}

## `p_spawn_boss` is the answer the CALCULATE_WAVE pipeline came to. It used to
## be rolled, stored, emitted and printed with nothing reading it, so a boss
## wave was announced and then played out exactly like any other.
func begin(p_wave_number: int, p_player_count: int = 1, p_spawn_boss: bool = false,
		p_size: float = 1.0) -> void:
	wave_number = p_wave_number
	player_count = maxi(1, p_player_count)
	elapsed = 0.0
	_finished = false
	active_modifiers = []
	_max_entry_cost = 0.0
	_boss_pending = p_spawn_boss
	_schedule.clear()
	_cursor = 0
	_limits.clear()
	_major.clear()
	_active.clear()

	if table == null:
		duration = 0.0
		_events_left = 0
		return

	active_modifiers = table.modifiers_for(wave_number)
	_max_entry_cost = table.max_entry_cost_for(wave_number)

	duration = table.duration_for(wave_number)
	_budget = table.budget_for(wave_number, player_count) * p_size
	_spent = 0.0
	_next_event_at = 0.0
	if table.use_schedule:
		_events_left = 0
		_plan(table.schedule_scale(wave_number, player_count) * p_size)
		return

	# Only schedule as many events as the budget can actually pay for, then
	# spread THOSE across the wave. With a fixed event count, a wave whose
	# budget covers three batches spends everything in the first seconds and
	# leaves the rest of the wave empty.
	#
	# The ceiling scales with the player count and the wave's modifiers, which
	# is what turns extra budget into more frequent arrivals rather than the
	# same twelve arrivals at twice the size.
	_events_left = clampi(
		roundi(_budget / _average_batch_cost()), 1, maxi(1, roundi(table.events_for(wave_number, player_count) * p_size))
	)
	_planned_events = _events_left

## Advances the wave and returns whatever should spawn this frame.
func advance(delta: float, rng: RunRandom) -> Array[SpawnGroup]:
	var spawns: Array[SpawnGroup] = []
	if _finished or table == null:
		return spawns

	elapsed += delta

	# The first boss starts digging at the opening.
	if _boss_pending:
		_boss_pending = false
		var boss := _draw_boss(rng)
		if boss != null:
			if table.use_schedule:
				for i in boss.count:
					var single := SpawnGroup.new()
					single.enemy = boss.enemy
					single.pattern = boss.pattern
					single.count = 1
					single.due = i * 8.0
					_schedule.append(single)
				_schedule.sort_custom(_earlier)
			else:
				spawns.append(boss)

	while _cursor < _schedule.size() and _schedule[_cursor].due <= elapsed:
		var group := _schedule[_cursor]
		_cursor += 1
		if group.cost > 0.0 and _at_limit(group.enemy):
			continue
		reserve(group.enemy, group.count)
		_spent += group.cost * group.count
		spawns.append(group)

	# Spawning is spread across the whole wave rather than dumped at the start,
	# so pressure builds instead of arriving all at once.
	while _events_left > 0 and elapsed >= _next_event_at:
		spawns.append_array(_run_spawn_event(rng))
		_events_left -= 1
		_next_event_at = _event_time(_planned_events - _events_left)

	if elapsed >= duration:
		_finished = true
		wave_finished.emit()

	return spawns

func is_finished() -> bool:
	return _finished

func time_remaining() -> float:
	return maxf(0.0, duration - elapsed)

func budget_spent_ratio() -> float:
	return _spent / _budget if _budget > 0.0 else 1.0

# --- internals -------------------------------------------------------------

## Event `index` out of the PLANNED count, spread over the wave. The last events
## land before the very end, leaving a stretch to clear what is left.
func _event_time(index: int) -> float:
	var window := duration * 0.85
	return window * float(index) / float(maxi(1, _planned_events))

## Cost of a typical batch, weighted the same way the picker weights entries -
## so the plan matches what actually gets drawn.
func _average_batch_cost() -> float:
	var available := table.available_entries(wave_number, _max_entry_cost)
	if available.is_empty():
		return 1.0

	var total_weight := 0.0
	var weighted_cost := 0.0
	for entry in available:
		var batch := entry.cost * float(maxi(1, entry.group_size))
		weighted_cost += batch * entry.weight
		total_weight += entry.weight

	return weighted_cost / total_weight if total_weight > 0.0 else 1.0

## One boss, weighted among whatever this wave allows. Costs no budget - see
## WaveTable.boss_entries.
func _draw_boss(rng: RunRandom) -> SpawnGroup:
	var available := table.boss_entries_for(wave_number)
	if available.is_empty():
		return null

	# Weighted through RunRandom like every other draw, on the SPAWNS stream:
	# which boss turns up is a spawn decision, and giving it its own stream
	# would make the boss roll shift every later spawn in the wave.
	var options: Array = []
	var weights := PackedFloat32Array()
	for entry in available:
		options.append(entry)
		weights.append(maxf(0.0, entry.weight))

	var chosen := rng.weighted_pick(RunRandom.Stream.SPAWNS, options, weights) as WaveEntry
	if chosen == null:
		return null

	var group := SpawnGroup.new()
	group.enemy = chosen.enemy
	group.count = maxi(1, chosen.group_size)
	group.pattern = chosen.pattern if chosen.pattern != null else table.default_pattern
	return group

func _run_spawn_event(rng: RunRandom) -> Array[SpawnGroup]:
	var result: Array[SpawnGroup] = []
	var available := table.available_entries(wave_number, _max_entry_cost)
	if available.is_empty():
		return result

	# Each event gets an equal share of what is left, so a wave cannot blow its
	# whole budget on the first batch.
	var share := (_budget - _spent) / float(maxi(1, _events_left))

	var options: Array = []
	var weights := PackedFloat32Array()
	for entry in available:
		options.append(entry)
		weights.append(entry.weight)

	var guard := 0
	while _spent < _budget and guard < 32:
		guard += 1
		var entry := rng.weighted_pick(RunRandom.Stream.SPAWNS, options, weights) as WaveEntry
		if entry == null:
			break

		var batch_cost := entry.cost * float(maxi(1, entry.group_size))
		if batch_cost > share and not result.is_empty():
			break
		if _spent + batch_cost > _budget and not result.is_empty():
			break

		# ONE group, not `group_size` loose enemies. The pattern travels with it
		# so the whole cluster shares an anchor when it is finally placed.
		var group := SpawnGroup.new()
		group.enemy = entry.enemy
		group.count = maxi(1, entry.group_size)
		group.pattern = entry.pattern if entry.pattern != null else table.default_pattern
		result.append(group)
		_spent += batch_cost

		if _spent >= _budget:
			break
		share -= batch_cost
		if share <= 0.0:
			break

	return result

## Fixed counts and a fixed clock. A good build can clear the screen.
## Per-species phases keep the first pulls of different species apart.
func _plan(scale: float) -> void:
	var chapter := floori((wave_number - 1) / 5.0)
	var index := 0
	for entry in table.entries:
		index += 1
		if entry.major_threat:
			_major[entry.enemy] = true
		if chapter < entry.active_limits.size():
			_limits[entry.enemy] = entry.active_limits[chapter] * player_count
		if not entry.is_available(wave_number) or (_max_entry_cost > 0 and entry.cost > _max_entry_cost):
			continue
		var amount := roundi(entry.wave_counts[wave_number - 1] * scale)
		var batch := maxi(1, entry.group_size)
		var groups := ceili(float(amount) / batch)
		var window := maxf(0.0, duration - entry.end_margin)
		for i in groups:
			var group := SpawnGroup.new()
			group.enemy = entry.enemy
			group.pattern = entry.pattern if entry.pattern != null else table.default_pattern
			group.count = mini(batch, amount - i * batch)
			group.cost = entry.cost
			var offset := fmod((index - 1) * 0.618, 1.0)
			var progress := (i + offset) / groups
			# Solo opener has two clusters. Specials arrive after the initial crowd.
			if entry.active_limits.is_empty():
				if index == 1 and i < 2:
					progress = 0.0
				group.due = _pulse_time(progress) * window
			else:
				group.due = lerpf(minf(5.0, window), window, progress)
			if table.timing == WaveTable.Timing.OPENING:
				group.due = 0.0
			elif table.timing == WaveTable.Timing.STEADY:
				group.due = progress * window
			_schedule.append(group)
	_schedule.sort_custom(_earlier)

func _earlier(a: SpawnGroup, b: SpawnGroup) -> bool:
	return a.due < b.due

## Compress the opening and final pushes, breathe around the midpoint.
func _pulse_time(progress: float) -> float:
	if progress < 0.2:
		return progress * 0.8
	if progress < 0.45:
		return lerpf(0.16, 0.46, (progress - 0.2) / 0.25)
	if progress < 0.55:
		return lerpf(0.46, 0.62, (progress - 0.45) / 0.1)
	return lerpf(0.62, 1.0, (progress - 0.55) / 0.45)

func _at_limit(enemy: EnemyData) -> bool:
	if _limits.has(enemy) and _active.get(enemy, 0) >= _limits[enemy]:
		return true
	if _major.has(enemy):
		var total := 0
		for kind in _major:
			total += int(_active.get(kind, 0))
		return total >= player_count * (3 if wave_number <= 10 else 6)
	return false

func reserve(enemy: EnemyData, count: int = 1) -> void:
	if _limits.has(enemy):
		_active[enemy] = _active.get(enemy, 0) + count

func release(enemy: EnemyData, wave: int) -> void:
	if wave == wave_number and _limits.has(enemy):
		_active[enemy] = maxi(0, _active.get(enemy, 0) - 1)
