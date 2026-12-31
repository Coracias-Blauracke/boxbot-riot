extends SceneTree

## Tests for the weapon logic layer:
##   godot --headless --path . --script res://tests/weapon_test.gd

var _passed: int = 0
var _failed: int = 0

func _initialize() -> void:
	_test_every_enemy_has_seats_for_its_statuses()
	_test_blood_on_the_floor()
	_test_shot_observation()
	_test_eighth_wave_damage_breakpoints()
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
	_test_target_without_a_status()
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
	_test_directed_swings()
	_test_swing_takes_half_of_attack_speed()
	_test_the_pause_starts_when_the_blow_ends()
	_test_the_wielder_stats_now_reach_the_weapon()
	_test_a_multiplier_multiplies_rather_than_adding()
	_test_inheritance_can_withhold_part_of_a_stat()
	_test_damage_scales_off_whatever_stat_it_names()
	_test_half_scaling_halves_the_bonus_not_the_weapon()
	_test_a_half_scaling_weapon_needs_two_points_for_one()
	_test_a_card_says_what_a_weapon_scales_with()
	_test_a_card_leaves_nothing_out()
	_test_every_authored_card_reads()
	_test_a_seat_says_only_what_a_chassis_trades()
	_test_every_chassis_fits_its_seat()
	_test_a_players_shot_ends_at_its_range()
	_test_a_gun_kicks_and_settles()
	_test_prices_compound_with_the_waves()
	_test_a_weapon_may_scale_off_many_stats_in_both_directions()
	_test_a_lead_in_delays_only_the_first_shot()
	_test_a_lead_in_commits_once_started()
	_test_a_lead_in_holds_a_whole_burst()
	_test_a_lead_in_shortens_with_attack_speed()
	_test_a_turn_passes_the_cooldown_on()
	_test_a_drawn_gun_points_its_barrel()
	_test_everything_on_sale_is_drawn()
	_test_a_rack_stands_beside_the_body()
	_test_every_gun_shoots_one_round()
	_test_a_weapons_own_effects_fire()
	_test_a_weapons_buff_is_its_own()
	_test_lightning_jumps_and_stops()
	_test_a_kill_reloads()
	_test_a_beam_takes_the_nearest_first()
	_test_orbiting_blades()
	_test_a_ring_and_a_crowd()
	_test_a_puddle_keeps_hurting()
	_test_a_blast_pushes()
	_test_a_ricochet_is_told_apart()
	_test_a_bounce_picks_its_target()
	_test_the_bouncing_build()
	_test_the_new_bouncing_weapons()
	_test_one_status_of_several()
	_test_the_fist_and_elemental_classes()
	_test_the_piercing_build()
	_test_the_precision_build()
	_test_the_heavy_build()
	_test_a_domino_falls_on_one_more()
	_test_the_fists_build()
	_test_the_fire_build()
	_test_the_cold_build()
	_test_the_poison_build()
	_test_a_status_is_handed_on()
	_test_the_bleed_build()
	_test_the_explosions_build()
	_test_the_lightning_build()
	_test_the_tank_build()
	_test_the_runner_build()
	_test_the_scrap_build()
	_test_the_regeneration_build()
	_test_the_machine_build()
	_test_machines_are_set_down()
	_test_a_weapon_that_leaves_takes_its_buff()
	_test_the_bridges()
	_test_a_critical_hit_wounds()
	_test_the_general_pieces()
	_test_lone_gun_stays_alone()
	_test_a_heal_is_heard()
	_test_a_dodge_is_answered()
	_test_a_weapon_answers_a_hit_on_its_holder()
	_test_arcs_are_counted()
	_test_an_explosion_goes_off_again()
	_test_fire_is_not_lost_on_the_dead()
	_test_a_blast_takes_the_weapons_share()
	_test_a_killing_blow_shortens_the_pause_once()
	_test_what_a_kill_did_not_need()
	_test_overkill_is_not_boosted_twice()
	_test_a_shot_grows_to_double()
	_test_which_shots_can_turn_back()
	_test_an_elemental_weapon_reads_elemental_damage()
	_test_every_family_is_whole()

	_finish.call_deferred()

## A node is ready only once the tree runs, so what needs one is asked last.
func _test_eighth_wave_damage_breakpoints() -> void:
	var holder := EntityModel.new()
	holder.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 15.0)
	var pipe := load("res://content/weapons/sawn_pipe_1.tres") as WeaponData
	var weapon := _weapon_from(pipe)
	weapon.set_wielder(holder)
	weapon.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.PERCENT, -1.0)
	var arch := EntityModel.new(load("res://content/enemies/archback.tres"))
	_check("one normal pellet deals six damage to an Archback", arch.apply_damage(weapon.build_shot(pipe).to_damage_event()), 6.0)
	# A pistol shoots about once a second and a better one a little faster.
	var pace := func(id: String) -> float: return (load(ShopEntryData.path_of("weapons", id)) as WeaponData).firing.base_interval
	_check("a starting pistol's pace", pace.call("bolt_driver_1"), 1.15)
	_check_bool("a red one shoots faster", pace.call("bolt_driver_4") < 0.95, true)
	_check("a machine gun does not", pace.call("heavy_stubber_4"), pace.call("heavy_stubber_1"))
	_check("Sawn Pipe no longer throws the shooter back", pipe.recoil, 0.0)
	var rocket := load("res://content/old/weapons/bug_bazooka_1.tres") as WeaponData
	var explosion := rocket.projectile.innate_effects[0] as EffectBlast
	_check_bool("a noncritical splash leaves a fresh Vaultshell alive at +6",
		StatTypes.whole_damage((rocket.base_stats[0].value + 6.0 * rocket.damage_scaling[0].coefficient) * explosion.blast.damage_scaling[0].coefficient) < 32.0, true)

func _test_shot_observation() -> void:
	var shot := ShotSnapshot.new()
	shot.amount = 7
	var hit := shot.to_damage_event()
	_check_bool("fragments share the original attack id", hit.attack_id == shot.scaled(0.5).to_damage_event().attack_id, true)
	_check_bool("separate attacks have distinct ids", hit.attack_id != ShotSnapshot.new().to_damage_event().attack_id, true)
	var target := EntityModel.new(load("res://content/enemies/scuttleback.tres"))
	var seen: Array[float] = []
	target.hit_observer = func(_event: DamageEvent, hp: float, amount: float) -> void:
		seen.append(amount - hp)
	target.apply_damage(hit)
	_check_bool("observer sees five excess damage before death", seen == [5.0], true)

func _finish() -> void:
	_test_a_blow_stays_with_its_target()
	# Needs a live tree, which there is none of before the first frame.
	await process_frame
	_test_a_shot_bounces_off_its_shooter()
	_test_a_blow_throws_one_spike()
	_test_a_kill_costs_no_piercing()
	_test_a_beam_counts_who_it_passes()
	_test_a_crit_goes_through_one_more()
	_test_a_blow_sends_a_bar_ahead()
	await _test_a_shot_turns_back_once()
	_test_a_bounce_sharpens_the_shot()

	print("\n=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)

# --- the arsenal's mechanics -------------------------------------------------

func _body(side: WorldTypes.Faction, at: Vector2, hp: float = 100.0) -> EntityModel:
	var body := EntityModel.new()
	body.rng = RunRandom.new(5)
	body.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, hp, &"body")
	body.revive(1.0)
	body.faction = side
	body.world_position = at
	return body

func _field(bodies: Array) -> WorldCensus:
	var census := WorldCensus.new()
	for body: EntityModel in bodies:
		census.register(body)
	return census

func _in_hands_of(holder: EntityModel, effects: Array[DynamicEffect], elemental: bool = false) -> WeaponModel:
	var data := WeaponData.new()
	data.elemental = elemental
	var damage := StatModifier.new()
	damage.stat = data.own_damage_stat()
	damage.value = 10.0
	data.base_stats = [damage]
	data.innate_effects = effects
	var weapon := WeaponModel.new(data)
	weapon.set_wielder(holder)
	weapon.rng = holder.rng
	return weapon

func _shot_from(weapon: WeaponModel) -> ShotSnapshot:
	return weapon.build_shot(weapon._weapon_data)

## The Serrated Drill never made anything bleed: what happens BECAUSE of a hit
## was only ever told to the holder, and the effect sat on the weapon.
func _test_a_weapons_own_effects_fire() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(50.0, 0.0))
	var other := _body(WorldTypes.Faction.ENEMIES, Vector2(60.0, 0.0))
	var bleed := EffectApplyStatusOnHit.new()
	bleed.status = load("res://content/statuses/bleed.tres")
	bleed.base_chance = 1.0
	var drill := _in_hands_of(holder, [bleed])
	var pistol := _in_hands_of(holder, [])
	bug.apply_damage(_shot_from(drill).to_damage_event())
	other.apply_damage(_shot_from(pistol).to_damage_event())
	_check_bool("a weapon's own on-hit effect lands", bug.statuses.has(&"bleed"), true)
	_check_bool("and only for that weapon's hits", other.statuses.has(&"bleed"), false)

	# The authored file, not only the rule.
	var authored := load("res://content/weapons/serrated_drill_1.tres") as WeaponData
	var real := WeaponModel.new(authored)
	real.set_wielder(holder)
	real.rng = holder.rng
	var patient := _body(WorldTypes.Faction.ENEMIES, Vector2(50.0, 0.0), 1000.0)
	for i in 30:
		patient.apply_damage(real.build_shot(authored).to_damage_event())
	_check_bool("the Serrated Drill makes things bleed", patient.statuses.has(&"bleed"), true)

func _test_a_weapons_buff_is_its_own() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var buff := EffectBuffOnEvent.new()
	buff.occasion = EffectOnEvent.Occasion.HIT
	buff.stat = StatTypes.Stat.ATTACK_SPEED
	buff.value = 0.5
	buff.duration = 1.0
	buff.weapon_only = true
	var fast := _in_hands_of(holder, [buff])
	var plain := _in_hands_of(holder, [])
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(50.0, 0.0))
	bug.apply_damage(_shot_from(fast).to_damage_event())
	_check("the weapon that hit speeds up", fast.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.5)
	_check("the one beside it does not", plain.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.0)
	var tick := TickEvent.new()
	tick.delta = 1.1
	tick.weapon = fast
	fast.effects.dispatch(holder, Hooks.Hook.ON_TICK, tick)
	_check("and it wears off on the weapon's clock", fast.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.0)

func _test_lightning_jumps_and_stops() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var bugs: Array = []
	for i in 5:
		bugs.append(_body(WorldTypes.Faction.ENEMIES, Vector2(100.0 * float(i + 1), 0.0)))
	var census := _field([holder] + bugs)
	var chain := EffectChain.new()
	chain.jumps = 2
	chain.radius = 120.0
	chain.share = 0.5
	var zapper := _in_hands_of(holder, [chain], true)
	var arcs: Array = []
	holder.arc_struck.connect(func(path: PackedVector2Array, _tint: Color) -> void: arcs.append(path.size()))
	(bugs[0] as EntityModel).apply_damage(_shot_from(zapper).to_damage_event())
	_check("the one that was hit takes it all", (bugs[0] as EntityModel).current_hp, 90.0)
	_check("the next takes a share", (bugs[1] as EntityModel).current_hp, 95.0)
	_check("so does the one after", (bugs[2] as EntityModel).current_hp, 95.0)
	_check("and it stops at its jumps", (bugs[3] as EntityModel).current_hp, 100.0)
	_check_int("one arc through three points is drawn", arcs.size(), 1)
	_check_int("with every creature on it", arcs[0], 3)
	_check_int("the census saw them all", census.count_alive(), 6)

func _test_a_kill_reloads() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var reload := EffectReloadOnEvent.new()
	var gun := _in_hands_of(holder, [reload])
	gun.cooldown = 2.0
	_body(WorldTypes.Faction.ENEMIES, Vector2.ZERO).apply_damage(_shot_from(gun).to_damage_event())
	_check("a hit changes nothing", gun.cooldown, 2.0)
	_body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 5.0).apply_damage(_shot_from(gun).to_damage_event())
	_check("a kill has it ready at once", gun.cooldown, 0.0)

func _test_a_beam_takes_the_nearest_first() -> void:
	var beam := BeamData.new()
	beam.width = 10.0
	var at := PackedVector2Array([
		Vector2(300.0, 0.0), Vector2(100.0, 20.0), Vector2(100.0, 40.0), Vector2(-50.0, 0.0), Vector2(500.0, 0.0),
	])
	var radii := PackedFloat32Array([20.0, 20.0, 20.0, 20.0, 20.0])
	_check_bool("everything on the line, nearest first",
		beam.hits(Vector2.ZERO, Vector2.RIGHT, 400.0, at, radii, 9) == [1, 0], true)
	_check_bool("and no more than it pierces",
		beam.hits(Vector2.ZERO, Vector2.RIGHT, 400.0, at, radii, 1) == [1], true)

func _test_orbiting_blades() -> void:
	var orbit := OrbitData.new()
	orbit.count = 2
	orbit.radius = 100.0
	orbit.turns_per_second = 0.5
	_check("a blade starts on its ring", orbit.offset_of(0, 0.0).x, 100.0)
	_check("the second one opposite", orbit.offset_of(1, 0.0).x, -100.0)
	_check("half a turn in a second", orbit.offset_of(0, 1.0).x, -100.0)
	_check("and reach widens the ring", orbit.offset_of(0, 0.0, 1.5).x, 150.0)

func _test_a_ring_and_a_crowd() -> void:
	var ring := SpreadRing.new()
	ring.count = 4
	var ways := ring.directions(Vector2.RIGHT, 0.0, RunRandom.new(1))
	_check_int("one shot each way", ways.size(), 4)
	_check("the first where it aims", ways[0].x, 1.0)
	_check("the third straight back", ways[2].x, -1.0)

	var at := PackedVector2Array([Vector2(50.0, 0.0), Vector2(300.0, 0.0), Vector2(320.0, 0.0), Vector2(310.0, 20.0), Vector2(450.0, 0.0)])
	var place := TargetByPlace.new()
	_check_bool("a crowd draws the shot", place.select(Vector2.ZERO, at, [], 500.0) in [1, 2, 3], true)
	place.mode = TargetByPlace.Mode.FARTHEST
	_check_int("or the farthest does", place.select(Vector2.ZERO, at, [], 500.0), 4)
	_check_int("within range", place.select(Vector2.ZERO, at, [], 100.0), 0)

func _test_a_puddle_keeps_hurting() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(10.0, 0.0))
	var census := _field([holder, bug])
	var blast := BlastData.new()
	blast.base_damage = 5.0
	blast.edge_damage_share = 1.0
	blast.linger_time = 2.0
	blast.linger_interval = 0.5
	var laid: Array = []
	holder.zone_laid.connect(func(zone: BlastZone) -> void: laid.append(zone))
	holder.detonate(blast, Vector2.ZERO)
	_check_int("a blast that lingers lays a patch", laid.size(), 1)
	_check("the first hit is the blast itself", bug.current_hp, 95.0)
	var zone: BlastZone = laid[0]
	for i in 4:
		zone.advance(0.25)
	_check("then one every half second", bug.current_hp, 85.0)
	for i in 12:
		zone.advance(0.25)
	_check("until it dries up", bug.current_hp, 75.0)
	_check_bool("and it lets go of its owner", zone.is_over() and zone.source == null, true)
	_check_int("the census saw both", census.count_alive(), 2)

func _test_a_blast_pushes() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(50.0, 0.0))
	var census := _field([holder, bug])
	var blast := BlastData.new()
	blast.base_damage = 1.0
	blast.push = 300.0
	holder.detonate(blast, Vector2.ZERO)
	_check("away from the centre", bug.take_shove().x, 300.0)
	_check("once", bug.take_shove().x, 0.0)
	blast.push = -300.0
	holder.detonate(blast, Vector2.ZERO)
	_check("or towards it", bug.take_shove().x, -300.0)
	_check_int("the census saw both", census.count_alive(), 2)

func _test_a_ricochet_is_told_apart() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var trick := EffectConditionalDamage.new()
	trick.condition = EffectConditionalDamage.Condition.BOUNCED
	trick.bonus = 1.0
	var gun := _in_hands_of(holder, [trick])
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	bug.apply_damage(_shot_from(gun).to_damage_event())
	_check("a straight hit is plain", bug.current_hp, 90.0)
	var second := _shot_from(gun).to_damage_event()
	second.bounces = 1
	bug.apply_damage(second)
	_check("a ricochet doubles", bug.current_hp, 70.0)

## A bounce goes to anybody at all, and to the nearest only when it is told to.
func _test_a_bounce_picks_its_target() -> void:
	var rng := RunRandom.new(11)
	var spots := PackedVector2Array([Vector2(900, 0), Vector2(50, 0), Vector2(0, -400)])
	var seen := {}
	for roll in 60:
		seen[Ricochet.pick(spots, Vector2.ZERO, false, rng)] = true
	_check_int("any of them may be next", seen.size(), 3)
	_check_int("homing takes the nearest", Ricochet.pick(spots, Vector2.ZERO, true, rng), 1)
	_check_int("measured from where it struck", Ricochet.pick(spots, Vector2(800, 0), true, rng), 0)
	_check_int("nobody left", Ricochet.pick(PackedVector2Array(), Vector2.ZERO, false, rng), -1)
	var arena := Vector2(2048, 1536)
	_check_bool("a bounce lives long enough to cross the arena",
		Ricochet.lifetime(0.8, 850.0, arena) * 850.0 > arena.length(), true)
	_check("no lifetime stays none", Ricochet.lifetime(0.0, 850.0, arena), 0.0)

## Flames and bubbles sit where output/enemies/status_marks/draw.cjs measured the back.
## A sheet added or cut otherwise since then would have none, or somebody else's.
func _test_every_enemy_has_seats_for_its_statuses() -> void:
	var missing := PackedStringArray()
	var outside := PackedStringArray()
	for file in DirAccess.get_files_at("res://content/enemies"):
		var bug := load("res://content/enemies/" + file.trim_suffix(".remap")) as EnemyData
		var books: Array[FlipbookData] = [bug.flipbook]
		books.append_array(bug.flipbook_variants)
		if bug.hatch_clip != null:
			books.append(bug.hatch_clip)
		for armament in bug.armaments:
			if armament != null and armament.clip != null:
				books.append(armament.clip)
		for book in books:
			var back := StatusMarks.back_of(book)
			if back == null or not [1, book.frames].has(back.flames.size()) or back.bubbles.size() != back.flames.size():
				missing.append(file)
				continue
			var picture := book.picture().grow(1.0)
			for facing: float in [1.0, -1.0]:
				var placed := StatusMarks.place(book, facing)
				for seats: PackedVector2Array in back.flames:
					for seat in seats:
						var at := placed * seat
						if not picture.has_point(Vector2(at.x * facing, at.y)):
							outside.append(file)
	_check_bool("every enemy sheet has seats for its marks %s" % [missing], missing.is_empty(), true)
	_check_bool("all of them on the picture, mirrored too %s" % [outside], outside.is_empty(), true)
	var crawl := load("res://content/appearances/archback.tres") as FlipbookData
	_check_int("the archback's follow every frame", StatusMarks.back_of(crawl).flames.size(), crawl.frames)

	var bug := EntityModel.new(load("res://content/enemies/scuttleback.tres"))
	bug.rng = RunRandom.new(1)
	_check_int("nothing on it, nothing shown", StatusMarks.of(bug.statuses), 0)
	bug.statuses.apply(bug, load("res://content/statuses/slow.tres"))
	bug.statuses.apply(bug, load("res://content/statuses/bleed.tres"))
	_check_int("what sits on it is shown", StatusMarks.of(bug.statuses), StatusMarks.SLOW | StatusMarks.BLEED)
	bug.statuses.clear_all(bug)
	_check_int("and nothing once it is gone", StatusMarks.of(bug.statuses), 0)

func _test_blood_on_the_floor() -> void:
	var blood := BloodMarks.new()
	blood._ready()
	var trail := BloodMarks.Trail.new()
	var at := Vector2.ZERO
	var walk := func(bleeds: bool, seconds: float, speed: float) -> void:
		for i in int(seconds * 60.0):
			blood._now += 1.0 / 60.0
			at.x += speed / 60.0
			blood.follow(trail, bleeds, Vector2(at.x, 0.0), 1.0, 30.0)
	walk.call(false, 0.5, 280.0)
	_check_int("nobody bleeds, no blood", blood.steps + blood.puddles, 0)
	walk.call(true, 1.0, 280.0)
	_check_bool("a smear behind whoever walks", blood.steps >= 17 and blood.steps <= 20, true)
	_check_int("and no puddle", blood.puddles, 0)
	var steps := blood.steps
	walk.call(true, 6.0, 0.0)
	_check_int("one puddle under whoever stands, however long", blood.puddles, 1)
	_check_int("and no smear", blood.steps, steps)
	_check_int("one creature bleeds", blood._bleeding, 1)
	blood.forget(trail)
	blood.forget(trail)
	_check_int("a dead one is counted out once", blood._bleeding, 0)

	_check_bool("a small one leaves a shorter smear",
		BloodMarks.smear_time(0.85, 250.0, 1) < BloodMarks.smear_time(1.4, 250.0, 1), true)
	_check("half as long with twice as many as fit",
		BloodMarks.smear_time(1.0, 250.0, BloodMarks.FULL * 2), BloodMarks.smear_time(1.0, 250.0, 1) * 0.5)
	for i in BloodMarks.CAPACITY * 2:
		blood._next()
	_check_int("the floor holds so much and no more", blood.multimesh.visible_instance_count, BloodMarks.CAPACITY)
	blood.free()

## Hits `bug` with a shot that has `bounces` left and returns it, still flying.
func _bouncing_shot(player: Actor, bounces: int, seek: float, keep: float) -> Projectile:
	var shot := (load("res://scenes/projectiles/projectile.tscn") as PackedScene).instantiate() as Projectile
	var weapon := _in_hands_of(player.model, [])
	shot.launch(load("res://content/projectiles/bullet.tres"), _shot_from(weapon), Vector2.RIGHT, 0, bounces, 1.0, player.world)
	shot.ricochet(seek, keep)
	root.add_child(shot)
	return shot

func _test_a_shot_bounces_off_its_shooter() -> void:
	var world := WorldModel.new()
	var player := (load("res://scenes/actors/character.tscn") as PackedScene).instantiate() as Character
	var chassis := load("res://content/characters/standard_unit.tres") as CharacterData
	player.bind(EntityModel.new(chassis), chassis, world)
	root.add_child(player)
	player.model.rng = RunRandom.new(4)
	var boss_data := load("res://content/enemies/stiltfang.tres") as EnemyData
	var boss := (load("res://scenes/actors/enemy.tscn") as PackedScene).instantiate() as Enemy
	boss.bind(EntityModel.new(boss_data), boss_data, world)
	boss.position = Vector2(400.0, 0.0)
	root.add_child(boss)

	# Alone with a boss: nobody else to go to, so it flies off and is gone.
	var plain := _bouncing_shot(player, 1, 0.0, 0.0)
	plain._already_hit.append(boss.model)
	plain._hit(boss.model, Vector2(330.0, 0.0))
	_check_int("the bounce is spent", plain.bounce_left, 0)
	_check_bool("it does not vanish on the spot", plain.is_queued_for_deletion(), false)
	_check_bool("it does not turn to the player", plain._homeward == null, true)

	# With Side Mirrors the player is the one target left.
	player.model.add_item(load("res://content/items/side_mirrors.tres"))
	var shot := _bouncing_shot(player, 1, 0.0, 0.0)
	shot._already_hit.append(boss.model)
	shot._hit(boss.model, Vector2(330.0, 0.0))
	_check_bool("it flies back at the player", shot._homeward == player, true)
	_check("straight at them", shot.direction.angle_to(Vector2.LEFT), 0.0)
	shot.global_position = Vector2(20.0, 0.0)
	_check_bool("and bounces off", shot._passed_shooter(Vector2(-30.0, 0.0)), true)
	_check_bool("the boss may be hit again", shot._already_hit.has(boss.model), false)
	_check_bool("and is where it goes", shot.direction.x > 0.99, true)
	_check("the player is not hurt", player.model.current_hp, player.model.get_max_hp())

	# A bounce that is not used up is still there.
	var spared := 0
	for i in 200:
		var one := _bouncing_shot(player, 1, 0.0, 5.0)
		one._already_hit.append(boss.model)
		one._hit(boss.model, Vector2(330.0, 0.0))
		spared += one.bounce_left
		one.free()
		boss.model.set_hp(boss.model.get_max_hp())
	_check_bool("never kept more than 80%% of the time (%d of 200)" % spared, spared > 140 and spared < 180, true)
	for node: Node in [plain, shot, boss, player]:
		node.free()

## The characters, items and class settled in docs/builds.md, as authored.
func _test_the_bouncing_build() -> void:
	var hit := func(holder: EntityModel, amount: float, bounces: int) -> float:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		var event := _shot_from(_in_hands_of(holder, [])).to_damage_event()
		event.amount = amount
		event.bounces = bounces
		return bug.apply_damage(event)

	var banker := EntityModel.new(load("res://content/characters/bank_shot.tres") as CharacterData)
	_check("Bank Shot: half before a bounce", hit.call(banker, 40.0, 0), 20.0)
	_check("half as much again after one", hit.call(banker, 40.0, 1), 60.0)
	_check("and no more after three", hit.call(banker, 40.0, 3), 60.0)

	var pinball := EntityModel.new(load("res://content/characters/pinball.tres") as CharacterData)
	_check("Pinball: 30% off every hit", hit.call(pinball, 40.0, 1), 28.0)
	_check("one bounce for every weapon", pinball.stats.get_stat(StatTypes.Stat.BOUNCING), 1.0)
	pinball.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"item")
	for tick in 5:
		pinball.notify(Hooks.Hook.ON_TICK, TickEvent.new())
	_check("ten collected are worth seven", pinball.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 7.0)
	_check("melee has nothing to lose", pinball.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 0.0)
	pinball.stats.remove_all_from_source(&"item")
	pinball.notify(Hooks.Hook.ON_TICK, TickEvent.new())
	_check("and selling it leaves nothing behind", pinball.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 0.0)

	var kit := EntityModel.new()
	kit.add_item(load("res://content/items/ricochet_kit.tres"))
	_check("Ricochet Kit: 35% off every hit", hit.call(kit, 40.0, 0), 26.0)
	var seeker := EntityModel.new()
	var chip := load("res://content/items/radar_dish.tres") as ItemData
	seeker.add_item(chip, 2)
	_check("two chips are an even chance", seeker.stats.get_stat(StatTypes.Stat.BOUNCE_SEEK), 0.5)
	_check_bool("and a third is not for sale", chip.can_be_acquired_by(seeker), false)

	var gunner := EntityModel.new()
	gunner.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
	gunner.weapon_classes = load("res://content/weapons/classes/default_classes.tres")
	var carom := load("res://content/weapons/carom_pistol_1.tres") as WeaponData
	for copy in 3:
		gunner.add_weapon(carom)
	_check("three Carom Pistols lend nobody a bounce", gunner.stats.get_stat(StatTypes.Stat.BOUNCING), 0.0)
	_check("a hit in two hundred heals", gunner.stats.get_stat(StatTypes.Stat.LIFESTEAL), 0.005)
	var regular := EntityModel.new()
	regular.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
	regular.weapon_classes = gunner.weapon_classes
	for copy in 6:
		regular.add_weapon(carom)
	_check("and six heal no more than three", regular.stats.get_stat(StatTypes.Stat.LIFESTEAL), 0.005)
	_check_bool("a bounce hits a little harder", hit.call(gunner, 100.0, 1) >= 104.0, true)
	_check("a first hit does not", hit.call(gunner, 100.0, 0), 100.0)

func _family(id: String, tier: int) -> WeaponData:
	return load("res://content/weapons/%s_%d.tres" % [id, tier]) as WeaponData

func _test_the_new_bouncing_weapons() -> void:
	for tier in range(1, 5):
		var dice := WeaponModel.new(_family("lucky_break", tier))
		_check("Lucky Break %d keeps a bounce" % tier, dice.stats.get_stat(StatTypes.Stat.BOUNCE_KEEP), 0.15 + 0.05 * tier)
		for id: String in ["carom_pistol", "lucky_break", "roulette_cannon", "spike_knuckles"]:
			_check("%s %d starts with one bounce" % [id, tier],
				WeaponModel.new(_family(id, tier)).stats.get_stat(StatTypes.Stat.BOUNCING), 1.0)
	_check_int("the cannon deals elemental damage", _family("roulette_cannon", 1).own_damage_type(), StatTypes.DamageType.ELEMENTAL)

func _bug_at(world: WorldModel, at: Vector2) -> Enemy:
	var data := load("res://content/enemies/stiltfang.tres") as EnemyData
	var bug := (load("res://scenes/actors/enemy.tscn") as PackedScene).instantiate() as Enemy
	bug.bind(EntityModel.new(data), data, world)
	bug.position = at
	root.add_child(bug)
	return bug

func _spikes() -> Array:
	return root.get_children().filter(func(node: Node) -> bool: return node is Projectile)

## Spike Knuckles: one spike a blow, however many it lands on, and never at
## whoever was struck.
func _test_a_blow_throws_one_spike() -> void:
	var world := WorldModel.new()
	var player := (load("res://scenes/actors/character.tscn") as PackedScene).instantiate() as Character
	var chassis := load("res://content/characters/standard_unit.tres") as CharacterData
	player.bind(EntityModel.new(chassis), chassis, world)
	root.add_child(player)
	player.model.rng = RunRandom.new(4)
	var near := _bug_at(world, Vector2(100.0, 0.0))
	var fist := Weapon.new()
	fist.bind(_family("spike_knuckles", 1), player)
	fist.model.rng = player.model.rng
	root.add_child(fist)

	fist._start_swing(fist.model.build_shot(fist.data))
	fist._land_swing_hit(near, Vector2.ZERO)
	_check_int("nobody else to throw at", _spikes().size(), 0)

	var beside := _bug_at(world, Vector2(100.0, 40.0))
	var far := _bug_at(world, Vector2(-600.0, 0.0))
	fist._cancel_swing()
	var shot := fist.model.build_shot(fist.data)
	fist._start_swing(shot)
	fist._land_swing_hit(near, Vector2.ZERO)
	fist._land_swing_hit(beside, Vector2.ZERO)
	_check_int("one spike for a blow that hit two", _spikes().size(), 1)
	var spike: Projectile = _spikes()[0]
	_check("half as strong as the blow", spike.snapshot.amount, shot.amount * 0.5)
	_check_int("it is a melee hit", spike.snapshot.damage_type, StatTypes.DamageType.MELEE)
	_check_int("with a bounce left", spike.bounce_left, 1)
	_check_bool("it leaves the struck one alone", spike._already_hit.has(near.model), true)
	var towards: Array = [beside, far].map(
		func(bug: Actor) -> float: return absf(spike.direction.angle_to(bug.global_position - near.global_position)))
	_check("and flies straight at another", towards.min(), 0.0)
	spike.free()

	fist._cancel_swing()
	fist._start_swing(fist.model.build_shot(fist.data))
	fist._land_swing_hit(near, Vector2.ZERO)
	_check_int("the next blow throws again", _spikes().size(), 1)
	for node: Node in _spikes() + [fist, near, beside, far, player]:
		node.free()

## The Roulette Cannon's: one of three, never two at once, a third of the time.
func _test_one_status_of_several() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var effect: DynamicEffect = _family("roulette_cannon", 1).innate_effects[0]
	var cannon := _in_hands_of(holder, [effect], true)
	var seen := {}
	var landed := 0
	for roll in 600:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 1000.0)
		bug.rng = holder.rng
		bug.apply_damage(_shot_from(cannon).to_damage_event())
		var on_it: Array = ["burn", "slow", "shock"].filter(
			func(id: String) -> bool: return bug.statuses.has(StringName(id)))
		landed += on_it.size()
		for id: String in on_it:
			seen[id] = seen.get(id, 0) + 1
		if on_it.size() > 1:
			_check_int("never two from one hit", on_it.size(), 1)
	_check_bool("a third of the hits (%d of 600)" % landed, landed > 160 and landed < 236, true)
	_check_int("any of the three", seen.size(), 3)
	for id: String in seen:
		_check_bool("%s as often as the others (%d)" % [id, seen[id]], seen[id] > 40, true)
	_check_bool("the card names them", effect.describe(EffectInstance.new(effect, null, 1)).contains("burn, slow or shock"), true)

func _test_the_fist_and_elemental_classes() -> void:
	var bonus := func(id: String, count: int, stat: StatTypes.Stat) -> float:
		var holder := EntityModel.new()
		holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
		holder.weapon_classes = load("res://content/weapons/classes/default_classes.tres")
		for copy in count:
			holder.add_weapon(_family(id, 1))
		return holder.stats.get_stat(stat)
	var armor := [0.0, 2.0, 2.0, 3.0, 3.0, 5.0]
	var dodge := [0.0, 0.0, 0.03, 0.03, 0.06, 0.09]
	var elemental := [0.0, 1.0, 1.0, 2.0, 2.0, 3.0]
	var chance := [0.0, 0.0, 0.03, 0.03, 0.06, 0.06]
	for i in 6:
		_check("%d fists: armor" % (i + 1), bonus.call("spike_knuckles", i + 1, StatTypes.Stat.ARMOR), armor[i])
		_check("%d fists: dodge" % (i + 1), bonus.call("spike_knuckles", i + 1, StatTypes.Stat.DODGE), dodge[i])
		_check("%d elemental: damage" % (i + 1), bonus.call("roulette_cannon", i + 1, StatTypes.Stat.ELEMENTAL_DAMAGE), elemental[i])
		_check("%d elemental: status chance" % (i + 1), bonus.call("roulette_cannon", i + 1, StatTypes.Stat.STATUS_CHANCE), chance[i])

# --- piercing ----------------------------------------------------------------

const PIERCING_WEAPONS := {"crossbow": 2, "harpoon_gun": 3, "anti_tank_rifle": 6, "coil_lance": 30, "rebar_spear": 2}

func _item(id: String) -> ItemData:
	return load("res://content/items/%s.tres" % id) as ItemData

func _holding(id: String) -> EntityModel:
	var holder := EntityModel.new()
	holder.add_item(_item(id))
	return holder

## The items, class, weapons and character of the piercing build, as authored.
func _test_the_piercing_build() -> void:
	# A hit of `amount` by a shot that has been through `pierced` enemies and may
	# go through `left` more; -1 is no shot at all.
	var hit := func(holder: EntityModel, amount: float, pierced: int, left: int, bounces: int = 0) -> float:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		var event := _shot_from(_in_hands_of(holder, [])).to_damage_event()
		event.amount = amount
		event.pierced = pierced
		event.pierces_left = left
		event.bounces = bounces
		return bug.apply_damage(event)

	var waxed := _holding("waxed_rounds")
	_check("Waxed Rounds: nothing for the first", hit.call(waxed, 10.0, 0, 2), 10.0)
	_check("a point for the one behind", hit.call(waxed, 10.0, 1, 1), 11.0)
	_check("and nothing for a blow", hit.call(waxed, 10.0, 0, -1), 10.0)
	waxed.add_item(_item("waxed_rounds"))
	_check("two copies are two points", hit.call(waxed, 10.0, 3, 0), 12.0)

	var coil := _holding("railgun_coil")
	_check("Railgun Coil: one more piercing", coil.stats.get_stat(StatTypes.Stat.PIERCING), 1.0)
	_check("for 8% of every hit", hit.call(coil, 50.0, 0, 1), 46.0)
	_check("a blow too", hit.call(coil, 50.0, 0, -1), 46.0)

	var sign_post := _holding("dead_end")
	_check("Dead End: 10% a piercing on the first", hit.call(sign_post, 20.0, 0, 2), 24.0)
	_check("half as much again at most", hit.call(sign_post, 20.0, 0, 30), 30.0)
	_check("nothing without piercing", hit.call(sign_post, 20.0, 0, 0), 20.0)
	_check("nothing for the second", hit.call(sign_post, 20.0, 1, 5), 20.0)
	_check("nothing after a bounce", hit.call(sign_post, 20.0, 0, 5, 1), 20.0)
	_check("nothing for a blow", hit.call(sign_post, 20.0, 0, -1), 20.0)
	_check("Return Stroke: a fifth off every hit", hit.call(_holding("return_stroke"), 20.0, 1, 1), 16.0)

	var skewer := EntityModel.new(load("res://content/characters/skewer.tres") as CharacterData)
	_check("Skewer: two piercing for every weapon", skewer.stats.get_stat(StatTypes.Stat.PIERCING), 2.0)
	_check("40% off the first", hit.call(skewer, 20.0, 0, 2), 12.0)
	_check("nothing off the next", hit.call(skewer, 20.0, 1, 1), 20.0)
	_check("nothing off a blow or a blast", hit.call(skewer, 20.0, 0, -1), 20.0)

	var behind := [0.0, 1.0, 1.0, 2.0, 2.0, 3.0]
	var reach := [0.0, 0.0, 15.0, 15.0, 30.0, 30.0]
	for i in 6:
		var holder := EntityModel.new()
		holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
		holder.weapon_classes = load("res://content/weapons/classes/default_classes.tres")
		for copy in i + 1:
			holder.add_weapon(_family("crossbow", 1))
		_check("%d piercing weapons: behind the first" % (i + 1), hit.call(holder, 10.0, 1, 1), 10.0 + behind[i])
		_check("%d piercing weapons: the first" % (i + 1), hit.call(holder, 10.0, 0, 2), 10.0)
		_check("%d piercing weapons: range" % (i + 1), holder.stats.get_stat(StatTypes.Stat.RANGE), reach[i])

	for id: String in PIERCING_WEAPONS:
		for tier in range(1, 5):
			var data := _family(id, tier)
			_check("%s %d: piercing" % [id, tier],
				WeaponModel.new(data).stats.get_stat(StatTypes.Stat.PIERCING), PIERCING_WEAPONS[id])
			_check_bool("%s %d is of its class alone" % [id, tier], data.tags == [&"piercing"], true)
			_check_bool("%s %d takes a share of the stat" % [id, tier], data.damage_scaling[0].coefficient <= 0.6, true)

	var says := func(id: String, words: String) -> bool:
		for effect in _item(id).dynamic_effects:
			if effect.describe(EffectInstance.new(effect, null, 1)) == words:
				return true
		return false
	_check_bool("the card of Waxed Rounds", says.call("waxed_rounds", "+1 damage to enemies behind the first"), true)
	_check_bool("the card of Dead End", says.call("dead_end",
		"+10% damage to the first enemy a shot hits for every piercing it has, up to +50%"), true)

# --- precision ---------------------------------------------------------------

## Family: [damage, piercing, crit, share of the stat, range].
const PRECISION_WEAPONS := {
	"long_rifle": [22, 0, 0.25, 1.0, 1000], "overwatch_rifle": [16, 0, 0.15, 0.9, 950],
	"marksman_rifle": [9, 0, 0.1, 0.6, 820], "hand_cannon": [12, 1, 0.25, 0.7, 520],
	"bayonet": [11, 0, 0.25, 0.8, 200],
}

## The items, class, weapons and character of the precision build, as authored.
func _test_the_precision_build() -> void:
	const S := StatTypes.Stat
	var hit := func(holder: EntityModel, crit: bool, away: float = 0.0, melee: bool = false) -> float:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(away, 0.0))
		var event := DamageEvent.new()
		event.source = holder
		event.amount = 20.0
		event.damage_type = StatTypes.DamageType.MELEE if melee else StatTypes.DamageType.RANGED
		event.is_crit = crit
		return bug.apply_damage(event)

	_check("Glass Eye: crit chance", _holding("glass_eye").stats.get_stat(S.CRIT_CHANCE), 0.03)
	var scope := _holding("spotting_scope")
	_check("Spotting Scope: a tenth more from afar", hit.call(scope, false, 351.0), 22.0)
	_check("and nothing from near", hit.call(scope, false, 349.0), 20.0)
	scope.add_item(_item("spotting_scope"))
	_check("two copies are a fifth", hit.call(scope, false, 351.0), 24.0)
	var shells := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	shells.add_item(_item("hollow_points"))
	_check("Hollow Points: what a crit multiplies by", _in_hands_of(shells, []).combined_stat(S.CRIT_MULTIPLIER), 2.5)
	_check_int("one copy of it", _item("hollow_points").max_copies, 1)
	_check_int("one copy of Exit Wound", _item("exit_wound").max_copies, 1)
	_check_int("one of Overkill", _item("overkill").max_copies, 1)

	var bullseye := EntityModel.new(load("res://content/characters/bullseye.tres") as CharacterData)
	_check("Bullseye: crit chance", bullseye.stats.get_stat(S.CRIT_CHANCE), 0.1)
	_check("20 HP", bullseye.get_max_hp(), 20.0)
	_check("30% more on a crit", hit.call(bullseye, true), 26.0)
	_check("30% less on the rest", hit.call(bullseye, false), 14.0)
	_check("a blow counts too", hit.call(bullseye, false, 0.0, true), 14.0)

	var chance := [0.0, 0.02, 0.02, 0.04, 0.04, 0.07]
	var reach := [0.0, 0.0, 20.0, 20.0, 40.0, 40.0]
	for i in 6:
		var holder := EntityModel.new()
		holder.stats.add_modifier(S.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
		holder.weapon_classes = load("res://content/weapons/classes/default_classes.tres")
		for copy in i + 1:
			holder.add_weapon(_family("hand_cannon", 1))
		_check("%d precision weapons: crit chance" % (i + 1), holder.stats.get_stat(S.CRIT_CHANCE), chance[i])
		_check("%d precision weapons: range" % (i + 1), holder.stats.get_stat(S.RANGE), reach[i])

	for id: String in PRECISION_WEAPONS:
		var row: Array = PRECISION_WEAPONS[id]
		_check("%s: damage" % id, WeaponModel.new(_family(id, 1)).stats.get_stat(_family(id, 1).own_damage_stat()), row[0])
		for tier in range(1, 5):
			var data := _family(id, tier)
			var model := WeaponModel.new(data)
			_check("%s %d: piercing" % [id, tier], model.stats.get_stat(S.PIERCING), row[1])
			_check("%s %d: crit" % [id, tier], model.stats.get_stat(S.CRIT_CHANCE), row[2])
			_check("%s %d: range" % [id, tier], model.stats.get_stat(S.RANGE), row[4])
			_check("%s %d: share of the stat" % [id, tier], data.damage_scaling[0].coefficient, row[3])
			_check_bool("%s %d is of its class alone" % [id, tier], data.tags == [&"precision"], true)

	# In a row on one enemy, and from the start on another.
	var marksman := WeaponModel.new(_family("marksman_rifle", 1))
	var shooter := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	marksman.set_wielder(shooter)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 1000.0)
	var dealt: Array[float] = []
	for i in 7:
		var event := DamageEvent.new()
		event.source = shooter
		event.weapon = marksman
		event.amount = 20.0
		event.damage_type = StatTypes.DamageType.RANGED
		dealt.append(bug.apply_damage(event))
	_check_bool("Marksman Rifle: 15% a hit up to 75%", dealt == [20.0, 23.0, 26.0, 29.0, 32.0, 35.0, 35.0], true)

	var says := func(id: String, words: String) -> bool:
		var effect := _item(id).dynamic_effects[0]
		return effect.describe(EffectInstance.new(effect, null, 1)) == words
	_check_bool("the card of Exit Wound", says.call("exit_wound", "A critical shot goes through one more enemy"), true)
	_check_bool("the card of Overkill", says.call("overkill",
		"Damage a kill did not need goes to the nearest enemy within 250, up to 3 times"), true)

## Bugs of 5 HP a hundred apart, the first one hit for `amount`. Returns their HP.
func _overkill(holder: EntityModel, amount: float, bugs: Array, crit: bool = false, type: StatTypes.DamageType = StatTypes.DamageType.RANGED) -> Array[float]:
	holder.add_item(_item("overkill"))
	var census := _field([holder] + bugs)
	var event := DamageEvent.new()
	event.source = holder
	event.amount = amount
	event.damage_type = type
	event.is_crit = crit
	(bugs[0] as EntityModel).apply_damage(event)
	var left: Array[float] = []
	for bug: EntityModel in bugs:
		left.append(bug.current_hp)
	census.invalidate()
	_check_int("only the dead are gone", census.count_alive(), 1 + bugs.size() - left.count(0.0))
	return left

func _line_of_bugs(count: int, apart: float = 100.0, hp: float = 5.0) -> Array:
	var bugs: Array = []
	for i in count:
		bugs.append(_body(WorldTypes.Faction.ENEMIES, Vector2(apart * float(i + 1), 0.0), hp))
	return bugs

func _test_what_a_kill_did_not_need() -> void:
	var shooter := func() -> EntityModel: return _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	_check_bool("the rest goes to the next one", _overkill(shooter.call(), 8.0, _line_of_bugs(3)) == [0.0, 2.0, 5.0], true)
	_check_bool("and what that one did not need goes on",
		_overkill(shooter.call(), 13.0, _line_of_bugs(3)) == [0.0, 0.0, 2.0], true)
	_check_bool("three times at most",
		_overkill(shooter.call(), 1000.0, _line_of_bugs(6)) == [0.0, 0.0, 0.0, 0.0, 5.0, 5.0], true)
	_check_bool("nothing beyond 250", _overkill(shooter.call(), 50.0, _line_of_bugs(2, 251.0)) == [0.0, 5.0], true)
	_check_bool("nothing when it was just enough", _overkill(shooter.call(), 5.0, _line_of_bugs(2)) == [0.0, 5.0], true)
	_check_bool("a status tick passes nothing on",
		_overkill(shooter.call(), 50.0, _line_of_bugs(2), false, StatTypes.DamageType.BLEED) == [0.0, 5.0], true)

## The number that goes on has every bonus in it already.
func _test_overkill_is_not_boosted_twice() -> void:
	var bullseye := EntityModel.new(load("res://content/characters/bullseye.tres") as CharacterData)
	bullseye.faction = WorldTypes.Faction.PLAYERS
	var bugs := _line_of_bugs(2, 100.0, 50.0)
	# 50 on a crit is 65: 15 too many, and 19 if the bonus came again.
	_check_bool("a crit", _overkill(bullseye, 50.0, bugs, true) == [0.0, 35.0], true)
	_check_int("the kill is the player's", bullseye.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED), 1)

## Exit Wound: a projectile, a beam, and what a blow throws; one crit, one more.
func _test_a_crit_goes_through_one_more() -> void:
	var player := _range_with(["exit_wound"])
	var plain := _range_with([])
	var pierce_of := func(holder: Character, id: String, crit: bool) -> int:
		var gun := Weapon.new()
		gun.bind(_family(id, 1), holder)
		gun.model.rng = holder.model.rng
		gun.model.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.FLAT, 1.0 if crit else -1.0, &"test")
		root.add_child(gun)
		var shot := gun.model.build_shot(gun.data)
		gun._fire_projectiles(shot, PackedVector2Array([Vector2.RIGHT]))
		var bullet: Projectile = _spikes()[0]
		var passes := bullet.pierce_left
		bullet.free()
		gun.free()
		return passes
	_check_int("Hand Cannon goes through one", pierce_of.call(player, "hand_cannon", false), 1)
	_check_int("through two on a crit", pierce_of.call(player, "hand_cannon", true), 2)
	_check_int("Long Rifle through one", pierce_of.call(player, "long_rifle", true), 1)
	_check_int("and not without the item", pierce_of.call(plain, "long_rifle", true), 0)

	var bugs: Array[Enemy] = []
	for i in 3:
		bugs.append(_standing_bug(player.world, Vector2(200.0 + 150.0 * i, 0.0)))
	var laser := Weapon.new()
	laser.bind(load("res://content/weapons/laser_sight_1.tres"), player)
	root.add_child(laser)
	var beam := ShotSnapshot.new()
	beam.source = player.model
	beam.amount = 20.0
	beam.crit_chance = 1.0
	beam.roll_crit(player.model.rng, laser.model, player.model)
	laser._fire_beam(beam, Vector2.RIGHT)
	_check_bool("a beam reaches the third", bugs[2].model.current_hp < 1000.0, true)

	var spear := Weapon.new()
	spear.bind(_family("rebar_spear", 1), player)
	spear.model.rng = player.model.rng
	spear.model.stats.add_modifier(StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.FLAT, 1.0, &"test")
	root.add_child(spear)
	spear._start_swing(spear.model.build_shot(spear.data))
	spear._land_swing_hit(bugs[0], Vector2.ZERO)
	_check_int("so does the bar of a blow", (_spikes()[0] as Projectile).pierce_left, 3)
	for node: Node in _spikes() + root.get_children().filter(func(one: Node) -> bool: return one is BeamFlash) + bugs + [laser, spear, player, plain]:
		node.free()

# --- heavy blows -------------------------------------------------------------

## Family: [damage, pause after the blow, share of Melee Damage].
const HEAVY_WEAPONS := {
	"fire_axe": [18, 1.1, 0.8], "pickaxe": [15, 0.9, 0.8], "baseball_bat": [12, 0.6, 0.6],
	"steel_pipe": [8, 0.6, 0.5], "slug_gun": [14, 1.5, 0.6],
}

## The items, class, weapons and character of the heavy build, as authored.
func _test_the_heavy_build() -> void:
	const S := StatTypes.Stat
	for id: String in HEAVY_WEAPONS:
		var row: Array = HEAVY_WEAPONS[id]
		var data := _family(id, 1)
		_check("%s: damage" % id, WeaponModel.new(data).stats.get_stat(data.own_damage_stat()), row[0])
		_check("%s: seconds" % id, data.firing.base_interval, row[1])
		_check_bool("%s is of its class alone" % id, data.tags == [&"heavy"], true)
		var holder := EntityModel.new()
		holder.stats.add_modifier(S.MELEE_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"item")
		holder.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 100.0, &"item")
		var held := WeaponModel.new(data)
		held.set_wielder(holder)
		_check("%s grows with Melee Damage only" % id,
			held._base_damage(holder, data.own_damage_type(), data), row[0] + 10.0 * row[2])
	var sheet := load("res://content/stats/stat_sheet.tres") as StatSheet
	_check_int("the card of the Slug Gun names one stat", EntryLines.build(_family("slug_gun", 1), sheet)[0].parts.size(), 3)

	var melee := [0.0, 2.0, 2.0, 3.0, 3.0, 4.0]
	var armor := [10.0, 10.0, 8.0, 8.0, 6.4, 6.4]
	for i in 6:
		var holder := EntityModel.new()
		holder.stats.add_modifier(S.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
		holder.weapon_classes = load("res://content/weapons/classes/default_classes.tres")
		for copy in i + 1:
			holder.add_weapon(_family("steel_pipe", 1))
		_check("%d heavy weapons: Melee Damage" % (i + 1), holder.stats.get_stat(S.MELEE_DAMAGE), melee[i])
		var hit := DamageEvent.new()
		hit.source = holder
		hit.target = _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		hit.armor = 10.0
		holder.pipeline(Hooks.Hook.ON_OUTGOING_DAMAGE, hit)
		_check("%d heavy weapons: what is left of 10 armor" % (i + 1), hit.armor, armor[i])

	_check("Whetstone", _holding("whetstone").stats.get_stat(S.MELEE_DAMAGE), 1.0)
	var dumbbell := _holding("dumbbell")
	_check("Dumbbell: Melee Damage", dumbbell.stats.get_stat(S.MELEE_DAMAGE), 3.0)
	_check("and its price", dumbbell.stats.get_stat(S.ATTACK_SPEED), 0.96)

	var anvil := _holding("dead_weight")
	_check("Dead Weight: slower", anvil.stats.get_stat(S.ATTACK_SPEED), 0.85)
	_check("half as much again for a blow", _hit_by(anvil, StatTypes.DamageType.MELEE, -1), 30.0)
	_check("nothing for what a blow lets go", _hit_by(anvil, StatTypes.DamageType.MELEE, 2), 20.0)
	_check("nor for a gun", _hit_by(anvil, StatTypes.DamageType.RANGED, 0), 20.0)

	var wrecker := EntityModel.new(load("res://content/characters/wrecker.tres") as CharacterData)
	_check("Wrecker has collected nothing", wrecker.stats.get_stat(S.MELEE_DAMAGE), 0.0)
	wrecker.stats.add_modifier(S.MELEE_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"item")
	for tick in 5:
		wrecker.notify(Hooks.Hook.ON_TICK, TickEvent.new())
	_check("ten collected are worth thirteen", wrecker.stats.get_stat(S.MELEE_DAMAGE), 13.0)
	wrecker.stats.remove_all_from_source(&"item")
	wrecker.notify(Hooks.Hook.ON_TICK, TickEvent.new())
	_check("and selling it leaves nothing behind", wrecker.stats.get_stat(S.MELEE_DAMAGE), 0.0)
	wrecker.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"item")
	_check("half of what a gun collects", wrecker.stats.get_stat(S.RANGED_DAMAGE), 5.0)

	var card := func(effect: DynamicEffect) -> String: return effect.describe(EffectInstance.new(effect, null, 1))
	_check_bool("Wrecker's card", card.call(
		(load("res://content/characters/wrecker.tres") as CharacterData).innate_effects[0]) \
		== "Melee Damage you collect counts 30% more", true)
	_check_bool("the card of Follow-Through", card.call(_item("follow_through").dynamic_effects[0]) \
		== "A melee blow that kills: the pause before the next one is 33% shorter", true)

## What 20 damage of `holder` does to somebody without armor.
func _hit_by(holder: EntityModel, type: StatTypes.DamageType, left: int) -> float:
	var event := DamageEvent.new()
	event.source = holder
	event.amount = 20.0
	event.damage_type = type
	event.pierces_left = left
	return _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO).apply_damage(event)

func _test_a_domino_falls_on_one_more() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	holder.add_item(_item("domino"))
	var struck := _body(WorldTypes.Faction.ENEMIES, Vector2(150.0, 0.0))
	var beside := _body(WorldTypes.Faction.ENEMIES, Vector2(150.0, 60.0))
	var behind := _body(WorldTypes.Faction.ENEMIES, Vector2(250.0, 30.0))
	var last := _body(WorldTypes.Faction.ENEMIES, Vector2(330.0, 30.0))
	var census := _field([holder, struck, beside, behind, last])
	var strike := func(left: int) -> void:
		var event := DamageEvent.new()
		event.source = holder
		event.amount = 20.0
		event.damage_type = StatTypes.DamageType.MELEE
		event.pierces_left = left
		struck.apply_damage(event)
	strike.call(1)
	_check("a shot knocks nobody over", behind.current_hp, 100.0)
	strike.call(-1)
	_check("Domino: half of the blow for the one behind", behind.current_hp, 90.0)
	_check("nobody beside", beside.current_hp, 100.0)
	_check("and it stops there", last.current_hp, 100.0)
	_check_int("all of them still stand", census.count_alive(), 5)

func _test_a_killing_blow_shortens_the_pause_once() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	holder.add_item(_item("follow_through"))
	var bat := WeaponModel.new(_family("baseball_bat", 1))
	bat.set_wielder(holder)
	bat.rng = holder.rng
	bat.cooldown = 1.0
	var land := func(shot: ShotSnapshot, hp: float) -> void:
		_body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, hp).apply_damage(shot.to_damage_event())
	var blow := _shot_from(bat)
	land.call(blow, 500.0)
	_check("nobody died, nothing changes", bat.cooldown, 1.0)
	land.call(blow, 1.0)
	_check("Follow-Through: a third off", bat.cooldown, 0.67)
	land.call(blow, 1.0)
	_check("once a blow, however many it kills", bat.cooldown, 0.67)
	bat.cooldown = 1.0
	land.call(_shot_from(bat), 1.0)
	_check("and again with the next blow", bat.cooldown, 0.67)
	var gun := WeaponModel.new(_family("slug_gun", 1))
	gun.set_wielder(holder)
	gun.rng = holder.rng
	gun.cooldown = 1.0
	land.call(_shot_from(gun), 1.0)
	_check("nothing for a gun", gun.cooldown, 1.0)

# --- fists -------------------------------------------------------------------

## Family: [damage, share of Melee Damage, crit].
const FIST_WEAPONS := {"work_gloves": [9, 0.7, 0.05], "brass_knuckles": [8, 0.7, 0.2], "combo_gloves": [7, 0.5, 0.05]}

## The items, weapons and character of the fists build, as authored.
func _test_the_fists_build() -> void:
	const S := StatTypes.Stat
	for id: String in FIST_WEAPONS:
		var data := _family(id, 1)
		var model := WeaponModel.new(data)
		_check("%s: damage" % id, model.stats.get_stat(S.MELEE_DAMAGE), FIST_WEAPONS[id][0])
		_check("%s: share" % id, data.damage_scaling[0].coefficient, FIST_WEAPONS[id][1])
		_check("%s: crit" % id, model.stats.get_stat(S.CRIT_CHANCE), FIST_WEAPONS[id][2])
		_check("%s: pause" % id, data.firing.base_interval, 0.2)
		_check_bool("%s is of its class alone" % id, data.tags == [&"fist"], true)
	var gloves := WeaponModel.new(_family("combo_gloves", 1))
	gloves.rng = RunRandom.new(5)
	gloves.stats.add_modifier(S.CRIT_CHANCE, StatTypes.Modifier.FLAT, -1.0, &"test")
	var blows: Array[float] = []
	for i in 4:
		blows.append(_shot_from(gloves).amount)
	_check_bool("Combo Gloves: every third blow is double", blows == [7.0, 7.0, 14.0, 7.0], true)

	# Melee Damage after so many hits, and two seconds without one.
	var after := func(holder: EntityModel, hits: int) -> float:
		for i in hits:
			_hit_by(holder, StatTypes.DamageType.MELEE, -1)
		return holder.stats.get_stat(S.MELEE_DAMAGE)
	var rest := func(holder: EntityModel) -> float:
		var tick := TickEvent.new()
		tick.delta = 2.1
		tick.in_combat = true
		holder.notify(Hooks.Hook.ON_TICK, tick)
		return holder.stats.get_stat(S.MELEE_DAMAGE)

	var wraps := _holding("hand_wraps")
	_check("Hand Wraps: one hit", after.call(wraps, 1), 1.0)
	_check("two at most", after.call(wraps, 5), 2.0)
	_check("gone after two seconds without a hit", rest.call(wraps), 0.0)
	wraps.add_item(_item("hand_wraps"))
	_check("two copies are four", after.call(wraps, 5), 4.0)
	var brawler := EntityModel.new(load("res://content/characters/brawler.tres") as CharacterData)
	_check("Brawler: three at most", after.call(brawler, 9), 3.0)
	_check("gone after two seconds without a hit", rest.call(brawler), 0.0)
	_check("20 HP", brawler.get_max_hp(), 20.0)
	brawler.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"item")
	_check("half of what a gun collects", brawler.stats.get_stat(S.RANGED_DAMAGE), 5.0)

	var belt := _holding("title_belt")
	_check("Title Belt: nothing for nine hits", after.call(belt, 9), 0.0)
	_check("one for ten", after.call(belt, 1), 1.0)
	_check("eight at most", after.call(belt, 200), 8.0)
	_check("a pause costs nothing", rest.call(belt), 8.0)
	var over := WaveEvent.new()
	over.ended = true
	belt.notify(Hooks.Hook.ON_WAVE_ENDED, over)
	_check("the next wave starts from nothing", belt.stats.get_stat(S.MELEE_DAMAGE), 0.0)

	var glass := _holding("close_quarters")
	_check("Close Quarters: 15% from near", _hit_by(glass, StatTypes.DamageType.MELEE, -1), 23.0)
	glass.world_position = Vector2(201.0, 0.0)
	_check("nothing from further", _hit_by(glass, StatTypes.DamageType.MELEE, -1), 20.0)

	var masked := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	masked.add_item(_item("second_skin"))
	for near in [1, 3, 8]:
		var crowd: Array = [masked, _body(WorldTypes.Faction.ENEMIES, Vector2(201.0, 0.0))]
		for i in near:
			crowd.append(_body(WorldTypes.Faction.ENEMIES, Vector2(150.0, 0.0)))
		var tick := TickEvent.new()
		tick.census = _field(crowd)
		masked.notify(Hooks.Hook.ON_TICK, tick)
		_check("Second Skin: armor with %d near" % near, masked.stats.get_stat(S.ARMOR), minf(near, 5.0))

	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	holder.add_item(_item("one_two"))
	var fist := _in_hands_of(holder, [])
	var total := 0.0
	for i in 8:
		var shot := _shot_from(fist)
		total += shot.amount / (2.0 if shot.is_crit else 1.0)
	_check("One-Two: two attacks of eight are double", total, 100.0)

# --- fire --------------------------------------------------------------------

## Family: [damage, seconds between attacks or the pause after a blow, share of
## Elemental Damage, piercing].
const FIRE_WEAPONS := {
	"flare_gun": [8, 1.3, 0.3, 0], "dragon_breath": [6, 1.4, 0.2, 0], "molotov": [5, 2.4, 0.2, 0],
	"nest_torch": [3, 1.0, 0.25, 2], "thermal_lance": [9, 0.6, 0.5, 0],
}

## Damage, pace, share and piercing of a family, its classes, and that all tiers agree.
## Weapons of a build that carry the class of another one too.
const SECOND_CLASSES := {
	"sledgehammer": &"heavy", "grudge_hammer": &"heavy", "stun_grenade": &"explosive",
	"mine_layer": &"explosive", "throwing_knives": &"piercing",
}

func _check_families(rows: Dictionary, tags: Array[StringName]) -> void:
	for id: String in rows:
		var row: Array = rows[id]
		var expected := tags.duplicate()
		if SECOND_CLASSES.has(id):
			expected.append(SECOND_CLASSES[id])
		var first := _family(id, 1)
		_check("%s: damage" % id, WeaponModel.new(first).stats.get_stat(first.own_damage_stat()), row[0])
		_check("%s: pace" % id, first.firing.base_interval, row[1])
		for tier in range(1, 5):
			var data := _family(id, tier)
			_check("%s %d: share of the stat" % [id, tier], data.damage_scaling[0].coefficient, row[2])
			_check("%s %d: piercing" % [id, tier], WeaponModel.new(data).stats.get_stat(StatTypes.Stat.PIERCING), row[3])
			_check_bool("%s %d is of its classes alone" % [id, tier], data.tags == expected, true)

## A holder with so many of one weapon and their class.
func _rack_of(id: String, count: int) -> EntityModel:
	var holder := EntityModel.new()
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"hands")
	holder.weapon_classes = load("res://content/weapons/classes/default_classes.tres")
	for copy in count:
		holder.add_weapon(_family(id, 1))
	return holder

func _says(id: String) -> String:
	var effect := _item(id).dynamic_effects[0]
	return effect.describe(EffectInstance.new(effect, null, 1))

## The items, class, weapons and character of the fire build, as authored.
func _test_the_fire_build() -> void:
	const S := StatTypes.Stat
	_check_families(FIRE_WEAPONS, [&"fire", &"elemental"])
	for id: String in FIRE_WEAPONS:
		var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
		var weapon := _weapon_from(_family(id, 1))
		weapon.set_wielder(holder)
		weapon.rng = holder.rng
		var lit := 0
		for i in 20:
			var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
			bug.apply_damage(_shot_from(weapon).to_damage_event())
			lit += int(bug.statuses.has(&"burn"))
		_check_int("%s always lights" % id, lit, 20)
	_check_bool("Flare Gun looks for whoever does not burn", _family("flare_gun", 1).targeting is TargetWithoutStatus, true)

	_check("Hot Coil: burn damage", _holding("hot_coil").stats.get_stat(S.BURN_DAMAGE), 1.0)
	_check("and it costs health", _body_with("hot_coil").get_max_hp(), 99.0)
	_check("Dry Grass: one more catches fire", _holding("dry_grass").stats.get_stat(S.BURN_SPREAD_TARGETS), 1.0)
	_check("Firestorm: four more", _holding("firestorm").stats.get_stat(S.BURN_SPREAD_TARGETS), 4.0)
	_check("and further", _holding("firestorm").stats.get_stat(S.BURN_SPREAD_RADIUS), 0.3)
	_check("for a quarter of every hit", _hit_by(_holding("firestorm"), StatTypes.DamageType.MELEE, -1), 15.0)
	_check("a fire is no hit", _hit_by(_holding("firestorm"), StatTypes.DamageType.BURN, -1), 20.0)
	var flash := _holding("flash_point")
	var twice := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	for i in 3:
		twice.apply_status(load("res://content/statuses/burn.tres"), flash)
	_check_int("Flash Point: two fires on one bug", twice.statuses.get_stacks(&"burn"), 2)

	var joy := _body_with("pyrojoy")
	var crowd: Array = [joy]
	for i in 20:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		bug.apply_status(load("res://content/statuses/burn.tres"))
		crowd.append(bug)
		if i == 9 or i == 19:
			var tick := TickEvent.new()
			tick.census = _field(crowd)
			joy.notify(Hooks.Hook.ON_TICK, tick)
			_check("Pyrojoy: attack speed with %d burning" % (i + 1), joy.stats.get_stat(S.ATTACK_SPEED), 1.1 if i == 9 else 1.15)
	_check_bool("the card says where it ends", _says("pyrojoy").ends_with("for every enemy with burn, up to +15% Attack Speed"), true)

	var reach := [0.0, 0.1, 0.2, 0.2, 0.3, 0.4]
	for i in 6:
		var rack := _rack_of("flare_gun", i + 1)
		_check("%d fire weapons: how far fire jumps" % (i + 1), rack.stats.get_stat(S.BURN_SPREAD_RADIUS), reach[i])
		_check("%d fire weapons: burn damage" % (i + 1), rack.stats.get_stat(S.BURN_DAMAGE), 1.0 if i >= 3 else 0.0)

	var pyro := EntityModel.new(load("res://content/characters/pyromaniac.tres") as CharacterData)
	pyro.faction = WorldTypes.Faction.PLAYERS
	_check_bool("Pyromaniac starts with more than one shot", (load("res://content/characters/pyromaniac.tres") as CharacterData).starting_weapons == [_family("dragon_breath", 1)], true)
	_check("Pyromaniac: hits deal 40% less", _hit_by(pyro, StatTypes.DamageType.MELEE, -1), 12.0)
	var hit := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	var event := DamageEvent.new()
	event.source = pyro
	event.amount = 5.0
	hit.apply_damage(event)
	_check_bool("and light, whatever they are", hit.statuses.has(&"burn"), true)

func _body_with(id: String) -> EntityModel:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	holder.add_item(_item(id))
	return holder

# --- cold --------------------------------------------------------------------

## Family: [damage, pace, share of Elemental Damage, piercing].
const COLD_WEAPONS := {
	"frost_sprayer": [2, 1.0, 0.2, 3], "cryo_grenade": [3, 2.8, 0.2, 0],
	"icicle_rifle": [9, 1.15, 0.5, 0], "ice_pick": [9, 0.3, 0.5, 0],
}

## Damage of a hit for 20 on a bug that is slowed, or not.
func _hit_slowed(holder: EntityModel, slowed: bool, weapon: WeaponModel = null) -> float:
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	if slowed:
		bug.apply_status(load("res://content/statuses/slow.tres"))
	var event := DamageEvent.new()
	event.source = holder
	event.weapon = weapon
	event.amount = 20.0
	event.damage_type = StatTypes.DamageType.ELEMENTAL
	return bug.apply_damage(event)

## The items, class, weapons and character of the cold build, as authored.
func _test_the_cold_build() -> void:
	const S := StatTypes.Stat
	_check_families(COLD_WEAPONS, [&"cold", &"elemental"])
	var plain := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	for id: String in COLD_WEAPONS:
		var weapon := _weapon_from(_family(id, 1))
		var slows := id in ["frost_sprayer", "cryo_grenade"]
		_check("%s: a hit on the slowed" % id, _hit_slowed(plain, true, weapon), 20.0 if slows else 30.0)
		var status := weapon._weapon_data.innate_effects[0] as EffectApplyStatusOnHit
		_check("%s: chance to slow" % id, status.base_chance if status != null else 0.0, {"frost_sprayer": 0.6, "cryo_grenade": 1.0}.get(id, 0.0))

	var core := _body_with("frozen_gem")
	_check("Frozen Gem: 15% more to the slowed", _hit_slowed(core, true), 23.0)
	_check("nothing to the rest", _hit_slowed(core, false), 20.0)
	_check_bool("the card of Damp Rag", _says("damp_rag") == "Hits have a 10% base chance to cause 1 slow", true)
	_check_bool("the card of Black Ice", _says("black_ice") == "Hits on enemies with slow have a 5% base chance to cause 1 shock", true)

	# [item, seconds until it works, how far it reaches]
	for row: Array in [["frost_vent", 4.0, 220.0], ["absolute_zero", 0.5, 250.0]]:
		var holder := _body_with(row[0])
		var near := _body(WorldTypes.Faction.ENEMIES, Vector2(row[2] - 1.0, 0.0))
		var far := _body(WorldTypes.Faction.ENEMIES, Vector2(row[2] + 1.0, 0.0))
		var census := _field([holder, near, far])
		var tick := TickEvent.new()
		tick.in_combat = true
		tick.census = census
		tick.delta = row[1] - 0.1
		holder.notify(Hooks.Hook.ON_TICK, tick)
		_check_bool("%s: not yet" % row[0], near.statuses.has(&"slow"), false)
		tick.delta = 0.2
		holder.notify(Hooks.Hook.ON_TICK, tick)
		_check_bool("%s: slows whoever is near" % row[0], near.statuses.has(&"slow"), true)
		_check_bool("and nobody else", far.statuses.has(&"slow"), false)
	var zero := _body_with("absolute_zero")
	zero.stats.add_modifier(S.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 440.0, &"legs")
	_check("Absolute Zero: slower itself", zero.stats.get_stat(S.MOVEMENT_SPEED), 396.0)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	bug.stats.add_modifier(S.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0, &"legs")
	bug.apply_status(load("res://content/statuses/slow.tres"), zero)
	_check("a slow takes 45% instead of 30%", bug.stats.get_stat(S.MOVEMENT_SPEED), 55.0)

	var chance := [0.0, 0.05, 0.05, 0.1, 0.1, 0.15]
	var power := [0.0, 0.0, 0.05, 0.05, 0.1, 0.15]
	for i in 6:
		var rack := _rack_of("ice_pick", i + 1)
		_check("%d cold weapons: slow chance" % (i + 1), rack.stats.get_stat(S.SLOW_CHANCE), chance[i])
		_check("%d cold weapons: slow power" % (i + 1), rack.stats.get_stat(S.SLOW_POWER), power[i])

	var frostbite := EntityModel.new(load("res://content/characters/frostbite.tres") as CharacterData)
	frostbite.faction = WorldTypes.Faction.PLAYERS
	_check("Frostbite: a quarter less", _hit_slowed(frostbite, false), 15.0)
	_check("60% more to the slowed", _hit_slowed(frostbite, true), 24.0)

# --- poison ------------------------------------------------------------------

## Family: [damage, pace, share of the stat, piercing].
const POISON_WEAPONS := {
	"toxic_dart": [6, 1.1, 0.3, 1], "pest_sprayer": [2, 1.0, 0.1, 3], "gas_grenade": [3, 2.6, 0.2, 0],
	"poison_dagger": [8, 0.25, 0.4, 0], "catalyst_rifle": [10, 1.5, 0.5, 0],
}

func _dosed(doses: int, at: Vector2 = Vector2.ZERO, hp: float = 100.0) -> EntityModel:
	var bug := _body(WorldTypes.Faction.ENEMIES, at, hp)
	if doses > 0:
		bug.apply_status(load("res://content/statuses/poison.tres"), null, doses)
	return bug

## The items, class, weapons and character of the poison build, as authored.
func _test_the_poison_build() -> void:
	const S := StatTypes.Stat
	_check_families(POISON_WEAPONS, [&"chemical"])
	var chances := {"toxic_dart": 0.3, "pest_sprayer": 0.1, "gas_grenade": 0.15, "poison_dagger": 0.25}
	for id: String in chances:
		var dose := _family(id, 1).innate_effects[0] as EffectApplyStatusOnHit
		_check("%s: chance of a dose" % id, dose.base_chance, chances[id])
		_check_int("%s: doses" % id, dose.stacks, 2 if id == "poison_dagger" else 1)

	var shooter := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var rifle := _weapon_from(_family("catalyst_rifle", 1))
	for row: Array in [[0, 10.0], [1, 11.0], [7, 17.0], [10, 20.0], [40, 20.0]]:
		var event := DamageEvent.new()
		event.source = shooter
		event.weapon = rifle
		event.amount = 10.0
		event.damage_type = StatTypes.DamageType.RANGED
		_check("Catalyst Rifle on %d doses" % row[0], _dosed(row[0]).apply_damage(event), row[1])
	var says := rifle._weapon_data.innate_effects[0]
	_check_bool("and its card", says.describe(EffectInstance.new(says, null, 1)) == "+1 damage for every poison on the target, up to +10", true)

	# What a bug hits a player for, out of 100 so that armor shows.
	var knees := _body_with("weak_knees")
	for doses in [0, 1, 4]:
		var bite := DamageEvent.new()
		bite.source = _dosed(doses)
		bite.amount = 100.0
		_check("Weak Knees: a bite of a bug with %d doses" % doses, knees.apply_damage(bite), 100.0 if doses == 0 else 75.0)
		knees.revive(1.0)
		knees.set_hp(100.0)
	_check_bool("the card of Weak Knees", _says("weak_knees") == "+5 Armor against enemies with poison", true)
	_check("Terminal Dose: poison rate", _holding("terminal_dose").stats.get_stat(S.POISON_RATE), 0.3)

	var thick := _body_with("concentrate")
	_check("Concentrate: a quarter less for a hit", _hit_by(thick, StatTypes.DamageType.MELEE, -1), 15.0)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	bug.apply_status(load("res://content/statuses/poison.tres"), thick, 3)
	bug.tick_statuses(1.0)
	_check("three doses are six points", bug.current_hp, 94.0)

	var chance := [0.0, 0.01, 0.01, 0.02, 0.02, 0.03]
	var rate := [0.0, 0.0, 0.05, 0.05, 0.1, 0.15]
	for i in 6:
		var rack := _rack_of("toxic_dart", i + 1)
		_check("%d chemical weapons: poison chance" % (i + 1), rack.stats.get_stat(S.POISON_CHANCE), chance[i])
		_check("%d chemical weapons: poison rate" % (i + 1), rack.stats.get_stat(S.POISON_RATE), rate[i])

	var doctor := EntityModel.new(load("res://content/characters/toxicologist.tres") as CharacterData)
	doctor.faction = WorldTypes.Faction.PLAYERS
	doctor.rng = RunRandom.new(5)
	_check("Toxicologist: 30% less for a hit", _hit_by(doctor, StatTypes.DamageType.MELEE, -1), 14.0)
	var target := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 5000.0)
	for i in 200:
		var event := DamageEvent.new()
		event.source = doctor
		event.amount = 5.0
		target.apply_damage(event)
	var dosed := target.statuses.get_stacks(&"poison")
	_check_bool("about a fifth of the hits leave a dose (%d of 200)" % dosed, dosed > 25 and dosed < 55, true)

## Plague Vector: half, rounded up, five at most, one step a kill.
func _test_a_status_is_handed_on() -> void:
	var left := func(doses: int, away: float, by_poison: bool, item: String = "plague_vector") -> int:
		var holder := _body_with(item)
		var near := _dosed(0, Vector2(away, 0.0))
		var further := _dosed(0, Vector2(away + 50.0, 0.0))
		var victim := _dosed(0, Vector2.ZERO, 5.0)
		victim.apply_status(load("res://content/statuses/poison.tres"), holder, doses)
		var census := _field([holder, victim, near, further])
		if by_poison:
			victim.tick_statuses(1.0)
		else:
			var event := DamageEvent.new()
			event.source = holder
			event.amount = 50.0
			victim.apply_damage(event)
		_check_bool("it is dead", victim.is_alive, false)
		_check_int("only the nearest gets any", further.statuses.get_stacks(&"poison"), 0)
		census.invalidate()
		return near.statuses.get_stacks(&"poison")
	_check_int("half of six", left.call(6, 100.0, false), 3)
	_check_int("of one, one", left.call(1, 100.0, false), 1)
	_check_int("five at most", left.call(40, 100.0, false), 5)
	_check_int("when poison itself killed as well", left.call(8, 100.0, true), 4)
	_check_int("nobody within 200", left.call(6, 201.0, false), 0)
	_check_bool("the card of Plague Vector", _says("plague_vector") ==
		"An enemy you kill hands 50% of its poison, up to 5, to the nearest within 200", true)

# --- bleed -------------------------------------------------------------------

## Family: [damage, pace, share of the stat, piercing].
const BLEED_WEAPONS := {
	"serrated_drill": [3, 0.3, 0.25, 0], "kukri": [6, 0.3, 0.5, 0], "glaive": [11, 0.6, 0.5, 0],
	"bone_saw": [10, 0.4, 0.5, 0], "throwing_knives": [6, 1.0, 0.4, 1],
}

## The items, class, weapons and character of the bleed build, as authored.
func _test_the_bleed_build() -> void:
	const S := StatTypes.Stat
	var bleed := load("res://content/statuses/bleed.tres") as StatusEffect
	_check_families(BLEED_WEAPONS, [&"bloody"])
	var chances := {"serrated_drill": 0.25, "kukri": 0.35, "glaive": 0.5, "throwing_knives": 0.3}
	for id: String in chances:
		_check("%s: chance of a wound" % id, (_family(id, 1).innate_effects[0] as EffectApplyStatusOnHit).base_chance, chances[id])
	_check_int("the drill bites four times", _family("serrated_drill", 1).melee_combo[0].grind_pulses, 4)

	var saw := _weapon_from(_family("bone_saw", 1))
	for wounded in [false, true]:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		if wounded:
			bug.apply_status(bleed)
		var event := DamageEvent.new()
		event.source = _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
		event.weapon = saw
		event.amount = 10.0
		_check("Bone Saw on %s" % ("the wounded" if wounded else "the rest"), bug.apply_damage(event), 14.0 if wounded else 10.0)

	# Points a second out of a bug with all the wounds it can carry.
	var bleeding := func(holder: EntityModel) -> float:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		bug.apply_status(bleed, holder, 50)
		bug.tick_statuses(1.0)
		return 100.0 - bug.current_hp
	_check("ten wounds are 20 a second", bleeding.call(EntityModel.new()), 20.0)
	_check("Open Veins: twenty are 40", bleeding.call(_holding("open_veins")), 40.0)
	_check("for three points of health", _body_with("open_veins").get_max_hp(), 97.0)
	_check("Pacemaker: bleed rate", _holding("pacemaker").stats.get_stat(S.BLEED_RATE), 0.15)
	_check_bool("the card of Sharp Blade", _says("sharp_blade") == "Hits have a 10% base chance to cause 1 bleed", true)
	_check_bool("the card of Arterial Spray", _says("arterial_spray") ==
		"An enemy you kill hands 50% of its bleed, up to 5, to the nearest within 200", true)
	_check_bool("the card of Feeding Frenzy", _says("feeding_frenzy") == "1% chance to heal 1 HP when hitting an enemy with bleed", true)

	var chance := [0.0, 0.03, 0.06, 0.06, 0.09, 0.09]
	var rate := [0.0, 0.0, 0.0, 0.1, 0.1, 0.2]
	for i in 6:
		var rack := _rack_of("kukri", i + 1)
		_check("%d bloody weapons: bleed chance" % (i + 1), rack.stats.get_stat(S.BLEED_CHANCE), chance[i])
		_check("%d bloody weapons: bleed rate" % (i + 1), rack.stats.get_stat(S.BLEED_RATE), rate[i])
		_check("%d bloody weapons: no bleed damage" % (i + 1), rack.stats.get_stat(S.BLEED_DAMAGE), 0.0)

	var letter := EntityModel.new(load("res://content/characters/bloodletter.tres") as CharacterData)
	_check("Bloodletter: 15 HP", letter.get_max_hp(), 15.0)
	_check_bool("and starts with a long reach", (load("res://content/characters/bloodletter.tres") as CharacterData).starting_weapons == [_family("glaive", 1)], true)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 5000.0)
	letter.faction = WorldTypes.Faction.PLAYERS
	for i in 100:
		var event := DamageEvent.new()
		event.source = letter
		event.amount = 5.0
		bug.apply_damage(event)
	_check_int("whoever he keeps hitting carries all ten wounds", bug.statuses.get_stacks(&"bleed"), 10)

# --- explosions ----------------------------------------------------------------

## Family: [damage, pace, share of the stat, piercing].
const EXPLOSION_WEAPONS := {
	"slag_mortar": [12, 1.8, 0.5, 0], "sticky_charge": [8, 2.0, 0.5, 0], "cluster_bomb": [9, 3.0, 0.4, 0],
	"rocket_pod": [4, 2.6, 0.4, 0], "sledgehammer": [14, 1.1, 0.6, 0],
}

func _plain_blast(damage: float, radius: float = 100.0) -> BlastData:
	var blast := BlastData.new()
	blast.radius = radius
	blast.base_damage = damage
	blast.edge_damage_share = 1.0
	return blast

## The items, class, weapons and character of the explosions build, as authored.
func _test_the_explosions_build() -> void:
	const S := StatTypes.Stat
	_check_families(EXPLOSION_WEAPONS, [&"explosive"])
	var small := _family("cluster_bomb", 1).projectile
	_check_int("Cluster Bomb: five small ones", small.split_count, 5)
	_check("each at half of the damage",
		(small.split_into.innate_effects[0] as EffectBlast).blast.damage_scaling[0].coefficient, 0.5)

	# What each of three bugs in a line loses to a blast on the first of them.
	var losses := func(holder: EntityModel) -> Array:
		var bugs: Array = [holder]
		for i in 3:
			bugs.append(_body(WorldTypes.Faction.ENEMIES, Vector2(300.0 + 30.0 * (2 - i), 0.0)))
		var census := _field(bugs)
		holder.detonate(_plain_blast(20.0), Vector2(300.0, 0.0))
		_check_int("nobody died of it", census.count_alive(), 4)
		return bugs.slice(1).map(func(bug: EntityModel) -> int: return roundi(100.0 - bug.current_hp))
	_check_bool("a blast hurts all alike", losses.call(_body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)) == [20, 20, 20], true)
	_check_bool("Direct Hit: a quarter more for the one in the middle", losses.call(_body_with("direct_hit")) == [20, 20, 25], true)
	_check("and nothing for a plain hit", _hit_by(_holding("direct_hit"), StatTypes.DamageType.RANGED, 0), 20.0)
	_check("Short Fuse: area", _holding("short_fuse").stats.get_stat(S.AREA_SIZE), 1.1)

	var bomber := EntityModel.new(load("res://content/characters/demolitionist.tres") as CharacterData)
	bomber.faction = WorldTypes.Faction.PLAYERS
	_check("Demolitionist: a hit deals 30% less", _hit_by(bomber, StatTypes.DamageType.RANGED, 0), 14.0)
	_check_bool("an explosion does not", losses.call(bomber) == [20, 20, 20], true)
	_check("and reaches further", bomber.stats.get_stat(S.AREA_SIZE), 1.2)

	# Two kinds of a blast on a kill, neither fed by a stat.
	var charged := _body_with("singularity")
	charged.stats.add_modifier(S.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 50.0, &"test")
	var field: Array = [charged]
	var tough := _body(WorldTypes.Faction.ENEMIES, Vector2(500.0, 0.0))
	field.append(tough)
	for i in 15:
		field.append(_body(WorldTypes.Faction.ENEMIES, Vector2(480.0, 0.0), 1.0))
	var census := _field(field)
	for i in 15:
		_check("%d kills" % i, 100.0 - tough.current_hp, 0.0)
		var event := DamageEvent.new()
		event.source = charged
		event.amount = 1.0
		(field[i + 2] as EntityModel).apply_damage(event)
	_check_bool("the fifteenth explodes for a part of 20 and none of the stat",
		tough.current_hp > 79.0 and tough.current_hp < 90.0, true)
	_check_int("the rest is dead", census.count_alive(), 2)
	_check_bool("the card promises no share of a stat", _says("chain_detonator") ==
		"Each kill, 25% chance: explode on the target for 3 damage in a 110 radius", true)

	for i in 6:
		_check("%d explosive weapons: area" % (i + 1), _rack_of("slag_mortar", i + 1).stats.get_stat(S.AREA_SIZE), 1.0 + 0.03 * i)

## What a blow brings up from the floor is not the blow.
func _test_an_explosion_goes_off_again() -> void:
	var holder := _body_with("aftershock")
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(40.0, 0.0))
	var census := _field([holder, bug])
	var lit: Array = []
	holder.fuse_lit.connect(func(fuse: BlastFuse) -> void: lit.append(fuse))
	var weapon := _in_hands_of(holder, [])
	var blast := _plain_blast(20.0)
	blast.damage_scaling = [_scaling(StatTypes.Stat.ELEMENTAL_DAMAGE, 0.0)]
	holder.detonate(blast, Vector2.ZERO)
	_check_int("Aftershock leaves an item's explosion alone", lit.size(), 0)
	bug.set_hp(100.0)
	holder.detonate(blast, Vector2.ZERO, weapon)
	_check("a weapon's lands", bug.current_hp, 80.0)
	_check_int("and lights another", lit.size(), 1)
	var fuse := lit[0] as BlastFuse
	fuse.advance(0.4)
	_check("which waits", bug.current_hp, 80.0)
	fuse.advance(0.2)
	_check("and deals half", bug.current_hp, 70.0)
	_check_int("but starts no third", lit.size(), 1)
	blast.linger_time = 2.0
	holder.detonate(blast, Vector2.ZERO, weapon)
	_check_int("a puddle is left alone", lit.size(), 1)
	_check_int("the bug lives", census.count_alive(), 2)

	var ring := DamageEvent.new()
	ring.damage_type = StatTypes.DamageType.MELEE
	_check_bool("a blow is a blow", ring.is_blow(), true)
	ring.from_blast = true
	_check_bool("the floor coming up round it is not", ring.is_blow(), false)

# --- lightning -----------------------------------------------------------------

## Family: [damage, pace, share of Elemental Damage, piercing].
const LIGHTNING_WEAPONS := {
	"tesla_rifle": [4, 1.1, 0.4, 0], "capacitor_pistol": [7, 1.1, 0.5, 0],
	"stun_grenade": [7, 2.0, 0.3, 0], "cattle_prod": [10, 0.6, 0.6, 0],
}

## The items, weapons and character of the lightning build, as authored.
func _test_the_lightning_build() -> void:
	const S := StatTypes.Stat
	_check_families(LIGHTNING_WEAPONS, [&"elemental"])
	for id: String in ["stun_grenade", "cattle_prod"]:
		var shock := _family(id, 1).innate_effects[0] as EffectApplyStatusOnHit
		_check("%s: chance to shock" % id, shock.base_chance, 0.4)
		_check_bool("which rests before the next", shock.status.rest_time >= 2.0, true)
	var gun := _weapon_from(_family("capacitor_pistol", 1))
	gun.stats.add_modifier(S.CRIT_CHANCE, StatTypes.Modifier.FLAT, -1.0, &"test")
	var shots: Array = range(10).map(func(_i: int) -> int: return roundi(_shot_from(gun).amount))
	_check_bool("every fifth shot of the Capacitor Pistol is three", shots == [7, 7, 7, 7, 21, 7, 7, 7, 7, 21], true)

	_check("Soldering Iron", _holding("soldering_iron").stats.get_stat(S.ELEMENTAL_DAMAGE), 1.0)
	_check("Storm Crown", _holding("storm_crown").stats.get_stat(S.ELEMENTAL_DAMAGE), 2.0)
	_check_bool("the card of Static Soles", _says("static_soles") ==
		"Every 10 steps: deal 3 damage + 50% Elemental Damage to the 2 nearest enemies", true)

	# What ten armor leaves of 20, on an arc and on any other hit.
	for arc in [false, true]:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		bug.stats.add_modifier(S.ARMOR, StatTypes.Modifier.FLAT, 10.0, &"shell")
		var event := DamageEvent.new()
		event.source = _holding("grounding_rod")
		event.amount = 20.0
		event.damage_type = StatTypes.DamageType.ELEMENTAL
		event.is_arc = arc
		_check("Grounding Rod: %s" % ("an arc" if arc else "any other hit"), bug.apply_damage(event), 20.0 if arc else 12.0)

	var tesla := EntityModel.new(load("res://content/characters/tesla.tres") as CharacterData)
	_check("Tesla: Elemental Damage", tesla.stats.get_stat(S.ELEMENTAL_DAMAGE), 1.0)
	tesla.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 20.0, &"test")
	_check("a quarter less of the others", tesla.stats.get_stat(S.RANGED_DAMAGE), 15.0)
	_check_int("and a full rack", tesla.weapon_slots(), 6)

## ARC_TARGETS counts for a weapon's jumps and for what an item strikes with.
func _test_arcs_are_counted() -> void:
	var hurt := func(items: Array[String], strike: Callable) -> int:
		var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
		for id in items:
			holder.add_item(_item(id))
		var drawn: Array = []
		holder.arc_struck.connect(func(path: PackedVector2Array, _tint: Color) -> void: drawn.append(path.size()))
		var bugs: Array = []
		for i in 7:
			bugs.append(_body(WorldTypes.Faction.ENEMIES, Vector2(50.0 * (i + 1), 0.0)))
		var census := _field([holder] + bugs)
		strike.call(holder, bugs)
		_check_int("all are counted", census.count_alive(), 8)
		_check_bool("and every arc is drawn", drawn.is_empty(), false)
		return bugs.filter(func(bug: EntityModel) -> bool: return bug.current_hp < 100.0).size()
	var rifle := func(holder: EntityModel, bugs: Array) -> void:
		var weapon := _weapon_from(_family("tesla_rifle", 1))
		weapon.set_wielder(holder)
		weapon.rng = holder.rng
		(bugs[0] as EntityModel).apply_damage(_shot_from(weapon).to_damage_event())
	var second := func(holder: EntityModel, _bugs: Array) -> void:
		var tick := TickEvent.new()
		tick.in_combat = true
		tick.delta = 1.6
		holder.notify(Hooks.Hook.ON_TICK, tick)
	_check_int("Tesla Rifle: one and three more", hurt.call([] as Array[String], rifle), 4)
	_check_int("with Conductor four more", hurt.call(["conductor"] as Array[String], rifle), 5)
	_check_int("Storm Crown: four", hurt.call(["storm_crown"] as Array[String], second), 4)
	_check_int("with Conductor five", hurt.call(["storm_crown", "conductor"] as Array[String], second), 5)

# --- tank ----------------------------------------------------------------------

## Family: [damage, pace, share of its own stat, piercing].
const TANK_WEAPONS := {
	"shield_bash": [9, 0.5, 0.3, 0], "siege_gun": [6, 1.5, 0.3, 0],
	"port_gun": [7, 1.4, 0.3, 0], "grudge_hammer": [13, 0.8, 0.5, 0],
}

## What `holder` hits back with when a bug hits them for 1.
func _bitten(holder: EntityModel) -> float:
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(40.0, 0.0))
	holder.faction = WorldTypes.Faction.PLAYERS
	var census := _field([holder, bug])
	var bite := DamageEvent.new()
	bite.source = bug
	bite.amount = 1.0
	holder.apply_damage(bite)
	_check_int("both live", census.count_alive(), 2)
	return 100.0 - bug.current_hp

## The items, class, weapons and character of the tank build, as authored.
func _test_the_tank_build() -> void:
	const S := StatTypes.Stat
	_check_families(TANK_WEAPONS, [&"guard"])
	var shot_of := func(id: String) -> float:
		var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO, 20.0)
		holder.stats.add_modifier(S.ARMOR, StatTypes.Modifier.FLAT, 5.0, &"test")
		var weapon := _weapon_from(_family(id, 1))
		weapon.set_wielder(holder)
		return weapon._base_damage(holder, _family(id, 1).own_damage_type(), _family(id, 1))
	_check("Shield Bash with 5 armor", shot_of.call("shield_bash"), 13.0)
	_check("Port Gun with 5 armor", shot_of.call("port_gun"), 10.0)
	_check("Siege Gun with 20 health", shot_of.call("siege_gun"), 14.0)

	_check("Tin Bucket", _holding("tin_bucket").stats.get_stat(S.ARMOR), 1.0)
	_check("Scrap Shrapnel: 5 at the centre, so 4 to whoever stands at 40", _bitten(_body_with("scrap_shrapnel")), 4.0)
	_check("Steel Thorns, with its own point of armor", _bitten(_body_with("steel_thorns")), 4.0)
	var thorny := _body_with("steel_thorns")
	thorny.stats.add_modifier(S.ARMOR, StatTypes.Modifier.FLAT, 9.0, &"test")
	_check("and with ten", _bitten(thorny), 9.0)
	var cage := _body_with("roll_cage")
	_check("Roll Cage: health", cage.get_max_hp(), 106.0)
	_check("armor", cage.stats.get_stat(S.ARMOR), 3.0)
	var rock := _body_with("immovable")
	rock.stats.add_modifier(S.ARMOR, StatTypes.Modifier.FLAT, -4.0, &"test")
	var taken: Array = [1.0, 2.0, 3.0].map(func(amount: float) -> int:
		var event := DamageEvent.new()
		event.amount = amount
		return roundi(rock.apply_damage(event)))
	_check_bool("Immovable: one less of what hits for more than one", taken == [1, 1, 2], true)
	for id: String in ["scrap_shrapnel", "steel_thorns", "roll_cage", "immovable"]:
		_check_int("one %s and no more" % id, _item(id).max_copies, 1)

	var armor := [0.0, 1.0, 1.0, 2.0, 2.0, 3.0]
	var health := [0.0, 0.0, 1.0, 1.0, 2.0, 2.0]
	for i in 6:
		var rack := _rack_of("shield_bash", i + 1)
		_check("%d guards: armor" % (i + 1), rack.stats.get_stat(S.ARMOR), armor[i])
		_check("%d guards: health" % (i + 1), rack.stats.get_pool_breakdown(S.MAX_HP)[StatTypes.Modifier.FLAT], health[i])

	var pine := EntityModel.new(load("res://content/characters/porcupine.tres") as CharacterData)
	_check("Porcupine: armor", pine.stats.get_stat(S.ARMOR), 3.0)
	_check("4 and half of the armor for whoever bites", _bitten(pine), 5.0)

## Grudge Hammer: the weapon in the hand is told of a hit on whoever holds it.
func _test_a_weapon_answers_a_hit_on_its_holder() -> void:
	const S := StatTypes.Stat
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	var arm := func(id: String) -> WeaponModel:
		var weapon := _weapon_from(_family(id, 1))
		weapon.set_wielder(holder)
		return weapon
	var hammer: WeaponModel = arm.call("grudge_hammer")
	var second: WeaponModel = arm.call("grudge_hammer")
	var pipe: WeaponModel = arm.call("steel_pipe")
	var theirs := _in_hands_of(_body(WorldTypes.Faction.ENEMIES, Vector2.ZERO), [])
	var bite := func() -> void:
		var event := DamageEvent.new()
		event.weapon = theirs
		event.amount = 1.0
		holder.apply_damage(event)
	bite.call()
	_check("a hit taken: two more damage", hammer.stats.get_stat(S.MELEE_DAMAGE), 15.0)
	_check("on every hammer held", second.stats.get_stat(S.MELEE_DAMAGE), 15.0)
	_check("on no other weapon", pipe.stats.get_stat(S.MELEE_DAMAGE), 8.0)
	_check("nor on the holder", holder.stats.get_stat(S.MELEE_DAMAGE), 0.0)
	_check("nor on what hit them", theirs.stats.get_stat(S.MELEE_DAMAGE), 0.0)
	for i in 6:
		bite.call()
	_check("four times at most", hammer.stats.get_stat(S.MELEE_DAMAGE), 21.0)
	var tick := TickEvent.new()
	tick.delta = 4.1
	tick.weapon = hammer
	hammer.effects.dispatch(holder, Hooks.Hook.ON_TICK, tick)
	_check("it wears off after four seconds", hammer.stats.get_stat(S.MELEE_DAMAGE), 13.0)
	second.set_wielder(null)
	second.effects.dispatch(holder, Hooks.Hook.ON_TICK, tick)
	bite.call()
	_check("a hammer put down hears nothing", second.stats.get_stat(S.MELEE_DAMAGE), 13.0)
	_check("the one still held does", hammer.stats.get_stat(S.MELEE_DAMAGE), 15.0)

# --- runner --------------------------------------------------------------------

## Family: [damage, pace, share of its own stat, piercing].
const RUNNER_WEAPONS := {
	"kinetic_rifle": [5, 1.2, 0.4, 0], "rear_guard": [8, 1.1, 0.6, 0],
	"mine_layer": [10, 2.2, 0.4, 0], "claw_scythe": [9, 0.8, 0.4, 0],
}

## Seconds of combat in which `holder` moves at 100 a second, or stands.
func _run_for(holder: EntityModel, seconds: float, moves: bool = true) -> void:
	for i in roundi(seconds / 0.1):
		if moves:
			holder.world_position += Vector2(10.0, 0.0)
		var tick := TickEvent.new()
		tick.in_combat = true
		tick.delta = 0.1
		holder.notify(Hooks.Hook.ON_TICK, tick)

## The items, class, weapons and character of the runner build, as authored.
func _test_the_runner_build() -> void:
	const S := StatTypes.Stat
	_check_families(RUNNER_WEAPONS, [&"swift"])
	var damage_at := func(id: String, speed: float) -> float:
		var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
		holder.stats.add_modifier(S.MOVEMENT_SPEED, StatTypes.Modifier.BASE, speed, &"legs")
		var weapon := _weapon_from(_family(id, 1))
		weapon.set_wielder(holder)
		return weapon._base_damage(holder, _family(id, 1).own_damage_type(), _family(id, 1))
	_check("Kinetic Rifle at 440", damage_at.call("kinetic_rifle", 440.0), 12.92)
	_check("and at 500", damage_at.call("kinetic_rifle", 500.0), 14.0)
	_check("Claw Scythe at 440", damage_at.call("claw_scythe", 440.0), 13.4)
	_check("Claw Scythe: as hard on the last one it cuts as on the first", _family("claw_scythe", 1).melee_combo[0].cleave_retained, 1.0)
	_check("a mine waits", _family("mine_layer", 1).projectile.rest_time, 12.0)

	var skater := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	skater.stats.add_modifier(S.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 440.0, &"legs")
	skater.add_item(_item("roller_skates"))
	_check("Roller Skates", skater.stats.get_stat(S.MOVEMENT_SPEED), 453.2)

	var wheel := _body_with("flywheel")
	_run_for(wheel, 3.2)
	_check("Flywheel after three seconds", wheel.stats.get_stat(S.ATTACK_SPEED), 1.06)
	_run_for(wheel, 9.0)
	_check("and at its most", wheel.stats.get_stat(S.ATTACK_SPEED), 1.12)
	_run_for(wheel, 0.1, false)
	_check("lost on stopping", wheel.stats.get_stat(S.ATTACK_SPEED), 1.0)

	var wings := _body_with("slipstream")
	_check("Slipstream costs armor", wings.stats.get_stat(S.ARMOR), -5.0)
	_check("and gives nothing at rest", wings.stats.get_stat(S.DODGE), 0.0)
	_run_for(wings, 1.2)
	_check("a second on the move: dodge", wings.stats.get_stat(S.DODGE), 0.12)
	_check("and attack speed", wings.stats.get_stat(S.ATTACK_SPEED), 1.15)

	var speed := [1.0, 1.02, 1.02, 1.04, 1.04, 1.06]
	var dodge := [0.0, 0.0, 0.03, 0.03, 0.06, 0.06]
	for i in 6:
		var rack := _rack_of("rear_guard", i + 1)
		rack.stats.add_modifier(S.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0, &"legs")
		_check("%d swift weapons: speed" % (i + 1), rack.stats.get_stat(S.MOVEMENT_SPEED), 100.0 * speed[i])
		_check("%d swift weapons: dodge" % (i + 1), rack.stats.get_stat(S.DODGE), dodge[i])

	var chassis := load("res://content/characters/marathoner.tres") as CharacterData
	var runner := EntityModel.new(chassis)
	_check_bool("Marathoner starts with what hits more than one", chassis.starting_weapons == [_family("mine_layer", 1)], true)
	_check("16 HP", runner.get_max_hp(), 16.0)
	_check("slow while standing", runner.stats.get_stat(S.ATTACK_SPEED), 0.85)
	_run_for(runner, 12.0)
	_check("fast after a run", runner.stats.get_stat(S.ATTACK_SPEED), 1.17)

## Through a real hit: what answers a dodge was never told of one.
func _test_a_dodge_is_answered() -> void:
	const S := StatTypes.Stat
	var holder := _body_with("sprint_spikes")
	holder.add_item(_item("chrome_breastplate"))
	holder.stats.add_modifier(S.DODGE, StatTypes.Modifier.FLAT, -1.0, &"never")
	holder.stats.add_modifier(S.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 50.0, &"test")
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
	var census := _field([holder, bug])
	var bite := func() -> bool:
		var event := DamageEvent.new()
		event.source = bug
		event.amount = 1.0
		holder.apply_damage(event)
		return event.dodged
	bite.call()
	_check("a hit that lands answers nothing", bug.current_hp, 100.0)
	holder.stats.remove_all_from_source(&"never")
	holder.stats.add_modifier(S.DODGE, StatTypes.Modifier.FLAT, 1.0, &"mostly")
	for i in 50:
		if bite.call():
			break
	_check("Chrome Breastplate: 10 damage and no share of a stat", bug.current_hp, 90.0)
	_check("Sprint Spikes: faster for a while", holder.stats.get_stat(S.ATTACK_SPEED), 1.12)
	_run_for(holder, 3.2)
	_check("and then no more", holder.stats.get_stat(S.ATTACK_SPEED), 1.0)
	_check_int("both live", census.count_alive(), 2)

# --- scrap ---------------------------------------------------------------------

## The items and the character of the scrap build, as authored. It has no weapons.
func _test_the_scrap_build() -> void:
	const S := StatTypes.Stat
	var hold := func(holder: EntityModel, scrap: int) -> void:
		holder.counters.set_value(CounterTypes.Counter.CURRENCY, scrap)
		var tick := TickEvent.new()
		tick.in_combat = true
		holder.notify(Hooks.Hook.ON_TICK, tick)
	var wave_over := func(holder: EntityModel) -> int:
		var before := holder.get_currency()
		var wave := WaveEvent.new()
		wave.ended = true
		holder.notify(Hooks.Hook.ON_WAVE_ENDED, wave)
		return holder.get_currency() - before

	for id: String in ["coin_slot", "bounty_board", "investors_ledger", "compound_interest"]:
		_check_bool("%s has no class, as the build has none" % id, _item(id).tags.is_empty(), true)
	_check_bool("Golden Heart is of use to a tank", _item("golden_heart").tags == [&"guard"], true)
	var miser := _body_with("coin_slot")
	for i in 20:
		miser.add_currency(1)
	_check_int("Coin Slot: 21 for 20", miser.get_currency(), 21)
	_check_int("three slots and no more", _item("coin_slot").max_copies, 3)
	_check_bool("the card of Bounty Board", _says("bounty_board") == "Every 30 kills: +2 scrap", true)

	var saver := _body_with("compound_interest")
	hold.call(saver, 95)
	_check_int("Compound Interest: 9 on 95", wave_over.call(saver), 9)
	hold.call(saver, 1000)
	_check_int("and 20 at most", wave_over.call(saver), 20)

	var ledger := _body_with("investors_ledger")
	for row: Array in [[14, 1.0], [15, 1.01], [180, 1.12], [900, 1.12], [0, 1.0]]:
		hold.call(ledger, row[0])
		_check("Investor's Ledger with %d scrap" % row[0], ledger.stats.get_stat(S.ATTACK_SPEED), row[1])
	var heart := _body_with("golden_heart")
	for row: Array in [[29, 100.0], [60, 102.0], [900, 110.0], [0, 100.0]]:
		hold.call(heart, row[0])
		_check("Golden Heart with %d scrap" % row[0], heart.get_max_hp(), row[1])

	var chassis := load("res://content/characters/hoarder.tres") as CharacterData
	_check_bool("Hoarder starts with what goes through three", chassis.starting_weapons == [_family("crossbow", 1)], true)
	var rich := EntityModel.new(chassis)
	for row: Array in [[0, 0.8], [120, 1.0], [240, 1.2], [900, 1.2]]:
		hold.call(rich, row[0])
		_check("Hoarder with %d scrap" % row[0], rich.stats.get_stat(S.ATTACK_SPEED), row[1])

# --- regeneration --------------------------------------------------------------

## Family: [damage, pace, share of its own stat, piercing].
const REGENERATION_WEAPONS := {
	"suture_gun": [8, 1.1, 0.6, 1], "feedback_rifle": [10, 1.4, 0.6, 0],
	"pulse_emitter": [5, 2.0, 0.0, 0], "defibrillator": [11, 0.6, 0.6, 0],
}

## The items, class, weapons and character of the regeneration build, as authored.
func _test_the_regeneration_build() -> void:
	const S := StatTypes.Stat
	_check_families(REGENERATION_WEAPONS, [&"medical"])
	var medic := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	medic.stats.add_modifier(S.HP_REGEN, StatTypes.Modifier.FLAT, 6.0, &"test")
	medic.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 50.0, &"test")
	var emitter := _weapon_from(_family("pulse_emitter", 1))
	emitter.set_wielder(medic)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(100.0, 0.0))
	var census := _field([medic, bug])
	medic.detonate(_family("pulse_emitter", 1).strikes[0], Vector2.ZERO, emitter)
	_check("Pulse Emitter: 5, a point for each of HP Regen, and nothing of Ranged Damage",
		100.0 - bug.current_hp, 11.0)
	_check_int("both live", census.count_alive(), 2)

	_check("Drip Feed", _holding("drip_feed").stats.get_stat(S.HP_REGEN), 1.0)
	_check("Healing Ointment", _holding("healing_ointment").stats.get_stat(S.HP_REGEN), 2.0)
	_check("Stim Pump", _holding("stim_pump").stats.get_stat(S.HP_REGEN), 2.0)
	for row: Array in [["drip_feed", 3], ["healing_ointment", 2], ["overflow_valve", 1], ["stim_pump", 1], ["living_battery", 1]]:
		_check_int("%s: this many and no more" % row[0], _item(row[0]).max_copies, row[1])

	var regen := [0.0, 1.0, 1.0, 2.0, 2.0, 3.0]
	var health := [0.0, 0.0, 1.0, 1.0, 2.0, 2.0]
	for i in 6:
		var rack := _rack_of("defibrillator", i + 1)
		_check("%d medical: regeneration" % (i + 1), rack.stats.get_stat(S.HP_REGEN), regen[i])
		_check("%d medical: health" % (i + 1), rack.stats.get_pool_breakdown(S.MAX_HP)[StatTypes.Modifier.FLAT], health[i])

	var surgeon := EntityModel.new(load("res://content/characters/field_surgeon.tres") as CharacterData)
	surgeon.stats.add_modifier(S.HP_REGEN, StatTypes.Modifier.FLAT, 6.0, &"test")
	surgeon.stats.add_modifier(S.LIFESTEAL, StatTypes.Modifier.FLAT, 0.02, &"test")
	surgeon.notify(Hooks.Hook.ON_TICK, TickEvent.new())
	_check("Field Surgeon: 8 points are worth 10", surgeon.stats.get_stat(S.HP_REGEN), 10.0)
	_check("and Lifesteal nothing", surgeon.stats.get_stat(S.LIFESTEAL), 0.0)

## Whatever answers a heal: on the holder, on the weapon in the hand, and at full
## health with Overflow Valve only.
func _test_a_heal_is_heard() -> void:
	const S := StatTypes.Stat
	var holder := _body_with("stim_pump")
	var rifle := _weapon_from(_family("feedback_rifle", 1))
	rifle.set_wielder(holder)
	holder.heal(1.0, holder)
	_check("at full health nothing was healed", rifle.stats.get_stat(S.RANGED_DAMAGE), 10.0)
	holder.set_hp(50.0)
	holder.heal(1.0, holder)
	_check("a heal: Feedback Rifle hits harder", rifle.stats.get_stat(S.RANGED_DAMAGE), 13.0)
	_check("and Stim Pump speeds up", holder.stats.get_stat(S.ATTACK_SPEED), 1.1)
	for i in 5:
		holder.heal(1.0, holder)
	_check("three times at most", rifle.stats.get_stat(S.RANGED_DAMAGE), 19.0)
	var tick := TickEvent.new()
	tick.delta = 6.1
	tick.weapon = rifle
	rifle.effects.dispatch(holder, Hooks.Hook.ON_TICK, tick)
	_check("it wears off after six seconds", rifle.stats.get_stat(S.RANGED_DAMAGE), 10.0)

	holder.add_item(_item("overflow_valve"))
	holder.set_hp(100.0)
	_check("with Overflow Valve full health heals nothing", holder.heal(1.0, holder), 0.0)
	_check("and it still counts", rifle.stats.get_stat(S.RANGED_DAMAGE), 13.0)

	var charged := _body_with("living_battery")
	charged.stats.add_modifier(S.HP_REGEN, StatTypes.Modifier.FLAT, 3.0, &"test")
	var bugs: Array[EntityModel] = []
	for x: float in [60.0, 120.0, 180.0]:
		bugs.append(_body(WorldTypes.Faction.ENEMIES, Vector2(x, 0.0)))
	var census := _field([charged] + bugs)
	charged.set_hp(50.0)
	# Its own strikes may drink: a heal inside a heal sets nothing else off.
	charged.stats.add_modifier(S.LIFESTEAL, StatTypes.Modifier.FLAT, 1.0, &"test")
	charged.heal(1.0, charged)
	_check_bool("Living Battery: 12 and the regeneration, to the two nearest",
		bugs.map(func(bug: EntityModel) -> int: return roundi(100.0 - bug.current_hp)) == [15, 15, 0], true)
	_check("a point healed and two drunk", charged.current_hp, 53.0)
	_check_int("all live", census.count_alive(), 4)

# --- machines ------------------------------------------------------------------

## Family: [damage, seconds between two attacks of a machine, share of Engineering, how
## many it keeps out, how long one lasts].
const MACHINE_WEAPONS := {
	"pocket_turret": [5, 1.0, 0.5, 2, 11.0], "mortar_nest": [10, 1.8, 0.5, 2, 12.0],
	"wasp_drone": [4, 1.1, 0.4, 2, 11.0],
}

## `more` is what a family is besides a machine.
func _check_machines(rows: Dictionary, more: Dictionary) -> void:
	const S := StatTypes.Stat
	for id: String in rows:
		var row: Array = rows[id]
		var tags: Array[StringName] = [&"machine"]
		tags.append_array(more.get(id, []))
		for tier in range(1, 5):
			var data := _family(id, tier)
			_check_bool("%s %d is of its classes alone" % [id, tier], data.tags == tags, true)
			_check_int("%s %d: how many" % [id, tier], data.summon.max_alive, row[3])
		var summon := _family(id, 1).summon
		_check("%s: its pace" % id, summon.weapon.firing.base_interval, row[1])
		_check("%s: how long it lasts" % id, summon.lifetime, row[4])
		var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
		var gun := _weapon_from(summon.weapon)
		gun.set_wielder(holder)
		_check("%s: damage" % id, gun._base_damage(holder, summon.weapon.own_damage_type(), summon.weapon), row[0])
		for stat: StatTypes.Stat in [S.RANGED_DAMAGE, S.MELEE_DAMAGE, S.ELEMENTAL_DAMAGE]:
			holder.stats.add_modifier(stat, StatTypes.Modifier.FLAT, 7.0, &"test")
			holder.stats.add_modifier(stat, StatTypes.Modifier.PERCENT, -0.4, &"test")
		holder.stats.add_modifier(S.ENGINEERING, StatTypes.Modifier.FLAT, 10.0, &"test")
		_check("%s: Engineering feeds it, and no other damage" % id,
			gun._base_damage(holder, summon.weapon.own_damage_type(), summon.weapon), row[0] + 10.0 * row[2])
		var card := EntryLines.build(_family(id, 1), load("res://content/stats/stat_sheet.tres"))[0]
		_check_int("%s: its card names Engineering" % id, card.parts[card.parts.size() - 1].stat, S.ENGINEERING)

## The items, class, weapons and character of the machine build, as authored.
func _test_the_machine_build() -> void:
	const S := StatTypes.Stat
	_check_families({"monkey_wrench": [11, 0.5, 0.5, 0]}, [&"machine"])
	_check_machines(MACHINE_WEAPONS, {})

	var smith := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	smith.stats.add_modifier(S.ENGINEERING, StatTypes.Modifier.FLAT, 4.0, &"test")
	smith.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 50.0, &"test")
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(300.0, 0.0))
	var census := _field([smith, bug])
	var nest := _weapon_from(_family("mortar_nest", 1).summon.weapon)
	nest.set_wielder(smith)
	var shell: BlastData = _family("mortar_nest", 1).summon.weapon.strikes[0].duplicate()
	shell.fuse_time = 0.0
	smith.detonate(shell, bug.world_position, nest)
	_check("a shell too: 10 and half of Engineering", 100.0 - bug.current_hp, 12.0)
	_check_int("both live", census.count_alive(), 2)

	_check("Spare Parts", _holding("spare_parts").stats.get_stat(S.ENGINEERING), 2.0)
	_check("Oil Can", _holding("oil_can").stats.get_stat(S.MACHINE_SPEED), 1.05)
	_check("Tow Cable", _holding("tow_cable").stats.get_stat(S.MACHINE_TOW), 90.0)
	_check("Blueprint", _holding("blueprint").stats.get_stat(S.MACHINE_COUNT), 1.0)
	_check("Assembly Line", _holding("assembly_line").stats.get_stat(S.MACHINE_SPEED), 1.2)
	for row: Array in [["spare_parts", 2], ["oil_can", 3], ["tow_cable", 1], ["blueprint", 1], ["assembly_line", 1]]:
		_check_int("%s: this many and no more" % row[0], _item(row[0]).max_copies, row[1])

	var engineering := [0.0, 1.0, 1.0, 2.0, 2.0, 3.0]
	var pace := [1.0, 1.0, 1.04, 1.04, 1.08, 1.08]
	for i in 6:
		var rack := _rack_of("wasp_drone", i + 1)
		_check("%d machines: Engineering" % (i + 1), rack.stats.get_stat(S.ENGINEERING), engineering[i])
		_check("%d machines: their pace" % (i + 1), rack.stats.get_stat(S.MACHINE_SPEED), pace[i])

	var foreman := EntityModel.new(load("res://content/characters/foreman.tres") as CharacterData)
	_check_int("Foreman: one more of each", _family("pocket_turret", 1).summon.most_alive(foreman), 3)
	_check("a fifth slower", foreman.stats.get_stat(S.MACHINE_SPEED), 0.8)

## What a weapon sets down: how many, for how long, how fast it attacks and whether it
## comes along.
func _test_machines_are_set_down() -> void:
	const S := StatTypes.Stat
	var world := WorldModel.new()
	var player := (load("res://scenes/actors/character.tscn") as PackedScene).instantiate() as Character
	var chassis := load("res://content/characters/standard_unit.tres") as CharacterData
	player.bind(EntityModel.new(chassis), chassis, world)
	player.model.rng = RunRandom.new(4)
	root.add_child(player)
	var held := Weapon.new()
	held.bind(_family("pocket_turret", 1), player)
	player.add_child(held)
	var out := func() -> Array:
		return root.get_children().filter(func(node: Node) -> bool: return node is Summon and not node.is_queued_for_deletion())

	for i in 4:
		held._deploy()
	_check_int("two turrets and no more", out.call().size(), 2)
	_check("each for eleven seconds", out.call()[0]._left, 11.0)
	player.model.add_item(_item("blueprint"))
	for i in 4:
		held._deploy()
	_check_int("three with a Blueprint", out.call().size(), 3)
	_check("each lasts until the third stands and longer", out.call()[2]._left, 16.5)

	var turret: Summon = out.call()[2]
	player.model.stats.add_modifier(S.MACHINE_SPEED, StatTypes.Modifier.PERCENT, 0.5, &"test")
	_check("a machine feels Machine Attack Speed", turret._weapon.model.combined_stat(S.ATTACK_SPEED), 1.5)
	_check("what sets it down does not", held.model.combined_stat(S.ATTACK_SPEED), 1.0)
	player.model.stats.add_modifier(S.ATTACK_SPEED, StatTypes.Modifier.PERCENT, 0.2, &"test")
	_check("and plain Attack Speed on top", turret._weapon.model.combined_stat(S.ATTACK_SPEED), 1.8)

	turret.position = player.position + Vector2(400.0, 0.0)
	turret._physics_process(1.0)
	_check("a turret stays where it stands", turret.position.x - player.position.x, 400.0)
	player.model.add_item(_item("tow_cable"))
	turret._physics_process(1.0)
	_check("with Tow Cable it comes along", turret.position.x - player.position.x, 310.0)
	for i in 5:
		turret._physics_process(1.0)
	_check_bool("until it is near enough", absf(turret.position.x - player.position.x - 220.0) < 0.01, true)

	var wrench := _weapon_from(_family("monkey_wrench", 1))
	wrench.set_wielder(player.model)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(60.0, 0.0))
	for i in 3:
		var blow := _shot_from(wrench).to_damage_event()
		blow.target = bug
		player.model.notify_through(wrench, Hooks.Hook.ON_DAMAGE_DEALT, blow)
	_check("Monkey Wrench: 15% more, once", player.model.stats.get_stat(S.MACHINE_SPEED), 1.65)
	player.model.let_go(wrench)
	_check("and nothing once it is out of the hand", player.model.stats.get_stat(S.MACHINE_SPEED), 1.5)
	for machine: Summon in out.call():
		machine.free()
	player.free()

## On the real rack: a weapon sold or merged while a buff of its own lasts takes the
## buff along, and one that stays keeps its own.
func _test_a_weapon_that_leaves_takes_its_buff() -> void:
	const S := StatTypes.Stat
	var chassis := load("res://content/characters/standard_unit.tres") as CharacterData
	var player := (load("res://scenes/actors/character.tscn") as PackedScene).instantiate() as Character
	player.bind(EntityModel.new(chassis), chassis, WorldModel.new())
	root.add_child(player)
	var holder := player.model
	holder.rng = RunRandom.new(4)
	# There is no tree yet in here, so what _ready and leaving it do is called by hand.
	holder.weapons_changed.connect(player._on_weapons_changed)
	var bug := _body(WorldTypes.Faction.ENEMIES, Vector2(60.0, 0.0))
	var hit := func(held: Weapon) -> void:
		var blow := held.model.build_shot(held.data).to_damage_event()
		blow.target = bug
		holder.notify_through(held.model, Hooks.Hook.ON_DAMAGE_DEALT, blow)
	var drop := func() -> void:
		for node in player.get_node("WeaponMount").get_children():
			if node.is_queued_for_deletion():
				node._exit_tree()
				node.free()

	var wrench := _family("monkey_wrench", 1)
	holder.add_weapon(wrench)
	holder.add_weapon(wrench)
	for held in player.get_weapons():
		hit.call(held)
	_check("two wrenches, two buffs", holder.stats.get_stat(S.MACHINE_SPEED), 1.3)
	holder.remove_weapon(wrench)
	drop.call()
	_check("one sold: the other keeps its own", holder.stats.get_stat(S.MACHINE_SPEED), 1.15)
	holder.add_weapon(wrench)
	hit.call(player.get_weapons()[1])
	holder.merge_weapon(wrench)
	drop.call()
	_check_int("two merged into one", player.get_weapons().size(), 1)
	_check("and both buffs are gone", holder.stats.get_stat(S.MACHINE_SPEED), 1.0)

	hit.call(player.get_weapons()[0])
	_check("the new one gives its own", holder.stats.get_stat(S.MACHINE_SPEED), 1.15)
	player.get_weapons()[0]._tick_own_effects(2.1)
	_check("which ends by its clock, wave or no wave", holder.stats.get_stat(S.MACHINE_SPEED), 1.0)
	player.free()

# --- bridges -------------------------------------------------------------------

const BRIDGE_CLASSES := {
	"needle_pistol": [[4, 1.25, 0.3, 0], [&"bouncy", &"chemical"]],
	"magnum": [[10, 1.4, 0.6, 0], [&"precision", &"explosive"]],
	"combat_shotgun": [[3, 1.4, 0.2, 0], [&"bloody", &"medical"]],
}
## As MACHINE_WEAPONS.
const BRIDGE_MACHINES := {"flame_turret": [3, 1.2, 0.25, 2, 12.0], "tesla_post": [4, 1.2, 0.35, 2, 12.0]}

## The items, weapons and characters that join two builds, as authored.
func _test_the_bridges() -> void:
	const S := StatTypes.Stat
	for id: String in BRIDGE_CLASSES:
		var tags: Array[StringName] = []
		tags.assign(BRIDGE_CLASSES[id][1])
		_check_families({id: BRIDGE_CLASSES[id][0]}, tags)
	_check_machines(BRIDGE_MACHINES, {"flame_turret": [&"fire", &"elemental"], "tesla_post": [&"elemental"]})
	_check_int("Combat Shotgun: four pellets", (_family("combat_shotgun", 1).spread as SpreadCone).count, 4)

	for row: Array in [
		["iron_gauntlet", [&"fist", &"guard"]], ["battering_ram", [&"heavy", &"swift"]], ["ice_pack", [&"cold", &"guard"]],
		["butchers_apron", [&"bloody", &"guard"]], ["fresh_point", [&"bouncy", &"piercing"]],
		["straight_razor", [&"precision", &"bloody"]], ["spark_plug", [&"precision", &"elemental"]],
		["road_flares", [&"swift", &"fire"]], ["overflowing_toxins", [&"chemical", &"medical"]],
		["pressure_cooker", [&"medical", &"explosive"]], ["universal_doubler", [&"chemical", &"bloody"]],
		["diverse_effect", [&"fire", &"cold", &"chemical", &"bloody", &"elemental"]],
		["parking_meter", [&"machine"]], ["duct_tape", [&"medical"]],
		# Of one build, and useful to another.
		["black_ice", [&"cold", &"elemental"]], ["scrap_shrapnel", [&"guard", &"explosive"]],
		["second_skin", [&"fist", &"guard"]], ["exit_wound", [&"precision", &"piercing"]],
		["chrome_breastplate", [&"swift", &"explosive"]], ["static_soles", [&"elemental", &"swift"]],
		["feeding_frenzy", [&"bloody", &"medical"]],
	]:
		_check_bool("%s carries its classes" % row[0], Array(_item(row[0]).tags) == row[1], true)
		_check_bool("%s has a limit" % row[0], _item(row[0]).max_copies > 0, true)

	var knight := _body_with("iron_gauntlet")
	var tick := TickEvent.new()
	tick.in_combat = true
	for row: Array in [[2.0, 0.0], [3.0, 1.0], [30.0, 3.0]]:
		knight.stats.replace_from_source(S.ARMOR, StatTypes.Modifier.FLAT, row[0], &"test")
		knight.notify(Hooks.Hook.ON_TICK, tick)
		_check("Iron Gauntlet with %d Armor" % row[0], knight.stats.get_stat(S.MELEE_DAMAGE), row[1])
	var ram := _body_with("battering_ram")
	_run_for(ram, 4.1)
	_check("Battering Ram after four seconds", ram.stats.get_stat(S.MELEE_DAMAGE), 2.0)
	_run_for(ram, 8.0)
	_check("and three at most", ram.stats.get_stat(S.MELEE_DAMAGE), 3.0)
	_run_for(ram, 0.5, false)
	_check("lost on stopping", ram.stats.get_stat(S.MELEE_DAMAGE), 0.0)

	var iced := _body_with("ice_pack")
	var near := _body(WorldTypes.Faction.ENEMIES, Vector2(140.0, 0.0))
	var far := _body(WorldTypes.Faction.ENEMIES, Vector2(160.0, 0.0))
	var census := _field([iced, near, far])
	var bite := DamageEvent.new()
	bite.source = far
	bite.amount = 1.0
	iced.apply_damage(bite)
	_check_bool("Ice Pack slows whoever is near", near.statuses.has(&"slow") and not far.statuses.has(&"slow"), true)

	var butcher := _body_with("butchers_apron")
	for wounded: bool in [false, true]:
		if wounded:
			near.apply_status(load("res://content/statuses/bleed.tres"), butcher)
		var cut := DamageEvent.new()
		cut.source = near
		cut.amount = 10.0
		butcher.set_hp(100.0)
		butcher.apply_damage(cut)
		_check("Butcher's Apron: armor%s" % (" against the wounded" if wounded else ", none against the rest"),
			cut.armor, 5.0 if wounded else 0.0)
	_check_int("all live", census.count_alive(), 3)

	var nurse := _body_with("overflowing_toxins")
	for row: Array in [[199, 0.0], [200, 1.0], [5000, 4.0]]:
		nurse.counters.set_value(CounterTypes.Counter.ENEMIES_POISONED, row[0])
		nurse.notify(Hooks.Hook.ON_TICK, tick)
		_check("Overflowing Toxins after %d doses" % row[0], nurse.stats.get_stat(S.HP_REGEN), row[1])
	var meter := _body_with("parking_meter")
	for row: Array in [[39, 0.0], [40, 1.0], [1000, 4.0], [0, 0.0]]:
		meter.counters.set_value(CounterTypes.Counter.CURRENCY, row[0])
		meter.notify(Hooks.Hook.ON_TICK, tick)
		_check("Parking Meter with %d scrap" % row[0], meter.stats.get_stat(S.ENGINEERING), row[1])
	_check_bool("the card of Road Flares", _says("road_flares") == "Every 12 steps: put 1 burn on enemies within 250", true)
	_check_bool("the card of Pressure Cooker",
		_says("pressure_cooker") == "Every 3 heals: explode around you for 12 damage in a 180 radius", true)

	var tycoon := EntityModel.new(load("res://content/characters/tycoon.tres") as CharacterData)
	for row: Array in [[24, 0.0], [25, 1.0], [900, 8.0]]:
		tycoon.counters.set_value(CounterTypes.Counter.CURRENCY, row[0])
		tycoon.notify(Hooks.Hook.ON_TICK, tick)
		_check("Tycoon with %d scrap" % row[0], tycoon.stats.get_stat(S.ARMOR), row[1])
	var trapper := EntityModel.new(load("res://content/characters/trapper.tres") as CharacterData)
	_check("Trapper", trapper.stats.get_stat(S.ENGINEERING), 1.0)
	var sapper := (load("res://content/characters/sapper.tres") as CharacterData).innate_effects[0]
	_check_bool("Sapper's card names the fuse", sapper.describe(EffectInstance.new(sapper))
		== "Every 12 steps: explode around you for 10 damage + 50% of Ranged Damage in a 130 radius, after 1s", true)

	var rod := EntityModel.new(load("res://content/characters/lightning_rod.tres") as CharacterData)
	rod.rng = RunRandom.new(2)
	rod.faction = WorldTypes.Faction.PLAYERS
	rod.stats.add_modifier(S.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 2.0, &"test")
	var bugs: Array[EntityModel] = []
	for x: float in [60.0, 120.0, 180.0, 240.0]:
		bugs.append(_body(WorldTypes.Faction.ENEMIES, Vector2(x, 0.0)))
	var field := _field([rod] + bugs)
	var sting := DamageEvent.new()
	sting.source = bugs[3]
	sting.amount = 1.0
	rod.apply_damage(sting)
	_check_bool("Lightning Rod: 5 and all of Elemental Damage, to the three nearest",
		bugs.map(func(bug: EntityModel) -> int: return roundi(100.0 - bug.current_hp)) == [7, 7, 7, 0], true)
	_check_int("all of them live", field.count_alive(), 5)

func _test_a_critical_hit_wounds() -> void:
	var barber := _body_with("straight_razor")
	var pistol := _weapon_from(_family("hand_cannon", 1))
	pistol.set_wielder(barber)
	for crit: bool in [false, true]:
		var bug := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO)
		var hit := _shot_from(pistol).to_damage_event()
		hit.is_crit = crit
		bug.apply_damage(hit)
		_check_int("Straight Razor: %s" % ("two wounds from a crit" if crit else "none from an ordinary hit"),
			bug.statuses.get_stacks(&"bleed"), 2 if crit else 0)
	_check_bool("its card", _says("straight_razor") == "Critical hits cause 2 bleed", true)

## Fresh Point: what a bounce adds counts from the bounce on, never before it.
func _test_a_bounce_sharpens_the_shot() -> void:
	var bolt := _family("carom_pistol", 1).projectile
	var tough := func() -> EntityModel: return _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 1000.0)
	for sharp: bool in [false, true]:
		var items: Array[String] = []
		if sharp:
			items.append("fresh_point")
		var player := _range_with(items)
		var shot := _let_go(player, bolt, 0, 2, 560.0)
		shot._hit(tough.call(), Vector2.ZERO)
		_check_int("the first hit bounces", shot._bounces, 1)
		_check_int("piercing after it", shot.pierce_left, 1 if sharp else 0)
		if sharp:
			shot._hit(tough.call(), Vector2.ZERO)
			_check_int("the next one is gone through", shot._bounces, 1)
			_check_int("at the cost of that point", shot.pierce_left, 0)
		shot._hit(tough.call(), Vector2.ZERO)
		_check_int("then it bounces again", shot._bounces, 2)
		_check_int("and is sharp once more", shot.pierce_left, 1 if sharp else 0)
		shot.free()
		player.free()

# --- for anybody -----------------------------------------------------------------

## Family: [damage, pause, share of the stat, piercing].
const GENERAL_WEAPONS := {
	"bolt_driver": [9, 1.15, 0.7, 1], "patrol_carbine": [8, 1.0, 0.7, 0], "battle_rifle": [11, 1.4, 0.8, 1],
	"blunderbuss": [4, 1.5, 0.25, 0], "sawn_pipe": [3, 1.5, 0.2, 0], "laser_sight": [7, 1.0, 0.6, 1],
	"claw_hammer": [8, 0.1, 0.6, 0], "machete": [7, 0.35, 0.5, 0], "garden_fork": [10, 0.55, 0.6, 0],
}

## Item: [copies, {stat: what a holder with nothing else gets of it}].
const GENERAL_ITEMS := {
	"dented_hubcap": [0, {StatTypes.Stat.MAX_HP: 102.0}], "jack_stands": [0, {StatTypes.Stat.MAX_HP: 104.0}],
	"bent_antenna": [0, {StatTypes.Stat.RANGE: 40.0}], "fridge_magnet": [3, {StatTypes.Stat.PICKUP_RANGE: 50.0}],
	"machined_sights": [0, {StatTypes.Stat.RANGED_DAMAGE: 1.0}],
	"long_barrel": [0, {StatTypes.Stat.RANGED_DAMAGE: 1.0, StatTypes.Stat.RANGE: 70.0}],
	"computer_fan": [2, {StatTypes.Stat.ATTACK_SPEED: 1.06, StatTypes.Stat.MAX_HP: 99.0}],
	"belt_feed": [2, {StatTypes.Stat.ATTACK_SPEED: 1.08}], "gyroscope": [0, {StatTypes.Stat.DODGE: 0.05}],
	"leech_wire": [2, {StatTypes.Stat.LIFESTEAL: 0.005}], "knights_visor": [2, {StatTypes.Stat.ARMOR: 5.0}],
	"magnum_load": [2, {StatTypes.Stat.RANGED_DAMAGE: 3.0, StatTypes.Stat.ATTACK_SPEED: 0.95}],
	"display_case": [2, {StatTypes.Stat.SHOP_SLOTS: 1.0}],
	"extra_arm": [1, {StatTypes.Stat.WEAPON_SLOTS: 1.0, StatTypes.Stat.MAX_HP: 98.0}],
	"arsenal_harness": [1, {StatTypes.Stat.WEAPON_SLOTS: 2.0, StatTypes.Stat.ATTACK_SPEED: 1.0}],
	"glass_cannon": [1, {StatTypes.Stat.MAX_HP: 75.0}],
	"first_aid_kit": [1, {}], "lunch_money": [3, {}], "coupon_book": [2, {}], "crash_pad": [2, {}],
	"training_dummy": [1, {}], "emergency_shield": [1, {}], "growth_serum": [1, {}], "silver_tongue": [2, {}],
	"wind_up_key": [1, {}], "big_game_license": [1, {}], "black_market_pass": [1, {}], "phoenix_feathers": [1, {}],
}

## The weapons, items and characters that belong to no build, as authored.
func _test_the_general_pieces() -> void:
	const S := StatTypes.Stat
	_check_families(GENERAL_WEAPONS, [])
	_check_int("Blunderbuss: five pellets", (_family("blunderbuss", 1).spread as SpreadCone).count, 5)
	_check_int("Sawn Pipe: seven", (_family("sawn_pipe", 1).spread as SpreadCone).count, 7)
	_check_bool("Machete has no trick left", _family("machete", 1).innate_effects.is_empty(), true)
	_check("the fourth blow of a Claw Hammer is twice as hard",
		(_family("claw_hammer", 1).innate_effects[0] as EffectNthShot).multiplier, 2.0)
	for id: String in GENERAL_ITEMS:
		var row: Array = GENERAL_ITEMS[id]
		_check_int("%s: how many" % id, _item(id).max_copies, row[0])
		_check_bool("%s is for anybody" % id, _item(id).tags.is_empty(), true)
		var holder := _body_with(id)
		for stat: StatTypes.Stat in row[1]:
			_check("%s: %s" % [id, S.keys()[stat]], holder.stats.get_stat(stat), row[1][stat])
	var fragile := _body_with("glass_cannon")
	fragile.stats.add_modifier(S.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"test")
	_check("Glass Cannon: 30% on whatever damage there is", fragile.stats.get_stat(S.ELEMENTAL_DAMAGE), 13.0)
	for row: Array in [
		["crash_pad", "Blocks the first 3 hits of a wave"], ["big_game_license", "+20% damage to enemies with 25+ max HP"],
		["training_dummy", "Each wave survived: +1 Max HP for good, up to 6 times"],
	]:
		_check_bool("the card of %s" % row[0], _says(row[0]) == row[1], true)

	var collector := EntityModel.new(load("res://content/characters/collector.tres") as CharacterData)
	var tick := TickEvent.new()
	var carry := func(weapon: WeaponData) -> float:
		collector.add_weapon(weapon)
		collector.notify(Hooks.Hook.ON_TICK, tick)
		return collector.stats.get_pool_breakdown(S.RANGED_DAMAGE)[StatTypes.Modifier.PERCENT]
	_check("Collector with one weapon", carry.call(_family("carom_pistol", 1)), -0.12)
	_check("another tier of it is not another weapon", carry.call(_family("carom_pistol", 2)), -0.12)
	_check("another family is", carry.call(_family("crossbow", 1)), -0.04)

	var bargain := EntityModel.new(load("res://content/characters/bargain_bin.tres") as CharacterData)
	var roll := ShopRollEvent.new()
	roll.tier_weights = PackedFloat32Array([10.0, 20.0, 30.0, 40.0, 50.0])
	bargain.pipeline(Hooks.Hook.ROLL_SHOP_ITEMS, roll)
	_check_bool("Bargain Bin sees nothing above tier 3",
		roll.tier_weights == PackedFloat32Array([10.0, 20.0, 30.0, 0.0, 0.0]), true)
	for row: Array in [["phoenix", 10.0], ["prototype", 18.0], ["standard_unit", 20.0]]:
		var chassis := load("res://content/characters/%s.tres" % row[0]) as CharacterData
		_check("%s: health" % row[0], EntityModel.new(chassis).get_max_hp(), row[1])

## One slot is what Lone Gun came with, and it stays the only one.
func _test_lone_gun_stays_alone() -> void:
	const S := StatTypes.Stat
	var loner := EntityModel.new(load("res://content/characters/lone_gun.tres") as CharacterData)
	var tick := TickEvent.new()
	loner.notify(Hooks.Hook.ON_TICK, tick)
	_check_int("the slot of the chassis stays", loner.weapon_slots(), 1)
	_check("and what goes with it", loner.stats.get_stat(S.PIERCING), 3.0)
	for id: String in ["extra_arm", "arsenal_harness"]:
		loner.add_item(_item(id))
		loner.notify(Hooks.Hook.ON_ITEM_BOUGHT, PriceEvent.new())
		_check_int("%s adds none, not for a moment" % id, loner.weapon_slots(), 1)
	for i in 3:
		loner.notify(Hooks.Hook.ON_TICK, tick)
	_check_int("nor does time take any", loner.weapon_slots(), 1)
	loner.remove_item(_item("arsenal_harness"))
	loner.notify(Hooks.Hook.ON_TICK, tick)
	_check_int("selling one costs none either", loner.weapon_slots(), 1)

	var pinball := EntityModel.new(load("res://content/characters/pinball.tres") as CharacterData)
	pinball.stats.add_modifier(S.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 10.0, &"test")
	pinball.notify(Hooks.Hook.ON_TICK, tick)
	_check("what Pinball collects is still worth 70%", pinball.stats.get_stat(S.RANGED_DAMAGE), 7.0)

## The census lists whoever lived when the frame began.
func _test_fire_is_not_lost_on_the_dead() -> void:
	var burn := load("res://content/statuses/burn.tres") as StatusEffect
	var bugs := _line_of_bugs(3, 50.0)
	var census := _field(bugs)
	_check_int("three stand", census.count_alive(), 3)
	(bugs[0] as EntityModel).apply_status(burn)
	(bugs[1] as EntityModel).set_hp(0.0)
	(bugs[0] as EntityModel).set_hp(0.0)
	_check_bool("fire jumps over one that died in the same frame", (bugs[2] as EntityModel).statuses.has(&"burn"), true)

## A blast, a puddle and a strike take the share of a stat that the weapon takes, and
## whatever else feeds the weapon.
func _test_a_blast_takes_the_weapons_share() -> void:
	const S := StatTypes.Stat
	var Builder := load("res://tools/build_weapons.gd")
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	holder.stats.add_modifier(S.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 20.0, &"test")
	var bottle := _family("molotov", 1)
	var model := _weapon_from(bottle)
	model.set_wielder(holder)
	model.rng = holder.rng
	_check("the bottle: 5 and a fifth of 20", model._base_damage(holder, bottle.own_damage_type(), bottle), 9.0)
	var puddle := (bottle.projectile.innate_effects[0] as EffectBlast).blast
	_check("its puddle: 60% of that", puddle._damage_from(holder, model), 5.4)

	holder.stats.add_modifier(S.MOVEMENT_SPEED, StatTypes.Modifier.FLAT, 100.0, &"test")
	var fed: BlastData = Builder._blast({"r": 100, "share": 0.5}, S.ELEMENTAL_DAMAGE, StatTypes.DamageType.ELEMENTAL, {"MOVEMENT_SPEED": 0.1})
	_check("and half of a tenth of another stat", fed._damage_from(holder, model), 0.5 * (9.0 + 10.0))
	for row in WeaponFamilies.all():
		if not row.has("share") or not Builder._explodes(row):
			continue
		var data := load(ShopEntryData.path_of("weapons", row["id"] + "_1")) as WeaponData
		_check("%s: what its blast takes" % row["id"], _weapon_from(data).inheritance_share(data.own_damage_stat()), row["share"])

## Harder with every enemy passed is exponential, so it stops at double.
func _test_a_shot_grows_to_double() -> void:
	var share := _family("anti_tank_rifle", 1).projectile.damage_retained_on_pierce
	var worth := 1.0
	for passed in 6:
		worth = ProjectileData.retained_after(worth, share)
		if passed == 1:
			_check("two passed", worth, 1.44)
	_check("six passed are worth double", worth, 2.0)
	_check("a shot that tapers still tapers", ProjectileData.retained_after(0.8, 0.8), 0.64)

## What Return Stroke works on: a shot its RANGE ends, and nothing else.
func _test_which_shots_can_turn_back() -> void:
	for id: String in ["crossbow", "harpoon_gun", "anti_tank_rifle", "coil_lance"]:
		_check_bool("%s can" % id, _family(id, 1).projectile.can_turn_back(), true)
	_check_bool("the bar of the Rebar Spear can", _family("rebar_spear", 1).thrown.can_turn_back(), true)
	for id: String in ["bug_bazooka", "flak_cannon", "blunderbuss"]:
		_check_bool("%s can" % id, (load(ShopEntryData.path_of("weapons", id + "_1")) as WeaponData).projectile.can_turn_back(), true)
	for id: String in ["grenade_tosser", "mine_layer", "seeker_missile"]:
		_check_bool("%s cannot" % id, (load(ShopEntryData.path_of("weapons", id + "_1")) as WeaponData).projectile.can_turn_back(), false)

## A standing target in front of a player who fires nothing alone.
func _range_with(items: Array[String]) -> Character:
	var player := (load("res://scenes/actors/character.tscn") as PackedScene).instantiate() as Character
	var chassis := load("res://content/characters/standard_unit.tres") as CharacterData
	player.bind(EntityModel.new(chassis), chassis, WorldModel.new())
	root.add_child(player)
	player.model.rng = RunRandom.new(4)
	player.set_physics_process(false)
	for id in items:
		player.model.add_item(_item(id))
	return player

func _standing_bug(world: WorldModel, at: Vector2, hp: float = 1000.0) -> Enemy:
	var bug := _bug_at(world, at)
	bug.model.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.FLAT, hp, &"test")
	bug.model.set_hp(hp)
	bug.set_physics_process(false)
	return bug

func _let_go(player: Character, data: ProjectileData, pierce: int, bounce: int, reach: float, amount: float = 10.0) -> Projectile:
	var shot := (load("res://scenes/projectiles/projectile.tscn") as PackedScene).instantiate() as Projectile
	var snapshot := ShotSnapshot.new()
	snapshot.source = player.model
	snapshot.amount = amount
	shot.launch(data, snapshot, Vector2.RIGHT, pierce, bounce, 1.0, player.world, &"enemies",
		Actor.LAYER_PLAYER_HITBOX, Actor.LAYER_ENEMY_HURTBOX, reach)
	root.add_child(shot)
	return shot

## Flies `shot` with real physics. Returns [seconds, furthest x, last x].
func _fly(shot: Projectile) -> Array:
	var frames := 0
	var furthest := -INF
	var last := 0.0
	while is_instance_valid(shot) and not shot.is_queued_for_deletion() and frames < 600:
		last = shot.global_position.x
		furthest = maxf(furthest, last)
		frames += 1
		await physics_frame
	return [frames / float(Engine.physics_ticks_per_second), furthest, last]

func _test_a_shot_turns_back_once() -> void:
	var bolt := _family("crossbow", 1).projectile
	var plain := _range_with([])
	var bug := _standing_bug(plain.world, Vector2(300.0, 0.0))
	var near := _standing_bug(plain.world, Vector2(100.0, 0.0))
	await physics_frame

	var flight: Array = await _fly(_let_go(plain, bolt, 5, 0, 560.0))
	_check("without the item it hits once", bug.model.current_hp, 992.0)
	_check_bool("and ends at its range (%d)" % flight[2], flight[2] > 480.0, true)

	var player := _range_with(["return_stroke"])
	for one: Enemy in [bug, near]:
		one.model.set_hp(1000.0)
	flight = await _fly(_let_go(player, bolt, 5, 0, 560.0))
	# 10 a hit, a fifth off, and 20% less for every enemy passed: 8, 6, then 5, 4.
	_check("with it, whoever is near is hit on the way out and back", near.model.current_hp, 1000.0 - 8.0 - 4.0)
	_check("and so is the one behind", bug.model.current_hp, 1000.0 - 6.0 - 5.0)
	_check_bool("it turns at its range (%d)" % flight[1], flight[1] > 480.0 and flight[1] < 640.0, true)
	_check_bool("and ends where it was fired (%d)" % flight[2], absf(flight[2]) < 80.0, true)

	near.model.set_hp(1000.0)
	flight = await _fly(_let_go(player, bolt, 0, 0, 560.0))
	_check("it turns with the piercing it has left: none", near.model.current_hp, 992.0)

	# The wall is an end as well: Coil Lance reaches further than most rooms.
	flight = await _fly(_let_go(player, _family("coil_lance", 1).projectile, 30, 0, 5000.0))
	_check_bool("a wall turns it too (%d, %d)" % [flight[1], flight[2]], flight[1] > 900.0 and flight[2] < 100.0, true)

	# Everything together, and nobody can be killed: it still ends.
	for id: String in ["clean_exit", "side_mirrors", "railgun_coil", "ricochet_kit"]:
		player.model.add_item(_item(id))
	flight = await _fly(_let_go(player, _family("coil_lance", 1).projectile, 30, 0, 900.0))
	_check_bool("with every item of the build it ends (%.1f s)" % flight[0], flight[0] < 2.0, true)

	flight = await _fly(_let_go(player, bolt, 1, 3, 560.0))
	_check_bool("one that bounces ends as well (%.1f s)" % flight[0], flight[0] < 6.0, true)

	# A bounce has no range, so no end to turn at.
	var bounced := _let_go(player, bolt, 0, 1, 560.0)
	bounced._hit(bug.model, Vector2(300.0, 0.0))
	_check_bool("a shot that has bounced is not sent back", bounced._sent_back(), false)
	bounced.free()
	var grenade := _let_go(player, (load("res://content/old/weapons/grenade_tosser_1.tres") as WeaponData).projectile, 0, 0, 440.0)
	_check_bool("a grenade goes off where it lands", grenade._sent_back(), false)
	grenade.free()
	var seeker := _let_go(player, (load("res://content/old/weapons/seeker_missile_1.tres") as WeaponData).projectile, 0, 0, 800.0)
	_check_bool("a homing shot is left alone", seeker._sent_back(), false)
	seeker.free()
	for node: Node in [bug, near, plain, player]:
		node.free()

func _test_a_kill_costs_no_piercing() -> void:
	var bolt := _family("crossbow", 1).projectile
	var player := _range_with(["clean_exit"])
	var plain := _range_with([])
	var weak := func() -> EntityModel: return _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 5.0)
	var tough := _body(WorldTypes.Faction.ENEMIES, Vector2.ZERO, 1000.0)

	var shot := _let_go(plain, bolt, 2, 0, 560.0)
	shot._hit(weak.call(), Vector2.ZERO)
	_check_int("a kill costs one piercing", shot.pierce_left, 1)
	shot.free()
	shot = _let_go(player, bolt, 2, 0, 560.0)
	shot._hit(weak.call(), Vector2.ZERO)
	_check_int("Clean Exit: a kill costs none", shot.pierce_left, 2)
	_check("but the shot still tapers", shot._retained, 0.8)
	shot._hit(tough, Vector2.ZERO)
	_check_int("whoever lives costs one", shot.pierce_left, 1)
	shot.free()
	shot = _let_go(player, bolt, 0, 0, 560.0)
	shot._hit(weak.call(), Vector2.ZERO)
	_check_bool("a spent shot stops on its kill", shot.is_queued_for_deletion(), true)
	for node: Node in [shot, player, plain]:
		node.free()

## A beam tells who is first in line exactly as a shot does.
func _test_a_beam_counts_who_it_passes() -> void:
	var player := _range_with(["waxed_rounds", "dead_end"])
	var first := _standing_bug(player.world, Vector2(200.0, 0.0))
	var second := _standing_bug(player.world, Vector2(400.0, 0.0))
	var laser := Weapon.new()
	laser.bind(load("res://content/weapons/laser_sight_1.tres"), player)
	root.add_child(laser)
	var shot := ShotSnapshot.new()
	shot.source = player.model
	shot.amount = 20.0
	laser._fire_beam(shot, Vector2.RIGHT)
	_check("the first, with one piercing left", first.model.current_hp, 1000.0 - 22.0)
	_check("the one behind it", second.model.current_hp, 1000.0 - 21.0)
	for node: Node in root.get_children().filter(func(one: Node) -> bool: return one is BeamFlash) + [laser, first, second, player]:
		node.free()

## Rebar Spear: the bar flies on along the blow, whoever else is about.
func _test_a_blow_sends_a_bar_ahead() -> void:
	var player := _range_with([])
	var struck := _standing_bug(player.world, Vector2(150.0, 0.0))
	var spear := Weapon.new()
	spear.bind(_family("rebar_spear", 1), player)
	spear.model.rng = player.model.rng
	root.add_child(spear)
	spear.rotation = 0.5
	var shot := spear.model.build_shot(spear.data)
	spear._start_swing(shot)
	spear._land_swing_hit(struck, Vector2.ZERO)
	spear._land_swing_hit(struck, Vector2.ZERO)
	_check_int("one bar a blow, with nobody else about", _spikes().size(), 1)
	var bar: Projectile = _spikes()[0]
	_check("straight along the blow", bar.direction.angle(), 0.5)
	_check("half as strong", bar.snapshot.amount, shot.amount * 0.5)
	_check_int("through two", bar.pierce_left, 2)
	_check("400 far", bar._reach, 400.0)
	_check_bool("past whoever was struck", bar._already_hit.has(struck.model), true)
	for node: Node in [bar, spear, struck, player]:
		node.free()

func _test_an_elemental_weapon_reads_elemental_damage() -> void:
	var holder := _body(WorldTypes.Faction.PLAYERS, Vector2.ZERO)
	holder.stats.add_modifier(StatTypes.Stat.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 3.0, &"item")
	holder.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.FLAT, 50.0, &"item")
	var shot := _shot_from(_in_hands_of(holder, [], true))
	_check("it grows with that stat alone", shot.amount, 13.0)
	_check_int("and deals that kind", shot.damage_type, StatTypes.DamageType.ELEMENTAL)

## Every weapon on sale can attack and climbs through four tiers.
func _test_every_family_is_whole() -> void:
	var shop := load("res://content/shop/default_shop.tres") as ShopData
	var families := 0
	var broken := 0
	var weak := 0
	for weapon in shop.weapon_pool:
		if weapon.tier != 1:
			continue
		families += 1
		var steps := 1
		var step := weapon
		while step.upgrades_into != null:
			var next := step.upgrades_into
			var before := WeaponModel.new(step).stats.get_stat(step.own_damage_stat())
			if WeaponModel.new(next).stats.get_stat(next.own_damage_stat()) <= before or next.base_price <= step.base_price:
				weak += 1
			step = next
			steps += 1
		if steps != 4 or weapon.firing == null or weapon.targeting == null or weapon.spread == null:
			broken += 1
	_check_int("every family in the table is on sale", families, WeaponFamilies.all().size())
	_check_bool("which is at least the hundred asked for", families >= 100, true)
	_check_int("all with four tiers and a way to attack", broken, 0)
	_check_int("each tier stronger and dearer", weak, 0)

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

func _test_target_without_a_status() -> void:
	var positions := PackedVector2Array([Vector2(100, 0), Vector2(30, 0), Vector2(300, 0)])
	var models: Array = [_body(WorldTypes.Faction.ENEMIES, positions[0]), _body(WorldTypes.Faction.ENEMIES, positions[1]), _body(WorldTypes.Faction.ENEMIES, positions[2])]
	var selector := TargetWithoutStatus.new()
	var burn := load("res://content/statuses/burn.tres") as StatusEffect
	_check_int("the nearest while nobody burns", selector.select(Vector2.ZERO, positions, models, 200.0), 1)
	(models[1] as EntityModel).apply_status(burn)
	_check_int("then the nearest that does not", selector.select(Vector2.ZERO, positions, models, 200.0), 0)
	(models[0] as EntityModel).apply_status(burn)
	_check_int("the nearest again when all in range burn", selector.select(Vector2.ZERO, positions, models, 200.0), 1)
	_check_int("nobody out of range", selector.select(Vector2.ZERO, positions, models, 20.0), -1)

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

## A sweep lifts over the head, cuts through a point straight ahead and finishes
## low - not a rotation about the wielder at a fixed radius, which read as a
## slide.
func _test_swing_sweep_cuts_across_the_front() -> void:
	var swing := _make_swing(SwingPattern.Motion.SWEEP)
	var turn := deg_to_rad(swing.sweep_degrees)

	var start := swing.offset_at(1.0, false)
	_check_bool("the head moves behind the mount", start.x < -2.0, true)
	_check_bool("the blade lifts above the aim", start.y < 0.0, true)
	_check("blade winds past vertical", swing.tilt_at(1.0, false), -turn)
	_check_bool("overhead hold before contact", swing.offset_at(0.9, false).is_equal_approx(start), true)

	var point := swing.offset_at(1.5, false)
	_check("the point of the cut is straight ahead", point.y, 0.0)
	_check("at three quarters of reach", point.x, 60.0)
	_check("blade points forward there", swing.tilt_at(1.5, false), 0.0)

	var low := swing.offset_at(2.0, false)
	_check_bool("cut finishes low beside the mount", low.y > 20.0 and low.x < 0.0, true)
	_check_bool("blade finishes pointing down", swing.tilt_at(2.0, false) > PI / 2.0, true)
	_check_bool("the cut arcs outside the chord", swing.offset_at(1.25, false).y < start.y * 0.5, true)
	var before := point - swing.offset_at(1.499, false)
	var after := swing.offset_at(1.501, false) - point
	_check_bool("continuous motion across the aim", before.y > 0.0 and before.distance_to(after) < 0.01, true)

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
	# A left-facing sweep starts above the wielder after world rotation.
	var left := swing.offset_at(1.0, true).rotated(PI)
	_check_bool("left-facing lift stays overhead", left.y < 0.0, true)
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

	# A slam goes off where the blow lands, not where the hammer ends up.
	_check("a sweep lands at its furthest point", sweep.offset_at(sweep.contact_clock(), false).x, 60.0)
	_check("straight ahead", sweep.offset_at(sweep.contact_clock(), false).y, 0.0)
	_check("a thrust lands at the end of its strike", thrust.contact_clock(), 2.0)

## A blow that turned to the next bug whenever its own died killed eleven of
## twelve standing all round the player, with one stab.
func _test_a_blow_stays_with_its_target() -> void:
	var thrust := _make_swing(SwingPattern.Motion.THRUST)
	_check("a thrust is one straight line", thrust.tracking_rate(1.5), 0.0)
	_check("out and back", thrust.tracking_rate(2.5), 0.0)
	for id: String in ["ice_pick", "circular_saw"]:
		var chassis := load("res://content/characters/standard_unit.tres") as CharacterData
		var model := EntityModel.new(chassis)
		model.rng = RunRandom.new(5)
		var player := (load("res://scenes/actors/character.tscn") as PackedScene).instantiate() as Character
		player.bind(model, chassis, null)
		root.add_child(player)
		for held in model.weapons.duplicate():
			model.remove_weapon(held)
		model.add_weapon(load(ShopEntryData.path_of("weapons", id + "_1")))
		var weapon: Weapon = player.get_weapons()[0]
		var bugs: Array[Enemy] = []
		for i in 12:
			var data := load("res://content/enemies/scuttleback.tres") as EnemyData
			var body := EntityModel.new(data)
			body.rng = model.rng
			var bug := (load("res://scenes/actors/enemy.tscn") as PackedScene).instantiate() as Enemy
			bug.bind(body, data, null)
			bug.position = weapon.position + Vector2.from_angle(TAU * i / 12.0) * (105.0 + i % 3)
			root.add_child(bug)
			bugs.append(bug)
		var began := false
		for frame in 200:
			weapon._physics_process(1.0 / 60.0)
			began = began or weapon.debug_swing_state() != "-"
			if began and weapon.debug_swing_state() == "-":
				break
		var dead := 0
		for bug in bugs:
			dead += 0 if bug.model.is_alive else 1
			bug.free()
		player.free()
		_check_bool("%s hits what is in front of it" % id, dead >= 1, true)
		_check_bool("%s does not go round the whole ring" % id, dead <= 4, true)

func _test_directed_swings() -> void:
	var upper := _make_swing(SwingPattern.Motion.UPPERCUT)
	var cross_cut := _make_swing(SwingPattern.Motion.CROSS_CUT)
	var grind := _make_swing(SwingPattern.Motion.GRIND)
	_check_bool("uppercut starts low", upper.offset_at(1.0, false).y > 0.0, true)
	_check_bool("uppercut finishes high", upper.offset_at(2.0, false).y < 0.0, true)
	_check("two diagonals", cross_cut.contact_count(), 2)
	_check_bool("cross reset is safe", cross_cut.is_active(1.5), false)
	_check_bool("cross winds up past vertical", cross_cut.tilt_at(1.0, false) < -PI / 2.0, true)
	_check_bool("cross turns under the target", cross_cut.tilt_at(1.6, false) > PI / 2.0, true)
	_check_bool("cross finishes high", cross_cut.tilt_at(2.0, false) < -1.4, true)
	_check_bool("cross returns upward", cross_cut.offset_at(1.7, false).y > 0.0, true)
	_check("ten grind pulses", grind.contact_count(), 10)
	_check("limited grind tracking", grind.tracking_rate(1.5), 155.0)
	_check("free to turn while it recharges", grind.tracking_rate(2.5), 900.0)
	_check_bool("first diagonal leads with the edge", cross_cut.turns_over_at(1.2), false)
	_check_bool("and so does the one going back up", cross_cut.turns_over_at(1.8), true)
	_check_bool("the blade is the right way up at rest", cross_cut.turns_over_at(3.0), false)
	grind.damage_on_return = true
	_check_bool("pulling out is harmless", grind.is_active(2.1), false)
	_check("and it is home when the swing ends", grind.offset_at(3.0, false).x, grind.rest_distance)
	var overhead := _make_swing(SwingPattern.Motion.OVERHEAD)
	_check("one overhead blow", overhead.contact_count(), 1)
	_check_bool("raised above half its reach", -overhead.offset_at(1.0, false).y > overhead.reach * 0.5, true)
	_check_bool("and folded back over the shoulder", overhead.tilt_at(1.0, false) < -PI / 2.0, true)
	_check_bool("still up there before it falls", -overhead.offset_at(1.28, false).y > overhead.reach * 0.5, true)
	overhead.hitbox_radius = 90.0
	_check("a hammer is drawn landing on the bug, not past it", overhead.tip_distance(), SwingPattern.OVERHEAD_TIP)
	_check("a blade reaches the edge of its hurt", cross_cut.tip_distance(), cross_cut.hitbox_radius)
	_check("lands flat", overhead.tilt_at(overhead.contact_clock(), false), 0.0)
	_check("and it stays where it landed", overhead.offset_at(1.9, false, 42.0).x, 42.0)
	_check_bool("lifting it hurts nobody", overhead.pulses_only(), true)
	for swing: SwingPattern in [upper, cross_cut, grind, overhead]:
		for i in swing.contact_count():
			var s := swing.contact_clock(i)
			_check_bool("contact lies in live strike", swing.is_active(s), true)
			_check("lands at nearest target depth", swing.offset_at(s, false, 42.0).x, 42.0)
			_check_bool("contact on aim line", absf(swing.offset_at(s, true).y) < 0.001, true)
		for s in [1.0, 2.0, 3.0]:
			var step := swing.offset_at(s - 0.00001, false).distance_to(swing.offset_at(s, false))
			_check_bool("no jump between phases", step < 0.01, true)
	_check_bool("a grind kicks back between pulses", grind.offset_at(1.1, false, 42.0).x < 42.0 - 5.0, true)
	grind.grind_pulses = 4
	_check("configurable pulse count", grind.contact_count(), 4)
	_check("pulses scale with attack speed", grind.phase_durations(2.0).y / grind.contact_count(), 0.2 / 1.5 / 4.0)

## The motion takes half of a bonus and the pause the rest: at full speed a fast
## blade crosses the screen in a frame or two and nobody sees it swing.
func _test_swing_takes_half_of_attack_speed() -> void:
	var swing := _make_swing(SwingPattern.Motion.THRUST)

	var neutral := swing.phase_durations(1.0)
	_check("neutral windup is authored", neutral.x, 0.1)
	_check("neutral strike is authored", neutral.y, 0.2)
	_check("neutral return is authored", neutral.z, 0.2)

	var doubled := swing.phase_durations(2.0)
	_check("double speed plays the windup half again as fast", doubled.x, 0.1 / 1.5)
	_check("and the strike", doubled.y, 0.2 / 1.5)
	_check("and the return", doubled.z, 0.2 / 1.5)

	var halved := swing.phase_durations(0.5)
	_check("half speed doubles the strike", halved.y, 0.4)
	_check("half speed doubles the return alike", halved.z, 0.4)

	# Every weapon attacking one way takes the same time over it, so quick and
	# slow is the pause alone.
	var lengths := {}
	for family in WeaponFamilies.all():
		if not family.has("swing"):
			continue
		var weapon := load(ShopEntryData.path_of("weapons", family["id"] + "_1")) as WeaponData
		var total := 0.0
		for blow in weapon.melee_combo:
			var phases := blow.phase_durations(1.0)
			var length := phases.x + phases.y + phases.z
			total += length
			_check("%s takes as long as its kind" % family["id"], length, lengths.get_or_add(blow.motion, length))
		_check("%s says its blow plus its pause" % family["id"], weapon.attack_interval(),
			weapon.firing.base_interval + total / weapon.melee_combo.size())

## The pause belongs to the weapon and follows the blow, so it never runs out
## underneath one - and attack speed takes all of its bonus off it.
func _test_the_pause_starts_when_the_blow_ends() -> void:
	var pattern := FiringInstant.new()
	pattern.base_interval = 0.5
	var weapon := _make_weapon(2.0)
	_check_int("it attacks", pattern.advance(weapon, 0.02, true), 1)
	_check("twice the attack speed halves the pause", weapon.cooldown, 0.25)
	weapon.cooldown_held = true
	pattern.advance(weapon, 1.0, false)
	_check("which waits while the blow is struck", weapon.cooldown, 0.25)
	weapon.cooldown_held = false
	pattern.advance(weapon, 0.1, true)
	_check("and runs once it is over", weapon.cooldown, 0.15)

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
## watch half of it disappear, conclude the item is broken. A card is DERIVED
## from the same tables the arithmetic uses, so it cannot drift from them.
func _test_a_card_says_what_a_weapon_scales_with() -> void:
	var sheet := load("res://content/stats/stat_sheet.tres") as StatSheet

	var plain := WeaponData.new()
	var damage := EntryLines.build(plain, sheet)[0]
	_check_int("a weapon with no table has one share", damage.parts.size(), 3)
	_check_bool("all of its own damage", damage.parts[2].text == "100%", true)
	_check_int("marked with that stat's icon", damage.parts[2].stat, StatTypes.Stat.RANGED_DAMAGE)

	var data := WeaponData.new()
	data.delivery = WeaponData.DeliveryKind.MELEE_SWEEP
	data.damage_scaling = [
		_scaling(StatTypes.Stat.MELEE_DAMAGE, 0.5),
		_scaling(StatTypes.Stat.MOVEMENT_SPEED, -0.03),
	]
	data.stat_inheritance = [_scaling(StatTypes.Stat.ATTACK_SPEED, 0.5)]
	var lines := EntryLines.build(data, sheet)
	var shares := lines[0].parts.slice(2)
	_check_int("one share per entry", shares.size(), 2)
	_check_bool("as a percentage", shares[0].text == "50%", true)
	_check_int("of the stat it names", shares[0].stat, StatTypes.Stat.MELEE_DAMAGE)
	_check_int("a share that costs damage is red", shares[1].tone, EntryLines.Tone.BAD)
	_check_int("what it withholds is a line of its own", lines[1].parts[1].stat, StatTypes.Stat.ATTACK_SPEED)

## The card of WEAPON as text, a line each.
func _card(entry: ShopEntryData) -> PackedStringArray:
	var said := PackedStringArray()
	for line in EntryLines.build(entry, load("res://content/stats/stat_sheet.tres") as StatSheet):
		said.append(line.prose if not line.prose.is_empty() else " ".join(line.parts.map(
			func(part: EntryLines.Part) -> String: return part.text)))
	return said

## What a card once left out or said wrong: how often a blow lands, how far a machine
## reaches, at whom a weapon aims, what distance does to it and whom it throws back.
func _test_a_card_leaves_nothing_out() -> void:
	for row: Array in [
		["steel_pipe", "8x2"], ["kukri", "6x2"], ["machete", "7x2"], ["serrated_drill", "3x4"], ["rocket_pod", "4x4"],
		["blunderbuss", "4x5"], ["flame_turret", "3x3"], ["combo_gloves", "7"], ["bolt_driver", "9"],
	]:
		_check_bool("%s: hits %s" % row, _card(_family(row[0], 1))[0].begins_with("Damage %s " % row[1]), true)
	var both := WeaponData.new()
	both.spread = SpreadCone.new()
	(both.spread as SpreadCone).count = 7
	both.firing = FiringBurst.new()
	(both.firing as FiringBurst).shots_per_burst = 2
	_check_int("pellets of every shot of a burst", both.hits_per_attack(), 14)
	_check_bool("Kinetic Rifle takes 1.8%, not 2%", _card(_family("kinetic_rifle", 1))[0].ends_with(" 1.8%"), true)
	_check_bool("Hollow Points give 0.25", _card(_item("hollow_points"))[0].begins_with("+0.25 "), true)

	for row: Array in [["flame_turret", 270], ["tesla_post", 380], ["pocket_turret", 520], ["wasp_drone", 520], ["mortar_nest", 700]]:
		var ranges := Array(_card(_family(row[0], 1))).filter(func(said: String) -> bool: return said.begins_with("Range"))
		_check_bool("%s: the range of the machine, %d" % row, ranges == ["Range %d" % row[1]], true)
	_check_bool("and its piercing", _card(_family("flame_turret", 1)).has("Piercing 2"), true)

	for row: Array in [
		["overwatch_rifle", "Aims at the farthest enemy"], ["marksman_rifle", "Aims at the enemy with the most HP"],
		["flare_gun", "Aims at enemies without burn first"], ["molotov", "Aims at the thickest crowd"],
		["cluster_bomb", "Aims at the thickest crowd"], ["mortar_nest", "Aims at the thickest crowd"],
		["blunderbuss", "Full damage within 240, 50% beyond 480"],
		["baseball_bat", "Knocks enemies back"], ["shield_bash", "Knocks enemies back"],
	]:
		_check_int("%s: %s" % row, _card(_family(row[0], 1)).count(row[1]), 1)
	var plain := "\n".join(_card(_family("fire_axe", 1)) + _card(_family("bolt_driver", 1)))
	_check_bool("the nearest is not worth a line, nor is a stagger", plain.contains("Aims") or plain.contains("Knocks"), false)

	for row: Array in [
		["compound_interest", "Each wave survived: 10% interest on scrap held (max 20 before Currency Gain)"],
		["frozen_gem", "+15% damage to enemies with slow"], ["diverse_effect", "+20% damage to enemies with 2+ statuses"],
		["tow_cable", "+90 Machine Follow Speed"],
	]:
		_check_bool("the card of %s" % row[0], _card(_item(row[0])).has(row[1]), true)
	_check_bool("the card of overflowing_toxins",
		_says("overflowing_toxins") == "+1 HP Regen for every 200 enemies poisoned for the first time, up to +4 HP Regen", true)

	# Prototype printed the same long line twice.
	var prototype := load("res://content/characters/prototype.tres") as CharacterData
	var grows := Array(_card(prototype)).filter(func(said: String) -> bool: return said.contains("at random"))
	_check_int("Prototype says it once", grows.size(), 1)
	_check_bool("that it gains two", grows[0].begins_with("Each wave survived: gain 2 at random: "), true)
	var holder := EntityModel.new(prototype)
	var sum := func() -> float:
		var total := 0.0
		for option: StatModifier in (prototype.innate_effects[0] as EffectRandomStatOnEvent).options:
			total += roundf(holder.stats.get_pool_breakdown(option.stat)[option.modifier_type] / option.value * 100.0) / 100.0
		return total
	var before: float = sum.call()
	var survived := WaveEvent.new()
	survived.ended = true
	holder.notify(Hooks.Hook.ON_WAVE_ENDED, survived)
	_check("and gains two", sum.call() - before, 2.0)

## A miss must not cross the arena and kill something nobody aimed at, while a
## ricochet is let off - and every gun a player can buy obeys it.
func _test_a_players_shot_ends_at_its_range() -> void:
	var shot := ProjectileData.new()
	_check_bool("a shot flies on by default", is_inf(shot.flight_limit(560.0)), true)
	shot.expires_at_range = true
	_check("one that ends at its range stops there", shot.flight_limit(560.0), 560.0)
	_check_bool("until it has bounced", is_inf(shot.flight_limit(560.0, true)), true)

	_check("a hit covers the whole step", shot.sweep_length(46.0, 200.0), 46.0)
	_check("but never the ground behind the gun", shot.sweep_length(46.0, 20.0), 20.0)

	var endless := 0
	var short := 0
	var slow := 0
	var silent := 0
	var shop := load("res://content/shop/default_shop.tres") as ShopData
	for entry in shop.weapon_pool:
		var weapon := entry as WeaponData
		if weapon == null or weapon.delivery != WeaponData.DeliveryKind.PROJECTILE:
			continue
		var reach := WeaponModel.new(weapon).stats.get_stat(StatTypes.Stat.RANGE)
		var shot_on_sale := weapon.projectile
		if shot_on_sale.lifetime <= 0.0 and is_inf(shot_on_sale.flight_limit(reach)):
			endless += 1
		if shot_on_sale.homing_turn <= 0.0 and shot_on_sale.lifetime * shot_on_sale.speed < reach:
			short += 1
		# A saw, a flame or a grenade is slow on purpose. A bullet is not.
		if shot_on_sale.resource_path != "res://content/projectiles/bullet.tres":
			continue
		# Crossing its range must take well under a second, or it is a ball again.
		if reach / shot_on_sale.speed > 0.45:
			slow += 1
		if weapon.kick <= 0.0:
			silent += 1
	_check_int("no gun on sale shoots across the arena", endless, 0)
	_check_int("every shot gets to the end of its range", short, 0)
	_check_int("a bullet gets there fast", slow, 0)
	_check_int("and every gun kicks", silent, 0)

func _test_a_gun_kicks_and_settles() -> void:
	var gun := WeaponData.new()
	_check("a weapon with no kick stays put", gun.kick_offset(0.0), 0.0)
	gun.kick = 12.0
	_check("the whole kick lands with the shot", gun.kick_offset(0.0), 12.0)
	_check("a quarter of it is left halfway", gun.kick_offset(WeaponData.KICK_TIME * 0.5), 3.0)
	_check("and the gun is back in the hand after it", gun.kick_offset(WeaponData.KICK_TIME), 0.0)
	_check("where it was before the first shot", gun.kick_offset(INF), 0.0)

func _test_prices_compound_with_the_waves() -> void:
	var shop := ShopData.new()
	var item := ItemData.new()
	item.base_price = 100
	shop.price_per_wave = 0.5
	_check_int("a price rises in a line", shop.price_for(item, 3), 200)
	shop.price_growth = 1.1
	_check_int("wave one is the authored price", shop.price_for(item, 1), 100)
	_check_int("and the growth compounds on top", shop.price_for(item, 3), 242)

## Every weapon, item and character on sale has something to say, and none of it
## is a raw key.
func _test_a_seat_says_only_what_a_chassis_trades() -> void:
	var sheet := load("res://content/stats/stat_sheet.tres") as StatSheet
	var roster := load("res://content/characters/default_characters.tres") as CharacterSet
	var baseline := roster.baseline_or_first()
	var plain := EntryLines.build_trades(baseline, baseline, sheet)
	_check_bool("the baseline trades nothing", plain[-1].parts[0].text.begins_with("No strengths"), true)

	var riveter := load("res://content/old/characters/riveter.tres") as CharacterData
	var said := ""
	for line in EntryLines.build_trades(riveter, baseline, sheet):
		for part in line.parts:
			said += part.text + " "
	_check_bool("a percent of nothing is still said", said.contains("%"), true)
	_check_bool("a stat it shares with everybody is not", said.contains(tr("STAT_WEAPON_SLOTS")), false)

## A seat never scrolls, so a chassis too long for one is cut off with no error.
func _test_every_chassis_fits_its_seat() -> void:
	var view := JoinView.new()
	view.size = Vector2(1920.0, 1080.0)
	view.stat_sheet = load("res://content/stats/stat_sheet.tres") as StatSheet
	view.roster = PlayerRoster.new()
	view.roster.catalogue = load("res://content/characters/default_characters.tres") as CharacterSet
	var area := JoinView.text_area(view.slot_rect(0))
	var cut_off := 0
	for character in view.roster.catalogue.characters:
		var lines := view.trade_lines(character)
		var text := view._fitting_size(lines, area.size.x, area.size.y, JoinView.SLOT_TEXT)
		if view._flow(Vector2.ZERO, lines, area.size.x, text, false) > area.size.y:
			print("  too long for a seat: %s" % character.display_key)
			cut_off += 1
	_check_int("no chassis is cut off", cut_off, 0)
	view.free()

func _test_every_authored_card_reads() -> void:
	var sheet := load("res://content/stats/stat_sheet.tres") as StatSheet
	var shop := load("res://content/shop/default_shop.tres") as ShopData
	var roster := load("res://content/characters/default_characters.tres") as CharacterSet
	var entries: Array = []
	entries.append_array(shop.weapon_pool)
	entries.append_array(shop.pool)
	entries.append_array(roster.characters)

	var silent := 0
	var raw := 0
	for entry: ShopEntryData in entries:
		var lines := EntryLines.build(entry, sheet)
		if lines.is_empty() and not entry is CharacterData:
			silent += 1
		for line in lines:
			var text := line.prose
			for part in line.parts:
				text += part.text
			if text.contains("STAT_") or text.contains("_DESC") or (text.is_empty()):
				raw += 1
	_check_bool("the whole catalogue was read", entries.size() > 200, true)
	_check_int("no card is empty", silent, 0)
	_check_int("and none shows a key", raw, 0)

	# The mortar's blast has no damage of its own, and its card promised 0.
	var mortar := load("res://content/weapons/slag_mortar_1.tres") as WeaponData
	var said := EntryLines.build(mortar, sheet)[-1].prose
	_check_bool("a blast of a weapon says how much of its damage", said.contains("60% of its damage"), true)
	# None of the holder's Ranged Damage reaches these two, whatever their own is called.
	for id: String in ["mortar_nest", "pulse_emitter"]:
		var cards := EntryLines.build(_family(id, 1), sheet)
		_check_bool("%s: its card names no stat it does not feel" % id,
			cards.any(func(line: EntryLines.Line) -> bool: return line.prose.contains("for 100% of its damage in a"))
				and not cards.any(func(line: EntryLines.Line) -> bool: return line.prose.contains(tr("STAT_RANGED_DAMAGE"))), true)

	var tuned := load("res://content/items/machined_sights.tres") as ItemData
	var spread := 0
	for line in EntryLines.build(tuned, sheet):
		if not line.parts.is_empty() and line.parts[0].text.begins_with("-") and line.parts[0].tone == EntryLines.Tone.GOOD:
			spread += 1
	_check_int("less spread is written green", spread, 1)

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
	_check_int("each gets its own share on the card", EntryLines.build(data, null)[0].parts.size() - 2, 30)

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

func _test_a_drawn_gun_points_its_barrel() -> void:
	for file in DirAccess.get_files_at("res://content/weapon_looks/"):
		var look := load("res://content/weapon_looks/" + file) as WeaponLook
		_check_bool("%s fires from in front of its fist" % file, look.barrel().x > 0.0, true)
		# The barrel runs above the fist, so a gun turned straight at its target
		# would send every shot past it.
		var worst := 0.0
		for step in 24:
			var towards := Vector2.from_angle(TAU * float(step) / 24.0 + 0.01) * 240.0
			var side := signf(towards.x)
			var angle := look.aim(towards, side)
			var breech := Vector2(0.0, look.barrel().y * side).rotated(angle)
			worst = maxf(worst, absf((towards - breech).cross(Vector2.from_angle(angle))))
		_check("%s puts its barrel on the target all the way round" % file, snappedf(worst, 0.001), 0.0)
		var close := look.aim(Vector2(1.0, 0.0), 1.0)
		_check_bool("%s does not spin at what stands on its grip" % file, absf(close) < 0.7, true)

func _test_everything_on_sale_is_drawn() -> void:
	var bare: Array[String] = []
	for weapon in (load("res://content/shop/default_shop.tres") as ShopData).weapon_pool:
		if weapon.look == null or weapon.look.picture == null:
			bare.append(weapon.display_key)
		if weapon.summon != null and weapon.summon.look == null:
			bare.append(weapon.display_key + " (its machine)")
	_check_bool("every weapon on sale has a drawing, missing: %s" % [bare], bare.is_empty(), true)

	# A blade ends where its blow does, and a circling one is as wide as it cuts.
	var axe := load("res://content/weapons/fire_axe_1.tres") as WeaponData
	var along := Vector2.from_angle(0.7)
	var hit := axe.melee_combo[0].hitbox_radius
	var fist := axe.look.blade_grip(Vector2(50.0, 20.0), along, hit)
	_check("the tip is at the edge of the hurt", (fist + along * axe.look.barrel().x).distance_to(Vector2(50.0, 20.0)), hit)
	# Nothing on sale circles, so any drawing stands in for one that does.
	_check("a circling blade is drawn as wide as it cuts", axe.look.barrel().x * axe.look.rim_scale(30.0), 30.0)

	var tier := load("res://content/weapons/long_rifle_1.tres") as WeaponData
	var top := load("res://content/weapons/long_rifle_4.tres") as WeaponData
	_check_bool("every tier wears the family's look", tier.look != null and tier.look == top.look, true)
	_check_bool("and the shop shows it", tier.icon == tier.look.picture, true)

func _test_a_rack_stands_beside_the_body() -> void:
	for total in range(1, 13):
		var spots: Array[Vector2] = []
		for index in total:
			spots.append(WeaponFormation.spot(index, total))
		var nearest := INF
		var clear := true
		for i in spots.size():
			clear = clear and absf(spots[i].x) >= 30.0 and absf(spots[i].y) <= WeaponFormation.TALLEST * 0.5 + 0.01
			for j in i:
				nearest = minf(nearest, spots[i].distance_to(spots[j]))
		_check_bool("%d weapons keep off the body, the head and the feet" % total, clear, true)
		_check_bool("%d weapons stand apart" % total, nearest > 14.0, true)
	_check_bool("one weapon stands on the right", WeaponFormation.spot(0, 1) == Vector2(40.0, 0.0), true)
	_check_bool("the second on the left", WeaponFormation.spot(1, 2) == Vector2(-40.0, 0.0), true)
	_check_bool(
		"a long stock pushes its gun outwards",
		WeaponFormation.spot(1, 2, 60.0).x < WeaponFormation.spot(1, 2).x, true
	)

## One round for every gun: it is the weapon that says how big and how long a
## tail, never the colour, and a thicker tail than a pistol's was turned down.
func _test_every_gun_shoots_one_round() -> void:
	var colours := {}
	var rounds := 0
	var sane := true
	var long_tails := {}
	var strings := 0
	var shop := load("res://content/shop/default_shop.tres") as ShopData
	for weapon in shop.weapon_pool:
		if weapon.projectile == null or weapon.projectile.shape != ProjectileData.Shape.TRACER:
			continue
		rounds += 1
		colours[weapon.projectile.tint.to_html()] = true
		sane = sane and weapon.shot_size >= 0.7 and weapon.shot_size <= 1.3 and weapon.shot_trail > 0.0
		var burst := weapon.firing as FiringBurst
		var pace := burst.shot_interval if burst != null else weapon.firing.base_interval
		if weapon.shot_trail > weapon.projectile.speed * pace * 0.7:
			strings += 1
		if weapon.shot_trail > 64.0:
			long_tails[weapon.display_key.get_slice("_I", 0)] = true
	_check_bool("most guns shoot it", rounds >= 160, true)
	_check_int("in one colour", colours.size(), 1)
	_check_bool("each with a size and a tail in bounds", sane, true)
	_check_int("none long enough to run into the next round", strings, 0)
	_check_int("and only two families have a long one", long_tails.size(), 2)
	_check_bool("the sniper", long_tails.has("WEAPON_LONG_RIFLE"), true)
	_check_bool("and the bazooka", long_tails.has("WEAPON_BUG_BAZOOKA"), true)
