extends SceneTree

## The effect library: every occasion and reward an item or a character is
## built from, and every authored item and character put through a wave.
##   godot --headless --path . --script res://tests/effect_test.gd

const S := StatTypes.Stat
const FLAT := StatTypes.Modifier.FLAT
const PERCENT := StatTypes.Modifier.PERCENT

var _passed: int = 0
var _failed: int = 0

func _initialize() -> void:
	print("=== EFFECT TESTS ===\n")
	_test_occasions_are_told_apart()
	_test_every_nth_and_the_wave_limit()
	_test_an_interval_counts_only_combat()
	_test_a_buff_runs_out()
	_test_a_wave_buff_ends_with_the_wave()
	_test_growth_for_the_run()
	_test_a_max_hp_bonus_does_not_heal_by_being_refreshed()
	_test_heal_and_currency()
	_test_a_burst_on_a_crit_does_not_feed_itself()
	_test_thorns_and_arcs()
	_test_statuses_on_an_event()
	_test_a_random_stat()
	_test_live_values()
	_test_streaks()
	_test_conditional_damage()
	_test_first_aid()
	_test_ignoring_armor()
	_test_every_nth_shot()
	_test_focus()
	_test_guards()
	_test_a_second_life()
	_test_wave_size_reaches_the_director()
	_test_shop_odds_and_cheap_rerolls()
	_test_steps_are_counted()
	_test_a_small_payment_keeps_its_change()
	_test_pickups_are_announced()
	_test_duct_tape()
	_test_shares_agree_with_the_stat_sheet()
	_test_every_authored_effect_survives_a_wave()
	print("\n=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)

# --- helpers ----------------------------------------------------------------

func _check(label: String, actual: float, expected: float) -> void:
	_check_bool("%s (got %s, expected %s)" % [label, actual, expected], absf(actual - expected) < 0.001, true)

func _check_bool(label: String, actual: bool, expected: bool) -> void:
	if actual == expected:
		_passed += 1
		return
	_failed += 1
	printerr("  FAIL  %s" % label)

func _entity(hp: float, side: WorldTypes.Faction, at: Vector2 = Vector2.ZERO) -> EntityModel:
	var entity := EntityModel.new()
	entity.rng = RunRandom.new(5)
	entity.stats.add_modifier(S.MAX_HP, StatTypes.Modifier.BASE, hp, &"body")
	entity.set_hp(hp)
	entity.faction = side
	entity.world_position = at
	return entity

func _player(hp: float = 100.0) -> EntityModel:
	return _entity(hp, WorldTypes.Faction.PLAYERS)

func _bug(hp: float = 100.0, at: Vector2 = Vector2.ZERO) -> EntityModel:
	return _entity(hp, WorldTypes.Faction.ENEMIES, at)

func _census(entities: Array) -> WorldCensus:
	var census := WorldCensus.new()
	for entity in entities:
		census.register(entity)
	return census

func _give(entity: EntityModel, effect: DynamicEffect, copies: int = 1) -> EffectInstance:
	var inst := EffectInstance.new(effect, &"test", copies)
	entity.effects.register(inst)
	return inst

func _strike(from: EntityModel, to: EntityModel, amount: float) -> float:
	var blow := DamageEvent.new()
	blow.source = from
	blow.amount = amount
	return to.apply_damage(blow)

func _tick(entity: EntityModel, seconds: float, census: WorldCensus = null, combat: bool = true) -> void:
	if census != null:
		census.invalidate()
	var event := TickEvent.new()
	event.delta = seconds
	event.census = census
	event.in_combat = combat
	entity.notify(Hooks.Hook.ON_TICK, event)

func _wave(entity: EntityModel, ended: bool) -> void:
	var event := WaveEvent.new()
	event.ended = ended
	entity.notify(Hooks.Hook.ON_WAVE_ENDED if ended else Hooks.Hook.ON_WAVE_STARTED, event)

func _buff(occasion: EffectOnEvent.Occasion, stat: StatTypes.Stat, value: float) -> EffectBuffOnEvent:
	var effect := EffectBuffOnEvent.new()
	effect.occasion = occasion
	effect.stat = stat
	effect.modifier_type = FLAT
	effect.value = value
	effect.lasts = EffectBuffOnEvent.Lasts.RUN
	effect.max_stacks = 0
	return effect

func _shot(entity: EntityModel, amount: float) -> ShotSnapshot:
	var shot := ShotSnapshot.new()
	shot.source = entity
	shot.weapon = EntityModel.new()
	shot.amount = amount
	entity.pipeline(Hooks.Hook.CALCULATE_DAMAGE, shot)
	return shot

# --- occasions --------------------------------------------------------------

func _test_occasions_are_told_apart() -> void:
	var player := _player()
	var bug := _bug(10.0)
	_give(player, _buff(EffectOnEvent.Occasion.HURT, S.ARMOR, 1.0))
	_give(player, _buff(EffectOnEvent.Occasion.DODGE, S.HP_REGEN, 1.0))
	_give(player, _buff(EffectOnEvent.Occasion.KILL, S.RANGE, 1.0))
	_give(player, _buff(EffectOnEvent.Occasion.HIT, S.PIERCING, 1.0))
	_strike(bug, player, 5.0)
	_check("a wound counts as hurt", player.stats.get_stat(S.ARMOR), 1.0)
	_check("and not as a dodge", player.stats.get_stat(S.HP_REGEN), 0.0)
	var missed := DamageEvent.new()
	missed.source = bug
	missed.target = player
	missed.amount = 5.0
	missed.dodged = true
	player.notify(Hooks.Hook.ON_DAMAGE_TAKEN, missed)
	_check("a dodge counts as a dodge", player.stats.get_stat(S.HP_REGEN), 1.0)
	_check("and not as hurt", player.stats.get_stat(S.ARMOR), 1.0)
	_strike(player, bug, 4.0)
	_check("a hit is a hit", player.stats.get_stat(S.PIERCING), 1.0)
	_check("and no kill", player.stats.get_stat(S.RANGE), 0.0)
	_strike(player, bug, 40.0)
	_check("a kill is a kill", player.stats.get_stat(S.RANGE), 1.0)
	_check("which was a hit too", player.stats.get_stat(S.PIERCING), 2.0)

	var waves := _player()
	_give(waves, _buff(EffectOnEvent.Occasion.WAVE_STARTED, S.ARMOR, 1.0))
	_give(waves, _buff(EffectOnEvent.Occasion.WAVE_ENDED, S.RANGE, 1.0))
	_wave(waves, false)
	_check("a wave starts", waves.stats.get_stat(S.ARMOR), 1.0)
	_check("without ending", waves.stats.get_stat(S.RANGE), 0.0)
	_wave(waves, true)
	_check("and ends", waves.stats.get_stat(S.RANGE), 1.0)
	_check("without starting again", waves.stats.get_stat(S.ARMOR), 1.0)

func _test_every_nth_and_the_wave_limit() -> void:
	var player := _player()
	var third := _buff(EffectOnEvent.Occasion.STEP, S.ARMOR, 1.0)
	third.every = 3
	_give(player, third)
	var capped := _buff(EffectOnEvent.Occasion.STEP, S.RANGE, 1.0)
	capped.limit_per_wave = 2
	_give(player, capped)
	var never := _buff(EffectOnEvent.Occasion.STEP, S.PIERCING, 1.0)
	never.chance = 0.0
	_give(player, never)
	for i in 7:
		player.notify(Hooks.Hook.ON_STEP, EventPayload.new())
	_check("two threes in seven", player.stats.get_stat(S.ARMOR), 2.0)
	_check("no more than the limit", player.stats.get_stat(S.RANGE), 2.0)
	_check("no chance is no chance", player.stats.get_stat(S.PIERCING), 0.0)
	_wave(player, false)
	player.notify(Hooks.Hook.ON_STEP, EventPayload.new())
	_check("a new wave opens the limit again", player.stats.get_stat(S.RANGE), 3.0)

func _test_an_interval_counts_only_combat() -> void:
	var player := _player()
	var effect := _buff(EffectOnEvent.Occasion.INTERVAL, S.ARMOR, 1.0)
	effect.interval = 2.0
	_give(player, effect)
	for i in 5:
		_tick(player, 1.0, null, false)
	_check("the shop is not time", player.stats.get_stat(S.ARMOR), 0.0)
	for i in 5:
		_tick(player, 1.0)
	_check("five seconds hold two intervals of two", player.stats.get_stat(S.ARMOR), 2.0)

# --- rewards ----------------------------------------------------------------

func _test_a_buff_runs_out() -> void:
	var player := _player()
	var effect := _buff(EffectOnEvent.Occasion.STEP, S.ARMOR, 2.0)
	effect.lasts = EffectBuffOnEvent.Lasts.SECONDS
	effect.duration = 3.0
	effect.max_stacks = 2
	_give(player, effect)
	for i in 4:
		player.notify(Hooks.Hook.ON_STEP, EventPayload.new())
	_check("it piles up to its limit", player.stats.get_stat(S.ARMOR), 4.0)
	_tick(player, 2.0)
	player.notify(Hooks.Hook.ON_STEP, EventPayload.new())
	_tick(player, 2.0)
	_check("a fresh one starts the clock over", player.stats.get_stat(S.ARMOR), 4.0)
	_tick(player, 1.1)
	_check("and then it is gone", player.stats.get_stat(S.ARMOR), 0.0)

func _test_a_wave_buff_ends_with_the_wave() -> void:
	var player := _player()
	var effect := _buff(EffectOnEvent.Occasion.KILL, S.ARMOR, 1.0)
	effect.lasts = EffectBuffOnEvent.Lasts.WAVE
	_give(player, effect)
	for i in 3:
		_strike(player, _bug(1.0), 5.0)
	_check("it grows over the wave", player.stats.get_stat(S.ARMOR), 3.0)
	_wave(player, true)
	_check("and starts again", player.stats.get_stat(S.ARMOR), 0.0)

func _test_growth_for_the_run() -> void:
	var player := _player()
	var effect := _buff(EffectOnEvent.Occasion.WAVE_ENDED, S.ARMOR, 1.0)
	var inst := _give(player, effect)
	_wave(player, true)
	_wave(player, true)
	inst.stacks = 2
	_wave(player, true)
	_check("a late second copy pays only from then on", player.stats.get_stat(S.ARMOR), 4.0)

func _test_a_max_hp_bonus_does_not_heal_by_being_refreshed() -> void:
	var player := _player(100.0)
	var effect := EffectStatPerValue.new()
	effect.source = EffectStatPerValue.Source.COUNTER
	effect.counter = CounterTypes.Counter.STEPS_TAKEN
	effect.stat = S.MAX_HP
	effect.modifier_type = FLAT
	effect.value_per_step = 1.0
	_give(player, effect)
	player.counters.add(CounterTypes.Counter.STEPS_TAKEN, 20)
	_tick(player, 0.1)
	_check("twenty more", player.get_max_hp(), 120.0)
	player.set_hp(50.0)
	player.counters.add(CounterTypes.Counter.STEPS_TAKEN, 1)
	_tick(player, 0.1)
	_check("one more point heals one point, not twenty one", player.current_hp, 51.0)

func _test_heal_and_currency() -> void:
	var player := _player(100.0)
	player.set_hp(40.0)
	var heal := EffectHealOnEvent.new()
	heal.occasion = EffectOnEvent.Occasion.KILL
	heal.amount = 2.0
	heal.share_of_max = 0.05
	_give(player, heal)
	_strike(player, _bug(1.0), 5.0)
	_check("two and a twentieth of a hundred", player.current_hp, 47.0)

	var interest := EffectCurrencyOnEvent.new()
	interest.occasion = EffectOnEvent.Occasion.WAVE_ENDED
	interest.amount = 3
	interest.share_of_balance = 0.1
	interest.interest_cap = 8
	_give(player, interest)
	player.add_currency(50)
	_wave(player, true)
	_check("three and a tenth of fifty", player.get_currency(), 58.0)
	player.add_currency(500)
	_wave(player, true)
	_check("interest is capped", player.get_currency(), 569.0)

func _test_a_burst_on_a_crit_does_not_feed_itself() -> void:
	var player := _player()
	player.stats.add_modifier(S.CRIT_CHANCE, FLAT, 1.0, &"always")
	var bug := _bug(1000.0, Vector2(20.0, 0.0))
	var census := _census([player, bug])
	var effect := EffectBlastOnEvent.new()
	effect.occasion = EffectOnEvent.Occasion.CRIT
	effect.blast = BlastData.new()
	effect.blast.base_damage = 5.0
	effect.blast.edge_damage_share = 1.0
	_give(player, effect)
	player.notify(Hooks.Hook.ON_CRIT, ShotSnapshot.new())
	_check("one burst of five, itself a crit", bug.current_hp, 990.0)
	_check("the census saw both", census.count_alive(), 2.0)

func _test_thorns_and_arcs() -> void:
	var player := _player()
	player.stats.add_modifier(S.ARMOR, FLAT, 15.0, &"plate")
	var bug := _bug(50.0, Vector2(10.0, 0.0))
	var near := _bug(50.0, Vector2(60.0, 0.0))
	var far := _bug(50.0, Vector2(390.0, 0.0))
	var census := _census([player, bug, near, far])
	var thorns := EffectDamageOnEvent.new()
	thorns.occasion = EffectOnEvent.Occasion.HURT
	thorns.damage = 2.0
	thorns.scaling = StatScaling.new()
	thorns.scaling.stat = S.ARMOR
	thorns.scaling.coefficient = 0.2
	_give(player, thorns)
	_strike(bug, player, 10.0)
	_check("two and a fifth of the armor comes back", bug.current_hp, 45.0)
	_check("at nobody else", near.current_hp, 50.0)
	# Armor may take a whole hit, and whoever dealt it pays all the same.
	var wall := _player(20.0)
	wall.stats.add_modifier(S.ARMOR, FLAT, 1000000.0, &"plate")
	var spikes := EffectDamageOnEvent.new()
	spikes.occasion = EffectOnEvent.Occasion.HURT
	spikes.damage = 2.0
	spikes.scaling = StatScaling.new()
	spikes.scaling.coefficient = 0.0
	_give(wall, spikes)
	var biter := _bug(50.0)
	_check("armor takes all of a bite", _strike(biter, wall, 1.0), 0.0)
	_check("no health is gone", wall.current_hp, 20.0)
	_check("and the thorns answer it", biter.current_hp, 48.0)
	var arc := EffectDamageOnEvent.new()
	arc.occasion = EffectOnEvent.Occasion.STEP
	arc.damage = 4.0
	arc.targets = 2
	_give(player, arc)
	player.notify(Hooks.Hook.ON_STEP, EventPayload.new())
	_check("an arc takes the nearest", bug.current_hp, 41.0)
	_check("and the next", near.current_hp, 46.0)
	_check("and no more than two", far.current_hp, 50.0)
	_check("all three still stand", float(census.count_hostile(player)), 3.0)

func _test_statuses_on_an_event() -> void:
	var player := _player()
	var bug := _bug(50.0, Vector2(100.0, 0.0))
	var far := _bug(50.0, Vector2(500.0, 0.0))
	var census := _census([player, bug, far])
	var effect := EffectStatusOnEvent.new()
	effect.occasion = EffectOnEvent.Occasion.HURT
	effect.status = load("res://content/statuses/burn.tres")
	effect.stacks = 2
	effect.radius = 200.0
	_give(player, effect)
	_strike(bug, player, 5.0)
	_check_bool("what is near burns", bug.statuses.has(&"burn"), true)
	_check_bool("what is far does not", far.statuses.has(&"burn"), false)
	_check("the census sees one", census.count_with_status(&"burn"), 1.0)

func _test_a_random_stat() -> void:
	var player := _player()
	var effect := EffectRandomStatOnEvent.new()
	effect.occasion = EffectOnEvent.Occasion.WAVE_ENDED
	for stat in [S.ARMOR, S.RANGE]:
		var option := StatModifier.new()
		option.stat = stat
		option.modifier_type = FLAT
		option.value = 1.0
		effect.options.append(option)
	_give(player, effect)
	for i in 40:
		_wave(player, true)
	var armor := player.stats.get_stat(S.ARMOR)
	_check("one of them every time", armor + player.stats.get_stat(S.RANGE), 40.0)
	_check_bool("and not always the same", armor > 5.0 and armor < 35.0, true)

# --- live values ------------------------------------------------------------

func _per(source: EffectStatPerValue.Source, step: float, cap: int = 0) -> EffectStatPerValue:
	var effect := EffectStatPerValue.new()
	effect.source = source
	effect.step = step
	effect.max_steps = cap
	effect.stat = S.DODGE
	effect.modifier_type = FLAT
	effect.value_per_step = 0.01
	return effect

func _test_live_values() -> void:
	var player := _player()
	var bugs := [_bug(10.0), _bug(10.0, Vector2(900.0, 0.0)), _bug(10.0)]
	var census := _census([player] + bugs)
	_give(player, _per(EffectStatPerValue.Source.ENEMIES_ALIVE, 1.0))
	_tick(player, 0.1, census)
	_check("three bugs, and not the player", player.stats.get_stat(S.DODGE), 0.03)
	_strike(player, bugs[0], 50.0)
	_tick(player, 0.1, census)
	_check("one fewer", player.stats.get_stat(S.DODGE), 0.02)

	var brave := _player()
	var near := _per(EffectStatPerValue.Source.ENEMIES_NEAR, 1.0)
	near.radius = 200.0
	_give(brave, near)
	_tick(brave, 0.1, census)
	_check("only the one that is close", brave.stats.get_stat(S.DODGE), 0.01)

	var hurt := _player(200.0)
	_give(hurt, _per(EffectStatPerValue.Source.MISSING_HP_PERCENT, 10.0))
	hurt.set_hp(90.0)
	_tick(hurt, 0.1)
	_check("55% gone is five tens", hurt.stats.get_stat(S.DODGE), 0.05)

	var rich := _player()
	_give(rich, _per(EffectStatPerValue.Source.SCRAP_HELD, 10.0, 4))
	rich.add_currency(500)
	_tick(rich, 0.1)
	_check("capped at four steps", rich.stats.get_stat(S.DODGE), 0.04)

	var plated := _player()
	var from_armor := _per(EffectStatPerValue.Source.STAT, 5.0, 10)
	_give(plated, from_armor, 2)
	plated.stats.add_modifier(S.ARMOR, FLAT, 15.0, &"plate")
	_tick(plated, 0.1)
	_check("three fives, two copies", plated.stats.get_stat(S.DODGE), 0.06)

func _test_streaks() -> void:
	var player := _player()
	var still := _per(EffectStatPerValue.Source.STILL_SECONDS, 1.0, 1)
	_give(player, still)
	_wave(player, false)
	for i in 6:
		_tick(player, 0.25)
	_check("standing pays", player.stats.get_stat(S.DODGE), 0.01)
	player.world_position += Vector2(50.0, 0.0)
	_tick(player, 0.25)
	_check("a step ends it", player.stats.get_stat(S.DODGE), 0.0)

	var careful := _player()
	_give(careful, _per(EffectStatPerValue.Source.UNHURT_SECONDS, 2.0))
	_wave(careful, false)
	for i in 5:
		_tick(careful, 1.0)
	_check("five seconds are two pairs", careful.stats.get_stat(S.DODGE), 0.02)
	_strike(_bug(), careful, 5.0)
	_tick(careful, 1.0)
	_check("a wound starts it over", careful.stats.get_stat(S.DODGE), 0.0)

# --- damage -----------------------------------------------------------------

func _test_conditional_damage() -> void:
	var player := _player()
	var opener := EffectConditionalDamage.new()
	opener.condition = EffectConditionalDamage.Condition.TARGET_UNHURT
	opener.bonus = 1.0
	_give(player, opener)
	var bug := _bug(100.0)
	_check("double on the unhurt", _strike(player, bug, 10.0), 20.0)
	_check("and plain afterwards", _strike(player, bug, 10.0), 10.0)
	var far := EffectConditionalDamage.new()
	far.condition = EffectConditionalDamage.Condition.TARGET_FAR
	far.threshold = 300.0
	far.flat = 3.0
	_give(player, far)
	bug.world_position = Vector2(400.0, 0.0)
	_check("three more from afar", _strike(player, bug, 10.0), 13.0)
	var tick := DamageEvent.new()
	tick.source = player
	tick.amount = 10.0
	tick.damage_type = StatTypes.DamageType.BLEED
	_check("a status tick is not a blow", bug.apply_damage(tick), 10.0)

func _test_first_aid() -> void:
	var player := _player()
	var kit := load("res://content/old/items/first_aid_kit.tres") as ItemData
	player.add_item(kit)
	var healed := 0
	for i in 12:
		var before := player.current_hp
		var taken := _strike(_bug(), player, 1.0)
		healed += roundi(player.current_hp - before + taken)
	_check("First Aid Kit: 1 HP for every six hits", float(healed), 2.0)
	_check("one a player", float(kit.max_copies), 1.0)

func _test_ignoring_armor() -> void:
	var player := _player()
	var bug := _bug(100.0)
	bug.stats.add_modifier(S.ARMOR, FLAT, 15.0, &"plate")
	_check("half without it", _strike(player, bug, 10.0), 5.0)
	var pick := EffectConditionalDamage.new()
	pick.armor_ignored = 1.0
	_give(player, pick)
	_check("all of it with", _strike(player, bug, 10.0), 10.0)

func _test_every_nth_shot() -> void:
	var player := _player()
	var effect := EffectNthShot.new()
	effect.every = 3
	effect.multiplier = 3.0
	_give(player, effect)
	var total := 0.0
	for i in 6:
		total += _shot(player, 10.0).amount
	_check("two of six are tripled", total, 100.0)

func _test_focus() -> void:
	var player := _player()
	var effect := EffectFocusDamage.new()
	effect.bonus = 0.5
	effect.max_steps = 2
	_give(player, effect)
	var one := _player()
	var other := _player()
	var landed: Array[float] = []
	for target: EntityModel in [one, one, one, one, other, one]:
		var hit := DamageEvent.new()
		hit.source = player
		hit.target = target
		hit.amount = 10.0
		player.notify(Hooks.Hook.ON_OUTGOING_DAMAGE, hit)
		landed.append(hit.amount)
	_check("it climbs on one target and stops at its cap",
		landed[0] + landed[1] * 10.0 + landed[2] * 100.0 + landed[3] * 1000.0, 22160.0)
	_check("somebody else starts it over", landed[4], 10.0)
	_check("and so does coming back", landed[5], 10.0)

func _test_guards() -> void:
	var player := _player(100.0)
	var block := EffectGuard.new()
	block.blocks_per_wave = 2
	_give(player, block)
	_wave(player, false)
	for i in 3:
		_strike(_bug(), player, 10.0)
	_check("two of three blocked", player.current_hp, 90.0)
	var plate := _player(100.0)
	var flat := EffectGuard.new()
	flat.flat_reduction = 3.0
	flat.ceiling_share = 0.1
	_give(plate, flat)
	_check("three off", _strike(_bug(), plate, 8.0), 5.0)
	_check("never to nothing", _strike(_bug(), plate, 2.0), 1.0)
	_check("and never above a tenth", _strike(_bug(), plate, 60.0), 10.0)
	var timed := _player(100.0)
	var recharging := EffectGuard.new()
	recharging.recharge = 5.0
	_give(timed, recharging)
	_wave(timed, false)
	_check("ready at the start", _strike(_bug(), timed, 10.0), 0.0)
	_check("then spent", _strike(_bug(), timed, 10.0), 10.0)
	_tick(timed, 5.1)
	_check("and ready again", _strike(_bug(), timed, 10.0), 0.0)

func _test_a_second_life() -> void:
	var player := _player(100.0)
	var effect := EffectSecondLife.new()
	_give(player, effect)
	_strike(_bug(), player, 500.0)
	_check_bool("it survives", player.is_alive, true)
	_check("at half", player.current_hp, 50.0)
	_wave(player, false)
	_strike(_bug(), player, 500.0)
	_check_bool("once", player.is_alive, false)
	var frail := _player(9.0)
	_give(frail, EffectSecondLife.new())
	_strike(_bug(), frail, 500.0)
	_check("half of 9 is 5, a whole one", frail.current_hp, 5.0)

# --- the run ----------------------------------------------------------------

func _table() -> WaveTable:
	return load("res://content/waves/default_waves.tres")

func _test_wave_size_reaches_the_director() -> void:
	var plain := WaveDirector.new()
	plain.table = _table()
	plain.begin(5)
	var run := RunModel.new(3, null, _table())
	var player := _player()
	run.add_player(player)
	var effect := EffectWaveSize.new()
	effect.bonus = 0.5
	_give(player, effect)
	run.wave_number = 4
	run.start_wave()
	_check("half as much again", run.director._budget, plain._budget * 1.5)

func _test_shop_odds_and_cheap_rerolls() -> void:
	var player := _player()
	var odds := EffectTierOdds.new()
	odds.from_tier = 2
	odds.bonus = 1.0
	_give(player, odds)
	var roll := ShopRollEvent.new()
	roll.tier_weights = PackedFloat32Array([10.0, 5.0, 0.0])
	player.pipeline(Hooks.Hook.ROLL_SHOP_ITEMS, roll)
	_check("the first tier is untouched", roll.tier_weights[0], 10.0)
	_check("the second doubles", roll.tier_weights[1], 10.0)
	_check("a closed tier stays closed", roll.tier_weights[2], 0.0)

	var free := EffectPriceModifier.new()
	free.applies_to = EffectPriceModifier.Applies.REROLLS
	free.price_share = 0.0
	free.first_rerolls = 1
	_give(player, free)
	var shop := ShopManager.new()
	shop.data = load("res://content/shop/default_shop.tres")
	shop.open(player, 1, player.rng)
	_check("the first reroll is free", shop.reroll_price, 0.0)
	_check_bool("and can be taken with nothing", shop.reroll(player, player.rng), true)
	_check_bool("the second is not", shop.reroll_price > 0, true)
	_check_bool("an item is not either", shop.offers[0].price > 0, true)

func _test_steps_are_counted() -> void:
	var player := _player()
	_give(player, _buff(EffectOnEvent.Occasion.STEP, S.ARMOR, 1.0))
	for i in 10:
		player.walk(EntityModel.STEP_LENGTH * 0.25)
	_check("ten quarters are two steps", player.counters.get_value(CounterTypes.Counter.STEPS_TAKEN), 2.0)
	_check("each of them an occasion", player.stats.get_stat(S.ARMOR), 2.0)

func _test_a_small_payment_keeps_its_change() -> void:
	var player := _player()
	player.stats.add_modifier(S.CURRENCY_GAIN, FLAT, 0.3, &"greed")
	for i in 10:
		player.add_currency(1)
	_check("ten ones at +30% are thirteen", player.get_currency(), 13.0)

func _test_duct_tape() -> void:
	var run := RunModel.new(3, null, _table())
	var player := _player()
	run.add_player(player)
	var tape := load("res://content/old/items/duct_tape.tres") as ItemData
	player.add_item(tape, 4)
	_wave(player, false)
	for i in 60:
		run.credit_pickup(5)
	player.set_hp(10.0)
	for i in 59:
		run.credit_pickup(5)
	_check("counts pickups, not scrap value", player.current_hp, 10.0)
	run.credit_pickup(5)
	_check("four copies heal four", player.current_hp, 14.0)
	for i in 60 * 5 + 8:
		run.credit_pickup(5)
	_check("three successful heals shared by the stack", player.current_hp, 22.0)
	_wave(player, false)
	for i in 59:
		run.credit_pickup(1)
	_check("partial progress resets", player.current_hp, 22.0)
	run.credit_pickup(1)
	_check("next wave renews the allowance", player.current_hp, 26.0)
	player.remove_item(tape, 3)
	for i in 60:
		run.credit_pickup(1)
	_check("one remaining copy", player.current_hp, 27.0)
	player.remove_item(tape)
	for i in 60:
		run.credit_pickup(1)
	_check("selling stops healing", player.current_hp, 27.0)

func _test_pickups_are_announced() -> void:
	var run := RunModel.new(3, null, _table())
	var player := _player()
	run.add_player(player)
	_give(player, _buff(EffectOnEvent.Occasion.PICKUP, S.ARMOR, 1.0))
	run.credit_pickup(1)
	_check("collecting is an occasion", player.stats.get_stat(S.ARMOR), 1.0)

# --- content ----------------------------------------------------------------

func _test_shares_agree_with_the_stat_sheet() -> void:
	var sheet: StatSheet = load("res://content/stats/stat_sheet.tres")
	for entry in sheet.entries:
		_check_bool("%s reads in one unit everywhere" % entry.display_key,
			StatTypes.SHARES.has(entry.stat), entry.format == StatMetadata.Format.PERCENT)

## Every item and every character, one at a time, through everything a wave
## does. What it catches is an effect that errors, runs away or says nothing.
func _test_every_authored_effect_survives_a_wave() -> void:
	var shop: ShopData = load("res://content/shop/default_shop.tres")
	for item in shop.pool:
		var player := _player(100.0)
		_put_through_a_wave(player, func() -> void: player.add_item(item, 2), item.display_key)
		for effect in item.dynamic_effects:
			_check_bool("%s describes itself" % item.display_key,
				effect.describe(EffectInstance.new(effect, item, 1)).length() > 8, true)
	var roster: CharacterSet = load("res://content/characters/default_characters.tres")
	for character in roster.characters:
		var player := EntityModel.new(character)
		player.rng = RunRandom.new(5)
		player.faction = WorldTypes.Faction.PLAYERS
		_put_through_a_wave(player, func() -> void: pass, character.display_key)
		for effect in character.innate_effects:
			_check_bool("%s describes itself" % character.display_key,
				effect.describe(EffectInstance.new(effect, character, 1)).length() > 8, true)

func _put_through_a_wave(player: EntityModel, equip: Callable, label: String) -> void:
	var run := RunModel.new(3, null, _table())
	run.shop_data = load("res://content/shop/default_shop.tres")
	run.add_player(player)
	equip.call()
	var weapon: WeaponData = load("res://content/old/weapons/bolt_driver_1.tres")
	player.add_weapon(weapon)
	run.start_wave()
	var bugs: Array[EntityModel] = []
	for i in 12:
		var bug := _bug(6.0, Vector2(40.0 + 20.0 * i, 0.0))
		run.census.register(bug)
		bugs.append(bug)
	var gun := WeaponModel.new(weapon)
	gun.set_wielder(player)
	gun.rng = player.rng
	for i in 60:
		run.census.invalidate()
		player.walk(100.0)
		var shot := gun.build_shot(weapon)
		player.notify(Hooks.Hook.ON_WEAPON_FIRED, shot)
		bugs[i % 12].apply_damage(shot.to_damage_event())
		if i % 10 == 0:
			_strike(bugs[11], player, 1.0)
		_tick(player, 0.25, run.census)
		run.credit_pickup(1)
	run.end_wave()
	_check_bool("%s keeps its health a number" % label, is_finite(player.current_hp) and is_finite(player.get_max_hp()), true)
	var speed := player.stats.get_stat(S.ATTACK_SPEED)
	_check_bool("%s does not run away (attack speed %s)" % [label, speed], speed < 20.0, true)
	_check_bool("%s leaves the wave alive" % label, player.is_alive, true)
