extends SceneTree

## Tests for the weapon logic layer:
##   godot --headless --path . --script res://tests/weapon_test.gd

var _passed: int = 0
var _failed: int = 0

func _initialize() -> void:
	print("=== WEAPON TESTS ===\n")

	_test_instant_fire_rate()
	_test_neutral_attack_speed()
	_test_attack_speed_scales_every_pattern()
	_test_fire_rate_is_capped()
	_test_idling_does_not_bank_shots()
	_test_windup_gates_and_ramps()
	_test_burst_finishes_once_started()
	_test_channel_duration_and_recovery()
	_test_heat_disabled_by_default()
	_test_heat_overheats_and_vents()
	_test_heat_works_on_any_pattern()
	_test_spread_counts_and_cone()
	_test_spread_fan_is_even()
	_test_target_nearest()
	_test_target_by_health()
	_test_shot_damage_sums_weapon_and_wielder()
	_test_crit_is_rolled_once_per_shot()
	_test_pipeline_can_force_a_crit()
	_test_falloff()
	_test_swing_phase_clock()
	_test_swing_only_the_strike_is_live()
	_test_swing_thrust_snaps_out()
	_test_swing_sweep_cuts_across_the_front()
	_test_swing_mirroring()
	_test_swing_forward_reach()
	_test_swing_attack_speed_favours_the_return()
	_test_the_wielder_stats_now_reach_the_weapon()
	_test_a_multiplier_multiplies_rather_than_adding()
	_test_inheritance_can_withhold_part_of_a_stat()
	_test_damage_scales_off_whatever_stat_it_names()
	_test_half_scaling_halves_the_bonus_not_the_weapon()
	_test_a_half_scaling_weapon_needs_two_points_for_one()
	_test_a_weapon_says_what_it_scales_with()
	_test_a_weapon_may_scale_off_many_stats_in_both_directions()
	_test_a_lead_in_delays_only_the_first_shot()
	_test_a_lead_in_commits_once_started()
	_test_a_lead_in_holds_a_whole_burst()
	_test_a_lead_in_shortens_with_attack_speed()
	_test_a_turn_passes_the_cooldown_on()

	print("\n=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)

# --- helpers ---------------------------------------------------------------

## WeaponModel already supplies a neutral ATTACK_SPEED of 1.0, so a multiplier
## is expressed as a delta on top of it rather than another BASE.
func _make_weapon(attack_speed: float = 1.0) -> WeaponModel:
	var weapon := WeaponModel.new()
	if not is_equal_approx(attack_speed, 1.0):
		weapon.stats.add_modifier(
			StatTypes.Stat.ATTACK_SPEED, StatTypes.Modifier.FLAT, attack_speed - 1.0, &"test"
		)
	weapon.rng = RunRandom.new(1234)
	return weapon

## Runs a pattern for `seconds` at a fixed step and totals the shots fired.
func _simulate(weapon: WeaponModel, pattern: FiringPattern, seconds: float, step: float = 0.02, firing: bool = true) -> int:
	var shots := 0
	var elapsed := 0.0
	while elapsed < seconds:
		shots += pattern.advance(weapon, step, firing)
		weapon.cool(step)
		elapsed += step
	return shots

# --- firing patterns -------------------------------------------------------

func _test_instant_fire_rate() -> void:
	var weapon := _make_weapon(1.0)
	var pattern := FiringInstant.new()
	pattern.base_interval = 0.25

	# 2 seconds at 0.25s intervals
	_check_int("instant fires at its interval", _simulate(weapon, pattern, 2.0), 8)

	var idle := _make_weapon(1.0)
	_check_int("no trigger, no shots", _simulate(idle, pattern, 2.0, 0.02, false), 0)

## A weapon whose data says nothing about attack speed must be neutral, not
## fall to the 0.05 stat floor and end up twenty times too slow.
func _test_neutral_attack_speed() -> void:
	var bare := WeaponModel.new()
	_check("bare weapon has neutral attack speed", bare.stats.get_stat(StatTypes.Stat.ATTACK_SPEED), 1.0)
	_check("bare weapon has neutral crit multiplier", bare.stats.get_stat(StatTypes.Stat.CRIT_MULTIPLIER), 2.0)
	_check("bare weapon has neutral projectile speed", bare.stats.get_stat(StatTypes.Stat.PROJECTILE_SPEED), 1.0)

## Stacked haste must not drive the interval to zero and spawn a projectile
## every frame.
func _test_fire_rate_is_capped() -> void:
	var weapon := _make_weapon(1.0)
	weapon.stats.add_modifier(StatTypes.Stat.ATTACK_SPEED, StatTypes.Modifier.FLAT, 999.0, &"absurd")

	var pattern := FiringInstant.new()
	pattern.base_interval = 0.5
	_check("interval is floored", pattern.interval_for(weapon), FiringPattern.MIN_INTERVAL)

	# One second at the cap, so at most 1 / MIN_INTERVAL shots.
	var shots := _simulate(weapon, pattern, 1.0, 0.01)
	_check_bool("absurd haste stays bounded (%d shots)" % shots, shots <= 26, true)

## Regression: a weapon with no target used to tick its cooldown ever further
## negative, so the moment something walked into range it fired every frame
## until the debt was paid off. On a melee weapon each of those restarted the
## swing on top of the last, which read as the first attack being cancelled.
func _test_idling_does_not_bank_shots() -> void:
	for pattern in [FiringInstant.new(), FiringWindup.new()] as Array[FiringPattern]:
		var weapon := _make_weapon(1.0)
		var label: String = pattern.get_script().resource_path.get_file()

		# Ten seconds with nothing to shoot at.
		_simulate(weapon, pattern, 10.0, 0.02, false)
		_check_bool("%s banks no cooldown debt" % label, weapon.cooldown >= 0.0, true)

		# A target appears: a short burst of frames must not empty a magazine.
		var fired := 0
		for i in 8:
			fired += pattern.advance(weapon, 0.02, true)
		_check_bool("%s fires at most once on acquisition (%d)" % [label, fired], fired <= 1, true)

func _test_attack_speed_scales_every_pattern() -> void:
	var pattern := FiringInstant.new()
	pattern.base_interval = 0.25

	var slow := _simulate(_make_weapon(1.0), pattern, 2.0)
	var fast := _simulate(_make_weapon(2.0), pattern, 2.0)
	# Attack speed lives in the base class, so haste items reach every pattern
	# without any of them knowing about the stat.
	#
	# Asserted within one shot rather than exactly: shots do not land on step
	# boundaries, so an exact ratio would be testing the simulation step size
	# rather than the behaviour.
	_check_bool(
		"double attack speed roughly doubles the shots (%d vs %d)" % [fast, slow],
		absi(fast - slow * 2) <= 1,
		true
	)

func _test_windup_gates_and_ramps() -> void:
	var weapon := _make_weapon(1.0)
	var pattern := FiringWindup.new()
	pattern.base_interval = 0.1
	pattern.spin_up_time = 1.0
	pattern.min_spin_to_fire = 0.5
	pattern.rate_at_full_spin = 3.0

	# Below the spin threshold nothing comes out at all.
	_check_int("silent while spinning up", _simulate(weapon, pattern, 0.4), 0)
	_check_bool("spin is ramping", weapon.spin > 0.3 and weapon.spin < 0.5, true)

	var firing_shots := _simulate(weapon, pattern, 1.5)
	_check_bool("fires once spun up", firing_shots > 0, true)
	_check_bool("reaches full spin", is_equal_approx(weapon.spin, 1.0), true)

	# Releasing the trigger spins back down.
	_simulate(weapon, pattern, 1.0, 0.02, false)
	_check("spin decays when released", weapon.spin, 0.0)

func _test_burst_finishes_once_started() -> void:
	var weapon := _make_weapon(1.0)
	var pattern := FiringBurst.new()
	pattern.base_interval = 1.0
	pattern.shots_per_burst = 3
	pattern.shot_interval = 0.05

	# One trigger pull, then release immediately: the burst must still complete.
	var shots := pattern.advance(weapon, 0.02, true)
	for i in 30:
		shots += pattern.advance(weapon, 0.02, false)
	_check_int("a started burst completes after release", shots, 3)

	# And then respects the long cooldown.
	_check_int("burst then waits", pattern.advance(weapon, 0.02, true), 0)

func _test_channel_duration_and_recovery() -> void:
	var weapon := _make_weapon(1.0)
	var pattern := FiringChannel.new()
	pattern.channel_duration = 1.0
	pattern.tick_interval = 0.1
	pattern.recovery = 0.5

	var during := _simulate(weapon, pattern, 1.0, 0.02)
	_check_bool("channel ticks throughout", during >= 9 and during <= 11, true)

	# Immediately after the beam ends the weapon is recovering.
	_check_int("recovery blocks refiring", pattern.advance(weapon, 0.02, true), 0)

# --- heat ------------------------------------------------------------------

func _test_heat_disabled_by_default() -> void:
	var weapon := _make_weapon(1.0)
	weapon.stats.add_modifier(StatTypes.Stat.HEAT_CAPACITY, StatTypes.Modifier.BASE, 10.0, &"base")

	# heat_per_shot 0 means nothing ever calls add_heat - the common case.
	_check_bool("no heat, always able to fire", weapon.can_fire(), true)
	_check("heat starts empty", weapon.heat, 0.0)

func _test_heat_overheats_and_vents() -> void:
	var weapon := _make_weapon(1.0)
	weapon.stats.add_modifier(StatTypes.Stat.HEAT_CAPACITY, StatTypes.Modifier.BASE, 10.0, &"base")
	weapon.stats.add_modifier(StatTypes.Stat.HEAT_DISSIPATION, StatTypes.Modifier.BASE, 5.0, &"base")

	for i in 4:
		weapon.add_heat(2.0)
	_check("heat accumulates", weapon.heat, 8.0)
	_check_bool("still under the cap", weapon.can_fire(), true)

	weapon.add_heat(2.0)
	_check_bool("overheats at capacity", weapon.is_overheated, true)
	_check_bool("locked out while overheated", weapon.can_fire(), false)

	# Dipping just below the cap must NOT free it, or the weapon stutters one
	# shot at a time at maximum heat.
	weapon.cool(0.1)
	_check_bool("still locked just under the cap", weapon.can_fire(), false)

	weapon.cool(2.0)
	_check_bool("frees up once properly vented", weapon.can_fire(), true)

func _test_heat_works_on_any_pattern() -> void:
	# Heat is an orthogonal layer, not a firing pattern, so it must gate a plain
	# instant weapon exactly as it gates a minigun.
	for pattern in [FiringInstant.new(), FiringWindup.new(), FiringBurst.new()] as Array[FiringPattern]:
		var weapon := _make_weapon(1.0)
		weapon.stats.add_modifier(StatTypes.Stat.HEAT_CAPACITY, StatTypes.Modifier.BASE, 5.0, &"base")
		weapon.add_heat(5.0)
		_check_int(
			"overheated %s emits nothing" % pattern.get_script().resource_path.get_file(),
			pattern.advance(weapon, 0.5, true),
			0
		)

# --- spread ----------------------------------------------------------------

func _test_spread_counts_and_cone() -> void:
	var rng := RunRandom.new(99)
	var aim := Vector2.RIGHT

	var single := SpreadSingle.new()
	_check_int("single produces one direction", single.directions(aim, 0.0, rng).size(), 1)
	_check("zero spread fires perfectly straight", single.directions(aim, 0.0, rng)[0].angle(), 0.0)

	var cone := SpreadCone.new()
	cone.count = 8
	var pellets := cone.directions(aim, 20.0, rng)
	_check_int("cone produces every pellet", pellets.size(), 8)

	var widest := 0.0
	for direction in pellets:
		widest = maxf(widest, absf(direction.angle()))
	_check_bool("every pellet stays inside the cone", widest <= deg_to_rad(20.0) + 0.001, true)
	_check_bool("pellets actually scatter", widest > 0.0, true)

func _test_spread_fan_is_even() -> void:
	var rng := RunRandom.new(7)
	var fan := SpreadFan.new()
	fan.count = 3
	fan.jitter_ratio = 0.0

	var directions := fan.directions(Vector2.RIGHT, 30.0, rng)
	_check_int("fan produces every projectile", directions.size(), 3)
	_check("fan spans the full cone low", directions[0].angle(), -deg_to_rad(30.0))
	_check("fan centres the middle shot", directions[1].angle(), 0.0)
	_check("fan spans the full cone high", directions[2].angle(), deg_to_rad(30.0))

# --- targeting -------------------------------------------------------------

func _test_target_nearest() -> void:
	var positions := PackedVector2Array([Vector2(100, 0), Vector2(30, 0), Vector2(300, 0)])
	var models: Array = [EntityModel.new(), EntityModel.new(), EntityModel.new()]

	var selector := TargetNearest.new()
	_check_int("picks the closest", selector.select(Vector2.ZERO, positions, models, 0.0), 1)
	_check_int("respects max range", selector.select(Vector2.ZERO, positions, models, 20.0), -1)
	_check_int("nothing to shoot", selector.select(Vector2.ZERO, PackedVector2Array(), [], 0.0), -1)

func _test_target_by_health() -> void:
	var positions := PackedVector2Array([Vector2(100, 0), Vector2(30, 0), Vector2(300, 0)])
	var models: Array = []
	for hp in [50.0, 90.0, 10.0]:
		var model := EntityModel.new()
		model.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 100.0, &"base")
		model.set_hp(hp)
		models.append(model)

	var lowest := TargetByHealth.new()
	lowest.mode = TargetByHealth.Mode.LOWEST
	_check_int("finishes off the weakest", lowest.select(Vector2.ZERO, positions, models, 0.0), 2)

	var highest := TargetByHealth.new()
	highest.mode = TargetByHealth.Mode.HIGHEST
	_check_int("goes for the toughest", highest.select(Vector2.ZERO, positions, models, 0.0), 1)

	# Range still applies, so a sniper selector cannot reach past its range.
	_check_int("out of range means no target", lowest.select(Vector2.ZERO, positions, models, 50.0), 1)

# --- shot construction -----------------------------------------------------

func _test_shot_damage_sums_weapon_and_wielder() -> void:
	var wielder := EntityModel.new()
	wielder.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 5.0, &"char")

	var weapon := _make_weapon()
	weapon.set_wielder(wielder)
	weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"weapon")

	var shot := weapon.build_shot(null)
	# The wielder's damage stat adds to the weapon's, which is why a ranged
	# character improves every gun rather than one of them.
	_check("weapon and wielder damage combine", shot.amount, 17.0)
	_check_bool("no crit without crit chance", shot.is_crit, false)

func _test_crit_is_rolled_once_per_shot() -> void:
	var weapon := _make_weapon()
	weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 10.0, &"weapon")
	weapon.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.BASE, 1.0, &"weapon")
	# Neutral crit multiplier is 2.0, so +1.0 makes it 3.0.
	weapon.stats.add_modifier(StatTypes.Stat.CRIT_MULTIPLIER, StatTypes.Modifier.FLAT, 1.0, &"weapon")

	var shot := weapon.build_shot(null)
	_check_bool("guaranteed crit lands", shot.is_crit, true)
	_check("crit multiplies the shot", shot.amount, 30.0)

	# One snapshot feeds every pellet and every pierce, so all of them inherit
	# the same single roll - shotgun pellets crit together by construction.
	var first := shot.to_damage_event()
	var second := shot.to_damage_event()
	_check_bool("all hits from one shot share the crit", first.is_crit and second.is_crit, true)
	_check("all hits share the amount", second.amount, 30.0)

func _test_pipeline_can_force_a_crit() -> void:
	var weapon := _make_weapon()
	weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 10.0, &"weapon")

	var guarantee := GuaranteedCrit.new()
	weapon.effects.register(EffectInstance.new(guarantee, StringName("test")))

	# The pipeline runs BEFORE the roll, which is what lets "your next shot
	# always crits" exist at all.
	var shot := weapon.build_shot(null)
	_check_bool("effect forced the crit", shot.is_crit, true)
	_check("forced crit applies the multiplier", shot.amount, 20.0)

func _test_falloff() -> void:
	var shot := ShotSnapshot.new()
	shot.amount = 100.0
	shot.falloff_start = 100.0
	shot.falloff_end = 300.0
	shot.falloff_multiplier = 0.25

	_check("full damage inside the sweet spot", shot.to_damage_event(50.0).amount, 100.0)
	_check("half way through the falloff", shot.to_damage_event(200.0).amount, 62.5)
	_check("floor beyond the far end", shot.to_damage_event(500.0).amount, 25.0)

	var flat := ShotSnapshot.new()
	flat.amount = 100.0
	_check("falloff disabled by default", flat.to_damage_event(9999.0).amount, 100.0)

# --- melee swings ----------------------------------------------------------

func _make_swing(motion: SwingPattern.Motion) -> SwingPattern:
	var swing := SwingPattern.new()
	swing.motion = motion
	swing.reach = 80.0
	swing.rest_distance = 10.0
	swing.recoil = 12.0
	swing.windup_time = 0.1
	swing.strike_time = 0.2
	swing.return_time = 0.2
	return swing

## Seconds become a phase clock whose integer part is the phase. The phases
## have different lengths, so a single 0..1 could not say where a swing is.
func _test_swing_phase_clock() -> void:
	var swing := _make_swing(SwingPattern.Motion.THRUST)
	var phases := swing.phase_durations(1.0)

	_check("clock starts at zero", swing.clock_at(0.0, phases), 0.0)
	_check("halfway through the windup", swing.clock_at(0.05, phases), 0.5)
	_check("strike begins after the windup", swing.clock_at(0.1, phases), 1.0)
	_check("halfway through the strike", swing.clock_at(0.2, phases), 1.5)
	_check("return halfway", swing.clock_at(0.4, phases), 2.5)
	_check("clock stops at three", swing.clock_at(9.0, phases), 3.0)
	_check_bool("finished at the end", swing.is_finished(swing.clock_at(0.5, phases)), true)
	_check_bool("not finished one frame earlier", swing.is_finished(swing.clock_at(0.49, phases)), false)

	# A windup of zero is allowed - the strike then starts on the first frame.
	swing.windup_time = 0.0
	_check("zero windup skips straight to the strike", swing.clock_at(0.0, swing.phase_durations(1.0)), 1.0)

## The windup and the return are not live. The return used to be: a thrust was
## one sine curve, so it did damage all the way home.
func _test_swing_only_the_strike_is_live() -> void:
	var swing := _make_swing(SwingPattern.Motion.THRUST)

	_check_bool("no damage while drawing back", swing.is_active(0.5), false)
	_check_bool("live from the first instant of the strike", swing.is_active(1.0), true)
	_check_bool("live at the end of the strike", swing.is_active(1.99), true)
	_check_bool("no damage on the way home", swing.is_active(2.5), false)

	swing.damage_on_return = true
	_check_bool("unless the weapon says so", swing.is_active(2.5), true)
	_check_bool("and never once it is over", swing.is_active(3.0), false)

## A stab is a SNAP: most of the distance in the first moment of the strike,
## then braking. The old sine crept out as slowly as it came back.
func _test_swing_thrust_snaps_out() -> void:
	var swing := _make_swing(SwingPattern.Motion.THRUST)

	_check("starts at rest", swing.offset_at(0.0, false).x, 10.0)
	_check_bool(
		"draws BACK first",
		swing.offset_at(0.99, false).x < swing.offset_at(0.0, false).x,
		true
	)
	_check("the strike starts from the drawn-back pose", swing.offset_at(1.0, false).x, -2.0)
	_check_bool(
		"over 80% of the way out a quarter into the strike",
		swing.offset_at(1.25, false).x > -2.0 + 0.8 * 82.0,
		true
	)
	_check_bool("full reach at the end of the strike", absf(swing.offset_at(1.9999, false).x - 80.0) < 0.2, true)
	_check("home again at the end", swing.offset_at(3.0, false).x, 10.0)
	_check("a thrust never leaves the aim line", swing.offset_at(1.5, false).y, 0.0)
	_check("nor turns the blade", swing.tilt_at(1.5, false), 0.0)

## A sweep cuts from one side, through a point straight ahead, to the other
## side, with the blade spinning through the front - not a rotation about the
## wielder at a fixed radius, which read as a slide.
func _test_swing_sweep_cuts_across_the_front() -> void:
	var swing := _make_swing(SwingPattern.Motion.SWEEP)
	var turn := deg_to_rad(swing.sweep_degrees)

	var start := swing.offset_at(1.0, false)
	_check("cut starts drawn back", start.x, -2.0)
	_check("cut starts to one side", start.y, -40.0)
	_check("blade starts turned nearly backwards", swing.tilt_at(1.0, false), -turn)

	var point := swing.offset_at(1.5, false)
	_check("the point of the cut is straight ahead", point.y, 0.0)
	_check("at three quarters of reach", point.x, 60.0)
	_check("blade points forward there", swing.tilt_at(1.5, false), 0.0)

	_check_bool("cut ends on the other side", absf(swing.offset_at(1.9999, false).y - 40.0) < 0.1, true)

	# Linear through the live phase: a quarter of the way is exactly halfway to
	# the point. An eased cut visibly hesitates where it should be fastest.
	_check("linear on the way in", swing.offset_at(1.25, false).x, lerpf(-2.0, 60.0, 0.5))

	var previous := -INF
	var monotonic := true
	for i in 20:
		var tilt := swing.tilt_at(1.0 + float(i) / 20.0, false)
		if tilt < previous - 0.0001:
			monotonic = false
		previous = tilt
	_check_bool("the blade turns one way through the cut", monotonic, true)

	_check("home again at the end", swing.offset_at(3.0, false).y, 0.0)

func _test_swing_mirroring() -> void:
	var swing := _make_swing(SwingPattern.Motion.SWEEP)
	# Alternating sides is a sign flip, so a repeated swing does not read as a
	# loop, and the reach does not change.
	_check("mirrored cut starts on the other side", swing.offset_at(1.0, true).y, -swing.offset_at(1.0, false).y)
	_check("mirrored blade turns the other way", swing.tilt_at(1.0, true), -swing.tilt_at(1.0, false))
	_check("mirroring does not change reach", swing.offset_at(1.5, true).x, swing.offset_at(1.5, false).x)

## Targeting must not commit at a distance the blade cannot reach. A sweep's
## furthest point is the point of its cut, not its reach.
func _test_swing_forward_reach() -> void:
	var thrust := _make_swing(SwingPattern.Motion.THRUST)
	var sweep := _make_swing(SwingPattern.Motion.SWEEP)
	_check("a thrust reaches its full reach", thrust.forward_reach(), 80.0)
	_check("a sweep reaches the point of its cut", sweep.forward_reach(), 60.0)

	var furthest := 0.0
	for i in 61:
		furthest = maxf(furthest, sweep.offset_at(float(i) / 20.0, false).x)
	_check("no sweep pose goes beyond it", furthest, 60.0)

## Bonus attack speed goes mostly into RECOVERING. Playing the whole swing at
## double speed reads as fast-forward; getting back into position quickly reads
## as a fast weapon.
func _test_swing_attack_speed_favours_the_return() -> void:
	var swing := _make_swing(SwingPattern.Motion.THRUST)

	var neutral := swing.phase_durations(1.0)
	_check("neutral windup is authored", neutral.x, 0.1)
	_check("neutral strike is authored", neutral.y, 0.2)
	_check("neutral return is authored", neutral.z, 0.2)

	var doubled := swing.phase_durations(2.0)
	_check("double speed halves the windup", doubled.x, 0.05)
	_check("double speed halves the strike", doubled.y, 0.1)
	_check("double speed QUARTERS the return", doubled.z, 0.05)

	# Below neutral every phase slows alike, or a slowed weapon would recover
	# faster than it strikes.
	var halved := swing.phase_durations(0.5)
	_check("half speed doubles the strike", halved.y, 0.4)
	_check("half speed doubles the return alike", halved.z, 0.4)

# --- test-only effect ------------------------------------------------------

class GuaranteedCrit extends DynamicEffect:
	func get_hooks() -> Array:
		return [Hooks.Hook.CALCULATE_DAMAGE]

	func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
		var shot := event as ShotSnapshot
		if shot != null:
			shot.crit_chance = 1.0

# --- assertions ------------------------------------------------------------

# --- what a weapon inherits from whoever is holding it ----------------------

func _scaling(stat: StatTypes.Stat, coefficient: float) -> StatScaling:
	var entry := StatScaling.new()
	entry.stat = stat
	entry.coefficient = coefficient
	return entry

func _weapon_from(data: WeaponData) -> WeaponModel:
	var weapon := WeaponModel.new(data)
	weapon.rng = RunRandom.new(1234)
	return weapon

## REGRESSION. Only MELEE_DAMAGE and RANGED_DAMAGE ever crossed from holder to
## weapon; every other combat stat was read off the weapon alone, which made
## four authored items decorative - the stat sheet moved and no shot changed.
func _test_the_wielder_stats_now_reach_the_weapon() -> void:
	var wielder := EntityModel.new()
	wielder.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.FLAT, 0.25, &"item")
	wielder.stats.add_modifier(StatTypes.Stat.RANGE, StatTypes.Modifier.FLAT, 50.0, &"item")
	wielder.stats.add_modifier(StatTypes.Stat.PIERCING, StatTypes.Modifier.FLAT, 2.0, &"item")

	var weapon := _make_weapon()
	weapon.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.BASE, 0.1, &"weapon")
	weapon.stats.add_modifier(StatTypes.Stat.RANGE, StatTypes.Modifier.BASE, 300.0, &"weapon")

	_check("with no wielder a weapon is only itself", weapon.combined_stat(StatTypes.Stat.RANGE), 300.0)

	weapon.set_wielder(wielder)
	_check("the holder's crit chance arrives", weapon.combined_stat(StatTypes.Stat.CRIT_CHANCE), 0.35)
	_check("so does their range", weapon.combined_stat(StatTypes.Stat.RANGE), 350.0)
	_check("and their piercing", weapon.combined_stat(StatTypes.Stat.PIERCING), 2.0)

## The trap this whole mechanism exists to avoid. ATTACK_SPEED is a multiplier
## neutral at 1.0, so ADDING the holder's 1.0 to the weapon's 1.0 would double
## every weapon's rate of fire out of nowhere.
func _test_a_multiplier_multiplies_rather_than_adding() -> void:
	var wielder := EntityModel.new()
	var weapon := _make_weapon()
	weapon.set_wielder(wielder)

	# A player carrying nothing must leave the weapon exactly as it was. Before
	# EntityModel seeded neutrals this read the FLOOR of 0.05 and would have
	# slowed every weapon in the game to a twentieth of its rate.
	_check("a holder with no bonuses changes nothing", weapon.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.0)

	wielder.stats.add_modifier(StatTypes.Stat.ATTACK_SPEED, StatTypes.Modifier.FLAT, 0.4, &"item")
	_check("+40% on the holder is x1.4, not +1.4", weapon.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.4)

	var fast := _make_weapon(2.0)
	fast.set_wielder(wielder)
	_check("and it composes with the weapon's own rate", fast.combined_stat(StatTypes.Stat.ATTACK_SPEED), 2.8)

func _test_inheritance_can_withhold_part_of_a_stat() -> void:
	var wielder := EntityModel.new()
	wielder.stats.add_modifier(StatTypes.Stat.ATTACK_SPEED, StatTypes.Modifier.FLAT, 0.4, &"item")
	wielder.stats.add_modifier(StatTypes.Stat.RANGE, StatTypes.Modifier.FLAT, 100.0, &"item")

	var data := WeaponData.new()
	data.stat_inheritance = [
		_scaling(StatTypes.Stat.ATTACK_SPEED, 0.5),
		_scaling(StatTypes.Stat.RANGE, 0.0),
	]

	var weapon := _weapon_from(data)
	weapon.set_wielder(wielder)
	weapon.stats.add_modifier(StatTypes.Stat.RANGE, StatTypes.Modifier.BASE, 300.0, &"weapon")

	# HALF OF THE DEVIATION, not half of the number: half of a 1.4 attack speed
	# is 1.2. Halving the value itself would hand a well-equipped player a
	# SLOWER weapon than an empty-handed one.
	_check("half of +40% is +20%", weapon.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.2)
	_check("a share of zero takes nothing", weapon.combined_stat(StatTypes.Stat.RANGE), 300.0)
	# Unlisted stats are unaffected and still transfer in full.
	_check("what is not listed still arrives whole", weapon.inheritance_share(StatTypes.Stat.CRIT_CHANCE), 1.0)

func _test_damage_scales_off_whatever_stat_it_names() -> void:
	var wielder := EntityModel.new()
	wielder.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 100.0, &"char")
	wielder.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 200.0, &"char")
	wielder.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 10.0, &"char")

	# A weapon that grows with health and shrinks as its owner runs. Neither
	# needs a line of code - both are two entries in a .tres.
	var data := WeaponData.new()
	data.damage_scaling = [
		_scaling(StatTypes.Stat.MAX_HP, 0.1),
		_scaling(StatTypes.Stat.MOVEMENT_SPEED, -0.02),
	]

	var weapon := _weapon_from(data)
	weapon.set_wielder(wielder)
	weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"weapon")

	# 12 own + 10% of 100 max HP - 2% of 200 speed = 12 + 10 - 4.
	var shot := weapon.build_shot(data)
	_check("damage comes from the stats it names", shot.amount, 18.0)

	# And ONLY from those. A table that silently kept the damage type as well
	# would be a table nobody could read.
	_check_bool("the holder's ranged damage is not added too", is_equal_approx(shot.amount, 28.0), false)

func _test_half_scaling_halves_the_bonus_not_the_weapon() -> void:
	var wielder := EntityModel.new()
	wielder.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 10.0, &"char")

	var data := WeaponData.new()
	data.damage_scaling = [_scaling(StatTypes.Stat.RANGED_DAMAGE, 0.5)]

	var weapon := _weapon_from(data)
	weapon.set_wielder(wielder)
	weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"weapon")

	# The WEAPON's own 12 is untouched and only the holder's 10 is halved. This
	# is the whole lever: a flat bonus applies per hit, so without it a very
	# fast weapon converts every damage item into far more DPS than a slow one.
	_check("the weapon keeps all of its own damage", weapon.build_shot(data).amount, 17.0)

	var empty := WeaponData.new()
	var plain := _weapon_from(empty)
	plain.set_wielder(wielder)
	plain.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"weapon")
	_check("an empty table still means all of it", plain.build_shot(empty).amount, 22.0)

## The user's own example of why damage is rounded down ONCE, at the end: a
## weapon taking half of the holder's bonus gains NOTHING from one +1 and a
## whole point from two. That only holds because the shot carries the fraction
## and the blow is floored where it lands - rounding the +0.5 on the way would
## lose it every time and the weapon could never grow at all.
func _test_a_half_scaling_weapon_needs_two_points_for_one() -> void:
	print("\n-- whole points through a weapon --")
	var data := WeaponData.new()
	data.damage_scaling = [_scaling(StatTypes.Stat.RANGED_DAMAGE, 0.5)]

	var landed := []
	for bonus in [0.0, 1.0, 2.0]:
		var wielder := EntityModel.new()
		if bonus > 0.0:
			wielder.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, bonus, &"item")
		var weapon := _weapon_from(data)
		weapon.set_wielder(wielder)
		weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 3.0, &"weapon")
		weapon.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.PERCENT, -1.0, &"no_crit")

		var target := EntityModel.new()
		target.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 100.0, &"body")
		landed.append(target.apply_damage(weapon.build_shot(data).to_damage_event()))

	_check("bare, it hits for its own 3", landed[0], 3.0)
	_check("+1 is half a point, which is nothing yet", landed[1], 3.0)
	_check("+2 is a whole point", landed[2], 4.0)

## A mechanic the player cannot see reads as a bug: buy +50% ranged damage,
## watch half of it disappear, conclude the item is broken. The text is DERIVED
## from the same tables the arithmetic uses, so it cannot drift from them.
func _test_a_weapon_says_what_it_scales_with() -> void:
	var plain := WeaponData.new()
	_check_int("a weapon with no tables says nothing", plain.detail_notes().size(), 0)

	var data := WeaponData.new()
	data.damage_scaling = [
		_scaling(StatTypes.Stat.RANGED_DAMAGE, 0.5),
		_scaling(StatTypes.Stat.MAX_HP, 0.1),
	]
	data.stat_inheritance = [_scaling(StatTypes.Stat.ATTACK_SPEED, 0.5)]

	var notes := data.detail_notes()
	_check_int("one line per entry", notes.size(), 3)
	# The SAME name the stat sheet shows, and asserted THROUGH tr() rather than
	# against a spelling written out here. The note is a sentence with a name
	# inside it, so it is translated where it is built - a caller handed the
	# whole string could only translate all of it or none of it. Comparing
	# against tr() is what keeps this test honest whether or not a translation
	# happens to be loaded, and two spellings of one name is exactly how a
	# screen ends up disagreeing with itself.
	_check_bool(
		"names the stat as the sheet does",
		notes[0] == "scales 50%% with %s" % tr("STAT_RANGED_DAMAGE"), true
	)
	_check_bool(
		"and the foreign one too",
		notes[1] == "scales 10%% with %s" % tr("STAT_MAX_HP"), true
	)
	_check_bool(
		"inheritance reads differently",
		notes[2] == "inherits 50%% of %s" % tr("STAT_ATTACK_SPEED"), true
	)

## THIRTY stats at once, half of them pulling the other way.
##
## Asserted rather than assumed, because "it is just a list" is exactly the kind
## of claim that turns out to have a cap, a lookup that only checks the first
## match, or a sign that gets lost somewhere. The table is walked in full and
## every entry lands, positive and negative alike.
func _test_a_weapon_may_scale_off_many_stats_in_both_directions() -> void:
	var wielder := EntityModel.new()
	var data := WeaponData.new()
	var expected := 0.0
	var used := 0

	for stat in StatTypes.Stat.values():
		# The weapon's own damage type takes the other path - a share of the
		# holder's bonuses rather than a stat's value - and is covered above.
		if stat == StatTypes.Stat.RANGED_DAMAGE or stat == StatTypes.Stat.MELEE_DAMAGE:
			continue
		# The crit pair is held out for a reason worth recording: piling +10 onto
		# the holder's CRIT_CHANCE made every shot in this test a guaranteed
		# crit, and +10 on CRIT_MULTIPLIER turned the weapon's 2.0 into 22.0, so
		# the total came out 22x. That was the inheritance working exactly as
		# intended and the test asking the wrong question.
		if stat == StatTypes.Stat.CRIT_CHANCE or stat == StatTypes.Stat.CRIT_MULTIPLIER:
			continue
		if used >= 30:
			break

		wielder.stats.add_modifier(stat, StatTypes.Modifier.FLAT, 10.0, &"test")
		# Alternating, so a sign that was being dropped or taken as absolute
		# would show up as a wrong total rather than as a plausible one.
		var coefficient := 0.5 if used % 2 == 0 else -0.25
		data.damage_scaling.append(_scaling(stat, coefficient))
		# Read back rather than assumed to be 10: floors and neutrals apply, and
		# the expectation has to be whatever the stat actually reports.
		expected += wielder.stats.get_stat(stat) * coefficient
		used += 1

	var weapon := _weapon_from(data)
	weapon.set_wielder(wielder)
	weapon.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"weapon")

	_check_int("thirty stats feed one weapon", used, 30)
	_check("and every one of them lands", weapon.build_shot(data).amount, 12.0 + expected)
	_check_int("each gets its own line in the shop", data.detail_notes().size(), 30)

	# Scaled far enough into the negative, a shot comes out below zero. It must
	# deal NOTHING rather than heal what it hits - DamageEvent.final_amount()
	# floors at zero, which is what makes deep negative scaling safe to author.
	var cursed := WeaponData.new()
	cursed.damage_scaling = [_scaling(StatTypes.Stat.MOVEMENT_SPEED, -1.0)]
	var runner := EntityModel.new()
	runner.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 200.0, &"char")

	var weak := _weapon_from(cursed)
	weak.set_wielder(runner)
	weak.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"weapon")

	var shot := weak.build_shot(cursed)
	_check("a shot can go negative", shot.amount, -188.0)

	var victim := EntityModel.new()
	victim.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 50.0, &"body")
	victim.set_hp(50.0)
	var event := DamageEvent.new()
	event.amount = shot.amount
	victim.apply_damage(event)
	_check("but it heals nothing", victim.current_hp, 50.0)

func _check(label: String, actual: float, expected: float) -> void:
	if is_equal_approx(actual, expected):
		_passed += 1
		print("  PASS  %s" % label)
	else:
		_failed += 1
		printerr("  FAIL  %s -> got %s, expected %s" % [label, actual, expected])

func _check_int(label: String, actual: int, expected: int) -> void:
	if actual == expected:
		_passed += 1
		print("  PASS  %s" % label)
	else:
		_failed += 1
		printerr("  FAIL  %s -> got %d, expected %d" % [label, actual, expected])

func _check_bool(label: String, actual: bool, expected: bool) -> void:
	if actual == expected:
		_passed += 1
		print("  PASS  %s" % label)
	else:
		_failed += 1
		printerr("  FAIL  %s -> got %s, expected %s" % [label, actual, expected])

# --- lead-in ---------------------------------------------------------------

## Drives a pattern the way Weapon._physics_process does: the lead-in between
## the wish and the trigger, ended by the attack's first shot. `wants` says,
## per step index, whether there is a target. Returns the times shots went off.
func _simulate_lead(weapon: WeaponModel, pattern: FiringPattern, lead: float, seconds: float,
		wants: Callable = Callable(), step: float = 0.02) -> PackedFloat32Array:
	var times := PackedFloat32Array()
	var i := 0
	while float(i) * step < seconds:
		var wanted: bool = wants.call(i) if wants.is_valid() else true
		var trigger := weapon.step_lead(lead, step, wanted)
		var shots := pattern.advance(weapon, step, trigger)
		for n in shots:
			times.append(float(i + 1) * step)
		if shots > 0:
			weapon.end_lead()
		i += 1
	return times

func _test_a_lead_in_delays_only_the_first_shot() -> void:
	var pattern := FiringInstant.new()
	pattern.base_interval = 1.0
	var plain := _simulate_lead(_make_weapon(), pattern, 0.0, 10.0)
	var led := _simulate_lead(_make_weapon(), pattern, 0.4, 10.0)
	_check("without a lead-in the first shot is at once", plain[0], 0.02)
	_check_bool("with one it waits the lead-in out", absf(led[0] - 0.42) < 0.03, true)
	# Taken inside the interval, so the rate is the authored one: one a second.
	_check_bool("the lead-in costs no rate of fire", absf((led[led.size() - 1] - led[0]) / float(led.size() - 1) - 1.0) < 0.03, true)
	_check_int("and as many shots in ten seconds, bar the first's delay", led.size(), plain.size())

func _test_a_lead_in_commits_once_started() -> void:
	var pattern := FiringInstant.new()
	pattern.base_interval = 3.0
	var weapon := _make_weapon()
	# A target for one step only: the wind-up still runs out and fires.
	var shots := _simulate_lead(weapon, pattern, 0.8, 2.0, func(i: int) -> bool: return i == 0)
	_check_int("a started lead-in finishes with the target gone", shots.size(), 1)
	_check_bool("and fires when it runs out", absf(shots[0] - 0.82) < 0.03, true)
	_check_bool("the attack is over once it has", weapon.is_attacking(), false)
	# Never started without a target.
	var idle := _make_weapon()
	_check_int("no target, no lead-in", _simulate_lead(idle, pattern, 0.8, 2.0, func(_i: int) -> bool: return false).size(), 0)
	_check("and no clock running", idle.lead_clock, -1.0)

func _test_a_lead_in_holds_a_whole_burst() -> void:
	var pattern := FiringBurst.new()
	pattern.base_interval = 3.0
	pattern.shots_per_burst = 3
	pattern.shot_interval = 0.25
	var weapon := _make_weapon()
	var shots := _simulate_lead(weapon, pattern, 0.8, 1.5)
	# The Spinecaster's burst: released on clip frames 16, 21 and 26 at 20 fps.
	_check_int("the burst fires all three", shots.size(), 3)
	_check_bool("the first after the lead-in", absf(shots[0] - 0.82) < 0.03, true)
	_check_bool("the second a quarter second on", absf(shots[1] - shots[0] - 0.25) < 0.03, true)
	_check_bool("the third a quarter second after that", absf(shots[2] - shots[1] - 0.25) < 0.03, true)
	_check_bool("no new lead-in starts mid-burst", weapon.lead_clock < 0.0, true)

func _test_a_lead_in_shortens_with_attack_speed() -> void:
	var data := WeaponData.new()
	data.attack_lead = 0.8
	_check("a lead-in at speed 1", _make_weapon(1.0).lead_duration(data), 0.8)
	_check("halved at speed 2", _make_weapon(2.0).lead_duration(data), 0.4)
	data.attack_lead = 0.0
	_check("none authored is none", _make_weapon(2.0).lead_duration(data), 0.0)
	# The clip a lead-in plays through runs at the same rate, so a release drawn
	# 0.8 clip seconds in lands on the shot at every speed.
	var clip := FlipbookData.new()
	clip.frames = 26
	clip.frames_per_second = 20.0
	_check("a 26-frame clip at 20 fps lasts 1.3 s", clip.clip_length(), 1.3)
	_check_int("0.8 s in is frame 16, the volley's release", clip.clip_frame(0.8), 16)
	_check_int("a clip starts on frame 0", clip.clip_frame(0.0), 0)
	_check_int("and holds its last frame past the end", clip.clip_frame(9.0), 25)

func _test_a_turn_passes_the_cooldown_on() -> void:
	var first := _make_weapon()
	var second := _make_weapon()
	first.cooldown = 3.0
	second.cooldown = 0.0
	second.take_turn_from(first)
	_check("the next weapon waits what the last one would have", second.cooldown, 3.0)
	second.cooldown = 5.0
	second.take_turn_from(first)
	_check("but never less than its own", second.cooldown, 5.0)
	# Handed the turn, it starts its lead-in exactly as the first would have.
	var pattern := FiringInstant.new()
	pattern.base_interval = 3.0
	var next := _make_weapon()
	next.take_turn_from(first)
	var shots := _simulate_lead(next, pattern, 0.8, 4.0)
	_check_bool("its first shot comes on the passed-on cooldown", absf(shots[0] - 3.0) < 0.05, true)
