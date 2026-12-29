class_name RunModel
extends RefCounted

## One playthrough: the arena, the players, the wave loop and all randomness.
##
## Emits its own signals, which is what keeps core/ runnable headless: the scene
## layer connects to them directly and core/ reaches for nothing global.

signal phase_changed(phase: WorldTypes.Phase)
signal wave_started(wave_number: int, spawn_boss: bool)
signal wave_ended(wave_number: int)
signal player_downed(player_index: int)
signal player_revived(player_index: int)
signal run_ended(outcome: RunTypes.Outcome)

var rng: RunRandom
var world: WorldModel
var overrides: WorldOverrides
var director: WaveDirector

## Live counts of what is in the world, for "for each burning enemy" effects.
## Derived from truth rather than maintained by signals - see WorldCensus.
var census: WorldCensus

var players: Array[EntityModel] = []

## ONE SHOP PER PLAYER, index-aligned with `players`. Not one shop shared four
## ways: each has its own offers, its own reroll count, its own readiness and
## its own RNG sub-stream. Everything below the shop was already built this way
## - currency is a per-entity counter and prices come out of a pipeline
## evaluated per buyer - so a single shared shop would have been the odd one out.
var shops: Array[ShopManager] = []

## Authored rules, shared by every player's shop. The DATA is common; nothing
## about the state is.
var shop_data: ShopData = null
var wave_number: int = 0
var total_waves: int = 20
var phase: WorldTypes.Phase = WorldTypes.Phase.PREPARING

## How death is handled. Changing this is the ENTIRE difference between the
## normal mode and a permadeath challenge - the wave loop below is shared.
var death_rule: RunTypes.DeathRule = RunTypes.DeathRule.REVIVE_NEXT_WAVE

## Share of max HP a revived player stands up on. Full would make going down
## free, and being downed is supposed to cost the team something.
var revive_hp_fraction: float = 0.5

var outcome: RunTypes.Outcome = RunTypes.Outcome.UNDECIDED

## Indices of players currently down. Under REVIVE_NEXT_WAVE this empties when
## the shop opens; under the other rules it only ever grows.
var _downed: Array[int] = []

## Outcome of the CALCULATE_WAVE pipeline for the wave now in progress; the
## spawner reads this rather than having to catch the signal.
var spawn_boss_this_wave: bool = false

## Seconds after which the shop closes ON ITS OWN. 0 means it does not, and
## waits for every living player to declare ready.
##
## 0 now that there is a shop UI to press. It was 4.0 while there was nothing to
## press, and leaving it there once the UI existed meant the shop shut itself
## four seconds in, which is not long enough to read one item, let alone buy one.
##
## The capture runs set it back, because a scripted player never presses
## anything and a wave-two capture would otherwise sit in the shop forever.
var auto_intermission: float = 0.0
var _intermission_left: float = 0.0

func _init(run_seed: int = 0, world_data: WorldData = null, wave_table: WaveTable = null) -> void:
	rng = RunRandom.new(run_seed)
	world = WorldModel.new(world_data)
	overrides = WorldOverrides.new(rng)
	overrides.resolved.connect(_on_override_resolved)

	director = WaveDirector.new()
	director.table = wave_table
	census = WorldCensus.new()

	# Authored on the table, not hardcoded here. Still assignable afterwards so
	# tests and challenge modes can shorten a run without a second .tres.
	if wave_table != null:
		total_waves = wave_table.total_waves

## Players share one RunRandom so the whole run stays reproducible from one seed.
func add_player(player: EntityModel) -> int:
	var index := players.size()
	players.append(player)
	player.rng = rng
	# Note this does NOT close a reference cycle, despite RunModel holding the
	# player: a Godot signal connection stores the target by ObjectID, not as a
	# strong reference. That distinction matters here because RefCounted has no
	# cycle collector, so run_test.gd asserts it with a weakref rather than
	# taking it on trust.
	player.died.connect(_on_player_died)
	census.register(player)

	# Created here rather than when the shop opens, so the pairing with `players`
	# can never drift and player_index always matches the RNG sub-stream.
	var shop := ShopManager.new()
	shop.player_index = index
	shops.append(shop)

	return index

func shop_for(index: int) -> ShopManager:
	return shops[index] if index >= 0 and index < shops.size() else null

# --- picking things up -----------------------------------------------------
#
# WHOSE SCRAP IS IT is a run rule, not a property of the thing on the floor, so
# it lives here beside the death rule rather than on the pickup or in the view.

## Whose turn it is next. Survives a player going down and coming back, because
## it is an index into the roster rather than a reference to anybody.
var _pickup_turn: int = 0

## Credits one collected pickup, and hands the turn on.
##
## ROUND ROBIN rather than "whoever walked over it". Currency is a per-player
## counter and each player has their own shop, so paying the collector would be
## the obvious reading - and on a couch it turns every drop into a scramble, with
## the fastest chassis quietly funding itself while a slower one falls behind
## every wave. Rotating pays everybody the same without anybody having to be
## fair about it, and somebody still has to go and get it.
##
## Paid through add_currency, the one door, so CURRENCY_GAIN applies. Note what
## that means and is meant to mean: the bonus belongs to whoever's TURN it is,
## not to whoever picked it up.
func credit_pickup(amount: int) -> EntityModel:
	if amount <= 0:
		return null

	var taker := _next_collector()
	if taker == null:
		return null

	taker.add_currency(amount)
	var picked := PickupEvent.new()
	picked.value = amount
	taker.notify(Hooks.Hook.ON_PICKUP, picked)
	return taker

## The next LIVING player in the rotation, or null when there is nobody left.
##
## The dead are skipped rather than paid: under PERMANENT they can never spend it
## again, and under REVIVE_NEXT_WAVE handing a corpse every fourth drop would
## quietly tax the survivors for the rest of the wave.
func _next_collector() -> EntityModel:
	if players.is_empty():
		return null

	for offset in players.size():
		var index := (_pickup_turn + offset) % players.size()
		if players[index].is_alive:
			_pickup_turn = (index + 1) % players.size()
			return players[index]
	return null

# --- death and the end of the run ------------------------------------------

func living_player_count() -> int:
	var alive := 0
	for player in players:
		if player.is_alive:
			alive += 1
	return alive

func is_player_downed(index: int) -> bool:
	return _downed.has(index)

func is_run_over() -> bool:
	return outcome != RunTypes.Outcome.UNDECIDED

## Scans rather than taking the dead player as an argument, because the signal
## carries no sender and two players can go down in the same frame - a shared
## explosion, or the last tick of a poison both are carrying.
func _on_player_died() -> void:
	for index in players.size():
		if players[index].is_alive or _downed.has(index):
			continue
		_downed.append(index)
		player_downed.emit(index)

	if is_run_over():
		return

	var lost := (
		not _downed.is_empty()
		if death_rule == RunTypes.DeathRule.SHARED_FATE
		else living_player_count() == 0
	)
	if lost:
		_finish(RunTypes.Outcome.DEFEAT)

## Under REVIVE_NEXT_WAVE the downed stand up when the shop opens, NOT when the
## next wave starts. They are out for the rest of the wave either way, and a
## player who cannot spend the currency they died holding falls further behind
## every wave - which is the spiral this rule exists to avoid.
func _revive_downed() -> void:
	if death_rule != RunTypes.DeathRule.REVIVE_NEXT_WAVE:
		return
	for index in _downed:
		players[index].revive(revive_hp_fraction)
		player_revived.emit(index)
	_downed.clear()

## The single choke point for ending a run, so the first outcome sticks. The
## last player can die on the very frame the director runs out of time, and a
## defeat must not then be overwritten by the victory that wave would have been.
func _finish(p_outcome: RunTypes.Outcome) -> void:
	if is_run_over():
		return
	outcome = p_outcome
	phase = WorldTypes.Phase.FINISHED
	phase_changed.emit(phase)
	run_ended.emit(outcome)

# --- wave loop -------------------------------------------------------------

func start_wave() -> void:
	if is_run_over():
		return

	wave_number += 1
	phase = WorldTypes.Phase.COMBAT

	var event := WaveEvent.new()
	event.wave_number = wave_number
	event.context["run"] = self

	# WAVE-scoped counters reset here; RUN-scoped ones carry on.
	for player in players:
		player.counters.reset_scope(CounterTypes.Scope.WAVE)

	# Every wave is fought from full health, as in Brotato. Before the hooks, so
	# an effect that costs health when a wave starts still costs it, and written
	# rather than healed: "healing is 50% less effective" is about healing, and
	# ON_HEAL must not go off for everybody at once.
	for player in players:
		if player.is_alive:
			player.set_hp(player.get_max_hp())

	# The authored cadence first, so an effect that adds a chance of a boss can
	# only ever ADD one - see WaveTable.boss_every and EffectBossChancePerWave,
	# which returns early when the flag is already set.
	if director.table != null:
		event.spawn_boss = director.table.is_boss_wave(wave_number)

	# Pipeline first, so effects can influence how the wave is built. Two
	# players each carrying "10% chance of a boss" roll independently - this is
	# a probability, not a discrete override, so it never goes through
	# WorldOverrides.
	for player in players:
		player.pipeline(Hooks.Hook.CALCULATE_WAVE, event)

	spawn_boss_this_wave = event.spawn_boss
	# The player count is what scales the wave: more players means a bigger
	# budget AND more frequent arrivals, not the same wave shared out.
	director.begin(wave_number, players.size(), spawn_boss_this_wave, event.size_multiplier)

	for player in players:
		player.notify(Hooks.Hook.ON_WAVE_STARTED, event)

	phase_changed.emit(phase)
	wave_started.emit(wave_number, event.spawn_boss)

func end_wave() -> void:
	# The last player can die on the frame the director runs out of time. The
	# run is already lost by then and must not be handed a shop.
	if is_run_over():
		return

	var event := WaveEvent.new()
	event.ended = true
	event.wave_number = wave_number
	event.context["run"] = self

	# Only the living are credited with surviving. A corpse collecting
	# WAVES_SURVIVED would feed "every 5 waves, gain X" effects for free, and
	# under PERMANENT would go on doing so for the rest of the run.
	for player in players:
		if player.is_alive:
			player.counters.add(CounterTypes.Counter.WAVES_SURVIVED)
		player.notify(Hooks.Hook.ON_WAVE_ENDED, event)

	wave_ended.emit(wave_number)

	if wave_number >= total_waves:
		_finish(RunTypes.Outcome.VICTORY)
	else:
		open_shop()

func open_shop() -> void:
	phase = WorldTypes.Phase.SHOP
	_intermission_left = auto_intermission
	# Before everything else, so an effect hanging on ON_SHOP_OPENED sees a
	# living player rather than having to ask whether this one is a corpse - and
	# so a revived player gets a shop below.
	_revive_downed()

	for index in players.size():
		var shop := shops[index]
		shop.data = shop_data
		# A player still down does not get a shop. Under PERMANENT they never
		# will again, and rolling offers for a corpse would put a whole panel of
		# things on screen that nobody can buy.
		if players[index].is_alive:
			shop.open(players[index], wave_number, rng)
		else:
			shop.close()

	for player in players:
		player.notify(Hooks.Hook.ON_SHOP_OPENED, EventPayload.new())
	phase_changed.emit(phase)

func close_shop() -> void:
	for shop in shops:
		shop.close()
	for player in players:
		player.notify(Hooks.Hook.ON_SHOP_CLOSED, EventPayload.new())
	phase = WorldTypes.Phase.PREPARING
	phase_changed.emit(phase)

## Play-testing only: straight into wave `wave`, or into the shop after it, from
## wherever the run is. The wave being left is not survived, paid or counted.
func debug_go_to(wave: int, to_shop: bool) -> void:
	if is_run_over():
		return
	if phase == WorldTypes.Phase.SHOP:
		close_shop()
	if to_shop:
		wave_number = clampi(wave, 1, total_waves - 1)
		open_shop()
	else:
		wave_number = clampi(wave, 1, total_waves) - 1
		start_wave()

## Every LIVING player has to declare themselves ready.
##
## The living part matters: under PERMANENT a dead player can never press
## anything again, so counting them would hold the run hostage for the rest of
## it. Returns false when nobody is alive at all, because that is a lost run
## rather than a wave everyone is ready for.
func all_players_ready() -> bool:
	var any_living := false
	for index in players.size():
		if not players[index].is_alive:
			continue
		any_living = true
		if not shops[index].is_ready:
			return false
	return any_living

## The intended way out of the shop phase once there is a UI to press it.
## `auto_intermission` remains as the fallback until then.
func set_player_ready(index: int, value: bool) -> void:
	if index < 0 or index >= shops.size():
		return

	shops[index].set_ready(value)
	if phase == WorldTypes.Phase.SHOP and all_players_ready():
		close_shop()
		start_wave()

## Advances the wave and returns whatever should spawn this frame. Ends the wave
## on its own once the timer runs out.
##
## Note it does NOT tick statuses: in the running game each actor ticks its own,
## and doing it here as well would advance every player's statuses twice.
func advance_wave(delta: float) -> Array[SpawnGroup]:
	# One invalidation per tick, so twenty effects asking the same question this
	# frame pay for one walk rather than twenty.
	census.invalidate()

	# ON_TICK is the only hook that fires on a schedule. Effects whose answer
	# changes with no event to hang on - "for each burning enemy", regeneration -
	# have nowhere else to live.
	var tick := TickEvent.new()
	tick.delta = delta
	tick.census = census
	tick.in_combat = phase == WorldTypes.Phase.COMBAT
	for player in players:
		player.notify(Hooks.Hook.ON_TICK, tick)
		# Regeneration rides the same heartbeat, in every phase: a phase check
		# would buy nothing, since start_wave() refills health anyway.
		player.tick_regen(delta)

	if phase == WorldTypes.Phase.SHOP and auto_intermission > 0.0:
		_intermission_left -= delta
		if _intermission_left <= 0.0:
			close_shop()
			start_wave()
		return []

	if phase != WorldTypes.Phase.COMBAT:
		return []

	var spawns := director.advance(delta, rng)
	if director.is_finished():
		end_wave()
	return spawns

func wave_time_remaining() -> float:
	return director.time_remaining()

## Seconds left of the shop phase. TEMPORARY in the same sense as
## auto_intermission: once the shop closes on every player declaring themselves
## ready, this becomes meaningless and the HUD should show readiness instead.
func intermission_remaining() -> float:
	return maxf(0.0, _intermission_left)

## For headless tests, where there are no actor nodes to tick themselves.
func tick_statuses(delta: float) -> void:
	for player in players:
		player.tick_statuses(delta)

# --- world overrides -------------------------------------------------------

## Called by WORLD-scoped effects that demand a discrete arena property.
func claim_world_shape(new_shape: WorldTypes.MapShape, source: Variant, player_index: int) -> void:
	overrides.claim(WorldTypes.OVERRIDE_MAP_SHAPE, new_shape, source, player_index)

func _on_override_resolved(key: StringName, winner: Variant, _was_contested: bool) -> void:
	if key != WorldTypes.OVERRIDE_MAP_SHAPE:
		return
	world.set_shape(winner if winner != null else WorldTypes.MapShape.RECTANGLE)
