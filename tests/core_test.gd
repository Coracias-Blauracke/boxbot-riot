extends SceneTree

## Tests for the core/ layer, run WITHOUT THE EDITOR AND WITHOUT THE GAME:
##   godot --headless --path . --script res://tests/core_test.gd
##
## This works because core/ depends on neither the SceneTree nor any autoload.
## That is the dividend of keeping logic on RefCounted instead of on nodes.

## Records how many times a hook fired, so tests can assert that events reach
## the right entity.
class SpyEffect extends DynamicEffect:
	var watched: Hooks.Hook = Hooks.Hook.ON_KILL
	var calls: int = 0

	## Weak on purpose. Holding the payload strongly closes the cycle
	## effect -> event -> entity -> dispatcher -> effect, which RefCounted
	## cannot collect. Measured: 33 leaked objects from this alone.
	var last_target: WeakRef = null
	var last_applier: WeakRef = null

	func get_hooks() -> Array:
		return [watched]

	func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
		calls += 1
		if event is StatusEvent:
			last_target = weakref((event as StatusEvent).target)
			last_applier = weakref((event as StatusEvent).applier)

## Halves every price. Exists to prove CALCULATE_PRICE is actually consulted
## rather than the shop quietly using its own arithmetic.
class DiscountEffect extends DynamicEffect:
	func get_hooks() -> Array:
		return [Hooks.Hook.CALCULATE_PRICE]

	func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
		var price := event as PriceEvent
		if price != null:
			price.price = price.price / 2

## Switches the buyer onto paying with MAX_HP at one point per two currency.
##
## The EXCHANGE RATE lives here, in the effect, and not in ShopManager - which
## is the whole design. A character who pays in blood and one who pays in max HP
## want completely different numbers, and only the effect knows which it is.
class BloodPriceEffect extends DynamicEffect:
	func get_hooks() -> Array:
		return [Hooks.Hook.CALCULATE_PRICE]

	func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
		var price := event as PriceEvent
		if price == null:
			return
		price.uses_stat_payment = true
		price.pay_with_stat = StatTypes.Stat.MAX_HP
		price.price = maxi(1, price.price / 2)

var _passed: int = 0
var _failed: int = 0

func _initialize() -> void:
	print("=== CORE LAYER TESTS ===\n")

	_test_stats_formula()
	_test_mult_pool()
	_test_modifier_handles()
	_test_modifier_sources()
	_test_stat_floors()
	_test_max_hp_tracking()
	_test_counters()
	_test_currency()
	_test_notification_effect()
	_test_pipeline_effect()
	_test_counter_effect()
	_test_items_lifecycle()
	_test_item_tiers()
	_test_authored_tres()
	_test_status_modifier()
	_test_status_stacking()
	_test_status_refresh_modes()
	_test_status_damage_over_time()
	_test_status_events_reach_both_sides()
	_test_damage_pipeline_and_death()
	_test_landed_damage_is_announced()
	_test_a_corpse_takes_no_further_damage()
	_test_healing_cannot_raise_a_corpse()
	_test_revive_restores_a_fraction_of_max_hp()
	_test_shop_rolls_respect_tier_weights()
	_test_a_limited_item_leaves_the_shop()
	_test_shops_are_independent_per_player()
	_test_price_goes_through_the_pipeline()
	_test_buying_costs_currency_and_grants_the_item()
	_test_selling_refunds_without_crediting_earnings()
	_test_reroll_costs_more_every_time()
	_test_a_shop_bought_empty_rerolls_for_free()
	_test_stat_payment_spends_the_stat_not_the_currency()
	_test_shop_slot_count_comes_from_the_stat()
	_test_modifier_text_reads_as_a_change_not_a_value()
	_test_buying_an_authored_item_actually_changes_the_stat()
	_test_status_chance_scales_off_the_applier()
	_test_status_damage_is_snapshotted_not_read_live()
	_test_status_rate_makes_it_tick_faster()
	_test_status_max_stacks_scales_and_caps()
	_test_the_stronger_of_two_players_owns_a_status()
	_test_status_duration_scales()
	_test_status_tick_count_falls_out_of_duration()
	_test_status_damage_is_tallied_per_status()
	_test_a_status_on_a_player_behaves_the_same()
	_test_census_counts_by_status()
	_test_census_prunes_what_has_been_freed()
	_test_census_caches_within_a_generation()
	_test_census_finds_what_is_nearby()
	_test_stat_per_world_count_tracks_a_live_number()
	_test_a_run_picks_one_of_its_floors()
	_test_a_wall_closes_the_arena()
	_test_no_corner_is_out_of_reach()
	_test_burn_spreads_off_a_corpse()
	_test_authored_statuses_load_and_differ()
	_test_outgoing_damage_sees_the_target()
	_test_hits_can_apply_a_status_but_ticks_cannot()
	_test_damage_bonus_against_a_status()
	_test_a_status_that_rests()
	_test_copies_of_a_chance()
	_test_healing_off_a_statused_target()
	_test_doubling_stacks_only_on_the_applier_side()
	_test_apply_tally_counts_fresh_targets_only()
	_test_every_authored_item_loads()
	_test_slow_power_scales_a_debuff_and_a_buff_alike()
	_test_the_authored_character_bleeds_on_every_hit()
	_test_weapon_slots_cap_what_is_carried()
	_test_buying_a_weapon_takes_a_slot_and_selling_frees_it()
	_test_a_full_rack_refuses_the_purchase_and_keeps_the_money()
	_test_a_weapon_family_already_carried_is_offered_more_often()
	_test_items_of_the_class_held_are_offered_more_often()
	_test_the_settled_items_carry_their_class()
	_test_the_offer_mix_comes_from_the_chance_not_the_pool_sizes()
	_test_every_purchasable_describes_itself_the_same_way()
	_test_weapon_and_item_purchases_are_tallied_apart()
	_test_the_authored_items_that_were_decorative_now_work()
	_test_weapon_classes_grant_bonuses_by_count()
	_test_a_weapon_counts_toward_every_tag_it_names()
	_test_selling_takes_the_class_bonus_back()
	_test_a_threshold_can_grant_a_behaviour_and_take_it_back()
	_test_armor_halves_at_fifteen_and_never_reaches_all()
	_test_a_blow_lands_in_whole_points_rounded_down()
	_test_a_players_armor_leaves_a_chance()
	_test_health_is_whole()
	_test_armor_is_taken_before_the_rounding()
	_test_dodge_is_capped_and_only_answers_hits()
	_test_armor_takes_a_share_of_what_is_left()
	_test_the_riot_shield_finally_does_something()
	_test_lifesteal_is_a_chance_of_one_point()
	_test_regeneration_pays_whole_points()
	_test_the_bloodstone_finally_does_something()
	_test_merging_two_copies_frees_a_slot()
	_test_a_full_rack_takes_a_purchase_only_when_it_merges()
	_test_a_device_joins_once_and_the_keyboard_is_a_device()
	_test_leaving_closes_the_gap_rather_than_leaving_a_hole()
	_test_currency_gain_scales_earnings_and_never_spending()
	_test_a_price_effect_discounts_by_kind_and_switches_the_payment()
	_test_the_blood_bank_pays_for_everything_in_blood()
	_test_the_model_applies_exactly_the_slot_modifiers_the_data_names()
	_test_a_default_pick_prefers_a_chassis_nobody_is_on()
	_test_leaving_takes_that_player_s_character_with_it()
	_test_selecting_wraps_and_two_players_may_share_a_chassis()
	_test_no_catalogue_means_the_run_keeps_its_own_character()
	_test_confirming_freezes_a_cursor_and_backing_out_thaws_it()
	_test_the_run_waits_for_every_joined_player_to_confirm()
	_test_a_grid_step_is_a_delta_the_view_chooses()
	_test_a_cursor_wraps_inside_its_row_and_its_column()
	_test_a_crowd_is_parted_as_if_everybody_were_asked()
	_test_a_ragged_last_row_wraps_among_what_is_there()
	_test_the_rack_scrolls_only_when_the_cursor_would_leave_it()
	_test_an_armed_enemy_gets_a_rack_to_put_it_in()
	_test_neutral_is_nobody_s_ally_and_nobody_s_enemy()
	_test_a_blast_reaches_the_other_side_and_spares_its_own()
	_test_blast_damage_tapers_towards_the_rim()
	_test_a_capped_blast_takes_the_nearest()
	_test_area_size_scales_the_radius()
	_test_a_blast_rolls_one_crit_for_everything_it_catches()
	_test_an_explosion_inherits_the_crit_of_the_shot_that_set_it_off()
	_test_a_blast_announces_itself_to_whoever_is_listening()
	_test_a_blast_with_nowhere_to_look_hurts_nobody()
	_test_a_blast_goes_through_the_targets_own_defences()
	_test_elemental_damage_finally_feeds_something()
	_test_a_bug_that_bursts_hurts_the_players_and_not_the_swarm()
	_test_burstback_death_blast()
	_test_a_fused_blast_waits_and_goes_off_once()
	_test_a_stroked_blast_cuts_along_its_aim()
	_test_the_stilt_marks_lay_four_waves_at_random_turns()
	_test_a_tapered_stroke_ends_in_a_point()
	_test_the_cast_squash_crouches_then_stretches()
	_test_a_killed_creature_tips_over_and_shrinks()
	_test_the_scythe_marks_alternate_two_fused_cuts()
	_test_an_exploding_kill_goes_off_where_the_victim_was()
	_test_a_second_copy_of_an_exploding_item_hits_harder()
	_test_a_chain_does_not_spend_its_targets_on_corpses()
	_test_the_authored_mortar_explodes_where_it_lands()
	_test_a_dying_thing_can_ask_for_more_of_them()
	_test_a_timer_asks_once_per_interval_and_keeps_the_remainder()
	_test_two_holders_of_one_spawn_effect_keep_separate_clocks()
	_test_a_request_places_itself_around_whoever_asked()
	_test_standing_feet_are_planted()
	_test_a_foot_in_the_air_moves_forward()
	_test_the_two_feet_take_turns()
	_test_steps_follow_distance_not_time()
	_test_a_drawn_part_keeps_its_texture_shape()
	_test_robot_base_layers()
	_test_characters_with_a_look_of_their_own()
	_test_the_top_counts_what_is_worn()
	_test_a_worn_thing_can_move()
	_test_what_is_on_a_limb_does_not_raise_the_top()
	_test_bought_items_show_on_the_robot()
	_test_the_items_of_finished_builds_have_a_look()
	_test_the_body_squashes_after_each_footfall()
	_test_the_authored_robot_is_drawable()
	_test_a_flipbook_steps_through_its_frames_by_distance()
	_test_a_flipbook_frame_is_one_cell_of_the_sheet()
	_test_the_authored_scuttleback_is_drawable()
	_test_every_authored_enemy_has_its_written_numbers()
	_test_a_clutch_hatches_at_its_own_moments()
	_test_armaments_that_take_turns_pick_at_random()
	_test_the_spinecaster_is_what_was_decided()
	_test_the_burstback_plays_its_death_clips()
	_test_the_horn_orb_hits_through_the_shared_damage_system()
	_test_a_shooter_walks_in_holds_and_flees()
	_test_a_shooter_chooses_its_circle_on_every_arrival()
	_test_the_authored_lyrehorn_holds_within_reach()
	_test_the_lyrehorn_is_a_layered_body()
	_test_a_larva_hatches_on_its_clock()
	_test_leaving_is_not_dying()
	_test_a_charger_stops_then_dashes_then_chases()
	_test_a_charger_recovers_by_chasing()
	_test_chargers_keep_their_own_phase()
	_test_a_wanderer_crosses_the_arena_ignoring_the_player()
	_test_a_skittish_creature_strolls_rests_and_flees()
	_test_a_meanderer_edges_closer_off_the_line()
	_test_an_interceptor_heads_the_player_off()
	_test_the_stiltfang_walks_into_the_player()
	_test_wanderers_fly_their_own_legs()
	_test_a_charged_shot_grows_then_holds()
	_test_an_armament_point_mirrors_with_the_creature()

	print("\n=== RESULT: %d passed, %d failed ===" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)

# --- stats -----------------------------------------------------------------

func _test_stats_formula() -> void:
	var stats := StatsManager.new()
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.BASE, 10.0)
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.FLAT, 5.0)
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.PERCENT, 0.5)
	# (10 + 5) * 1.5
	_check("formula (base+flat)*(1+pct)", stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 22.5)

	# Single additive percent pool: +50% and +50% gives x2, not x2.25
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.PERCENT, 0.5)
	_check("percentages are additive", stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 30.0)

func _test_mult_pool() -> void:
	var stats := StatsManager.new()
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.BASE, 100.0)
	_check("empty MULT pool is neutral", stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 100.0)

	var first := stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.MULT, 1.5)
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.MULT, 1.5)
	# Multiplicative, unlike PERCENT: 1.5 * 1.5 = 2.25
	_check("MULT composes multiplicatively", stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 225.0)

	stats.remove_modifier(first)
	_check("MULT removal is exact", stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 150.0)

	# PERCENT and MULT coexist: (100) * (1 + 0.5) * 1.5
	stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.PERCENT, 0.5)
	_check("PERCENT and MULT combine", stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 225.0)

func _test_modifier_handles() -> void:
	var stats := StatsManager.new()
	var first := stats.add_modifier(StatTypes.Stat.ARMOR, StatTypes.Modifier.FLAT, 10.0)
	stats.add_modifier(StatTypes.Stat.ARMOR, StatTypes.Modifier.FLAT, 25.0)
	_check("two modifiers stack", stats.get_stat(StatTypes.Stat.ARMOR), 35.0)

	stats.remove_modifier(first)
	_check("handle removes exactly its own", stats.get_stat(StatTypes.Stat.ARMOR), 25.0)

	stats.remove_modifier(first)  # removing twice must be harmless
	_check("double removal is safe", stats.get_stat(StatTypes.Stat.ARMOR), 25.0)

func _test_modifier_sources() -> void:
	var stats := StatsManager.new()
	var slow_a := StringName("slow_a")
	var slow_b := StringName("slow_b")

	stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0)
	stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.PERCENT, -0.3, slow_a)
	stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.PERCENT, -0.2, slow_b)
	_check("two overlapping slows", stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 50.0)

	stats.remove_all_from_source(slow_a)
	_check("only one slow expires", stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 80.0)

	stats.remove_all_from_source(slow_b)
	_check("base restored after both expire", stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 100.0)

func _test_stat_floors() -> void:
	var stats := StatsManager.new()
	stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0)
	stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.PERCENT, -2.0)
	_check("speed never goes negative", stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 0.0)

# --- model -----------------------------------------------------------------

func _test_max_hp_tracking() -> void:
	var entity := EntityModel.new()
	entity.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 100.0, StringName("base"))
	entity.current_hp = entity.get_max_hp()
	_check("starts at full HP", entity.current_hp, 100.0)

	entity.set_hp(60.0)
	_check("takes damage", entity.current_hp, 60.0)

	var item_source := StringName("hp_item")
	entity.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.FLAT, 50.0, item_source)
	_check("max HP increase tops up current", entity.current_hp, 110.0)
	_check("new max HP", entity.get_max_hp(), 150.0)

	entity.stats.remove_all_from_source(item_source)
	_check("max HP decrease clamps current", entity.current_hp, 100.0)

func _test_counters() -> void:
	var counters := CounterManager.new()
	counters.add(CounterTypes.Counter.BULLETS_FIRED, 999)
	_check_int("counter increments", counters.get_value(CounterTypes.Counter.BULLETS_FIRED), 999)
	_check_int("no threshold before 1000", counters.crossings(CounterTypes.Counter.BULLETS_FIRED, 1000, 999), 0)

	counters.add(CounterTypes.Counter.BULLETS_FIRED, 1)
	_check_int("threshold 1000 crossed", counters.crossings(CounterTypes.Counter.BULLETS_FIRED, 1000, 1), 1)

	counters.add(CounterTypes.Counter.BULLETS_FIRED, 2500)
	_check_int("one event crosses several thresholds", counters.crossings(CounterTypes.Counter.BULLETS_FIRED, 1000, 2500), 2)

	counters.add(CounterTypes.Counter.STEPS_TAKEN, 42)
	counters.reset_scope(CounterTypes.Scope.WAVE)
	_check_int("WAVE scope is cleared", counters.get_value(CounterTypes.Counter.STEPS_TAKEN), 0)
	_check_int("RUN scope is untouched", counters.get_value(CounterTypes.Counter.BULLETS_FIRED), 3500)

func _test_currency() -> void:
	var entity := EntityModel.new()
	entity.add_currency(100)
	entity.add_currency(-30)
	_check_int("currency balance goes down when spent", entity.get_currency(), 70)
	# The lifetime tally must ignore spending, otherwise "every 500 currency earned"
	# would be gameable by hoarding.
	_check_int("lifetime earned ignores spending", entity.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED), 100)
	_check_bool("can_afford", entity.can_afford(70) and not entity.can_afford(71), true)

# --- effects ---------------------------------------------------------------

func _test_notification_effect() -> void:
	var entity := EntityModel.new()
	var effect := EffectCurrencyOnWaveEnd.new()
	effect.currency_per_stack = 50
	entity.effects.register(EffectInstance.new(effect, StringName("test"), 2))

	entity.notify(Hooks.Hook.ON_WAVE_ENDED, WaveEvent.new())
	_check_int("notification: currency scales with stacks", entity.get_currency(), 100)

	entity.notify(Hooks.Hook.ON_CRIT, EventPayload.new())
	_check_int("unrelated hook does not fire the effect", entity.get_currency(), 100)

func _test_pipeline_effect() -> void:
	var entity := EntityModel.new()
	entity.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 200.0)

	var armor := EffectArmorFromMaxHp.new()
	armor.max_hp_ratio = 0.1
	entity.effects.register(EffectInstance.new(armor, StringName("test")))

	var damage := DamageEvent.new()
	damage.amount = 50.0
	entity.pipeline(Hooks.Hook.TAKE_DAMAGE, damage)

	_check("pipeline absorbs damage", damage.absorbed, 20.0)
	_check("final damage", damage.final_amount(), 30.0)

	var small := DamageEvent.new()
	small.amount = 5.0
	entity.pipeline(Hooks.Hook.TAKE_DAMAGE, small)
	_check("absorption never exceeds damage", small.final_amount(), 0.0)

func _test_counter_effect() -> void:
	var entity := EntityModel.new()
	var effect := EffectStatPerCounter.new()
	effect.counter = CounterTypes.Counter.BULLETS_FIRED
	effect.step = 1000
	effect.stat = StatTypes.Stat.RANGED_DAMAGE
	effect.modifier_type = StatTypes.Modifier.PERCENT
	effect.value_per_step = 0.01

	entity.effects.register(EffectInstance.new(effect, StringName("test")))
	entity.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 100.0)

	entity.counters.add(CounterTypes.Counter.BULLETS_FIRED, 2500)
	entity.notify(Hooks.Hook.ON_WEAPON_FIRED, EventPayload.new())
	_check("counter effect applies thresholds", entity.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 102.0)

	entity.notify(Hooks.Hook.ON_WEAPON_FIRED, EventPayload.new())
	_check("counter effect is idempotent", entity.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 102.0)

	var other := EntityModel.new()
	other.effects.register(EffectInstance.new(effect, StringName("test")))
	other.stats.add_modifier(StatTypes.Stat.RANGED_DAMAGE, StatTypes.Modifier.BASE, 100.0)
	other.notify(Hooks.Hook.ON_WEAPON_FIRED, EventPayload.new())
	_check("state does not leak between holders", other.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 100.0)

# --- items -----------------------------------------------------------------

func _make_item(tier: int, speed_flat: float, currency: int) -> ItemData:
	var item := ItemData.new()
	item.display_key = "TEST_ITEM"
	item.tier = tier

	var modifier := StatModifier.new()
	modifier.stat = StatTypes.Stat.MOVEMENT_SPEED
	modifier.modifier_type = StatTypes.Modifier.FLAT
	modifier.value = speed_flat
	item.static_stats = [modifier]

	if currency > 0:
		var effect := EffectCurrencyOnWaveEnd.new()
		effect.currency_per_stack = currency
		item.dynamic_effects = [effect]

	return item

func _test_items_lifecycle() -> void:
	var entity := EntityModel.new()
	var item := _make_item(1, 100.0, 10)

	entity.add_item(item, 3)
	_check("3 copies apply their modifiers", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 300.0)
	_check_int("inventory quantity", entity.items.get_quantity(item), 3)

	entity.notify(Hooks.Hook.ON_WAVE_ENDED, WaveEvent.new())
	_check_int("effect scales with owned count", entity.get_currency(), 30)

	entity.remove_item(item, 1)
	_check("selling one copy", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 200.0)

	entity.counters.set_value(CounterTypes.Counter.CURRENCY, 0)
	entity.notify(Hooks.Hook.ON_WAVE_ENDED, WaveEvent.new())
	_check_int("effect recomputes after a sale", entity.get_currency(), 20)

	entity.remove_item(item, 5)  # more than owned
	_check("selling the rest clears modifiers", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 0.0)
	_check_int("empty inventory", entity.items.get_quantity(item), 0)

	entity.counters.set_value(CounterTypes.Counter.CURRENCY, 0)
	entity.notify(Hooks.Hook.ON_WAVE_ENDED, WaveEvent.new())
	_check_int("effect removed along with the item", entity.get_currency(), 0)

func _test_item_tiers() -> void:
	var entity := EntityModel.new()
	entity.add_item(_make_item(4, 1.0, 0), 2)
	entity.add_item(_make_item(4, 1.0, 0), 1)
	entity.add_item(_make_item(1, 1.0, 0), 5)
	_check_int("counting by tier", entity.items.count_by_tier(4), 3)

## Goes through a REAL file on disk rather than an object built in code -
## exercises the whole path: .tres -> ItemData -> StatsManager + EffectDispatcher.
func _test_authored_tres() -> void:
	var item: ItemData = load("res://content/old/items/turbo_springs.tres")
	if item == null:
		_failed += 1
		printerr("  FAIL  could not load turbo_springs.tres")
		return

	var entity := EntityModel.new()
	entity.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0, &"legs")
	entity.add_item(item, 2)

	# Two copies of +6%.
	_check("tres: stats loaded from file", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 112.0)

	entity.notify(Hooks.Hook.ON_WAVE_ENDED, WaveEvent.new())
	_check_int("tres: dynamic effect from file", entity.get_currency(), 8)

	entity.remove_item(item, 2)
	_check("tres: full teardown", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 100.0)

# --- statuses --------------------------------------------------------------

func _make_slow(id: StringName, value: float, duration: float) -> StatusStatModifier:
	var slow := StatusStatModifier.new()
	slow.status_id = id
	slow.stat = StatTypes.Stat.MOVEMENT_SPEED
	slow.modifier_type = StatTypes.Modifier.PERCENT
	slow.value_per_stack = value
	slow.base_duration = duration
	return slow

func _test_status_modifier() -> void:
	var entity := EntityModel.new()
	entity.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0)

	entity.apply_status(_make_slow(&"slow_web", -0.3, 2.0))
	entity.apply_status(_make_slow(&"slow_frost", -0.2, 5.0))
	_check("two independent slows apply", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 50.0)
	_check_bool("status is queryable", entity.statuses.has(&"slow_web"), true)

	# The shorter one expires first - and must remove ONLY its own contribution.
	entity.tick_statuses(2.5)
	_check("expiry is surgical", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 80.0)
	_check_bool("expired status is gone", entity.statuses.has(&"slow_web"), false)
	_check_bool("the other status survives", entity.statuses.has(&"slow_frost"), true)

	entity.tick_statuses(5.0)
	_check("base restored after all expire", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 100.0)

func _test_status_stacking() -> void:
	var entity := EntityModel.new()
	entity.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0)

	var slow := _make_slow(&"slow", -0.1, 5.0)
	slow.max_stacks = 3

	entity.apply_status(slow)
	entity.apply_status(slow)
	_check_int("stacks accumulate", entity.statuses.get_stacks(&"slow"), 2)
	_check("modifier scales with stacks", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 80.0)

	entity.apply_status(slow, null, 5)
	_check_int("stacks are capped", entity.statuses.get_stacks(&"slow"), 3)
	_check("capped stacks cap the modifier", entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 70.0)

func _test_status_refresh_modes() -> void:
	var entity := EntityModel.new()

	var refresh := _make_slow(&"r", -0.1, 4.0)
	refresh.refresh_mode = StatusEffect.RefreshMode.REFRESH
	entity.apply_status(refresh)
	entity.tick_statuses(3.0)
	entity.apply_status(refresh)
	_check("REFRESH resets the timer", entity.statuses.get_active(&"r").remaining, 4.0)

	var extend := _make_slow(&"e", -0.1, 4.0)
	extend.refresh_mode = StatusEffect.RefreshMode.EXTEND
	entity.apply_status(extend)
	entity.tick_statuses(3.0)
	entity.apply_status(extend)
	_check("EXTEND adds to remaining", entity.statuses.get_active(&"e").remaining, 5.0)

func _test_status_damage_over_time() -> void:
	var target := EntityModel.new()
	target.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 100.0)
	target.set_hp(100.0)

	var applier := EntityModel.new()
	applier.stats.add_modifier(StatTypes.Stat.POISON_DAMAGE, StatTypes.Modifier.BASE, 3.0)

	var poison := StatusDamageOverTime.new()
	poison.status_id = &"poison"
	poison.damage_per_stack = 2.0
	# Which stat scales it is now named through `scaling`, so bleed and burn
	# differ by authoring rather than by a field on the class.
	poison.scaling = [_make_scaling(StatusScaling.Axis.DAMAGE, StatTypes.Stat.POISON_DAMAGE)]
	poison.base_duration = 3.0
	poison.tick_interval = 1.0
	# A ticking status lives by its COUNT now, not by base_duration.
	poison.tick_count = 3

	target.apply_status(poison, applier)

	# damage_per_stack 2 + applier POISON_DAMAGE 3 = 5 per tick, 3 ticks
	target.tick_statuses(3.0)
	_check("DoT ticks scale off the applier", target.current_hp, 85.0)
	_check_bool("DoT expires with its duration", target.statuses.has(&"poison"), false)

	# The snapshot must survive the applier's death, not crash on it
	var orphan := EntityModel.new()
	orphan.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 100.0)
	orphan.set_hp(100.0)
	orphan.apply_status(poison, null)
	orphan.tick_statuses(1.0)
	_check("DoT works without a living applier", orphan.current_hp, 98.0)

func _test_status_events_reach_both_sides() -> void:
	var target := EntityModel.new()
	var applier := EntityModel.new()

	var on_target := SpyEffect.new()
	on_target.watched = Hooks.Hook.ON_STATUS_RECEIVED
	target.effects.register(EffectInstance.new(on_target, StringName("spy")))

	var on_applier := SpyEffect.new()
	on_applier.watched = Hooks.Hook.ON_STATUS_APPLIED
	applier.effects.register(EffectInstance.new(on_applier, StringName("spy")))

	target.apply_status(_make_slow(&"slow", -0.1, 1.0), applier)

	_check_int("target is notified it received a status", on_target.calls, 1)
	_check_int("applier is notified it applied a status", on_applier.calls, 1)
	_check_bool(
		"the event carries both sides",
		on_applier.last_target.get_ref() == target and on_applier.last_applier.get_ref() == applier,
		true
	)

func _test_damage_pipeline_and_death() -> void:
	var target := EntityModel.new()
	target.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 30.0)
	target.set_hp(30.0)

	var killer := EntityModel.new()
	var on_kill := SpyEffect.new()
	on_kill.watched = Hooks.Hook.ON_KILL
	killer.effects.register(EffectInstance.new(on_kill, StringName("spy")))

	var blow := DamageEvent.new()
	blow.amount = 50.0
	blow.source = killer
	var dealt := target.apply_damage(blow)

	_check("damage is applied", dealt, 50.0)
	_check_bool("target died", target.is_alive, false)
	_check_int("killer is notified of the kill", on_kill.calls, 1)
	_check_int("kill counter", killer.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED), 1)

# --- death, corpses and revival --------------------------------------------
#
# REGRESSIONS. All three only became reachable once a downed player stopped
# being freed on death: before that, everything that died left the tree in the
# same frame and nothing could ever address it again.

## A bare EntityModel sits at zero HP and can never die - set_hp() clamps to
## zero, sees no change and returns before it can flip is_alive. Every death
## test has to give it a body first.
func _living(maximum: float = 100.0) -> EntityModel:
	var entity := EntityModel.new()
	entity.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, maximum, &"test_body")
	return entity

func _hit(victim: EntityModel, amount: float, attacker: EntityModel = null) -> float:
	var event := DamageEvent.new()
	event.source = attacker
	event.amount = amount
	return victim.apply_damage(event)

## What the numbers over a creature are drawn from: the damage that came off it,
## not the damage that was sent, and nothing at all for a corpse.
func _test_landed_damage_is_announced() -> void:
	var victim := _living()
	victim.world_position = Vector2(30.0, 40.0)
	victim.stats.add_modifier(StatTypes.Stat.ARMOR, StatTypes.Modifier.FLAT, StatTypes.ARMOR_HALF_POINT)
	var landed: Array = []
	victim.damage_landed.connect(
		func(at: Vector2, amount: float, type: StatTypes.DamageType, crit: bool) -> void:
			landed.append([at, amount, type, crit]))
	var event := DamageEvent.new()
	event.amount = 9.0
	event.damage_type = StatTypes.DamageType.RANGED
	event.is_crit = true
	victim.apply_damage(event)
	_check_bool("a hit says where, how much was left of it, what and whether it crit",
		landed == [[Vector2(30.0, 40.0), 4.0, StatTypes.DamageType.RANGED, true]], true)
	_hit(victim, 100000.0)
	_hit(victim, 5.0)
	_check_int("the killing blow counts and a corpse says nothing", landed.size(), 2)

func _test_a_corpse_takes_no_further_damage() -> void:
	var killer := _living()
	var victim := _living()

	_hit(victim, 500.0, killer)
	_check_bool("victim died", victim.is_alive, false)
	_check_int("one kill credited", killer.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED), 1)

	# The kill credit below apply_damage() only ever checked `not is_alive`, so
	# every later hit on the same corpse awarded another kill. A poison ticking
	# on a downed player would have farmed it for the rest of the run.
	var on_kill := SpyEffect.new()
	on_kill.watched = Hooks.Hook.ON_KILL
	killer.effects.register(EffectInstance.new(on_kill, &"kill_watcher"))

	var banked := victim.counters.get_value(CounterTypes.Counter.DAMAGE_TAKEN)

	_check("hitting a corpse lands nothing", _hit(victim, 500.0, killer), 0.0)
	_check_int("no second kill credited", killer.counters.get_value(CounterTypes.Counter.ENEMIES_KILLED), 1)
	_check_int("ON_KILL does not fire again", on_kill.calls, 0)
	_check_int(
		"the corpse banks no further damage taken",
		victim.counters.get_value(CounterTypes.Counter.DAMAGE_TAKEN), banked
	)

func _test_healing_cannot_raise_a_corpse() -> void:
	var victim := _living()
	_hit(victim, 500.0)

	# set_hp() would happily push current_hp back above zero while is_alive
	# stayed false, leaving something neither dead nor playable. Lifesteal and
	# regeneration both route through heal(), so this was one tick away.
	_check("healing a corpse heals nothing", victim.heal(50.0), 0.0)
	_check("the corpse stays at zero", victim.current_hp, 0.0)
	_check_bool("and stays dead", victim.is_alive, false)

func _test_revive_restores_a_fraction_of_max_hp() -> void:
	var player := _living(200.0)
	_hit(player, 500.0)
	_check_bool("player is down", player.is_alive, false)

	# A one-element array, not an int: a lambda captures outer locals by VALUE,
	# so an int incremented inside one is silently lost. The array is a
	# reference, so mutating its contents survives.
	var revived: Array[int] = [0]
	player.revived.connect(func() -> void: revived[0] += 1)

	_check("revive returns the health it granted", player.revive(0.25), 50.0)
	_check_bool("player is up", player.is_alive, true)
	_check_int("the revived signal fired once", revived[0], 1)

	# Reviving something already standing must be a no-op, or a second call
	# would top a wounded player back up for free.
	_check("reviving the living grants nothing", player.revive(1.0), 0.0)
	_check("and leaves their health alone", player.current_hp, 50.0)
	_check_int("no second signal", revived[0], 1)

# --- shop ------------------------------------------------------------------

func _make_priced_item(key: String, tier: int, price: int) -> ItemData:
	var item := ItemData.new()
	item.display_key = key
	item.tier = tier
	item.base_price = price
	return item

## Tier 3 is deliberately unreachable and tier 4 only opens up later, so the
## weighting can be asserted rather than eyeballed.
func _make_shop_data() -> ShopData:
	var data := ShopData.new()
	data.pool = [
		_make_priced_item("T1_A", 1, 10),
		_make_priced_item("T1_B", 1, 10),
		_make_priced_item("T2_A", 2, 20),
		_make_priced_item("T4_A", 4, 60),
	]
	data.offer_count = 4
	data.price_per_wave = 0.0
	data.reroll_base_cost = 5
	data.reroll_cost_growth = 2.0
	data.sell_ratio = 0.5
	data.base_tier_weights = PackedFloat32Array([100.0, 20.0, 0.0, 0.0])
	data.tier_weight_per_wave = PackedFloat32Array([0.0, 0.0, 0.0, 10.0])
	return data

func _make_buyer(currency: int = 500) -> EntityModel:
	var buyer := _living(200.0)
	buyer.add_currency(currency)
	return buyer

func _make_shop(index: int = 0) -> ShopManager:
	var shop := ShopManager.new()
	shop.data = _make_shop_data()
	shop.player_index = index
	return shop

func _tiers_offered(shop: ShopManager) -> Array:
	var tiers: Array = []
	for offer in shop.offers:
		tiers.append(offer.entry.tier)
	return tiers

## An item with a limit is refused past it and no longer offered to that player,
## comes back once a copy is sold, and is still on sale for everybody else.
func _test_a_limited_item_leaves_the_shop() -> void:
	var shop := _make_shop()
	var limited: ItemData = shop.data.pool[0]
	limited.max_copies = 2
	var buyer := _make_buyer()
	var rng := RunRandom.new(97)
	var seen := func(who: EntityModel) -> bool:
		for attempt in 30:
			shop.open(who, 1, rng)
			for offer in shop.offers:
				if offer.entry == limited:
					return true
		return false

	buyer.add_item(limited)
	_check_bool("below its limit it is still offered", seen.call(buyer), true)
	buyer.add_item(limited)
	_check_bool("at its limit it is not", seen.call(buyer), false)
	_check_int("the shop is full without it", shop.offers.size(), 4)
	_check_bool("another player still finds it", seen.call(_make_buyer()), true)

	# On sale since before the limit was reached: refused, and nothing is paid.
	for index in shop.offers.size():
		if shop.offers[index].entry == limited:
			var money := buyer.get_currency()
			_check_bool("a copy past the limit is refused", shop.buy(buyer, index), false)
			_check_int("and costs nothing", buyer.get_currency(), money)
			break

	buyer.remove_item(limited)
	_check_bool("selling one brings it back", seen.call(buyer), true)
	limited.max_copies = 0
	buyer.add_item(limited, 20)
	_check_bool("no limit, no end", seen.call(buyer), true)

func _test_shop_rolls_respect_tier_weights() -> void:
	var shop := _make_shop()
	var buyer := _make_buyer()
	var rng := RunRandom.new(2468)

	var early_tiers: Array = []
	for attempt in 40:
		shop.open(buyer, 1, rng)
		early_tiers.append_array(_tiers_offered(shop))

	_check_int("the shop fills every slot", shop.offers.size(), 4)
	_check_bool("tier 4 is absent while its weight is 0", early_tiers.has(4), false)
	_check_bool("tier 3 has no items so it never appears", early_tiers.has(3), false)
	_check_bool("tier 1 dominates early", early_tiers.count(1) > early_tiers.count(2), true)

	# Its weight climbs 10 per wave, so by wave 20 it should be the common one.
	var late_tiers: Array = []
	for attempt in 40:
		shop.open(buyer, 20, rng)
		late_tiers.append_array(_tiers_offered(shop))

	_check_bool("tier 4 shows up once its weight has grown", late_tiers.has(4), true)

	# REGRESSION. Avoiding duplicates used to fall through to a zero-weight tier
	# once every other item had been drawn: the pool holds four items and the
	# shop wants four slots, so the tier 4 item was the only distinct one left
	# and went in on wave 1. Zero weight means "not yet", not "last resort".
	shop.data.allow_duplicate_offers = false
	var forced: Array = []
	for attempt in 30:
		shop.open(buyer, 1, rng)
		forced.append_array(_tiers_offered(shop))
	_check_bool("a zero-weight tier never fills a leftover slot", forced.has(4), false)
	_check_bool("repeats are preferred to breaking the curve", forced.size() > 30, true)

func _test_shops_are_independent_per_player() -> void:
	# Two shops, ONE generator, different sub-streams. This is what stops player
	# 1's rerolls from shifting what player 2 is offered.
	var rng := RunRandom.new(13579)
	var first := _make_shop(0)
	var second := _make_shop(1)
	var buyer := _make_buyer()

	first.open(buyer, 3, rng)
	var untouched: Array = _tiers_offered(first)

	# Player 2 rerolls repeatedly in between.
	second.open(buyer, 3, rng)
	for attempt in 5:
		second.open(buyer, 3, rng)

	var fresh_rng := RunRandom.new(13579)
	var replay := _make_shop(0)
	replay.open(buyer, 3, fresh_rng)

	_check_bool(
		"another player's rolls do not disturb this one",
		_tiers_offered(replay) == untouched, true
	)

func _test_price_goes_through_the_pipeline() -> void:
	var shop := _make_shop()
	var buyer := _make_buyer()
	var item := shop.data.pool[0]

	shop.wave_number = 1
	_check_int("base price with no effects", shop.quote(buyer, item).price, 10)

	# Wave scaling is authored on ShopData, not baked into the item.
	shop.data.price_per_wave = 0.5
	shop.wave_number = 3
	_check_int("price scales with the wave", shop.quote(buyer, item).price, 20)

	buyer.effects.register(EffectInstance.new(DiscountEffect.new(), &"half_off"))
	_check_int("and CALCULATE_PRICE gets the last word", shop.quote(buyer, item).price, 10)

func _test_buying_costs_currency_and_grants_the_item() -> void:
	var shop := _make_shop()
	var buyer := _make_buyer(30)
	var rng := RunRandom.new(555)
	shop.open(buyer, 1, rng)

	var offer := shop.offers[0]
	var price := offer.price

	_check_bool("the purchase goes through", shop.buy(buyer, 0), true)
	_check_int("currency is spent", buyer.get_currency(), 30 - price)
	_check_int("the item is owned", buyer.items.get_quantity(offer.entry as ItemData), 1)
	_check_int("and counted", buyer.counters.get_value(CounterTypes.Counter.ITEMS_BOUGHT), 1)
	_check_bool("the slot is marked sold", offer.sold, true)
	_check_bool("buying the same slot twice fails", shop.buy(buyer, 0), false)

	# Broke, so nothing else is affordable.
	buyer.counters.set_value(CounterTypes.Counter.CURRENCY, 0)
	_check_bool("no purchase without the currency", shop.buy(buyer, 1), false)
	_check_int("and nothing was taken", buyer.get_currency(), 0)

func _test_selling_refunds_without_crediting_earnings() -> void:
	var shop := _make_shop()
	var buyer := _make_buyer(100)
	var item := shop.data.pool[0]

	buyer.add_item(item)
	var earned_before := buyer.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED)

	_check_bool("the sale goes through", shop.sell(buyer, item), true)
	_check_int("the item is gone", buyer.items.get_quantity(item), 0)
	_check_int("half the authored price comes back", buyer.get_currency(), 105)

	# The exploit this guards: add_currency() also credits CURRENCY_EARNED, so a
	# buy-then-sell loop would farm every "for each 500 earned" effect for the
	# price of the spread.
	_check_int(
		"a refund is not earnings",
		buyer.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED), earned_before
	)
	_check_bool("selling what you do not own fails", shop.sell(buyer, item), false)
	_check_int("only completed sales appear in the report", shop.sales.size(), 1)
	_check_bool("sale records the item and wave", shop.sales[0].entry == item and shop.sales[0].wave == shop.wave_number, true)

func _test_reroll_costs_more_every_time() -> void:
	var shop := _make_shop()
	var buyer := _make_buyer(100)
	var rng := RunRandom.new(31)
	shop.open(buyer, 1, rng)

	_check_int("the first reroll is the base cost", shop.reroll_cost(), 5)
	_check_bool("and it is affordable", shop.reroll(buyer, rng), true)
	_check_int("currency is spent", buyer.get_currency(), 95)
	_check_int("the next one costs more", shop.reroll_cost(), 10)
	_check_int("the counter moves", buyer.counters.get_value(CounterTypes.Counter.REROLLS_USED), 1)

	# Reopening the shop resets the escalation - it is a per-visit decision, not
	# a per-run tax.
	shop.open(buyer, 2, rng)
	_check_int("reopening resets the price", shop.reroll_cost(), 5)

	buyer.counters.set_value(CounterTypes.Counter.CURRENCY, 2)
	_check_bool("a reroll you cannot afford fails", shop.reroll(buyer, rng), false)
	_check_int("and costs nothing", buyer.get_currency(), 2)

func _test_a_shop_bought_empty_rerolls_for_free() -> void:
	var shop := _make_shop()
	var buyer := _make_buyer(100000)
	var rng := RunRandom.new(31)
	shop.open(buyer, 1, rng)
	var last := shop.offers.size() - 1
	_check_bool("there is a shop to buy out", last >= 2, true)

	# Where the cursor goes once the card under it is gone.
	shop.buy(buyer, 1)
	_check_int("on to the next card", shop.next_unsold(1), 2)
	shop.buy(buyer, last)
	_check_int("back to the left from the last one", shop.next_unsold(last), last - 1 if last > 2 else 0)
	_check_bool("a shop with something left still charges", shop.reroll_price > 0, true)
	for index in shop.offers.size():
		shop.buy(buyer, index)
	_check_int("nowhere once all are sold", shop.next_unsold(0), -1)
	_check_int("and the reroll is free", shop.reroll_price, 0)

	var before := buyer.get_currency()
	_check_bool("it rolls", shop.reroll(buyer, rng), true)
	_check_int("for nothing", buyer.get_currency(), before)
	_check_int("and the next one costs what the first would have", shop.reroll_price, 5)

func _test_stat_payment_spends_the_stat_not_the_currency() -> void:
	# The feature PriceEvent was designed around: one co-op player pays currency
	# while another pays a stat, with no special case in the shop.
	var shop := _make_shop()
	var buyer := _make_buyer(100)
	buyer.effects.register(EffectInstance.new(BloodPriceEffect.new(), &"blood_price"))

	var rng := RunRandom.new(909)
	shop.open(buyer, 1, rng)

	var offer := shop.offers[0]
	_check_bool("the offer is flagged as a stat payment", offer.uses_stat_payment, true)

	var hp_before := buyer.get_max_hp()
	_check_bool("the purchase goes through", shop.buy(buyer, 0), true)
	_check_int("currency is untouched", buyer.get_currency(), 100)
	_check("max HP paid for it", buyer.get_max_hp(), hp_before - float(offer.price))

	# Must never be affordable down to the stat's floor - that would let a
	# purchase kill the buyer, or divide by zero further along.
	buyer.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.FLAT, -190.0, &"drain")
	_check_bool("cannot pay a stat down to its floor", shop.buy(buyer, 1), false)

func _test_shop_slot_count_comes_from_the_stat() -> void:
	# The requirement: one character sees 1 slot, another sees 8. Solved the way
	# WEAPON_SLOTS already solves it - as a stat - so an ITEM can grant a slot
	# too, and ShopManager never learns such a thing exists.
	var shop := _make_shop()
	var rng := RunRandom.new(4711)

	var plain := _make_buyer()
	shop.open(plain, 1, rng)
	_check_int("no opinion falls back to the authored count", shop.offers.size(), 4)

	var narrow := _make_buyer()
	narrow.stats.add_modifier(StatTypes.Stat.SHOP_SLOTS, StatTypes.Modifier.BASE, 1.0, &"character")
	shop.open(narrow, 1, rng)
	_check_int("a one-slot character sees one", shop.offers.size(), 1)

	var wide := _make_buyer()
	wide.stats.add_modifier(StatTypes.Stat.SHOP_SLOTS, StatTypes.Modifier.BASE, 8.0, &"character")
	shop.open(wide, 1, rng)
	_check_int("an eight-slot character sees eight", shop.offers.size(), 8)

	# And an item grants one on top, with no special case anywhere.
	wide.stats.add_modifier(StatTypes.Stat.SHOP_SLOTS, StatTypes.Modifier.FLAT, 1.0, &"item")
	shop.open(wide, 1, rng)
	_check_int("an item adds a slot", shop.offers.size(), 9)

## What a shop offer says it does. Derived from the item rather than authored
## per item, so it cannot drift away from the numbers it describes.
func _test_modifier_text_reads_as_a_change_not_a_value() -> void:
	var flat := StatMetadata.new()
	flat.stat = StatTypes.Stat.MAX_HP
	flat.format = StatMetadata.Format.FLAT

	_check_bool("a whole value drops its decimal", flat.format_value(100.0) == "100", true)
	_check_bool("a fractional one keeps it", flat.format_value(1.5) == "1.5", true)
	_check_bool("a flat modifier carries its sign", flat.format_modifier(StatTypes.Modifier.FLAT, 10.0) == "+10", true)
	_check_bool("and a negative one", flat.format_modifier(StatTypes.Modifier.FLAT, -10.0) == "-10", true)

	# A PERCENT modifier is a proportion, not a quantity of the stat, so it reads
	# as a percentage whatever the stat's own format says.
	_check_bool(
		"a percent modifier is a percentage",
		flat.format_modifier(StatTypes.Modifier.PERCENT, 0.5) == "+50%", true
	)
	_check_bool(
		"a mult modifier reads as a factor",
		flat.format_modifier(StatTypes.Modifier.MULT, 1.5) == "x1.50", true
	)

	# ...but a FLAT modifier to a percent-FORMATTED stat is in that stat's unit.
	var chance := StatMetadata.new()
	chance.stat = StatTypes.Stat.CRIT_CHANCE
	chance.format = StatMetadata.Format.PERCENT
	_check_bool(
		"a flat modifier to a percent stat stays in its unit",
		chance.format_modifier(StatTypes.Modifier.FLAT, 0.08) == "+8%", true
	)

	_check_bool("half a percent is said", chance.format_value(0.005) == "0.5%", true)
	_check_bool("as a change too", chance.format_modifier(StatTypes.Modifier.FLAT, -0.015) == "-1.5%", true)
	_check_bool("a whole percent has no decimal", chance.format_value(0.07) == "7%", true)
	_check_bool("a quarter is not rounded to 0.3", flat.format_modifier(StatTypes.Modifier.FLAT, 0.25) == "+0.25", true)
	_check_bool("nor half a percent to a whole one", flat.format_modifier(StatTypes.Modifier.PERCENT, -0.125) == "-12.5%", true)
	_check_bool("nothing is 0", flat.format_value(0.0) == "0", true)

	# Good and bad is not the same as positive and negative: less spread is an
	# improvement, which is what higher_is_better is for.
	var spread := StatMetadata.new()
	spread.stat = StatTypes.Stat.SPREAD_ANGLE
	spread.higher_is_better = false
	_check_bool("less spread is an improvement", spread.is_improvement(-0.2), true)
	_check_bool("more spread is not", spread.is_improvement(0.2), false)
	_check_bool("more health is", flat.is_improvement(10.0), true)

## END TO END on the REAL content, not on a fabricated item.
##
## Every other shop test builds items with no stats on them, so all of them
## would still pass if buying moved nothing at all. This one goes through the
## authored .tres, the authored pool and ShopManager.buy(), and then asks the
## stat.
func _test_buying_an_authored_item_actually_changes_the_stat() -> void:
	var shop_data: ShopData = load("res://content/shop/default_shop.tres")
	var plating: ItemData = load("res://content/items/scrap_plating.tres")
	var sights: ItemData = load("res://content/items/machined_sights.tres")
	if shop_data == null or plating == null or sights == null:
		_failed += 1
		printerr("  FAIL  authored shop content did not load")
		return

	_check_bool("the authored pool is not empty", shop_data.pool.is_empty(), false)

	var shop := ShopManager.new()
	shop.data = shop_data
	shop.wave_number = 1

	var buyer := _living(100.0)
	buyer.add_currency(500)

	# Placed by hand rather than rolled, so the assertion is about the purchase
	# rather than about what the dice offered.
	var offer := ShopOffer.new()
	offer.entry = plating
	offer.price = shop.quote(buyer, plating).price
	shop.offers = [offer]

	var hp_before := buyer.get_max_hp()
	_check_bool("scrap plating is bought", shop.buy(buyer, 0), true)
	_check("and max HP actually moves by the authored +2", buyer.get_max_hp(), hp_before + 2.0)

	# The other direction: an item whose whole point is a NEGATIVE modifier on a
	# stat where less is better.
	var spread_offer := ShopOffer.new()
	spread_offer.entry = sights
	shop.offers = [spread_offer]

	buyer.stats.add_modifier(StatTypes.Stat.SPREAD_ANGLE, StatTypes.Modifier.BASE, 10.0, &"weapon")
	var spread_before := buyer.stats.get_stat(StatTypes.Stat.SPREAD_ANGLE)
	_check_bool("machined sights are bought", shop.buy(buyer, 0), true)
	_check_bool(
		"spread went DOWN (%.1f -> %.1f)" % [spread_before, buyer.stats.get_stat(StatTypes.Stat.SPREAD_ANGLE)],
		buyer.stats.get_stat(StatTypes.Stat.SPREAD_ANGLE) < spread_before, true
	)
	_check(
		"ranged damage moves by the authored +1",
		buyer.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 1.0
	)

	# Selling has to hand the stat back, or an item is a one-way purchase that
	# quietly keeps working after it is gone.
	shop.sell(buyer, plating)
	_check("selling gives the max HP back", buyer.get_max_hp(), hp_before)

# --- statuses: the resolved-parameter machinery -----------------------------
#
# Every axis is checked the same way: give the APPLIER a stat, apply the status,
# then assert the status sitting on the TARGET behaves differently. That shape
# is the whole design - a status' parameters belong to whoever inflicted it and
# are frozen at the moment it landed.

func _make_scaling(axis: StatusScaling.Axis, stat: StatTypes.Stat) -> StatusScaling:
	var entry := StatusScaling.new()
	entry.axis = axis
	entry.stat = stat
	return entry

func _make_bleed(scaling: Array[StatusScaling] = []) -> StatusDamageOverTime:
	var bleed := StatusDamageOverTime.new()
	bleed.status_id = &"bleed"
	bleed.base_duration = 5.0
	bleed.tick_interval = 1.0
	bleed.max_stacks = 10
	bleed.damage_per_stack = 1.0
	bleed.damage_type = StatTypes.DamageType.BLEED
	bleed.tick_count = 5
	bleed.refresh_mode = StatusEffect.RefreshMode.REFRESH
	bleed.scaling = scaling
	return bleed

func _test_status_chance_scales_off_the_applier() -> void:
	# chance starts at 1.0, so a scaling stat is only visible in the FAILURE
	# direction: a negative modifier has to make the roll miss sometimes.
	var bleed := _make_bleed([_make_scaling(StatusScaling.Axis.CHANCE, StatTypes.Stat.BLEED_CHANCE)])

	var cursed := _living()
	cursed.stats.add_modifier(StatTypes.Stat.BLEED_CHANCE, StatTypes.Modifier.FLAT, -0.5, &"curse")

	var landed := 0
	for attempt in 400:
		var victim := _living()
		victim.rng = RunRandom.new(attempt + 1)
		if victim.apply_status(bleed, cursed) != null:
			landed += 1
	_check_bool("a chance stat moves the roll (%d/400)" % landed, landed > 120 and landed < 280, true)

	# Without the penalty it always lands, so the number above is the stat and
	# not the generator being noisy.
	var clean := _living()
	var always := 0
	for attempt in 50:
		var victim := _living()
		victim.rng = RunRandom.new(attempt + 1)
		if victim.apply_status(bleed, clean) != null:
			always += 1
	_check_int("with no penalty it always lands", always, 50)

func _test_status_damage_is_snapshotted_not_read_live() -> void:
	var bleed := _make_bleed([_make_scaling(StatusScaling.Axis.DAMAGE, StatTypes.Stat.BLEED_DAMAGE)])

	var attacker := _living()
	var handle := attacker.stats.add_modifier(
		StatTypes.Stat.BLEED_DAMAGE, StatTypes.Modifier.FLAT, 4.0, &"buff"
	)

	var victim := _living(200.0)
	victim.apply_status(bleed, attacker)

	# THE POINT: the buff is gone before the first tick. A live read would
	# retroactively weaken bleed already ticking; a snapshot does not.
	attacker.stats.remove_modifier(handle)

	var before := victim.current_hp
	victim.tick_statuses(1.0)
	_check("the snapshot survives the buff expiring", before - victim.current_hp, 5.0)

	# A status applied AFTER the buff is gone is correspondingly weaker, which is
	# what proves the snapshot is per application rather than taken once ever.
	var second := _living(200.0)
	second.apply_status(bleed, attacker)
	var second_before := second.current_hp
	second.tick_statuses(1.0)
	_check("a later application reads the weaker stats", second_before - second.current_hp, 1.0)

func _test_status_rate_makes_it_tick_faster() -> void:
	var bleed := _make_bleed([_make_scaling(StatusScaling.Axis.RATE, StatTypes.Stat.BLEED_RATE)])

	var plain_attacker := _living()
	var fast_attacker := _living()
	# +100% rate halves the interval, so one second buys two ticks, not one.
	fast_attacker.stats.add_modifier(
		StatTypes.Stat.BLEED_RATE, StatTypes.Modifier.FLAT, 1.0, &"pacemaker"
	)

	var plain := _living(200.0)
	plain.apply_status(bleed, plain_attacker)
	var plain_before := plain.current_hp
	plain.tick_statuses(1.0)

	var hurried := _living(200.0)
	hurried.apply_status(bleed, fast_attacker)
	var hurried_before := hurried.current_hp
	hurried.tick_statuses(1.0)

	_check("one tick at the authored rate", plain_before - plain.current_hp, 1.0)
	_check("two ticks at double rate", hurried_before - hurried.current_hp, 2.0)

	# But the TOTAL is unchanged: a faster status delivers its five ticks sooner,
	# it does not deliver more of them. Otherwise RATE would be a damage stat
	# wearing a pacing stat's name.
	for tick in 20:
		plain.tick_statuses(0.5)
		hurried.tick_statuses(0.5)
	_check("five ticks either way, just sooner", plain_before - plain.current_hp, 5.0)
	_check("and the fast one deals no more", hurried_before - hurried.current_hp, 5.0)

func _test_status_max_stacks_scales_and_caps() -> void:
	var bleed := _make_bleed(
		[_make_scaling(StatusScaling.Axis.MAX_STACKS, StatTypes.Stat.BLEED_MAX_STACKS)]
	)
	bleed.max_stacks = 2

	var attacker := _living()
	var victim := _living(500.0)
	for attempt in 6:
		victim.apply_status(bleed, attacker)
	_check_int("stacks stop at the authored cap", victim.statuses.get_stacks(&"bleed"), 2)

	# The raised cap has to apply on the very application that grants it, which
	# is why the cap is resolved BEFORE the stacks are clamped to it.
	attacker.stats.add_modifier(
		StatTypes.Stat.BLEED_MAX_STACKS, StatTypes.Modifier.FLAT, 1.0, &"item"
	)
	var wider := _living(500.0)
	for attempt in 6:
		wider.apply_status(bleed, attacker)
	_check_int("and at the raised cap with the item", wider.statuses.get_stacks(&"bleed"), 3)

	# Two players on one enemy.
	var partner := _living()
	wider.apply_status(bleed, partner)
	_check_int("a partner without the item takes nothing off the pile", wider.statuses.get_stacks(&"bleed"), 3)
	wider.apply_status(bleed, attacker)
	_check_int("and it is still full for whoever has it", wider.statuses.get_stacks(&"bleed"), 3)
	wider.statuses.clear_all(wider)
	for attempt in 6:
		wider.apply_status(bleed, partner)
	_check_int("the partner alone stops at their own cap", wider.statuses.get_stacks(&"bleed"), 2)

func _test_the_stronger_of_two_players_owns_a_status() -> void:
	var bleed := _make_bleed([
		_make_scaling(StatusScaling.Axis.DAMAGE, StatTypes.Stat.BLEED_DAMAGE),
		_make_scaling(StatusScaling.Axis.RATE, StatTypes.Stat.BLEED_RATE),
	])
	var weak := _living()
	var strong := _living()
	strong.stats.add_modifier(StatTypes.Stat.BLEED_DAMAGE, StatTypes.Modifier.FLAT, 2.0, &"item")

	var victim := _living(500.0)
	var status := victim.apply_status(bleed, strong)
	victim.tick_statuses(1.0)
	victim.apply_status(bleed, weak)
	_check("the weaker partner leaves the damage", status.tick_damage, 3.0)
	_check_bool("and the credit", status.get_applier() == strong, true)
	_check_int("but adds a stack", status.stacks, 2)
	_check_int("and refreshes it", status.ticks_left, 5)

	var other := _living(500.0)
	status = other.apply_status(bleed, weak)
	other.apply_status(bleed, strong)
	_check("the stronger one takes over", status.tick_damage, 3.0)
	_check_bool("with the credit", status.get_applier() == strong, true)

	# 1 damage at four times the pace is more than 3.
	var fast := _living()
	fast.stats.add_modifier(StatTypes.Stat.BLEED_RATE, StatTypes.Modifier.FLAT, 3.0, &"item")
	other.apply_status(bleed, fast)
	_check("pace counts as strength", status.tick_interval, 0.25)

	# Their own numbers follow their stats, down as well as up.
	strong.stats.remove_all_from_source(&"item")
	victim.apply_status(bleed, strong)
	_check("the owner's own next hit counts as it is now", victim.statuses.get_active(&"bleed").tick_damage, 1.0)

	var slow := _make_slow(&"slow", -0.3, 3.0)
	slow.max_stacks = 1
	slow.scaling = [
		_make_scaling(StatusScaling.Axis.POWER, StatTypes.Stat.SLOW_POWER),
		_make_scaling(StatusScaling.Axis.DURATION, StatTypes.Stat.SLOW_DURATION),
	]
	var cold := _living()
	cold.stats.add_modifier(StatTypes.Stat.SLOW_POWER, StatTypes.Modifier.FLAT, 0.2, &"item")
	cold.stats.add_modifier(StatTypes.Stat.SLOW_DURATION, StatTypes.Modifier.FLAT, 2.0, &"item")
	var walker := _living()
	walker.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0, &"body")
	var chill := walker.apply_status(slow, cold)
	walker.apply_status(slow, weak)
	_check("a weaker slow does not speed them up", walker.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 64.0)
	_check("nor end it sooner", chill.remaining, 5.0)

func _test_status_duration_scales() -> void:
	var bleed := _make_bleed(
		[_make_scaling(StatusScaling.Axis.DURATION, StatTypes.Stat.BLEED_RATE)]
	)

	var attacker := _living()
	attacker.stats.add_modifier(StatTypes.Stat.BLEED_RATE, StatTypes.Modifier.FLAT, 3.0, &"item")

	var victim := _living(500.0)
	var status := victim.apply_status(bleed, attacker)
	_check("duration takes the bonus", status.remaining, 8.0)

func _test_status_tick_count_falls_out_of_duration() -> void:
	# "Five ticks, and a new stack resets the count" is a COUNT, deliberately not
	# a duration. Measuring it in seconds would make a faster tick rate also
	# deliver more ticks, which turns pacing into damage.
	var bleed := _make_bleed()

	var attacker := _living()
	var victim := _living(500.0)
	victim.apply_status(bleed, attacker)

	var before := victim.current_hp
	for tick in 10:
		victim.tick_statuses(1.0)
	_check("exactly five ticks land, then it is gone", before - victim.current_hp, 5.0)
	_check_bool("and it has expired", victim.statuses.has(&"bleed"), false)

	# Reapplying partway through resets the clock, so the total exceeds five.
	var renewed := _living(500.0)
	renewed.apply_status(bleed, attacker)
	var renewed_before := renewed.current_hp
	for tick in 4:
		renewed.tick_statuses(1.0)
	renewed.apply_status(bleed, attacker)
	for tick in 10:
		renewed.tick_statuses(1.0)
	_check_bool(
		"a refresh extends the tick count (%.0f)" % (renewed_before - renewed.current_hp),
		renewed_before - renewed.current_hp > 5.0, true
	)

func _test_status_damage_is_tallied_per_status() -> void:
	# "Every 1000 fire damage dealt" must not be fed by a sword, so the tally is
	# per status rather than into DAMAGE_DEALT alone.
	var burn := _make_bleed()
	burn.status_id = &"burn"
	burn.damage_counter = CounterTypes.Counter.BURN_DAMAGE_DEALT
	burn.damage_per_stack = 3.0

	var attacker := _living()
	var victim := _living(200.0)
	victim.apply_status(burn, attacker)
	victim.tick_statuses(1.0)

	_check_int(
		"the burn tally moves",
		attacker.counters.get_value(CounterTypes.Counter.BURN_DAMAGE_DEALT), 3
	)
	_check_int(
		"and the generic damage tally moves too",
		attacker.counters.get_value(CounterTypes.Counter.DAMAGE_DEALT), 3
	)

func _test_a_status_on_a_player_behaves_the_same() -> void:
	# Statuses must work on a player and on a destructible crate exactly as on an
	# enemy. There is one EntityModel, so this is really a check that nothing has
	# quietly grown a special case for who can be afflicted.
	var bleed := _make_bleed()
	var enemy_side := _living(100.0)
	var player_side := _living(100.0)

	enemy_side.apply_status(bleed, player_side)
	player_side.apply_status(bleed, enemy_side)

	enemy_side.tick_statuses(1.0)
	player_side.tick_statuses(1.0)

	_check("the enemy bleeds", 100.0 - enemy_side.current_hp, 1.0)
	_check("and so does the player", 100.0 - player_side.current_hp, 1.0)

# --- census -----------------------------------------------------------------

func _test_census_counts_by_status() -> void:
	var burn := _make_bleed()
	burn.status_id = &"burn"

	var census := WorldCensus.new()
	var attacker := _living()
	var registered: Array[EntityModel] = []

	for index in 5:
		var entity := _living(100.0)
		census.register(entity)
		registered.append(entity)
		if index < 3:
			entity.apply_status(burn, attacker)

	_check_int("five registered and alive", census.count_alive(), 5)
	_check_int("three of them burning", census.count_with_status(&"burn"), 3)
	_check_int("none carry two statuses", census.count_with_at_least(2), 0)

	registered[0].apply_status(_make_bleed(), attacker)
	census.invalidate()
	_check_int("one now carries two", census.count_with_at_least(2), 1)

func _test_census_prunes_what_has_been_freed() -> void:
	# The reason this is derived rather than counted by signals: a freed entity
	# has to simply vanish. There is no unregister() to forget to call.
	var census := WorldCensus.new()
	var kept := _living(100.0)
	census.register(kept)

	var doomed := _living(100.0)
	census.register(doomed)
	_check_int("both counted", census.count_alive(), 2)

	doomed = null
	census.invalidate()
	_check_int("the freed one prunes itself", census.count_alive(), 1)

	# A corpse is still registered but is not alive, which is a different thing
	# from having been freed.
	_hit(kept, 500.0)
	census.invalidate()
	_check_int("a corpse is not counted alive", census.count_alive(), 0)

func _test_census_caches_within_a_generation() -> void:
	var census := WorldCensus.new()
	var entity := _living(100.0)
	census.register(entity)
	_check_int("counted once", census.count_alive(), 1)

	# Killed WITHOUT invalidating. The cached answer is deliberately stale for
	# the rest of the frame - that is what makes twenty queries cost one walk.
	_hit(entity, 500.0)
	_check_int("the cache holds for the frame", census.count_alive(), 1)

	census.invalidate()
	_check_int("and refreshes on the next", census.count_alive(), 0)

func _at(position: Vector2, maximum: float = 100.0) -> EntityModel:
	var entity := _living(maximum)
	entity.world_position = position
	return entity

func _test_census_finds_what_is_nearby() -> void:
	var census := WorldCensus.new()
	var centre := _at(Vector2.ZERO)
	var near := _at(Vector2(50.0, 0.0))
	var far := _at(Vector2(400.0, 0.0))
	for entity in [centre, near, far]:
		census.register(entity)

	var found := census.entities_within(Vector2.ZERO, 100.0, centre)
	_check_int("only the near one, and not the excluded centre", found.size(), 1)
	_check_bool("and it is the right one", found[0] == near, true)

	# A corpse is not a spread target: it is filtered by _living().
	_hit(near, 500.0)
	census.invalidate()
	_check_int("a corpse is not nearby", census.entities_within(Vector2.ZERO, 100.0, centre).size(), 0)

## The authored arena offers its floors, and a run picks one on the VISUALS
## stream: the same seed the same floor, and an empty list the flat colour.
func _test_a_run_picks_one_of_its_floors() -> void:
	var arena := load("res://content/worlds/test_arena.tres") as WorldData
	_check_bool("the arena offers several floors", arena.floor_paths.size() > 1, true)
	var seen := {}
	for n in range(1, 41):
		var picked := arena.pick_floor(RunRandom.new(n))
		_check_bool("a pick is one of the list", arena.floor_paths.has(picked.resource_path), true)
		seen[picked] = true
	_check_bool("every floor comes up", seen.size() == arena.floor_paths.size(), true)
	_check_bool("the same seed, the same floor",
		arena.pick_floor(RunRandom.new(7)) == arena.pick_floor(RunRandom.new(7)), true)
	var bare := WorldData.new()
	_check_bool("no floors, no texture", bare.pick_floor(RunRandom.new(7)) == null, true)
	# Every floor brings its own mounds, made of it, so a creature never digs
	# out of ground of another colour.
	var own := true
	for path in arena.floor_paths:
		var floor_data := load(path) as FloorData
		if floor_data.mounds.size() != 5:
			own = false
		for mound in floor_data.mounds:
			if mound.sheet.resource_path.get_base_dir() != floor_data.texture.resource_path.get_base_dir():
				own = false
	_check_bool("every floor digs out of five mounds of its own", own, true)
	# And its own wall, whose bands add up to both edges of the arena exactly.
	for path in arena.floor_paths:
		var walls := (load(path) as FloorData).walls
		var stretched := 0
		if walls != null:
			for placed in walls.arrange(arena.base_extents, 3):
				var drawn := placed.transform.get_scale().abs()
				if not is_equal_approx(drawn.x, drawn.y):
					stretched += 1
		_check_bool("%s has a sound wall that fits" % path.get_file(), walls != null \
			and walls.layout_problems().is_empty() and stretched == 0 \
			and walls.atlas.resource_path.get_base_dir().get_file() == path.get_file().get_basename(), true)
	var rng := RunRandom.new(7)
	var combat := RunRandom.new(7)
	arena.pick_floor(rng)
	_check("a floor never moves a combat roll", rng.randf_in(RunRandom.Stream.COMBAT, 0.0, 1.0),
		combat.randf_in(RunRandom.Stream.COMBAT, 0.0, 1.0))

## A wall closes the whole rectangle whatever its size: bands meet at exactly
## their stride from corner to corner, and no big prop stands beside a corner.
func _test_a_wall_closes_the_arena() -> void:
	var walls := (load("res://content/floors/sandstone.tres") as FloorData).walls
	_check_int("the layout is sound", walls.layout_problems().size(), 0)
	var gaps := 0
	var crowded := 0
	var uneven := 0
	var props := {}
	for extents: Vector2 in [Vector2(1024, 768), Vector2(1331, 998), Vector2(820, 615)]:
		for wall_seed in range(1, 21):
			# Per edge, how far its bands have got from its first corner.
			var reached := {}
			var last := {}
			for placed in walls.arrange(extents, wall_seed):
				var at := placed.transform.origin
				var side := absf(at.x) == extents.x
				var along := at.y if side else at.x
				var end := (extents.y if side else extents.x) - ArenaWallsData.CORNER
				var edge := Vector2(signf(at.x), 0) if side else Vector2(0, signf(at.y))
				if placed.piece.id.begins_with("corner"):
					continue
				var size := placed.piece.rect.size * placed.transform.get_scale().abs()
				if placed.piece.stride > 0.0:
					var stretch := (placed.transform.y.length() if side else placed.transform.x.length()) * 2.0
					var half := placed.piece.stride * stretch * 0.5
					if absf(along - half - float(reached.get(edge, -end))) > 0.01 or last.get(edge) == placed.piece:
						gaps += 1
					if absf(stretch - 1.0) > (0.001 if extents.x == 1024.0 else 0.05):
						uneven += 1
					reached[edge] = along + half
					last[edge] = placed.piece
				else:
					props[placed.piece.id] = true
					if absf(along) + (size.y if side else size.x) * 0.5 > end + 0.01:
						crowded += 1
					if placed.in_front == (edge == Vector2.UP):
						crowded += 1
			for edge: Vector2 in reached:
				var end := (extents.y if edge.x != 0.0 else extents.x) - ArenaWallsData.CORNER
				if absf(float(reached[edge]) - end) > 0.01:
					gaps += 1
			if reached.size() != 4:
				gaps += 1
	_check_int("bands run from corner to corner with no gap", gaps, 0)
	_check_int("the authored arena needs no stretching, another size next to none", uneven, 0)
	_check_int("props keep off the corners, and only the far ones stand behind", crowded, 0)
	_check_int("every prop comes up", props.size(), 13)
	_check_int("an arena too small for a band has its corners",
		walls.arrange(Vector2(160, 160), 1).size(), 4)
	var one := walls.arrange(Vector2(1024, 768), 5)
	var two := walls.arrange(Vector2(1024, 768), 5)
	var same := one.size() == two.size()
	for i in mini(one.size(), two.size()):
		same = same and one[i].piece == two[i].piece and one[i].transform == two[i].transform
	_check_bool("the same seed lays the same wall", same, true)
	_check_bool("an empty wall says so", ArenaWallsData.new().layout_problems().is_empty(), false)

## A wide creature stops further from a wall than a robot does, so in a corner it
## must still be able to touch one, or the corner is a place nothing can hurt you.
func _test_no_corner_is_out_of_reach() -> void:
	var world := WorldModel.new()
	var robot := load("res://content/characters/standard_unit.tres") as CharacterData
	for species in DirAccess.get_files_at("res://content/enemies"):
		var enemy := load("res://content/enemies/" + species.trim_suffix(".remap")) as EnemyData
		for corner: Vector2 in [Vector2(9999, 9999), Vector2(9999, -9999), Vector2(9999, 0)]:
			var gap := world.clamp_body(corner, robot.footprint()).distance_to(
				world.clamp_body(corner, enemy.footprint()))
			_check_bool("%s reaches a cornered robot (%.0f of %.0f)" % [
				species.get_basename(), gap, robot.collider_radius + enemy.collider_radius],
				gap < robot.collider_radius + enemy.collider_radius, true)

func _test_stat_per_world_count_tracks_a_live_number() -> void:
	# The distinguishing property against EffectStatPerCounter: this number goes
	# DOWN as well as up, so the effect has to be idempotent rather than additive.
	var burn := _make_bleed()
	burn.status_id = &"burn"

	var effect := EffectStatPerWorldCount.new()
	effect.status_id = &"burn"
	effect.stat = StatTypes.Stat.ATTACK_SPEED
	effect.modifier_type = StatTypes.Modifier.PERCENT
	effect.value_per_target = 0.01

	var census := WorldCensus.new()
	var player := _living()
	# A PERCENT modifier scales the base+flat pool, so without a base there is
	# nothing to scale and the stat sits on its floor. Easy to forget, and the
	# reason this assertion is written against 1.0 rather than 0.
	# No base of its own any more: EntityModel seeds every multiplicative stat
	# with its neutral, so adding another 1.0 here would read 2.0 and every
	# assertion below would be off by exactly double.
	player.effects.register(EffectInstance.new(effect, &"pyrojoy"))

	var burning: Array[EntityModel] = []
	for index in 3:
		var enemy := _living(100.0)
		census.register(enemy)
		enemy.apply_status(burn, player)
		burning.append(enemy)

	var tick := TickEvent.new()
	tick.census = census
	player.notify(Hooks.Hook.ON_TICK, tick)
	_check("three burning is +3%", player.stats.get_stat(StatTypes.Stat.ATTACK_SPEED), 1.03)

	# One dies. The bonus has to FALL, which an additive effect could not do.
	_hit(burning[0], 500.0)
	census.invalidate()
	player.notify(Hooks.Hook.ON_TICK, tick)
	_check("and drops back to +2% when one dies", player.stats.get_stat(StatTypes.Stat.ATTACK_SPEED), 1.02)

	# Ticking again with nothing changed must not stack it up.
	player.notify(Hooks.Hook.ON_TICK, tick)
	player.notify(Hooks.Hook.ON_TICK, tick)
	_check("repeated ticks do not accumulate", player.stats.get_stat(StatTypes.Stat.ATTACK_SPEED), 1.02)

	effect.most_targets = 1
	player.notify(Hooks.Hook.ON_TICK, tick)
	_check("no more than its limit counts", player.stats.get_stat(StatTypes.Stat.ATTACK_SPEED), 1.01)

func _test_burn_spreads_off_a_corpse() -> void:
	var burn := StatusSpreadOnDeath.new()
	burn.status_id = &"burn"
	burn.base_duration = 2.5
	burn.tick_interval = 0.5
	burn.max_stacks = 1
	burn.damage_per_stack = 1.0
	burn.spread_radius = 100.0
	burn.max_targets = 3

	var census := WorldCensus.new()
	var player := _living()
	census.register(player)

	var victim := _at(Vector2.ZERO, 3.0)
	var neighbour := _at(Vector2(60.0, 0.0))
	var distant := _at(Vector2(500.0, 0.0))
	for entity in [victim, neighbour, distant]:
		census.register(entity)

	victim.apply_status(burn, player)
	_check_bool("the victim is burning", victim.statuses.has(&"burn"), true)
	_check_bool("the neighbour is not yet", neighbour.statuses.has(&"burn"), false)

	# Burned to death by its own status, which is the case that matters: the
	# spread has to fire from ON_DEATH, and the status is what killed it.
	for tick in 6:
		victim.tick_statuses(0.5)

	_check_bool("the victim died", victim.is_alive, false)
	_check_bool("and the fire jumped to the neighbour", neighbour.statuses.has(&"burn"), true)
	_check_bool("but not across the map", distant.statuses.has(&"burn"), false)

	# To the NEAREST bug and never to a player standing closer still. The player
	# registers first, and used to catch it before anybody else.
	burn.max_targets = 1
	census = WorldCensus.new()
	player = _at(Vector2(10.0, 0.0))
	player.faction = WorldTypes.Faction.PLAYERS
	var burning := _at(Vector2.ZERO, 3.0)
	var further := _at(Vector2(80.0, 0.0))
	var nearest := _at(Vector2(40.0, 0.0))
	census.register(player)
	for entity in [burning, further, nearest]:
		entity.faction = WorldTypes.Faction.ENEMIES
		census.register(entity)
	burning.apply_status(burn, player)
	for tick in 6:
		burning.tick_statuses(0.5)
	_check_bool("the fire never jumps to a player", player.statuses.has(&"burn"), false)
	_check_bool("it goes to the nearest bug", nearest.statuses.has(&"burn"), true)
	_check_bool("and to that one alone", further.statuses.has(&"burn"), false)

	# Credit stays with the original applier through the jump, so a chain still
	# feeds that player's tallies rather than the corpse's.
	neighbour.tick_statuses(0.5)
	_check_bool(
		"the spreading fire still credits the player",
		player.counters.get_value(CounterTypes.Counter.DAMAGE_DEALT) > 0, true
	)

func _test_authored_statuses_load_and_differ() -> void:
	# The four are ONE mechanic with different numbers. This asserts the numbers
	# actually differ, because a copy-paste that left them identical would look
	# perfectly fine in the files.
	var bleed: StatusEffect = load("res://content/statuses/bleed.tres")
	var poison: StatusEffect = load("res://content/statuses/poison.tres")
	var burn: StatusEffect = load("res://content/statuses/burn.tres")
	var slow: StatusEffect = load("res://content/statuses/slow.tres")

	if bleed == null or poison == null or burn == null or slow == null:
		_failed += 1
		printerr("  FAIL  authored statuses did not load")
		return

	_check_int("bleed caps at ten stacks", bleed.max_stacks, 10)
	_check_bool("poison stacks effectively without limit", poison.max_stacks > 50, true)
	_check_int("burn allows exactly one", burn.max_stacks, 1)
	_check_bool("burn is the one that spreads", burn is StatusSpreadOnDeath, true)
	_check("slow never ticks", slow.tick_interval, 0.0)

	_check_int("bleed gives five ticks", bleed.tick_count, 5)
	_check_int("and so does burn", burn.tick_count, 5)

	# Poison is weak and never wears off.
	var chemist := _living()
	var poisoned := _living(200.0)
	poisoned.statuses.apply(poisoned, poison, chemist)
	for i in 60:
		poisoned.statuses.tick(poisoned, 1.0)
	_check("one poison deals a point a second, for ever", 200.0 - poisoned.current_hp, 60.0)
	_check_bool("and is still there after a minute", poisoned.statuses.has(&"poison"), true)
	poisoned.statuses.apply(poisoned, poison, chemist)
	poisoned.statuses.tick(poisoned, 1.0)
	_check("a second one piles on top", 200.0 - poisoned.current_hp, 62.0)

	# Burn cannot pile up; elemental damage is how it grows.
	chemist.stats.add_modifier(StatTypes.Stat.ELEMENTAL_DAMAGE, StatTypes.Modifier.FLAT, 4.0, &"item")
	var burned := _living(200.0)
	burned.statuses.apply(burned, burn, chemist)
	burned.statuses.apply(burned, burn, chemist)
	burned.statuses.tick(burned, 0.5)
	_check("one burn, fed by elemental damage", 200.0 - burned.current_hp, 7.0)

	_check_int("fire passes to one", _burning_after_a_death(burn, _living()), 1)
	var arsonist := _living()
	arsonist.stats.add_modifier(StatTypes.Stat.BURN_SPREAD_TARGETS, StatTypes.Modifier.FLAT, 2.0, &"item")
	_check_int("and to more for whoever built for it", _burning_after_a_death(burn, arsonist), 3)

	# The authored files name their axis by NUMBER. Both of these pointed one
	# axis short for as long as they existed, so two stats on sale did nothing.
	_check_int("the burn file's reach stat is on the reach axis",
		_axis_of(burn, StatTypes.Stat.BURN_SPREAD_RADIUS), StatusScaling.Axis.SPREAD_RADIUS)
	_check_int("the slow file's power stat is on the power axis",
		_axis_of(load("res://content/statuses/slow.tres"), StatTypes.Stat.SLOW_POWER), StatusScaling.Axis.POWER)

	_test_poison_is_rare_and_bleed_is_not()

func _axis_of(status: StatusEffect, stat: StatTypes.Stat) -> int:
	for entry in status.scaling:
		if entry.stat == stat:
			return entry.axis
	return -1

func _burning_after_a_death(burn: StatusEffect, applier: EntityModel) -> int:
	var census := WorldCensus.new()
	var victim := _at(Vector2.ZERO, 1.0)
	census.register(victim)
	var crowd: Array[EntityModel] = []
	for i in 5:
		crowd.append(_at(Vector2(20.0 * float(i + 1), 0.0)))
		census.register(crowd[i])
	victim.statuses.apply(victim, burn, applier)
	victim.tick_statuses(0.5)
	var burning := 0
	for entity in crowd:
		if entity.statuses.has(&"burn"):
			burning += 1
	return burning

## Every item's own chance, its stat line included: poison stays a rare find
## unless a character is built on it, and bleed lands more easily.
func _test_poison_is_rare_and_bleed_is_not() -> void:
	var shop := load("res://content/shop/default_shop.tres") as ShopData
	var worst := 0.0
	var weakest := 1.0
	for entry in shop.pool:
		for effect in entry.effects():
			var on_hit := effect as EffectApplyStatusOnHit
			if on_hit == null or on_hit.status == null:
				continue
			var chance := on_hit.base_chance
			for modifier in entry.modifiers():
				if modifier.stat == StatTypes.Stat.POISON_CHANCE or modifier.stat == StatTypes.Stat.BLEED_CHANCE:
					chance += modifier.value
			if on_hit.status.status_id == &"poison":
				worst = maxf(worst, chance)
			elif on_hit.status.status_id == &"bleed":
				weakest = minf(weakest, chance)
	_check_bool("no item poisons more than one hit in twenty", worst > 0.0 and worst <= 0.0501, true)
	_check_bool("every bleed item bleeds at least one in ten", weakest < 1.0 and weakest >= 0.1, true)

# --- the effect archetypes the authored items needed ------------------------

func _test_outgoing_damage_sees_the_target() -> void:
	# The distinction that made this hook necessary: CALCULATE_DAMAGE fires once
	# per SHOT, before a target exists. This one fires per impact and can read
	# who is being hit.
	var spy := SpyEffect.new()
	spy.watched = Hooks.Hook.ON_OUTGOING_DAMAGE

	var attacker := _living()
	attacker.effects.register(EffectInstance.new(spy, &"watcher"))
	var victim := _living(100.0)

	_hit(victim, 10.0, attacker)
	_check_int("the attacker's pipeline ran", spy.calls, 1)

	# And it is a PIPELINE, so it can still change the number.
	_check_int("it is registered as a pipeline", Hooks.kind_of(Hooks.Hook.ON_OUTGOING_DAMAGE), Hooks.Kind.PIPELINE)

func _test_hits_can_apply_a_status_but_ticks_cannot() -> void:
	# Named on the CHANCE axis, because a stat only reaches a status the status
	# actually lists - which is the point of StatusScaling and easy to forget.
	var bleed := _make_bleed([_make_scaling(StatusScaling.Axis.CHANCE, StatTypes.Stat.BLEED_CHANCE)])

	var on_hit := EffectApplyStatusOnHit.new()
	on_hit.status = bleed
	on_hit.damage_types = [StatTypes.DamageType.MELEE]
	# Certain, so the mechanism is what is under test rather than the dice.
	on_hit.base_chance = 1.0

	var attacker := _living()
	attacker.effects.register(EffectInstance.new(on_hit, &"sharp_blade"))

	var victim := _living(200.0)
	_hit(victim, 5.0, attacker)
	_check_bool("a melee hit causes bleeding", victim.statuses.has(&"bleed"), true)

	# THE TRAP: bleed deals BLEED damage, which would trigger the same effect and
	# reset its own tick count every tick - a status that never ends. Measured on
	# ticks_left, which is what a ticking status actually spends.
	var before := victim.statuses.get_active(&"bleed").ticks_left
	# A full interval, or no tick fires and the assertion proves nothing.
	victim.tick_statuses(1.0)
	var after := victim.statuses.get_active(&"bleed").ticks_left
	_check_bool("a bleed tick does not reapply bleed (%d -> %d)" % [before, after], after < before, true)

	# And a damage type it was not authored for does nothing.
	var untouched := _living(200.0)
	var ranged := DamageEvent.new()
	ranged.source = attacker
	ranged.amount = 5.0
	ranged.damage_type = StatTypes.DamageType.RANGED
	untouched.apply_damage(ranged)
	_check_bool("a ranged hit does not, on a melee-only item", untouched.statuses.has(&"bleed"), false)

	# The default is 0.0, so an item grants NOTHING on its own and every point of
	# chance comes from stats. Defaulting to certain made "+10% chance to cause
	# bleeding" mean "always, minus ten", which is the opposite of the item.
	var stingy := EffectApplyStatusOnHit.new()
	stingy.status = bleed
	var miser := _living()
	miser.effects.register(EffectInstance.new(stingy, &"no_chance"))

	var lucky := _living(200.0)
	for attempt in 20:
		_hit(lucky, 1.0, miser)
	_check_bool("with no chance granted, nothing lands", lucky.statuses.has(&"bleed"), false)

	# ...and a stat alone is enough to make it happen.
	miser.stats.add_modifier(StatTypes.Stat.BLEED_CHANCE, StatTypes.Modifier.FLAT, 1.0, &"item")
	_hit(lucky, 1.0, miser)
	_check_bool("a chance stat alone makes it land", lucky.statuses.has(&"bleed"), true)

## Shock from many weapons at once must not hold anybody for ever.
func _test_a_status_that_rests() -> void:
	var shock := load("res://content/statuses/shock.tres") as StatusEffect
	var bug := _living(200.0)
	_check_bool("a jolt lands", bug.apply_status(shock) != null, true)
	bug.tick_statuses(0.4)
	bug.apply_status(shock)
	bug.tick_statuses(0.3)
	_check_bool("a second one does not make it longer", bug.statuses.has(&"shock"), false)
	_check_bool("and none lands right after", bug.apply_status(shock) == null, true)
	bug.tick_statuses(1.9)
	_check_bool("nor just before two seconds", bug.apply_status(shock) == null, true)
	_check_bool("everything else does", bug.apply_status(load("res://content/statuses/slow.tres")) != null, true)
	bug.tick_statuses(0.2)
	_check_bool("then it can again", bug.apply_status(shock) != null, true)

## A slow has one stack, so more copies of an item have to mean more chance.
func _test_copies_of_a_chance() -> void:
	var landed := func(id: String, base: float, copies: int, needs: StringName = &"") -> int:
		var effect := EffectApplyStatusOnHit.new()
		effect.status = load("res://content/statuses/%s.tres" % id)
		effect.base_chance = base
		effect.required_status = needs
		var attacker := _living()
		attacker.effects.register(EffectInstance.new(effect, &"test", copies))
		var victim := _living(200.0)
		_hit(victim, 1.0, attacker)
		return victim.statuses.get_stacks(StringName(id))
	_check_int("two copies of half a chance to slow are a whole one", landed.call("slow", 0.5, 2), 1)
	_check_int("three copies of a bleed are three stacks", landed.call("bleed", 1.0, 3), 3)
	_check_int("nothing on a target without what it needs", landed.call("shock", 1.0, 1, &"slow"), 0)

func _test_damage_bonus_against_a_status() -> void:
	var burn := _make_bleed()
	burn.status_id = &"burn"

	var fuel := EffectDamageVersusStatus.new()
	fuel.status_id = &"burn"
	fuel.bonus = 0.5

	var attacker := _living()
	attacker.effects.register(EffectInstance.new(fuel, &"fuel"))

	var plain := _living(200.0)
	_check("no bonus against a clean target", _hit(plain, 10.0, attacker), 10.0)

	var burning := _living(200.0)
	burning.apply_status(burn, attacker)
	_check("and +50% against a burning one", _hit(burning, 10.0, attacker), 15.0)
	var tick := DamageEvent.new()
	tick.source = attacker
	tick.amount = 10.0
	tick.damage_type = StatTypes.DamageType.BURN
	_check("but not for the fire itself", burning.apply_damage(tick), 10.0)

	# The count variant, which is the same class with the other field set.
	var diverse := EffectDamageVersusStatus.new()
	diverse.status_id = &""
	diverse.minimum_status_count = 2
	diverse.bonus = 0.5

	var counter_attacker := _living()
	counter_attacker.effects.register(EffectInstance.new(diverse, &"diverse"))

	var one_status := _living(200.0)
	one_status.apply_status(burn, counter_attacker)
	_check("one status is not enough", _hit(one_status, 10.0, counter_attacker), 10.0)

	one_status.apply_status(_make_bleed(), counter_attacker)
	_check("two statuses earn the bonus", _hit(one_status, 10.0, counter_attacker), 15.0)

func _test_healing_off_a_statused_target() -> void:
	var poison := _make_bleed()
	poison.status_id = &"poison"

	var sandwich := EffectHealWhenHittingStatus.new()
	sandwich.status_id = &"poison"
	sandwich.chance = 1.0
	sandwich.heal_amount = 3.0

	var attacker := _living(100.0)
	attacker.effects.register(EffectInstance.new(sandwich, &"green_sandwich"))
	_hit(attacker, 50.0)
	_check("the attacker is wounded", attacker.current_hp, 50.0)

	var clean := _living(200.0)
	_hit(clean, 5.0, attacker)
	_check("hitting a clean target heals nothing", attacker.current_hp, 50.0)

	var poisoned := _living(200.0)
	poisoned.apply_status(poison, attacker)
	_hit(poisoned, 5.0, attacker)
	_check("hitting a poisoned one heals", attacker.current_hp, 53.0)
	var drip := DamageEvent.new()
	drip.source = attacker
	drip.amount = 5.0
	drip.damage_type = StatTypes.DamageType.POISON
	poisoned.apply_damage(drip)
	_check("a tick of the poison is no hit", attacker.current_hp, 53.0)

func _test_doubling_stacks_only_on_the_applier_side() -> void:
	var bleed := _make_bleed()

	var doubler := EffectDoubleStatusStacks.new()
	doubler.chance = 1.0
	doubler.multiplier = 2

	var attacker := _living()
	attacker.effects.register(EffectInstance.new(doubler, &"universal_doubler"))

	var victim := _living(500.0)
	victim.apply_status(bleed, attacker, 2)
	_check_int("stacks are doubled on application", victim.statuses.get_stacks(&"bleed"), 4)

	# StatusManager runs the pipeline on the applier AND on the target with the
	# same payload. Without the applier check the holder would also double what
	# is inflicted ON them, which is the opposite of the item.
	var holder := _living(500.0)
	holder.effects.register(EffectInstance.new(doubler, &"universal_doubler"))
	var enemy := _living()
	holder.apply_status(bleed, enemy, 2)
	_check_int("but not what is inflicted on the holder", holder.statuses.get_stacks(&"bleed"), 2)

func _test_apply_tally_counts_fresh_targets_only() -> void:
	var poison := _make_bleed()
	poison.status_id = &"poison"
	poison.apply_counter = CounterTypes.Counter.ENEMIES_POISONED

	var attacker := _living()
	var first := _living(200.0)
	var second := _living(200.0)

	first.apply_status(poison, attacker)
	second.apply_status(poison, attacker)
	_check_int("two targets poisoned", attacker.counters.get_value(CounterTypes.Counter.ENEMIES_POISONED), 2)

	# Refreshing something already poisoned is not a new victim - otherwise
	# "every 100 enemies poisoned" would be farmed on one target.
	first.apply_status(poison, attacker)
	first.apply_status(poison, attacker)
	_check_int("refreshing does not count again", attacker.counters.get_value(CounterTypes.Counter.ENEMIES_POISONED), 2)

func _test_every_authored_item_loads() -> void:
	# A .tres pointing at a deleted effect loads as null and fails silently
	# mid-wave. The validator catches it too; this catches it in the suite.
	var pool: ShopData = load("res://content/shop/default_shop.tres")
	if pool == null:
		_failed += 1
		printerr("  FAIL  the authored shop pool did not load")
		return

	var broken := 0
	var with_effects := 0
	for item in pool.pool:
		if item == null or item.display_key.is_empty():
			broken += 1
			continue
		for effect in item.dynamic_effects:
			if effect == null:
				broken += 1
			else:
				with_effects += 1

	_check_bool("the pool has grown past the first eight (%d)" % pool.pool.size(), pool.pool.size() >= 19, true)
	_check_int("nothing in it is broken", broken, 0)
	_check_bool("and several carry real behaviour (%d)" % with_effects, with_effects >= 7, true)

func _test_slow_power_scales_a_debuff_and_a_buff_alike() -> void:
	# POWER multiplies the authored magnitude rather than being added to it,
	# which is the whole reason one axis can serve a slow and a rage buff. Adding
	# would strengthen the buff and WEAKEN the debuff with the same number.
	var slow := StatusStatModifier.new()
	slow.status_id = &"slow"
	slow.base_duration = 3.0
	slow.max_stacks = 1
	slow.stat = StatTypes.Stat.MOVEMENT_SPEED
	slow.modifier_type = StatTypes.Modifier.PERCENT
	slow.value_per_stack = -0.3
	slow.scaling = [_make_scaling(StatusScaling.Axis.POWER, StatTypes.Stat.SLOW_POWER)]

	var plain := _living()
	var victim := _living()
	victim.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0, &"body")
	victim.apply_status(slow, plain)
	_check("authored slow is -30%", victim.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 70.0)

	var strong := _living()
	strong.stats.add_modifier(StatTypes.Stat.SLOW_POWER, StatTypes.Modifier.FLAT, 0.2, &"item")

	var harder := _living()
	harder.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, 100.0, &"body")
	harder.apply_status(slow, strong)
	# -0.3 * 1.2 = -0.36, so a stronger slow makes them SLOWER, not faster.
	_check("+20% power deepens it to -36%", harder.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED), 64.0)

	# The same axis on a positive magnitude strengthens rather than reverses it.
	var rage := StatusStatModifier.new()
	rage.status_id = &"rage"
	rage.base_duration = 3.0
	rage.max_stacks = 1
	rage.stat = StatTypes.Stat.MELEE_DAMAGE
	rage.modifier_type = StatTypes.Modifier.PERCENT
	rage.value_per_stack = 0.25
	rage.scaling = [_make_scaling(StatusScaling.Axis.POWER, StatTypes.Stat.SLOW_POWER)]

	var buffed := _living()
	buffed.stats.add_modifier(StatTypes.Stat.MELEE_DAMAGE, StatTypes.Modifier.BASE, 100.0, &"body")
	buffed.apply_status(rage, strong)
	_check("and the same +20% strengthens a buff", buffed.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 130.0)

	# Duration scales too, so "slows last a second longer" is an ordinary item.
	var longer := StatusStatModifier.new()
	longer.status_id = &"slow"
	longer.base_duration = 3.0
	longer.max_stacks = 1
	longer.scaling = [_make_scaling(StatusScaling.Axis.DURATION, StatTypes.Stat.SLOW_DURATION)]

	var patient := _living()
	patient.stats.add_modifier(StatTypes.Stat.SLOW_DURATION, StatTypes.Modifier.FLAT, 2.0, &"item")
	var target := _living()
	var status := target.apply_status(longer, patient)
	_check("duration takes its own stat", status.remaining, 5.0)

## The authored loadout, asserted rather than inferred from a screenshot. A
## capture can show four bleeding enemies without proving the chance is 100% -
## a slow single-target weapon looks the same at 60%.
func _test_the_authored_character_bleeds_on_every_hit() -> void:
	var character: CharacterData = load("res://content/characters/test_character.tres")
	var bleed: StatusEffect = load("res://content/statuses/bleed.tres")
	if character == null or bleed == null:
		_failed += 1
		printerr("  FAIL  authored character or bleed did not load")
		return

	var player := EntityModel.new(character)
	for item in character.starting_items:
		player.add_item(item)

	# Two barbed edges at +0.15 and six serrated rounds at +0.10.
	_check("the loadout grants +90% bleed chance", player.stats.get_stat(StatTypes.Stat.BLEED_CHANCE), 0.9)

	# Each item rolls with its OWN base chance plus that shared pool, so the
	# weaker of the two is what has to clear 1.0 for the answer to be "always".
	var lowest_base := 1.0
	for item in character.starting_items:
		for effect in item.dynamic_effects:
			var on_hit := effect as EffectApplyStatusOnHit
			if on_hit != null:
				lowest_base = minf(lowest_base, on_hit.base_chance)
	_check_bool(
		"even the weakest source clears 100%% (%.2f + 0.90)" % lowest_base,
		lowest_base + 0.9 >= 1.0, true
	)

	# And end to end: twenty ranged hits, twenty targets, all bleeding.
	var missed := 0
	for attempt in 20:
		var victim := _living(200.0)
		victim.rng = RunRandom.new(attempt + 1)
		var shot := DamageEvent.new()
		shot.source = player
		shot.amount = 1.0
		shot.damage_type = StatTypes.DamageType.RANGED
		victim.apply_damage(shot)
		if not victim.statuses.has(&"bleed"):
			missed += 1
	_check_int("every ranged hit causes bleeding", missed, 0)

# --- assertions ------------------------------------------------------------

func _check(label: String, actual: float, expected: float) -> void:
	if is_equal_approx(actual, expected):
		_passed += 1
		print("  PASS  %s" % label)
	else:
		_failed += 1
		printerr("  FAIL  %s -> got %s, expected %s" % [label, actual, expected])

# --- weapon classes ---------------------------------------------------------

func _make_class(tag: StringName, steps: Array) -> WeaponClassData:
	var made := WeaponClassData.new()
	made.tag = tag
	made.display_key = "CLASS_%s" % String(tag).to_upper()

	# Each step is [required, stat, value] as a FLAT modifier.
	for step in steps:
		var modifier := StatModifier.new()
		modifier.stat = step[1]
		modifier.modifier_type = StatTypes.Modifier.FLAT
		modifier.value = step[2]

		var tier := WeaponClassTier.new()
		tier.required = step[0]
		tier.modifiers = [modifier]
		made.tiers.append(tier)

	return made

func _make_tagged_weapon(tags: Array[StringName]) -> WeaponData:
	var made := WeaponData.new()
	made.display_key = "W"
	made.tags = tags
	return made

func _class_set(entries: Array[WeaponClassData]) -> WeaponClassSet:
	var made := WeaponClassSet.new()
	made.classes = entries
	return made

func _test_weapon_classes_grant_bonuses_by_count() -> void:
	print("\n-- weapon classes --")
	var blade := _make_class(&"blade", [
		[2, StatTypes.Stat.MELEE_DAMAGE, 4.0],
		[4, StatTypes.Stat.MELEE_DAMAGE, 6.0],
	])

	var holder := _living(100.0)
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"body")
	holder.weapon_classes = _class_set([blade])

	var sword := _make_tagged_weapon([&"blade"] as Array[StringName])
	holder.add_weapon(sword)
	_check("one blade is below the threshold", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 0.0)

	holder.add_weapon(sword)
	_check("two blades cross the first tier", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 4.0)
	_check_int("two copies of one weapon count as two", holder.weapon_tag_count(&"blade"), 2)

	holder.add_weapon(sword)
	_check("three is still the first tier", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 4.0)

	# CUMULATIVE: crossing the second tier keeps the first. "Highest only" would
	# read 6.0 here and could not express a class where each step adds.
	holder.add_weapon(sword)
	_check("four stacks both tiers", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 10.0)
	_check_int("and the shop knows nothing is left to reach", blade.next_threshold(4), 0)
	_check_int("while at two it names the next one", blade.next_threshold(2), 4)

func _test_a_weapon_counts_toward_every_tag_it_names() -> void:
	print("\n-- two tags at once --")
	var blade := _make_class(&"blade", [[2, StatTypes.Stat.MELEE_DAMAGE, 4.0]])
	var gun := _make_class(&"gun", [[2, StatTypes.Stat.RANGED_DAMAGE, 3.0]])

	var holder := _living(100.0)
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"body")
	holder.weapon_classes = _class_set([blade, gun])

	# A bayonet is both, and should raise both counts rather than forcing a
	# choice the fiction does not have.
	var bayonet := _make_tagged_weapon([&"blade", &"gun"] as Array[StringName])
	holder.add_weapon(bayonet)
	holder.add_weapon(bayonet)

	_check_int("it counted as a blade", holder.weapon_tag_count(&"blade"), 2)
	_check_int("and as a gun", holder.weapon_tag_count(&"gun"), 2)
	_check("both bonuses land", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 4.0)
	_check("at the same time", holder.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 3.0)

## THE ONE THAT MATTERS. A count goes DOWN as well as up, and an incremental
## version that adds on acquisition and subtracts on loss breaks permanently the
## first time an event is missed - exactly the bug WorldCensus exists to avoid.
func _test_selling_takes_the_class_bonus_back() -> void:
	print("\n-- selling a set --")
	var blade := _make_class(&"blade", [
		[2, StatTypes.Stat.MELEE_DAMAGE, 4.0],
		[3, StatTypes.Stat.MELEE_DAMAGE, 6.0],
	])

	var holder := _living(100.0)
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"body")
	holder.weapon_classes = _class_set([blade])

	var sword := _make_tagged_weapon([&"blade"] as Array[StringName])
	for i in 3:
		holder.add_weapon(sword)
	_check("three blades stack both tiers", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 10.0)

	holder.remove_weapon(sword)
	_check("selling one drops the second tier", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 4.0)

	holder.remove_weapon(sword)
	_check("selling another drops the first", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 0.0)

	# IDEMPOTENT: recomputing without anything changing must not stack a second
	# copy on top of the first, which is what an add-only version would do.
	# One added, because two were removed from three and one is still carried.
	holder.add_weapon(sword)
	_check("back to two blades", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 4.0)
	holder.weapon_classes = _class_set([blade])
	_check("recomputing changes nothing", holder.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), 4.0)

## Thresholds are authored individually and need not be contiguous: a class may
## give NOTHING from one to five and something large at six. That is the shape
## a stat line cannot express, which is why tiers carry effects at all.
func _test_a_threshold_can_grant_a_behaviour_and_take_it_back() -> void:
	print("\n-- a behaviour at the top of a class --")
	var spy := SpyEffect.new()
	spy.watched = Hooks.Hook.ON_KILL

	var payoff := WeaponClassTier.new()
	payoff.required = 6
	payoff.effects = [spy]

	var loyal := WeaponClassData.new()
	loyal.tag = &"loyal"
	loyal.display_key = "CLASS_LOYAL"
	# ONE tier, at six. Nothing at all for the first five weapons.
	loyal.tiers = [payoff]

	var holder := _living(100.0)
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"body")
	holder.weapon_classes = _class_set([loyal])

	var weapon := _make_tagged_weapon([&"loyal"] as Array[StringName])
	for i in 5:
		holder.add_weapon(weapon)

	holder.notify(Hooks.Hook.ON_KILL, EventPayload.new())
	_check_int("five weapons grant nothing", spy.calls, 0)

	holder.add_weapon(weapon)
	holder.notify(Hooks.Hook.ON_KILL, EventPayload.new())
	_check_int("the sixth turns the behaviour on", spy.calls, 1)

	# And it must come back off. An effect that outlives the count that granted
	# it is the same silent-drift bug as a stat bonus that is never stripped.
	holder.remove_weapon(weapon)
	holder.notify(Hooks.Hook.ON_KILL, EventPayload.new())
	_check_int("dropping to five turns it off again", spy.calls, 1)

	holder.add_weapon(weapon)
	holder.notify(Hooks.Hook.ON_KILL, EventPayload.new())
	_check_int("and back on without stacking a second copy", spy.calls, 2)

# --- defence ----------------------------------------------------------------

func _armoured(armor: float, maximum: float = 1000.0) -> EntityModel:
	var entity := _living(maximum)
	entity.stats.add_modifier(StatTypes.Stat.ARMOR, StatTypes.Modifier.BASE, armor, &"test")
	return entity

## The anchor the whole curve is built from: fifteen armor halves the blow.
## Diminishing in REDUCTION and linear in SURVIVAL, which is the property that
## makes armor worth buying for ever without ever making anything untouchable.
func _test_armor_halves_at_fifteen_and_never_reaches_all() -> void:
	print("\n-- armor --")
	_check("no armor takes it all", _hit(_armoured(0.0), 100.0), 100.0)
	_check("five armor takes a quarter off", _hit(_armoured(5.0), 100.0), 75.0)
	_check("fifteen halves it", _hit(_armoured(15.0), 100.0), 50.0)
	# A third of 100 is 33.3; a blow lands in whole points, rounded down.
	_check("thirty leaves a third, in whole points", _hit(_armoured(30.0), 100.0), 33.0)
	_check("forty-five leaves a quarter", _hit(_armoured(45.0), 100.0), 25.0)

	# The asymptote is the point. Something ALWAYS gets through, so effects that
	# hang on taking damage cannot be switched off by stacking armor.
	var mountain := _hit(_armoured(100000.0), 100.0)
	_check_bool("absurd armor still lets something through", mountain > 0.0, true)
	_check("but only the minimum of one point", mountain, 1.0)

	# Effective health rises LINEARLY: every point is worth 1/15 of max HP,
	# which is why there is no level at which armor stops paying. Asserted on
	# the CURVE, because a landed hit is rounded to whole points.
	_check("fifteen armor doubles effective health", 1.0 / (1.0 - StatTypes.armor_reduction(15.0)), 2.0)
	_check("thirty triples it", 1.0 / (1.0 - StatTypes.armor_reduction(30.0)), 3.0)

## Damage lands in WHOLE points, rounded DOWN, at least 1 - the rule that keeps
## the game's numbers small and its breakpoints readable. Asserted through
## apply_damage, because that is the one door every blow comes through.
func _test_a_blow_lands_in_whole_points_rounded_down() -> void:
	print("\n-- whole points --")
	_check("3.9 lands as 3", _hit(_living(), 3.9), 3.0)
	_check("3.5 lands as 3", _hit(_living(), 3.5), 3.0)
	_check("a whole number lands as itself", _hit(_living(), 4.0), 4.0)
	_check("under one still lands the minimum of one", _hit(_living(), 0.3), 1.0)
	_check("nothing stays nothing", _hit(_living(), 0.0), 0.0)
	_check("below nothing stays nothing", _hit(_living(), -2.0), 0.0)
	# Float arithmetic says 0.1 * 30 is 3.0000000000000004 and other sums land a
	# hair UNDER a whole number - which must not cost a point.
	_check("float noise under a whole number is not a lost point", _hit(_living(), 2.9999999999), 3.0)

	var victim := _living(10.0)
	_hit(victim, 2.5)
	_check("the health bar loses exactly what was reported", victim.current_hp, 8.0)

	# Listeners read final_amount(), and must see the number that came off the
	# bar rather than the fraction that was swung.
	var event := DamageEvent.new()
	event.amount = 6.7
	_living().apply_damage(event)
	_check("the event reports the rounded figure", event.final_amount(), 6.0)

	# Damage over time goes through the same door, so a tiny tick still counts.
	var tick := DamageEvent.new()
	tick.amount = 0.4
	tick.damage_type = StatTypes.DamageType.BLEED
	_check("a bleed tick under one still takes one", _living().apply_damage(tick), 1.0)

## The rounding happens ONCE, on the finished blow: armor takes its share of the
## fraction, and only what is left is floored.
func _test_armor_is_taken_before_the_rounding() -> void:
	_check("half of seven lands as three", _hit(_armoured(15.0), 7.0), 3.0)
	_check("half of one is still the minimum of one", _hit(_armoured(15.0), 1.0), 1.0)

## What `amount` costs on average with that much armor, over many hits.
func _mean_hit(side: WorldTypes.Faction, armor: float, amount: float) -> float:
	var victim := _armoured(armor, 1000000.0)
	victim.faction = side
	victim.rng = RunRandom.new(11)
	var total := 0.0
	for i in 2000:
		total += _hit(victim, amount)
	return total / 2000.0

## A player is hit for 1 to 3. Rounded down, one point of armor would halve every
## 2 and ten more would do nothing to a 1.
func _test_a_players_armor_leaves_a_chance() -> void:
	print("\n-- armor on a player --")
	const PLAYERS := WorldTypes.Faction.PLAYERS
	const ENEMIES := WorldTypes.Faction.ENEMIES
	_check_bool("fifteen armor stops half the hits for 1", absf(_mean_hit(PLAYERS, 15.0, 1.0) - 0.5) < 0.05, true)
	_check_bool("one armor is a sixteenth off a 2", absf(_mean_hit(PLAYERS, 1.0, 2.0) - 1.875) < 0.05, true)
	_check_bool("five are a quarter", absf(_mean_hit(PLAYERS, 5.0, 2.0) - 1.5) < 0.05, true)
	_check("none takes nothing off", _mean_hit(PLAYERS, 0.0, 1.0), 1.0)
	_check("a hit under a whole point is made whole before the armor", _mean_hit(PLAYERS, 0.0, 1.9), 1.0)
	_check_bool("so armor never makes it worse", _mean_hit(PLAYERS, 1.0, 1.9) <= 1.0, true)
	_check("an enemy at fifteen still loses the least of 1", _mean_hit(ENEMIES, 15.0, 1.0), 1.0)
	_check("and is rounded down as ever", _mean_hit(ENEMIES, 15.0, 7.0), 3.0)

	# On a stream of its own, and only when there is armor to ask about.
	var bare := _living()
	bare.faction = PLAYERS
	bare.rng = RunRandom.new(3)
	_hit(bare, 2.0)
	_check_int("without armor nothing is rolled", (bare.rng.to_dict()["states"] as Dictionary).size(), 0)
	var plated := _armoured(1.0)
	plated.faction = PLAYERS
	plated.rng = RunRandom.new(3)
	_hit(plated, 2.0)
	var streams: Array = (plated.rng.to_dict()["states"] as Dictionary).keys()
	_check_bool("with it only its own stream moves", streams == [RunRandom.Stream.ARMOR * 1000], true)

	var bleed := DamageEvent.new()
	bleed.amount = 1.0
	bleed.damage_type = StatTypes.DamageType.BLEED
	var bled := _armoured(100000.0)
	bled.faction = PLAYERS
	_check("a status tick on a player still takes one", bled.apply_damage(bleed), 1.0)

func _test_health_is_whole() -> void:
	print("\n-- whole health --")
	var body := EntityModel.new()
	body.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.BASE, 23.0, &"body")
	body.set_hp(23.0)
	body.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.PERCENT, -0.1, &"item")
	_check("a tenth off 23 is 20", body.get_max_hp(), 20.0)
	_check("the stat sheet says so too", body.stats.get_stat(StatTypes.Stat.MAX_HP), 20.0)
	_check("and the bar follows", body.current_hp, 20.0)
	body.stats.add_modifier(StatTypes.Stat.MAX_HP, StatTypes.Modifier.PERCENT, -5.0, &"more")
	_check("never under one", body.get_max_hp(), 1.0)

	var downed := _living(5.0)
	_hit(downed, 50.0)
	_check("half of 5 stands up with 3", downed.revive(0.5), 3.0)
	var frail := _living(20.0)
	_hit(frail, 50.0)
	_check("two fifths of 20 are exactly 8", frail.revive(0.4), 8.0)

func _test_dodge_is_capped_and_only_answers_hits() -> void:
	print("\n-- dodge --")
	var lucky := _living(1000.0)
	lucky.stats.add_modifier(StatTypes.Stat.DODGE, StatTypes.Modifier.BASE, 5.0, &"test")

	# Capped in get_stat, so the STAT SHEET shows the ceiling too - a player
	# stacking dodge past it can see that they have, instead of buying nothing.
	_check("dodge is capped where the table says", lucky.stats.get_stat(StatTypes.Stat.DODGE), 0.6)

	# Damage over time is not a blow and cannot be dodged. Without this every
	# status would quietly scale with the dodge stat.
	var certain := _living(1000.0)
	certain.stats.add_modifier(StatTypes.Stat.DODGE, StatTypes.Modifier.BASE, 1.0, &"test")
	certain.rng = RunRandom.new(4)

	var bleed := DamageEvent.new()
	bleed.amount = 20.0
	bleed.damage_type = StatTypes.DamageType.BLEED
	_check("a bleed tick cannot be dodged", certain.apply_damage(bleed), 20.0)

	# A hit at the cap is avoided 60% of the time, so over many swings some land
	# and some do not. Asserting the RANGE rather than a count keeps this from
	# breaking when the RNG stream shifts for an unrelated reason.
	var landed := 0
	for i in 200:
		var swing := DamageEvent.new()
		swing.amount = 1.0
		swing.damage_type = StatTypes.DamageType.MELEE
		if certain.apply_damage(swing) > 0.0:
			landed += 1
	_check_bool("some blows still land at the cap", landed > 0, true)
	_check_bool("and many do not", landed < 200, true)
	_check_bool("the dodges were tallied", certain.counters.get_value(CounterTypes.Counter.DODGES) > 0, true)

## ORDER, asserted rather than assumed. Flat absorption happens first and armor
## takes its share of what remains; the other way round would charge armor
## against damage an effect had already removed.
func _test_armor_takes_a_share_of_what_is_left() -> void:
	print("\n-- absorb then reduce --")
	var target := _armoured(15.0)

	var event := DamageEvent.new()
	event.amount = 100.0
	event.damage_type = StatTypes.DamageType.MELEE
	# As though an effect had soaked a flat 20 during TAKE_DAMAGE.
	event.absorbed = 20.0

	# 80 remain, armor halves them, so 40 land - not 30, which is what taking
	# half of the original 100 and then the flat 20 would give.
	_check("armor halves the remainder", target.apply_damage(event), 40.0)

## Against the AUTHORED file, because riot_shield has been documented as
## decorative since it was written - it granted ARMOR, ARMOR did nothing, and
## the item displayed perfectly while changing not one number in a fight.
func _test_the_riot_shield_finally_does_something() -> void:
	print("\n-- riot shield --")
	var shield := load("res://content/old/items/riot_shield.tres") as ItemData
	_check_bool("it loads", shield != null, true)

	var bare := _living(1000.0)
	var guarded := _living(1000.0)
	guarded.add_item(shield)

	var without := _hit(bare, 100.0)
	var with := _hit(guarded, 100.0)
	_check_bool("wearing it reduces the blow", with < without, true)

	# The exact figure follows from the curve and the item's authored ARMOR, so
	# retuning either shows up here rather than in a play-test six weeks later.
	var armor := guarded.stats.get_stat(StatTypes.Stat.ARMOR)
	_check("by exactly what the curve says, in whole points", with,
		StatTypes.whole_damage(100.0 * (1.0 - StatTypes.armor_reduction(armor))))

func _test_lifesteal_is_a_chance_of_one_point() -> void:
	print("\n-- lifesteal --")
	var thief := _living(200.0)
	thief.rng = RunRandom.new(5)
	thief.stats.add_modifier(StatTypes.Stat.LIFESTEAL, StatTypes.Modifier.BASE, 1.0, &"item")
	thief.set_hp(100.0)
	_hit(_living(1000.0), 40.0, thief)
	_check("a certain steal gives one point", thief.current_hp, 101.0)
	_hit(_living(1000.0), 400.0, thief)
	_check("a heavier blow gives no more", thief.current_hp, 102.0)
	thief.stats.add_modifier(StatTypes.Stat.LIFESTEAL, StatTypes.Modifier.FLAT, 1.0, &"more")
	_hit(_living(1000.0), 40.0, thief)
	_check("past 100% there is a second", thief.current_hp, 104.0)

	var lucky := _living(5000.0)
	lucky.rng = RunRandom.new(5)
	lucky.stats.add_modifier(StatTypes.Stat.LIFESTEAL, StatTypes.Modifier.BASE, 0.05, &"item")
	lucky.set_hp(1000.0)
	var target := _living(1000000.0)
	for blow in 2000:
		_hit(target, 1.0, lucky)
	var gained := lucky.current_hp - 1000.0
	_check_bool("5%% heals about one hit in twenty (%d of 2000)" % gained, gained > 70.0 and gained < 130.0, true)

	# HITS only. A bleed applied once would otherwise heal its applier for the
	# whole duration, and every status would quietly become a healing item.
	thief.set_hp(100.0)
	var tick := DamageEvent.new()
	tick.source = thief
	tick.amount = 40.0
	tick.damage_type = StatTypes.DamageType.BLEED
	_living(1000.0).apply_damage(tick)
	_check("a bleed tick steals nothing", thief.current_hp, 100.0)

func _test_regeneration_pays_whole_points() -> void:
	print("\n-- regeneration --")
	var mender := _living(200.0)
	mender.stats.add_modifier(StatTypes.Stat.HP_REGEN, StatTypes.Modifier.BASE, 4.0, &"item")
	mender.set_hp(100.0)
	var heals: Array[float] = []
	mender.hp_changed.connect(func(now: float, _most: float) -> void: heals.append(now))

	# One point is 1 HP every 20 seconds, so four are 1 HP every 5: paid as one
	# whole HP, never as fractions of it.
	for i in 299:
		mender.tick_regen(1.0 / 60.0)
	_check("nothing just before five seconds", mender.current_hp, 100.0)
	mender.tick_regen(1.0 / 30.0)
	_check("four points heal exactly 1 HP in five", mender.current_hp, 101.0)
	_check_int("in one heal", heals.size(), 1)

	# Losing the item must not pay out what was never earned.
	for i in 240:
		mender.tick_regen(1.0 / 60.0)
	mender.stats.remove_all_from_source(&"item")
	mender.tick_regen(1.0 / 60.0)
	mender.stats.add_modifier(StatTypes.Stat.HP_REGEN, StatTypes.Modifier.BASE, 4.0, &"item")
	mender.tick_regen(2.0)
	_check("the debt was cleared while the stat was zero", mender.current_hp, 101.0)

	# A corpse does not regenerate. Standing up goes through revive() alone.
	var corpse := _living(50.0)
	corpse.stats.add_modifier(StatTypes.Stat.HP_REGEN, StatTypes.Modifier.BASE, 5.0, &"item")
	_hit(corpse, 100.0)
	_check_bool("it is down", corpse.is_alive, false)
	corpse.tick_regen(2.0)
	_check("and stays down", corpse.current_hp, 0.0)

## The last of the items documented as decorative. bloodstone granted LIFESTEAL,
## LIFESTEAL did nothing, and the item read perfectly while changing no number.
func _test_the_bloodstone_finally_does_something() -> void:
	print("\n-- bloodstone --")
	var stone := load("res://content/old/items/bloodstone.tres") as ItemData
	_check_bool("it loads", stone != null, true)

	var wearer := _living(200.0)
	wearer.add_item(stone)
	wearer.set_hp(50.0)

	var share := wearer.stats.get_stat(StatTypes.Stat.LIFESTEAL)
	_check_bool("it grants some lifesteal", share > 0.0, true)

	wearer.rng = RunRandom.new(5)
	for blow in ceili(10.0 / share):
		_hit(_living(1000.0), 100.0, wearer)
	_check_bool("and the wearer heals sooner or later", wearer.current_hp > 50.0, true)

# --- merging ----------------------------------------------------------------

## A family as a chain: I -> II -> III, top tier upgrades into nothing.
func _make_family(tags: Array[StringName], links: int = 3) -> Array[WeaponData]:
	var chain: Array[WeaponData] = []
	for i in links:
		var link := _make_tagged_weapon(tags)
		link.display_key = "W_%d" % (i + 1)
		link.tier = mini(4, i + 1)
		chain.append(link)
	for i in links - 1:
		chain[i].upgrades_into = chain[i + 1]
	return chain

func _test_merging_two_copies_frees_a_slot() -> void:
	print("\n-- merging --")
	var chain := _make_family([&"gun"] as Array[StringName])
	var holder := _living(100.0)
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"body")

	holder.add_weapon(chain[0])
	_check_bool("one copy cannot merge", holder.can_merge_weapon(chain[0]), false)

	holder.add_weapon(chain[0])
	_check_bool("two can", holder.can_merge_weapon(chain[0]), true)
	_check_bool("and it goes through", holder.merge_weapon(chain[0]), true)

	_check_int("two became one", holder.weapons.size(), 1)
	_check_int("no copies of tier I are left", holder.weapon_count(chain[0]), 0)
	_check_int("and it is tier II", holder.weapon_count(chain[1]), 1)

	# The top of the chain is a perfectly good weapon that simply stops here.
	holder.add_weapon(chain[2])
	holder.add_weapon(chain[2])
	_check_bool("the top tier cannot merge further", holder.can_merge_weapon(chain[2]), false)
	_check_bool("and refuses when asked", holder.merge_weapon(chain[2]), false)
	_check_int("so both copies stay", holder.weapon_count(chain[2]), 2)

	# DUPLICATES ARE CARRIED, which is the whole reason a class set is
	# reachable: four copies of one weapon is four toward its tag.
	var loaded := _living(100.0)
	loaded.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 6.0, &"body")
	for i in 4:
		loaded.add_weapon(chain[0])
	_check_int("four copies are four weapons", loaded.weapons.size(), 4)
	_check_int("and four toward the tag", loaded.weapon_tag_count(&"gun"), 4)

func _test_a_full_rack_takes_a_purchase_only_when_it_merges() -> void:
	print("\n-- a full rack --")
	var chain := _make_family([&"gun"] as Array[StringName])
	var other := _make_tagged_weapon([&"gun"] as Array[StringName])

	var holder := _living(100.0)
	holder.stats.add_modifier(StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, 2.0, &"body")
	holder.add_weapon(chain[0])
	holder.add_weapon(other)
	_check_bool("the rack is full", holder.has_free_weapon_slot(), false)

	# Something new has nowhere to go.
	_check_bool("a stranger is refused", holder.can_take_weapon(_make_tagged_weapon([] as Array[StringName])), false)

	# A duplicate of something upgradeable merges instead of overflowing.
	_check_bool("a duplicate is accepted", holder.can_take_weapon(chain[0]), true)
	_check_bool("and lands", holder.take_weapon(chain[0]), true)
	_check_int("the rack is still two weapons", holder.weapons.size(), 2)
	_check_int("no tier I left", holder.weapon_count(chain[0]), 0)
	_check_int("one tier II gained", holder.weapon_count(chain[1]), 1)

	# A duplicate of a TOP-tier weapon has nothing to merge into, so a full rack
	# refuses it like anything else. `other` has no upgrade at all.
	_check_bool("a duplicate with no next tier is refused", holder.can_take_weapon(other), false)
	_check_bool("and does not land", holder.take_weapon(other), false)
	_check_int("nothing was added", holder.weapons.size(), 2)

# --- the four items that used to be decorative ------------------------------

## REGRESSION, against the AUTHORED files rather than against fixtures.
##
## Four items moved a number in the stat sheet and changed nothing about a shot,
## because only MELEE_DAMAGE and RANGED_DAMAGE ever crossed from a holder to
## their weapon. Written against content/ on purpose: a fixture proving the
## mechanism works would have passed the whole time this bug was live.
func _test_the_authored_items_that_were_decorative_now_work() -> void:
	print("\n-- the decorative four --")
	var wielder := _living(100.0)
	var weapon := WeaponModel.new()
	weapon.rng = RunRandom.new(7)
	weapon.set_wielder(wielder)
	# A spread of its own to be reduced. An item granting -20% of a stat needs
	# something to take a fifth OF.
	weapon.stats.add_modifier(StatTypes.Stat.SPREAD_ANGLE, StatTypes.Modifier.BASE, 3.0, &"weapon")

	var before_crit := weapon.combined_stat(StatTypes.Stat.CRIT_CHANCE)
	var before_speed := weapon.combined_stat(StatTypes.Stat.ATTACK_SPEED)
	var before_spread := weapon.combined_stat(StatTypes.Stat.SPREAD_ANGLE)

	var lucky_charm := load("res://content/old/items/lucky_charm.tres") as ItemData
	var sights := load("res://content/items/machined_sights.tres") as ItemData
	_check_bool("both items load", lucky_charm != null and sights != null, true)

	wielder.add_item(lucky_charm)
	_check_bool(
		"lucky_charm reaches the weapon's crit",
		weapon.combined_stat(StatTypes.Stat.CRIT_CHANCE) > before_crit, true
	)

	# pyrojoy is NOT tested through add_item: its attack speed comes from
	# EffectStatPerWorldCount, which only contributes on a tick with burning
	# enemies in the census. What the fix owes it is that a PERCENT modifier on
	# the holder reaches the weapon at all, so that is what is asserted.
	wielder.stats.add_modifier(
		StatTypes.Stat.ATTACK_SPEED, StatTypes.Modifier.PERCENT, 0.1, &"burning"
	)
	_check(
		"a percentage on the holder multiplies the weapon's rate",
		weapon.combined_stat(StatTypes.Stat.ATTACK_SPEED), before_speed * 1.1
	)

	wielder.add_item(sights)
	# Spread is a stat where LOWER is better, so the item lowers it. Asserting
	# "it moved" rather than "it grew" is the whole reason higher_is_better
	# exists elsewhere.
	#
	# It also only works because a holder's PERCENT is applied to the WEAPON's
	# value. The item is -20% SPREAD_ANGLE and the holder's own spread is zero,
	# so reading their total would give a fifth of nothing.
	_check("the weapon's own spread was 3.0", before_spread, 3.0)
	_check(
		"machined_sights takes a fifth off the weapon's spread",
		weapon.combined_stat(StatTypes.Stat.SPREAD_ANGLE), 2.4
	)

	# The other half of the same bug: a holder carrying nothing must leave a
	# weapon exactly as it was. ATTACK_SPEED floors at 0.05, so before every
	# entity was seeded with its neutral this would have read a twentieth.
	var empty_handed := _living(100.0)
	var untouched := WeaponModel.new()
	untouched.set_wielder(empty_handed)
	_check("an empty-handed holder slows nothing", untouched.combined_stat(StatTypes.Stat.ATTACK_SPEED), 1.0)
	_check("and a fresh entity reads its neutral", empty_handed.stats.get_stat(StatTypes.Stat.ATTACK_SPEED), 1.0)

# --- who is playing ---------------------------------------------------------

func _test_a_device_joins_once_and_the_keyboard_is_a_device() -> void:
	print("\n-- joining --")
	var roster := PlayerRoster.new()

	_check_int("nobody has joined yet", roster.count(), 0)
	_check_bool("the keyboard may join", roster.join(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_bool("the first pad may join", roster.join(0), true)
	_check_int("both are in", roster.count(), 2)

	# "Only one player on the keyboard" is NOT a rule of its own. It falls out of
	# a device joining once, because the keyboard is one device - which is the
	# whole reason the old keyboard-plus-pad-0 arrangement needed a special case.
	_check_bool("the keyboard cannot join twice", roster.join(PlayerRoster.KEYBOARD_DEVICE), false)
	_check_bool("nor can a pad already in", roster.join(0), false)
	_check_int("nothing was added", roster.count(), 2)

	# Join order is player order, everywhere downstream.
	_check_int("first to press is P1", roster.index_of(PlayerRoster.KEYBOARD_DEVICE), 0)
	_check_int("second is P2", roster.index_of(0), 1)
	_check_int("a device that never joined has no index", roster.index_of(3), -1)

	_check_bool("a third fits", roster.join(1), true)
	_check_bool("and a fourth", roster.join(2), true)
	_check_bool("the roster is full at four", roster.is_full(), true)
	_check_bool("a fifth is refused", roster.join(3), false)
	_check_int("four is the ceiling", roster.count(), PlayerRoster.MAX_PLAYERS)

func _test_leaving_closes_the_gap_rather_than_leaving_a_hole() -> void:
	print("\n-- leaving --")
	var roster := PlayerRoster.new()
	roster.join(PlayerRoster.KEYBOARD_DEVICE)
	roster.join(0)
	roster.join(1)

	_check_bool("the middle player leaves", roster.leave(0), true)
	_check_int("two are left", roster.count(), 2)

	# Every layout downstream is driven by the player COUNT: a hole would leave
	# an empty HUD corner and a shop panel nobody drives.
	_check_int("the keyboard is still P1", roster.index_of(PlayerRoster.KEYBOARD_DEVICE), 0)
	_check_int("the third player moved up into P2", roster.index_of(1), 1)

	_check_bool("leaving twice does nothing", roster.leave(0), false)
	_check_bool("a freed slot can be rejoined", roster.join(0), true)
	_check_int("and lands at the end", roster.index_of(0), 2)

	# What the run is actually handed, and it must be a COPY: a run editing the
	# roster it was given would rewrite the lobby behind its back.
	var handed := roster.to_player_devices()
	handed.append(99)
	_check_int("the roster is unchanged by its reader", roster.count(), 3)

# --- what a purchase costs --------------------------------------------------

func _test_currency_gain_scales_earnings_and_never_spending() -> void:
	print("\n-- currency gain --")
	var earner := _living(100.0)
	earner.stats.add_modifier(
		StatTypes.Stat.CURRENCY_GAIN, StatTypes.Modifier.FLAT, 0.3, &"prospector"
	)

	earner.add_currency(10)
	_check_int("a payout is worth 30% more", earner.get_currency(), 13)
	# The tally moves with the balance: it is what "for every 500 earned" hangs
	# on, and crediting the pre-bonus figure would hide the stat from exactly
	# the effects that count earnings.
	_check_int(
		"and the lifetime tally is credited the same figure",
		earner.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED), 13
	)

	# Spending arrives at the SAME call with a negative amount. A bonus that
	# also inflated prices would be a curse wearing a bonus's name.
	earner.add_currency(-13)
	_check_int("spending is not scaled", earner.get_currency(), 0)
	_check_int(
		"and never credits earnings",
		earner.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED), 13
	)

	# Floored on the STAT rather than clamped in add_currency, so the stat sheet
	# shows the same number the arithmetic uses.
	var cursed := _living(100.0)
	cursed.stats.add_modifier(
		StatTypes.Stat.CURRENCY_GAIN, StatTypes.Modifier.FLAT, -3.0, &"curse"
	)
	_check("the stat floors at -100%", cursed.stats.get_stat(StatTypes.Stat.CURRENCY_GAIN), -1.0)
	cursed.add_currency(50)
	_check_int("so a payout is worth nothing rather than costing money", cursed.get_currency(), 0)

	# A refund goes to CURRENCY directly and must stay out of this entirely, or
	# buying and selling with a currency bonus prints money.
	var shop := _make_shop()
	var trader := _make_buyer(0)
	trader.stats.add_modifier(
		StatTypes.Stat.CURRENCY_GAIN, StatTypes.Modifier.FLAT, 0.3, &"prospector"
	)
	var item := _make_priced_item("REFUND", 1, 100)
	trader.add_item(item)
	_check_bool("the sale goes through", shop.sell(trader, item), true)
	_check_int("a refund is half the authored price and no more", trader.get_currency(), 50)

func _test_a_price_effect_discounts_by_kind_and_switches_the_payment() -> void:
	print("\n-- priced by an effect --")
	var shop := _make_shop()
	var item := _make_priced_item("PRICED", 1, 100)
	var weapon := _make_weapon("PRICED_W", 1, 100)

	var buyer := _make_buyer(500)
	var discount := EffectPriceModifier.new()
	discount.price_share = 0.8
	discount.applies_to = EffectPriceModifier.Applies.ITEMS
	buyer.effects.register(EffectInstance.new(discount, &"discount"))

	_check_int("an item is a fifth cheaper", shop.quote(buyer, item).price, 80)
	# The kind filter is why this is ONE class rather than two: "weapons cost
	# more" and "items cost less" are the same sentence with a different subject.
	_check_int("a weapon is untouched by an items-only discount", shop.quote(buyer, weapon).price, 100)

	# Stacks MULTIPLY. Additive stacking would reach free at five copies and
	# then start paying the buyer, which the shop's own clamp would hide.
	var doubled := _make_buyer(500)
	var stacked := EffectInstance.new(discount, &"discount")
	stacked.stacks = 2
	doubled.effects.register(stacked)
	_check_int("two copies compound rather than add", shop.quote(doubled, item).price, 64)

	var payer := _make_buyer(500)
	var blood := EffectPriceModifier.new()
	blood.uses_stat_payment = true
	blood.payment_stat = StatTypes.Stat.MAX_HP
	blood.payment_rate = 0.5
	var blood_instance := EffectInstance.new(blood, &"blood")
	blood_instance.stacks = 2
	payer.effects.register(blood_instance)

	var quoted := shop.quote(payer, item)
	_check_bool("the buyer is switched onto a stat", quoted.uses_stat_payment, true)
	_check_int("which stat is the effect's business too", quoted.pay_with_stat, StatTypes.Stat.MAX_HP)
	# The EXCHANGE RATE lives in the effect, and is applied ONCE whatever the
	# stack count - two copies of "pay in HP" is still one payment, and
	# compounding it would make the second copy a discount.
	_check_int("the rate converts once, not once per stack", quoted.price, 50)

	# A reroll goes through the same pipeline, which is the whole reason it was
	# moved onto it: "you pay for everything in blood" must not leave the one
	# price on the screen that is still money.
	# The CACHED quote the screen reads, not just the freshly computed one. It
	# is refreshed by every path that can change what a reroll costs - opening,
	# rerolling, buying, and SELLING, because selling can take away the very
	# effect that priced it. Missing one leaves a stale number on screen.
	var trader := _make_buyer(500)
	var discount_item := _make_priced_item("DISCOUNTER", 1, 10)
	var seller_effect := EffectPriceModifier.new()
	seller_effect.price_share = 0.5
	discount_item.dynamic_effects = [seller_effect]

	var rng_sell := RunRandom.new(77)
	shop.open(trader, 1, rng_sell)
	_check_int("the reroll starts at its authored cost", shop.reroll_price, 5)

	trader.add_item(discount_item)
	shop.sell(trader, discount_item)
	_check_int("selling the discounter puts the reroll back up", shop.reroll_price, 5)

	trader.add_item(discount_item)
	shop.open(trader, 1, rng_sell)
	_check_int("and holding one halves it", shop.reroll_price, 3)
	shop.sell(trader, discount_item)
	_check_int("selling it refreshes the cached quote", shop.reroll_price, 5)

	var reroll := shop.quote_reroll(payer)
	_check_bool("and so does the reroll", reroll.uses_stat_payment, true)
	_check_bool("which knows it is not a purchase", reroll.is_reroll, true)
	_check_bool("and has no entry to be a kind of", reroll.entry == null, true)

	# A KIND filter is a statement about what is being bought, so it must not
	# reach the reroll at all - otherwise "items cost 20% less" quietly reprices
	# a thing that is not an item.
	_check_int(
		"an items-only effect leaves the reroll alone",
		shop.quote_reroll(buyer).price, shop.reroll_cost()
	)

## The authored file, asserted rather than a hand-built copy of it. Two of these
## exist already (riot_shield, bloodstone) and both caught a real gap between
## what a .tres says and what the engine does with it.
func _test_the_blood_bank_pays_for_everything_in_blood() -> void:
	print("\n-- blood bank --")
	var character: CharacterData = load("res://content/old/characters/blood_bank.tres")
	if character == null:
		_failed += 1
		printerr("  FAIL  blood_bank did not load")
		return

	var buyer := EntityModel.new(character)
	buyer.add_currency(500)
	var shop := _make_shop()

	var item_quote := shop.quote(buyer, _make_priced_item("ITEM", 1, 40))
	_check_bool("an item is paid for in a stat", item_quote.uses_stat_payment, true)
	_check_int("at the authored rate of 0.06", item_quote.price, 2)

	# EVERYTHING, weapons included. Max HP is this character's currency, so a
	# kind it could not buy with blood would be a kind it could barely buy at
	# all - its money only pays for rerolls.
	var weapon_quote := shop.quote(buyer, _make_weapon("WEAPON", 1, 40))
	_check_bool("and so is a weapon", weapon_quote.uses_stat_payment, true)
	_check_int("at the same rate", weapon_quote.price, 2)

	# End to end, through the shop rather than through quote(): the pool here is
	# items only, so the first offer is one.
	var rng := RunRandom.new(4242)
	shop.open(buyer, 1, rng)
	var hp_before := buyer.get_max_hp()
	var currency_before := buyer.get_currency()
	var price := shop.offers[0].price

	_check_bool("the purchase goes through", shop.buy(buyer, 0), true)
	_check_int("currency is untouched", buyer.get_currency(), currency_before)
	_check("max HP paid for it", buyer.get_max_hp(), hp_before - float(price))

	# Rerolling too. "Everything" has to include the one price that used to be
	# decided by arithmetic instead of by the pipeline.
	_check_bool("the reroll is quoted in blood as well", shop.reroll_uses_stat_payment, true)
	var hp_before_reroll := buyer.get_max_hp()
	var reroll_price := shop.reroll_price
	_check_bool("the reroll goes through", shop.reroll(buyer, rng), true)
	_check_int("and it too left the money alone", buyer.get_currency(), currency_before)
	_check("paying for it in blood", buyer.get_max_hp(), hp_before_reroll - float(reroll_price))
	# A shrinking MAX_HP has to drag current_hp down with it, or the buyer walks
	# around above their own maximum. This is the first content that shrinks it.
	_check_bool("and current health is clamped to the new maximum", buyer.current_hp <= buyer.get_max_hp(), true)

func _test_the_model_applies_exactly_the_slot_modifiers_the_data_names() -> void:
	print("\n-- slots as modifiers --")
	var character := CharacterData.new()
	character.weapon_slots = 5
	character.shop_slots = 7

	var model := EntityModel.new(character)
	_check("the rack is what the chassis says", model.stats.get_stat(StatTypes.Stat.WEAPON_SLOTS), 5.0)
	_check("and so is the shop", model.stats.get_stat(StatTypes.Stat.SHOP_SLOTS), 7.0)

	# The regression this guards: the rule "a slot count IS a BASE modifier on
	# its stat" used to live inside EntityModel, so any screen wanting to
	# describe a chassis had to know it a second time. Asserting the two agree
	# is asserting there is still only one copy of it.
	var named := character.slot_modifiers()
	_check_int("the data names both of them", named.size(), 2)
	for modifier in named:
		_check_int(
			"a named modifier is a BASE one", modifier.modifier_type, StatTypes.Modifier.BASE
		)
		_check(
			"and the model applies exactly it",
			model.stats.get_stat(modifier.stat), modifier.value
		)

# --- what they are playing --------------------------------------------------

## Three named chassis, so an assertion can say WHICH one a player ended up on
## rather than only that the number moved.
func _make_catalogue(names: Array) -> CharacterSet:
	var set_data := CharacterSet.new()
	var built: Array[CharacterData] = []
	for key in names:
		var character := CharacterData.new()
		character.display_key = str(key)
		built.append(character)
	set_data.characters = built
	return set_data

func _test_a_default_pick_prefers_a_chassis_nobody_is_on() -> void:
	print("\n-- default picks --")
	var roster := PlayerRoster.new()
	roster.catalogue = _make_catalogue(["ALPHA", "BETA", "GAMMA"])

	roster.join(PlayerRoster.KEYBOARD_DEVICE)
	roster.join(0)
	roster.join(1)

	# Four players and eight characters is the real case, and the point is that
	# the common one - everybody on something different - costs nobody a press.
	_check_int("P1 defaults to the first chassis", roster.pick_of(0), 0)
	_check_int("P2 does not double up on it", roster.pick_of(1), 1)
	_check_int("nor does P3", roster.pick_of(2), 2)

	# A DEFAULT, not a rule: past the end of the catalogue somebody has to share,
	# and the seat number decides who with rather than an arbitrary first entry.
	roster.join(2)
	_check_int("the fourth player shares, because there is nothing left", roster.pick_of(3), 0)

	var chosen := roster.to_player_characters()
	_check_int("one character per player, in player order", chosen.size(), 4)
	_check_bool("and P3 really holds the third", chosen[2].display_key == "GAMMA", true)

func _test_leaving_takes_that_player_s_character_with_it() -> void:
	print("\n-- leaving with a character --")
	var roster := PlayerRoster.new()
	roster.catalogue = _make_catalogue(["ALPHA", "BETA", "GAMMA"])
	roster.join(PlayerRoster.KEYBOARD_DEVICE)
	roster.join(0)
	roster.join(1)

	# The regression this test exists for: devices and picks are two lists that
	# must agree, and a leave that closes the gap in one and not the other hands
	# the player who moved up somebody else's chassis while they keep their pad.
	roster.leave(0)

	_check_int("two are left", roster.count(), 2)
	_check_bool("the keyboard kept its own", roster.character_for_device(PlayerRoster.KEYBOARD_DEVICE).display_key == "ALPHA", true)
	_check_bool("and the pad that moved up kept ITS own", roster.character_for_device(1).display_key == "GAMMA", true)
	_check_int("the emptied slot holds no pick at all", roster.pick_of(2), -1)

	# Which is also what a rejoin has to see: the freed BETA, not a third ALPHA.
	roster.join(0)
	_check_bool("a rejoining player takes what nobody is on", roster.character_for_device(0).display_key == "BETA", true)

func _test_selecting_wraps_and_two_players_may_share_a_chassis() -> void:
	print("\n-- selecting --")
	var roster := PlayerRoster.new()
	roster.catalogue = _make_catalogue(["ALPHA", "BETA", "GAMMA"])
	roster.join(PlayerRoster.KEYBOARD_DEVICE)
	roster.join(0)

	_check_bool("stepping forward answers yes", roster.select_next(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_int("P1 moved one along", roster.pick_of(0), 1)
	_check_int("and nobody else moved", roster.pick_of(1), 1)

	# Wrapping in both directions. A list with ends to fall off makes the last
	# character harder to reach than the first for no reason a player could name.
	roster.select_next(PlayerRoster.KEYBOARD_DEVICE)
	roster.select_next(PlayerRoster.KEYBOARD_DEVICE)
	_check_int("forward wraps to the start", roster.pick_of(0), 0)
	_check_bool("stepping back answers yes", roster.select_previous(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_int("and back wraps to the end", roster.pick_of(0), 2)

	# Duplicates are allowed on purpose - see the character list. Forbidding them
	# means answering what four players do with two authored characters.
	roster.select_previous(PlayerRoster.KEYBOARD_DEVICE)
	_check_int("two players may sit on one chassis", roster.pick_of(0), 1)
	_check_int("without displacing the other", roster.pick_of(1), 1)

	_check_bool("a device nobody joined on selects nothing", roster.select_next(7), false)

	# The signal the lobby redraws on. Deliberately NOT `changed`: the lobby
	# rebuilds its input list on that one, from inside a loop over that very
	# list, and stepping a selection would mutate the array being iterated.
	var beats: Array[int] = [0]
	roster.selection_changed.connect(func() -> void: beats[0] += 1)
	roster.changed.connect(func() -> void: beats[0] += 100)
	roster.select_next(0)
	_check_int("selecting reports selection_changed and nothing else", beats[0], 1)

func _test_no_catalogue_means_the_run_keeps_its_own_character() -> void:
	print("\n-- no catalogue --")
	var roster := PlayerRoster.new()
	roster.join(PlayerRoster.KEYBOARD_DEVICE)

	# main.tscn is still launchable on its own, and a capture run points straight
	# at it. Nothing injected has to mean "keep what you authored" rather than
	# "play as null".
	_check_int("a player joined with nothing to choose", roster.count(), 1)
	_check_bool("and holds no character", roster.character_at(0) == null, true)
	_check_int("so the run is handed one empty slot, not a null one", roster.to_player_characters().size(), 1)
	_check_bool("nothing is handed over", roster.to_player_characters()[0] == null, true)
	_check_bool("and there is nothing to step through", roster.select_next(PlayerRoster.KEYBOARD_DEVICE), false)

	# A catalogue arriving late must not leave picks pointing past its end.
	roster.catalogue = _make_catalogue(["ALPHA"])
	_check_bool("a late catalogue reaches the player already in", roster.character_at(0).display_key == "ALPHA", true)
	_check_bool("a single entry has nowhere to step to", roster.select_next(PlayerRoster.KEYBOARD_DEVICE), false)

func _test_confirming_freezes_a_cursor_and_backing_out_thaws_it() -> void:
	print("\n-- locking a chassis in --")
	var roster := PlayerRoster.new()
	roster.catalogue = _make_catalogue(["ALPHA", "BETA", "GAMMA"])
	roster.join(PlayerRoster.KEYBOARD_DEVICE)

	_check_bool("nobody starts confirmed", roster.is_confirmed(0), false)
	_check_bool("confirming answers yes", roster.confirm(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_bool("and confirming twice does not", roster.confirm(PlayerRoster.KEYBOARD_DEVICE), false)

	# The reason confirming is worth a flag at all: without the freeze somebody
	# locks one chassis, carries on browsing, and their slot shows a character
	# they will not be playing.
	_check_bool("a locked cursor refuses to move", roster.select_next(PlayerRoster.KEYBOARD_DEVICE), false)
	_check_int("and stays where it was", roster.pick_of(0), 0)

	# ONE button, two meanings, and the state says which - the same layering the
	# shop's tile menu uses for CLOSE.
	_check_bool("backing out of a lock answers yes", roster.back_out(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_bool("and returns to browsing rather than leaving", roster.has(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_bool("the cursor moves again", roster.select_next(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_int("to the next chassis", roster.pick_of(0), 1)

	# Backing out AGAIN is the one that leaves, which is what makes B a single
	# button a player never has to think about.
	_check_bool("backing out of browsing leaves", roster.back_out(PlayerRoster.KEYBOARD_DEVICE), true)
	_check_int("the lobby is empty", roster.count(), 0)
	_check_bool("and backing out of nothing does nothing", roster.back_out(PlayerRoster.KEYBOARD_DEVICE), false)

func _test_the_run_waits_for_every_joined_player_to_confirm() -> void:
	print("\n-- everybody, or nobody --")
	var roster := PlayerRoster.new()
	roster.catalogue = _make_catalogue(["ALPHA", "BETA"])

	# An empty lobby trivially satisfies "all of them agree", which would start a
	# run with no players in it.
	_check_bool("an empty lobby is not ready", roster.everyone_confirmed(), false)

	roster.join(PlayerRoster.KEYBOARD_DEVICE)
	roster.join(0)
	_check_bool("two joined and neither confirmed", roster.everyone_confirmed(), false)

	roster.confirm(PlayerRoster.KEYBOARD_DEVICE)
	_check_bool("one of two is not everybody", roster.everyone_confirmed(), false)

	roster.confirm(0)
	_check_bool("both confirmed", roster.everyone_confirmed(), true)

	# A third player arriving un-readies the lobby, which is the whole point of
	# asking every JOINED player rather than counting confirmations.
	roster.join(1)
	_check_bool("somebody joining takes it back", roster.everyone_confirmed(), false)

	# And leaving hands it back, rather than leaving a lobby nobody can start.
	roster.leave(1)
	_check_bool("and their leaving gives it back", roster.everyone_confirmed(), true)

	# The flags travel with the PLAYER, exactly as the picks do: P2 leaving must
	# not hand P3 somebody else's confirmation.
	roster.join(1)
	roster.confirm(1)
	roster.back_out(0)
	roster.leave(0)
	_check_int("two are left", roster.count(), 2)
	_check_bool("the keyboard is still locked", roster.is_confirmed(0), true)
	_check_bool("and the player who moved up kept their own lock", roster.is_confirmed(1), true)

func _test_a_grid_step_is_a_delta_the_view_chooses() -> void:
	print("\n-- landing on an entry --")
	var roster := PlayerRoster.new()
	roster.catalogue = _make_catalogue(["A", "B", "C", "D", "E", "F", "G", "H"])
	roster.join(PlayerRoster.KEYBOARD_DEVICE)

	# WHERE a nudge lands is GridCursor's answer, computed from the row the
	# cursor is in; the roster only stores it. A roster that worked it out would
	# have to know how wide the rack is drawn, which is a screen's business and
	# changes with an authored number.
	_check_bool("landing somewhere else answers yes", roster.select_index(PlayerRoster.KEYBOARD_DEVICE, 5), true)
	_check_int("and that is where the cursor is", roster.pick_of(0), 5)

	# A no-op is reported as one, so the lobby can skip the scroll-follow rather
	# than dragging a shared rack around for a press that changed nothing.
	_check_bool("landing where you already are is not a move", roster.select_index(PlayerRoster.KEYBOARD_DEVICE, 5), false)

	# Clamped rather than trusted: an index out of range would leave the panel
	# describing a character nobody can point at.
	roster.select_index(PlayerRoster.KEYBOARD_DEVICE, 99)
	_check_int("past the end lands on the last", roster.pick_of(0), 7)
	roster.select_index(PlayerRoster.KEYBOARD_DEVICE, -4)
	_check_int("before the start lands on the first", roster.pick_of(0), 0)

	# The flat stepper is still what a capture run drives, and a locked cursor
	# refuses both forms.
	_check_bool("stepping flat still works", roster.select_by(PlayerRoster.KEYBOARD_DEVICE, 3), true)
	_check_int("three entries on", roster.pick_of(0), 3)
	roster.confirm(PlayerRoster.KEYBOARD_DEVICE)
	_check_bool("a locked cursor refuses to be placed", roster.select_index(PlayerRoster.KEYBOARD_DEVICE, 1), false)
	_check_int("and has not moved", roster.pick_of(0), 3)

## A body is only shown the ones a grid says it could reach. It has to be parted
## exactly as if it had asked everybody - the grid is there for speed.
func _test_a_crowd_is_parted_as_if_everybody_were_asked() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var positions := PackedVector2Array()
	var radii := PackedFloat32Array()
	var reaches := PackedFloat32Array()
	var shoves := PackedByteArray()
	for i in 150:
		positions.append(Vector2(rng.randf_range(-400.0, 400.0), rng.randf_range(-400.0, 400.0)))
		radii.append([20.0, 24.0, 36.0, 72.0][rng.randi() % 4])
		reaches.append(radii[i] * (0.0 if i % 10 == 0 else 2.6))
		shoves.append(0 if i % 7 == 0 else 1)
	var solver := CrowdSolver.new()
	solver.gather(positions, radii, reaches, shoves)
	# Half of them have moved since, as they will have within a frame.
	for i in range(0, positions.size(), 2):
		positions[i] += Vector2.from_angle(float(i)) * 11.0
		solver.place(i, positions[i])
	var worst_steer := 0.0
	var worst_push := 0.0
	var pushed := 0
	for i in positions.size():
		var steer := Vector2.ZERO
		var push := Vector2.ZERO
		for j in positions.size():
			if i == j:
				continue
			var offset := positions[i] - positions[j]
			var distance := offset.length()
			if reaches[i] > 0.0:
				steer += offset / distance * (1.0 - clampf(distance / reaches[i], 0.0, 1.0))
			if shoves[i] and shoves[j] and distance < radii[i] + radii[j]:
				push += offset / distance * (radii[i] + radii[j] - distance)
		if push != Vector2.ZERO:
			pushed += 1
		solver.part(i)
		worst_steer = maxf(worst_steer, steer.distance_to(solver.separation))
		worst_push = maxf(worst_push, push.distance_to(solver.overlap))
	_check_bool("the crowd in this test really overlaps", pushed > 50, true)
	_check_bool("a crowd steers apart as if everybody were asked", worst_steer < 0.001, true)
	_check_bool("and is pushed out of its overlaps the same", worst_push < 0.01, true)

	solver.gather(PackedVector2Array([Vector2.ONE, Vector2.ONE]), PackedFloat32Array([24.0, 24.0]),
		PackedFloat32Array([62.0, 62.0]), PackedByteArray([1, 1]))
	solver.part(0)
	var first := solver.overlap
	solver.part(1)
	_check_bool("two on one spot are sent opposite ways",
		first.length() > 40.0 and first.is_equal_approx(-solver.overlap), true)

func _test_a_cursor_wraps_inside_its_row_and_its_column() -> void:
	print("\n-- wrapping in a rack --")
	# Twelve at four wide: three full rows.
	var total := 12
	var columns := 4

	# RIGHT from the end of a row returns to the start of THAT row, never to the
	# next one. A flat wrap reads as the cursor teleporting - you press right
	# expecting the row you are reading and land a row down, which is how
	# somebody loses their place in a rack of eighty.
	_check_int("right along a row", GridCursor.step_horizontal(1, total, columns, 1), 2)
	_check_int("right from the end wraps to the same row", GridCursor.step_horizontal(3, total, columns, 1), 0)
	_check_int("and in the middle row too", GridCursor.step_horizontal(7, total, columns, 1), 4)
	_check_int("left from the start wraps to the end of the row", GridCursor.step_horizontal(4, total, columns, -1), 7)

	# DOWN walks the column and wraps inside it, for the same reason.
	_check_int("down a column", GridCursor.step_vertical(1, total, columns, 1), 5)
	_check_int("down from the bottom wraps to the top", GridCursor.step_vertical(9, total, columns, 1), 1)
	_check_int("up from the top wraps to the bottom", GridCursor.step_vertical(2, total, columns, -1), 10)

	# One row, or one column, still has to answer.
	_check_int("a single row wraps on itself", GridCursor.step_horizontal(2, 3, 4, 1), 0)
	_check_int("a single column steps nowhere sideways", GridCursor.step_horizontal(1, 3, 1, 1), 1)
	_check_int("but still walks vertically", GridCursor.step_vertical(1, 3, 1, 1), 2)
	_check_int("an empty rack is index zero", GridCursor.step_horizontal(0, 0, 4, 1), 0)

func _test_a_ragged_last_row_wraps_among_what_is_there() -> void:
	print("\n-- a ragged last row --")
	# Ten at four wide: rows of 4, 4 and 2. The last row is where every
	# off-by-one in this kind of arithmetic lives.
	var total := 10
	var columns := 4

	_check_int("the last row holds two", GridCursor.row_length(8, total, columns), 2)
	_check_int("right in the short row wraps after the second", GridCursor.step_horizontal(9, total, columns, 1), 8)
	_check_int("and left from its start goes to the second", GridCursor.step_horizontal(8, total, columns, -1), 9)

	# A column the short row does not reach must wrap one row EARLIER, or the
	# cursor lands on an index that is not drawn and the panel describes a
	# character nobody can see.
	_check_int("column 0 reaches all three rows", GridCursor.column_length(0, total, columns), 3)
	_check_int("column 2 reaches only two", GridCursor.column_length(2, total, columns), 2)
	_check_int("down column 2 wraps at the second row", GridCursor.step_vertical(6, total, columns, 1), 2)
	_check_int("up column 2 lands on the last row that has it", GridCursor.step_vertical(2, total, columns, -1), 6)
	_check_int("while column 0 reaches the short row", GridCursor.step_vertical(4, total, columns, 1), 8)

	_check_int("three rows in all", GridCursor.row_count(total, columns), 3)
	_check_int("and one row for a rack smaller than a row", GridCursor.row_count(2, columns), 1)

func _test_the_rack_scrolls_only_when_the_cursor_would_leave_it() -> void:
	print("\n-- scrolling the rack --")
	var columns := 4
	# A cursor already on screen must not move the view. The rack is SHARED, so
	# a view that re-centred on every step would drag three other players'
	# screens around every time one of them nudged a stick.
	_check_int("a visible cursor leaves the view alone", GridCursor.scroll_to_show(5, columns, 0, 2), 0)
	_check_int("even at the bottom of the window", GridCursor.scroll_to_show(7, columns, 0, 2), 0)

	# And when it does move, it moves the LEAST it can.
	_check_int("dropping past the bottom scrolls one row", GridCursor.scroll_to_show(8, columns, 0, 2), 1)
	_check_int("rising above the top scrolls back", GridCursor.scroll_to_show(3, columns, 2, 2), 0)
	_check_int("a jump lands the row at the bottom", GridCursor.scroll_to_show(40, columns, 0, 3), 8)

	_check_int("the view cannot park past the end", GridCursor.clamp_scroll(9, 12, columns, 2), 1)
	_check_int("nor before the start", GridCursor.clamp_scroll(-3, 12, columns, 2), 0)
	_check_int("and a rack that fits never scrolls", GridCursor.clamp_scroll(2, 6, columns, 2), 0)

func _test_an_armed_enemy_gets_a_rack_to_put_it_in() -> void:
	print("\n-- an armed bug --")
	var unarmed := EnemyData.new()
	unarmed.display_key = "ENEMY_TEST"
	var plain := EntityModel.new(unarmed)
	_check("an unarmed bug has no rack", plain.stats.get_stat(StatTypes.Stat.WEAPON_SLOTS), 0.0)

	# The trap this exists for: add_weapon asks WEAPON_SLOTS exactly as it does
	# for a player, so without a seeded capacity a bug would be refused its own
	# authored gun - silently, since add_weapon returns false and nothing looks.
	var armed := EnemyData.new()
	armed.display_key = "ENEMY_TEST_ARMED"
	var spit := Armament.new()
	spit.weapon = _make_weapon("SPIT", 1, 0, 6.0)
	armed.armaments = [spit]

	var model := EntityModel.new(armed)
	_check("an armed bug gets exactly one slot", model.stats.get_stat(StatTypes.Stat.WEAPON_SLOTS), 1.0)
	_check_bool("and the weapon fits", model.add_weapon(spit.weapon), true)
	_check_int("it is carrying it", model.weapons.size(), 1)

	# Exactly what it was authored with, and no more: a bug never buys, sells or
	# merges, so a spare slot would be capacity nobody can ever use.
	_check_bool("with no room for a second", model.add_weapon(spit.weapon), false)

# --- weapons as purchasables -----------------------------------------------

func _make_weapon(key: String, tier: int, price: int, damage: float = 10.0) -> WeaponData:
	var weapon := WeaponData.new()
	weapon.display_key = key
	weapon.tier = tier
	weapon.base_price = price

	var modifier := StatModifier.new()
	modifier.stat = StatTypes.Stat.RANGED_DAMAGE
	modifier.modifier_type = StatTypes.Modifier.BASE
	modifier.value = damage
	weapon.base_stats = [modifier]
	return weapon

## A buyer with a real rack size. WEAPON_SLOTS is a stat, so a test that forgets
## to set one gets zero slots and every purchase refuses - which is correct, and
## is why the shop asks before it charges.
func _make_wielder(slots: int, currency: int = 500) -> EntityModel:
	var wielder := _living(200.0)
	wielder.stats.add_modifier(
		StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.BASE, float(slots), &"test_body"
	)
	wielder.add_currency(currency)
	return wielder

func _test_weapon_slots_cap_what_is_carried() -> void:
	print("\n-- weapon slots --")
	var wielder := _make_wielder(2)
	var pistol := _make_weapon("W_PISTOL", 1, 25)
	var blade := _make_weapon("W_BLADE", 1, 30)

	_check_int("an empty rack has the authored size", wielder.weapon_slots(), 2)
	_check_bool("the first weapon goes on", wielder.add_weapon(pistol), true)
	_check_bool("a duplicate is allowed", wielder.add_weapon(pistol), true)
	_check_int("both copies are counted", wielder.weapon_count(pistol), 2)
	_check_bool("a full rack refuses the third", wielder.add_weapon(blade), false)
	_check_int("nothing was carried past the cap", wielder.weapons.size(), 2)

	# ONE copy, not the stack. Selling one of two identical pistols must leave
	# the other one in your hands.
	_check_bool("removing takes one copy", wielder.remove_weapon(pistol), true)
	_check_int("the other copy stays", wielder.weapon_count(pistol), 1)
	_check_bool("the freed slot can be refilled", wielder.add_weapon(blade), true)

	# A slot granted by an item is an ordinary modifier, which is the whole
	# reason capacity is a stat rather than a number on the mount.
	wielder.stats.add_modifier(
		StatTypes.Stat.WEAPON_SLOTS, StatTypes.Modifier.FLAT, 1.0, &"test_item"
	)
	_check_bool("an item granting a slot makes room", wielder.add_weapon(blade), true)

func _make_weapon_shop() -> ShopManager:
	var data := ShopData.new()
	data.pool = [_make_priced_item("T1_ITEM", 1, 10)]
	data.weapon_pool = [_make_weapon("T1_GUN", 1, 25)]
	data.offer_count = 4
	data.price_per_wave = 0.0
	data.sell_ratio = 0.5
	data.allow_duplicate_offers = true
	data.base_tier_weights = PackedFloat32Array([100.0, 0.0, 0.0, 0.0])
	data.tier_weight_per_wave = PackedFloat32Array([0.0, 0.0, 0.0, 0.0])

	var shop := ShopManager.new()
	shop.data = data
	return shop

func _test_buying_a_weapon_takes_a_slot_and_selling_frees_it() -> void:
	print("\n-- buying a weapon --")
	var shop := _make_weapon_shop()
	shop.data.weapon_offer_chance = 1.0
	var buyer := _make_wielder(2, 200)
	shop.open(buyer, 1, RunRandom.new(99))

	var weapon := shop.offers[0].entry as WeaponData
	_check_bool("every slot rolled a weapon", weapon != null, true)
	_check_bool("the purchase goes through", shop.buy(buyer, 0), true)
	_check_int("it is carried", buyer.weapon_count(weapon), 1)
	_check_int("it cost what it was quoted", buyer.get_currency(), 200 - 25)

	# The same path an item takes: the shop asks the ENTRY what to do, so the
	# weapon lands in the rack rather than in the item inventory. A weapon's
	# base_stats belong to the WeaponModel, not to the wielder's StatsManager.
	_check_int("it did not land in the items", buyer.items.get_all().size(), 0)
	_check(
		"and pushed nothing into the wielder's stats",
		buyer.stats.get_stat(StatTypes.Stat.RANGED_DAMAGE), 0.0
	)

	_check_bool("it can be sold", shop.sell(buyer, weapon), true)
	_check_int("the rack is empty again", buyer.weapons.size(), 0)
	_check_int("half the authored price comes back", buyer.get_currency(), 200 - 25 + 12)

	# A refund is not earnings, exactly as for an item - otherwise buy-and-sell
	# farms every "for each 500 earned" effect for the price of the spread.
	_check_int(
		"selling credited no earnings",
		buyer.counters.get_value(CounterTypes.Counter.CURRENCY_EARNED), 200
	)

func _test_a_full_rack_refuses_the_purchase_and_keeps_the_money() -> void:
	print("\n-- a full rack --")
	var shop := _make_weapon_shop()
	shop.data.weapon_offer_chance = 1.0
	var buyer := _make_wielder(1, 500)
	shop.open(buyer, 1, RunRandom.new(7))

	_check_bool("the first weapon fits", shop.buy(buyer, 0), true)
	var before_refusal := buyer.get_currency()

	# THE MONEY MUST NOT MOVE. can_be_acquired_by is checked before the quote,
	# so a refusal cannot leave the buyer paying for something they never got.
	_check_bool("the second is refused", shop.buy(buyer, 1), false)
	_check_int("no money changed hands", buyer.get_currency(), before_refusal)
	_check_int("the rack is still one weapon", buyer.weapons.size(), 1)
	_check_bool("the offer was not marked sold", shop.offers[1].sold, false)

func _test_a_weapon_family_already_carried_is_offered_more_often() -> void:
	print("\n-- an owned family is offered more often --")
	var gun_2 := _make_weapon("GUN_II", 2, 50)
	var gun_1 := _make_weapon("GUN_I", 1, 25)
	gun_1.upgrades_into = gun_2
	var other := _make_weapon("OTHER_I", 1, 25)
	var other_2 := _make_weapon("OTHER_II", 2, 50)
	other.upgrades_into = other_2

	_check_bool("tier I shares a family with its tier II", gun_1.shares_family_with(gun_2), true)
	_check_bool("and the other way round", gun_2.shares_family_with(gun_1), true)
	_check_bool("two chains are not one family", gun_1.shares_family_with(other_2), false)

	var shop := _make_weapon_shop()
	shop.data.weapon_pool = [gun_1, other]
	shop.data.weapon_offer_chance = 1.0
	shop.data.offer_count = 1

	# Counted over many single-slot shops, the share of GUN_I among two tier I
	# weapons: the chance, plus half of what is left over.
	var share := func(buyer: EntityModel, chance: float) -> float:
		shop.data.owned_family_chance = chance
		var rng := RunRandom.new(31337)
		var hits := 0
		for attempt in 3000:
			shop.open(buyer, 1, rng)
			if shop.offers[0].entry == gun_1:
				hits += 1
		return hits / 3000.0

	var empty := _make_wielder(6, 0)
	_check_bool("nothing owned: an even draw", absf(share.call(empty, 0.4) - 0.5) < 0.04, true)

	# Owning the TIER II counts: the family, not the exact weapon.
	var holder := _make_wielder(6, 0)
	holder.add_weapon(gun_2)
	_check_bool("its family owned: the chance on top", absf(share.call(holder, 0.4) - 0.7) < 0.04, true)
	_check_bool("a chance of 0 switches the preference off", absf(share.call(holder, 0.0) - 0.5) < 0.04, true)

	# Three copies against one of the other: three times in four it is theirs.
	holder.add_weapon(gun_2)
	holder.add_weapon(gun_1)
	holder.add_weapon(other)
	_check_bool("the family carried most is fed most", absf(share.call(holder, 1.0) - 0.75) < 0.04, true)

## Each weapon held of an item's class makes the item likelier inside its tier, up
## to a ceiling: at 0.1 and 0.5 the sixth weapon adds nothing any more.
func _test_items_of_the_class_held_are_offered_more_often() -> void:
	print("\n-- the shop leans towards the class held --")
	var red := _make_weapon("RED", 1, 25)
	red.tags = [&"red"]
	var blue := _make_weapon("BLUE", 1, 25)
	blue.tags = [&"blue"]

	var shop := _make_weapon_shop()
	var red_item := _make_priced_item("RED_ITEM", 1, 10)
	red_item.tags = [&"red"]
	var plain := _make_priced_item("PLAIN", 1, 10)
	shop.data.pool = [red_item, plain]
	shop.data.weapon_offer_chance = 0.0
	shop.data.offer_count = 1
	shop.data.class_item_step = 0.1
	shop.data.class_item_most = 0.5

	for expected: Array in [[0, 1.0], [1, 1.1], [5, 1.5], [6, 1.5]]:
		_check("the weight at %d weapons" % expected[0], shop.data.class_item_weight(expected[0]), expected[1])

	var holding := func(rack: Array[WeaponData]) -> EntityModel:
		var buyer := _make_wielder(6, 0)
		for weapon in rack:
			buyer.add_weapon(weapon)
		return buyer
	# The share of the red item among two of its tier, over many one-slot shops.
	var share := func(buyer: EntityModel) -> float:
		var rng := RunRandom.new(31337)
		var hits := 0
		for attempt in 4000:
			shop.open(buyer, 1, rng)
			if shop.offers[0].entry == red_item:
				hits += 1
		return hits / 4000.0
	var near := func(got: float, wanted: float) -> bool: return absf(got - wanted) < 0.03

	var nobody: EntityModel = holding.call([] as Array[WeaponData])
	var devoted: EntityModel = holding.call([red, red, red, red, red, red] as Array[WeaponData])
	_check_bool("nothing held: an even draw", near.call(share.call(nobody), 0.5), true)
	_check_bool("another class held: still even", near.call(share.call(holding.call([blue, blue] as Array[WeaponData])), 0.5), true)
	_check_bool("six held: 1.5 against 1", near.call(share.call(devoted), 0.6), true)
	shop.data.class_item_step = 1.0
	shop.data.class_item_most = 9.0
	_check_bool("three held at a step of 1: 4 against 1", near.call(share.call(holding.call([red, red, red] as Array[WeaponData])), 0.8), true)

	# Both classes of one item: the better one, 1 + 4, and not 1 + 4 + 2.
	red_item.tags = [&"blue", &"red"]
	var both: EntityModel = holding.call([blue, blue, red, red, red, red] as Array[WeaponData])
	_check_bool("the best of two classes, not their sum", near.call(share.call(both), 5.0 / 6.0), true)

	# One weapon of each class: every class gains the same, so between their items
	# nothing moves.
	red_item.tags = [&"red"]
	plain.tags = [&"blue"]
	_check_bool("a mixed rack prefers neither", near.call(share.call(holding.call([red, blue] as Array[WeaponData])), 0.5), true)
	plain.tags = []

	# Every player's own rack decides, in their own shop on the same generator.
	var other := ShopManager.new()
	other.data = shop.data
	other.player_index = 1
	var rng := RunRandom.new(77)
	var hits := [0, 0]
	for attempt in 2000:
		shop.open(devoted, 1, rng)
		other.open(nobody, 1, rng)
		hits[0] += 1 if shop.offers[0].entry == red_item else 0
		hits[1] += 1 if other.offers[0].entry == red_item else 0
	_check_bool("six red weapons: 7 against 1", near.call(hits[0] / 2000.0, 7.0 / 8.0), true)
	_check_bool("and the other player's shop does not follow", near.call(hits[1] / 2000.0, 0.5), true)

	# Tiers first: an item of a tier that is not on sale yet stays away.
	red_item.tier = 4
	_check("a rare item is not pulled in early", share.call(devoted), 0.0)
	red_item.tier = 1
	red_item.max_copies = 1
	devoted.add_item(red_item)
	_check("nor is one past its limit", share.call(devoted), 0.0)

	# Whoever holds nothing that matters is offered what they always were.
	red_item.max_copies = 0
	var rolls: Array = []
	for step: float in [0.0, 1.0]:
		shop.data.class_item_step = step
		var fresh := RunRandom.new(5)
		var seen := []
		for attempt in 50:
			shop.open(nobody, 1, fresh)
			seen.append(shop.offers[0].entry)
		rolls.append(seen)
	_check_bool("no weapon of a class, no change in the draw", rolls[0] == rolls[1], true)

func _test_the_settled_items_carry_their_class() -> void:
	var classes: WeaponClassSet = load("res://content/weapons/classes/default_classes.tres")
	var shop_data: ShopData = load("res://content/shop/default_shop.tres")
	var carried: Dictionary = {}
	var old_ones := 0
	var unknown := 0
	for item in shop_data.pool:
		for tag in item.tags:
			carried[tag] = carried.get(tag, 0) + 1
			old_ones += 1 if item.is_old() else 0
			unknown += 1 if classes.class_for_tag(tag) == null else 0
	_check_int("what waits in old/ has no class", old_ones, 0)
	_check_int("every class named is a real one", unknown, 0)
	_check_bool("the authored shop leans at all", shop_data.class_item_weight(1) > 1.0, true)
	_check_int("five bouncing items and a bridge", carried.get(&"bouncy", 0), 6)
	_check_int("five piercing items and two bridges", carried.get(&"piercing", 0), 7)

## THE SCALABILITY GUARANTEE. The mix comes from an authored chance, never from
## how much content happens to exist - so authoring ninety more weapons must not
## quietly make items rarer and invalidate every balance judgement made before.
func _test_the_offer_mix_comes_from_the_chance_not_the_pool_sizes() -> void:
	print("\n-- the offer mix --")
	var shop := _make_weapon_shop()
	# Lopsided ON PURPOSE: five weapons against one item. A merged pool would
	# offer weapons five times out of six whatever anybody intended.
	shop.data.weapon_pool = [
		_make_weapon("G1", 1, 25), _make_weapon("G2", 1, 25), _make_weapon("G3", 1, 25),
		_make_weapon("G4", 1, 25), _make_weapon("G5", 1, 25),
	]
	var buyer := _make_wielder(6, 5000)
	var rng := RunRandom.new(4242)

	shop.data.weapon_offer_chance = 0.0
	var weapons_at_zero := 0
	for attempt in 20:
		shop.open(buyer, 1, rng)
		for offer in shop.offers:
			if offer.entry is WeaponData:
				weapons_at_zero += 1
	_check_int("chance 0 offers no weapons at all", weapons_at_zero, 0)

	shop.data.weapon_offer_chance = 1.0
	var items_at_one := 0
	for attempt in 20:
		shop.open(buyer, 1, rng)
		for offer in shop.offers:
			if not (offer.entry is WeaponData):
				items_at_one += 1
	_check_int("chance 1 offers no items at all", items_at_one, 0)

	shop.data.weapon_offer_chance = 0.5
	var mixed_weapons := 0
	var mixed_items := 0
	for attempt in 20:
		shop.open(buyer, 1, rng)
		for offer in shop.offers:
			if offer.entry is WeaponData:
				mixed_weapons += 1
			else:
				mixed_items += 1
	_check_bool("half and half offers both kinds", mixed_weapons > 0 and mixed_items > 0, true)
	_check_int("every slot is filled regardless", mixed_weapons + mixed_items, 80)

	# A slot must never come back EMPTY because the kind it rolled had nothing
	# left. Weapons switched off entirely, weapons still asked for.
	shop.data.weapon_pool = []
	shop.data.weapon_offer_chance = 1.0
	shop.open(buyer, 1, rng)
	_check_int("an empty weapon pool still fills the shop", shop.offers.size(), 4)

func _test_every_purchasable_describes_itself_the_same_way() -> void:
	print("\n-- one description path --")
	var item := _make_priced_item("I", 1, 10)
	var modifier := StatModifier.new()
	modifier.stat = StatTypes.Stat.MAX_HP
	modifier.modifier_type = StatTypes.Modifier.FLAT
	modifier.value = 5.0
	item.static_stats = [modifier]

	var weapon := _make_weapon("W", 2, 25, 14.0)
	var character := CharacterData.new()
	character.display_key = "C"
	character.base_stats = [modifier]

	# The detail block, the owned strip and the offer row all read these two,
	# which is what lets one renderer draw all three without a branch.
	_check_int("an item reports its static stats", item.modifiers().size(), 1)
	_check_int("a weapon reports its base stats", weapon.modifiers().size(), 1)
	_check_int("a character reports its base stats", character.modifiers().size(), 1)

	_check_bool("an item can be sold", item.can_be_sold(), true)
	_check_bool("a weapon can be sold", weapon.can_be_sold(), true)
	# You cannot sell yourself, and it falls out of the data rather than out of
	# a branch in the renderer.
	_check_bool("a character cannot be sold", character.can_be_sold(), false)

	var wielder := _make_wielder(1, 0)
	_check_bool("an item never refuses", item.can_be_acquired_by(wielder), true)
	_check_bool("a weapon fits while there is room", weapon.can_be_acquired_by(wielder), true)
	wielder.add_weapon(weapon)
	_check_bool("and refuses once there is not", weapon.can_be_acquired_by(wielder), false)

func _test_weapon_and_item_purchases_are_tallied_apart() -> void:
	print("\n-- two tallies --")
	var shop := _make_weapon_shop()
	var buyer := _make_wielder(4, 500)

	shop.data.weapon_offer_chance = 1.0
	shop.open(buyer, 1, RunRandom.new(11))
	shop.buy(buyer, 0)

	shop.data.weapon_offer_chance = 0.0
	shop.open(buyer, 1, RunRandom.new(11))
	shop.buy(buyer, 0)

	# "For every 5 items bought" must not be fed by a weapon. A counter is a
	# number effects do arithmetic on, and one tally covering both kinds cannot
	# be un-mixed afterwards.
	_check_int(
		"the weapon landed in its own tally",
		buyer.counters.get_value(CounterTypes.Counter.WEAPONS_BOUGHT), 1
	)
	_check_int(
		"the item landed in its own",
		buyer.counters.get_value(CounterTypes.Counter.ITEMS_BOUGHT), 1
	)

# --- area damage ------------------------------------------------------------
#
# Everything here rests on EntityModel.world_position, which is written by the
# view. These tests write it themselves, exactly as the census tests do, and are
# therefore blind to a view that never writes it at all - which is what happened.
# The guard for that is the `drift` figure in the capture state line, not this
# file, and the distinction is worth remembering before trusting a green suite.

func _sided(
	position: Vector2, side: WorldTypes.Faction, maximum: float = 100.0
) -> EntityModel:
	var entity := _at(position, maximum)
	entity.faction = side
	return entity

## Registers everything with one census and hands it back, so the caller keeps it
## alive - the entities only hold a weakref to it.
func _census_of(entities: Array) -> WorldCensus:
	var census := WorldCensus.new()
	for entity in entities:
		census.register(entity as EntityModel)
	return census

## Flat by default: most of these tests are about WHO is caught, and a taper
## would make every expected number a lerp.
func _make_blast(damage: float, size: float = 100.0) -> BlastData:
	var blast := BlastData.new()
	blast.base_damage = damage
	blast.radius = size
	blast.edge_damage_share = 1.0
	return blast

func _test_a_blast_reaches_the_other_side_and_spares_its_own() -> void:
	print("\n-- area damage --")
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var player := _sided(Vector2(40.0, 0.0), WorldTypes.Faction.PLAYERS)
	var swarm_mate := _sided(Vector2(40.0, 0.0), WorldTypes.Faction.ENEMIES)
	var crate := _sided(Vector2(40.0, 0.0), WorldTypes.Faction.NEUTRAL)
	var census := _census_of([bug, player, swarm_mate, crate])

	var event := bug.detonate(_make_blast(20.0), bug.world_position)

	_check("the other side took it", player.current_hp, 80.0)
	_check("its own side did not", swarm_mate.current_hp, 100.0)
	# NEUTRAL is not the enemy of anybody. A crate that every explosion in the
	# game hurts by default is how friendly fire arrives without being decided.
	_check("and neither did the furniture", crate.current_hp, 100.0)
	_check_int("one victim", event.victims.size(), 1)
	_check("and the total says so", event.damage_dealt, 20.0)

	# The same blast with the filter opened up, which is the ONE field that
	# answers "does a bursting bug hurt other bugs" - no second code path.
	var friendly_fire := _make_blast(20.0)
	friendly_fire.reach = BlastData.Reach.EVERYTHING
	bug.detonate(friendly_fire, bug.world_position)
	_check("friendly fire is a field", swarm_mate.current_hp, 80.0)
	_check("and it does not spare the crate either", crate.current_hp, 80.0)
	_check_int("the census is still the one built here", census.count_alive(), 4)

func _test_blast_damage_tapers_towards_the_rim() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var hugging := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var halfway := _sided(Vector2(50.0, 0.0), WorldTypes.Faction.PLAYERS)
	var at_the_rim := _sided(Vector2(100.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, hugging, halfway, at_the_rim])

	var blast := _make_blast(40.0)
	blast.edge_damage_share = 0.5
	bug.detonate(blast, Vector2.ZERO)

	# Standing at the edge has to be worth something, or the only decision an
	# explosion poses is whether you are inside it.
	_check("full damage at the centre", hugging.current_hp, 60.0)
	_check("three quarters halfway out", halfway.current_hp, 70.0)
	_check("half of it at the rim", at_the_rim.current_hp, 80.0)
	_check_int("all three were caught", census.count_alive(), 4)

func _test_a_capped_blast_takes_the_nearest() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var far := _sided(Vector2(90.0, 0.0), WorldTypes.Faction.PLAYERS)
	var near := _sided(Vector2(10.0, 0.0), WorldTypes.Faction.PLAYERS)
	var middle := _sided(Vector2(50.0, 0.0), WorldTypes.Faction.PLAYERS)
	# Registered furthest first on purpose: an uncapped blast hits the same set
	# whatever order it walks, so only a cap can expose an unsorted one.
	var census := _census_of([bug, far, near, middle])

	var blast := _make_blast(30.0)
	blast.max_targets = 2
	var event := bug.detonate(blast, Vector2.ZERO)

	_check_int("exactly two", event.victims.size(), 2)
	_check("the nearest was caught", near.current_hp, 70.0)
	_check("and the second nearest", middle.current_hp, 70.0)
	_check("the far one was not", far.current_hp, 100.0)
	_check_int("nothing was freed", census.count_alive(), 4)

func _test_area_size_scales_the_radius() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var outside := _sided(Vector2(120.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, outside])

	var blast := _make_blast(10.0)
	var missed := bug.detonate(blast, Vector2.ZERO)
	_check("out of reach", outside.current_hp, 100.0)
	_check("the authored radius", missed.radius, 100.0)

	# An ordinary PERCENT modifier on an ordinary stat. BlastData never learns
	# that "+50% explosion size" exists, which is the whole reason it is a stat.
	bug.stats.add_modifier(
		StatTypes.Stat.AREA_SIZE, StatTypes.Modifier.PERCENT, 0.5, &"bigger_bang"
	)
	var caught := bug.detonate(blast, Vector2.ZERO)
	_check("half again as wide", caught.radius, 150.0)
	_check("and it reaches now", outside.current_hp, 90.0)
	_check_int("both still alive", census.count_alive(), 2)

func _test_a_blast_rolls_one_crit_for_everything_it_catches() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var first := _sided(Vector2(10.0, 0.0), WorldTypes.Faction.PLAYERS)
	var second := _sided(Vector2(20.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, first, second])

	var spy := SpyEffect.new()
	spy.watched = Hooks.Hook.ON_CRIT
	bug.effects.register(EffectInstance.new(spy, &"test"))

	bug.stats.add_modifier(
		StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.BASE, 1.0, &"certain"
	)
	# Nothing authored about the MULTIPLIER on purpose: an entity's own reads the
	# neutral 1.0, so a blast that took it literally would "crit" for nothing.
	# StatTypes.DEFAULT_CRIT_MULTIPLIER is what a weapon already carried.
	var event := bug.detonate(_make_blast(15.0), Vector2.ZERO)

	# One explosion is ONE attack, exactly as a shotgun blast is: everybody
	# inside it crits together or nobody does.
	_check_bool("the explosion crit", event.is_crit, true)
	_check("the first took double", first.current_hp, 70.0)
	_check("and so did the second", second.current_hp, 70.0)
	_check_int("one roll, not one per victim", spy.calls, 1)
	_check_int("nothing died", census.count_alive(), 3)

func _test_an_explosion_inherits_the_crit_of_the_shot_that_set_it_off() -> void:
	var shooter := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var target := _sided(Vector2(10.0, 0.0), WorldTypes.Faction.ENEMIES)
	var census := _census_of([shooter, target])

	var spy := SpyEffect.new()
	spy.watched = Hooks.Hook.ON_CRIT
	shooter.effects.register(EffectInstance.new(spy, &"test"))

	# The bullet already crit and already paid for it. Its explosion is part of
	# the same attack, so it crits without rolling and without crediting twice.
	var bullet := ShotSnapshot.new()
	bullet.is_crit = true

	var blast := _make_blast(20.0)
	var event := shooter.detonate(blast, Vector2.ZERO, null, bullet)

	_check_bool("the explosion crit with the bullet", event.is_crit, true)
	_check("double damage, with crit chance at zero", target.current_hp, 60.0)
	_check_int("and the crit was not tallied twice", spy.calls, 0)
	_check_int("both still standing", census.count_alive(), 2)

func _test_a_blast_announces_itself_to_whoever_is_listening() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var player := _sided(Vector2(30.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, player])

	# An Array rather than a plain local: a lambda captures by VALUE, so assigning
	# to an outer local inside one is silently lost.
	#
	# What goes into it is COPIED OUT of the event and never the event itself.
	# Keeping one closes the cycle model -> signal -> lambda -> event -> model,
	# which RefCounted cannot collect - measured here at 48 leaked objects before
	# this line looked like it does now. BlastFlash.setup copies out for the same
	# reason, and it is the same rule that stops an effect caching a payload.
	var seen: Array[Dictionary] = []
	bug.blast_resolved.connect(
		func(event: BlastEvent) -> void:
			seen.append({
				&"centre": event.centre,
				&"radius": event.radius,
				&"victims": event.victims.size(),
			})
	)

	bug.detonate(_make_blast(5.0, 70.0), Vector2(12.0, 0.0))

	# This signal IS the view's only hook. Everything drawn for an explosion in
	# the running game comes off it, so a blast that resolves silently is an
	# explosion nobody can see.
	var centre: Vector2 = seen[0][&"centre"] if not seen.is_empty() else Vector2.ZERO
	var reported_radius: float = seen[0][&"radius"] if not seen.is_empty() else 0.0
	var caught: int = seen[0][&"victims"] if not seen.is_empty() else -1

	_check_int("the view was told once", seen.size(), 1)
	_check("where it went off", centre.x, 12.0)
	_check("how big it turned out", reported_radius, 70.0)
	_check_int("and who it caught", caught, 1)
	_check_int("census untouched", census.count_alive(), 2)

func _test_a_blast_with_nowhere_to_look_hurts_nobody() -> void:
	# No census: a model built for a test, or one whose run has gone away. It has
	# to be a quiet no-op rather than a crash, because the caller is content and
	# content cannot check.
	var stray := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var event := stray.detonate(_make_blast(50.0), Vector2.ZERO)
	_check_int("nobody was hurt", event.victims.size(), 0)
	_check("and the flash still has a size to draw", event.radius, 100.0)

func _test_a_bug_that_bursts_hurts_the_players_and_not_the_swarm() -> void:
	print("\n-- exploding on death, on a kill and on impact --")
	var burster := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES, 10.0)
	var player := _sided(Vector2(30.0, 0.0), WorldTypes.Faction.PLAYERS)
	var swarm_mate := _sided(Vector2(30.0, 0.0), WorldTypes.Faction.ENEMIES)
	var census := _census_of([burster, player, swarm_mate])

	var effect := EffectBlast.new()
	effect.trigger = EffectBlast.Trigger.ON_DEATH
	effect.blast = _make_blast(25.0)
	burster.effects.register(EffectInstance.new(effect, &"burster"))

	_hit(burster, 50.0)

	_check_bool("the bug died", burster.is_alive, false)
	_check("and took the player with part of it", player.current_hp, 75.0)
	_check("the swarm is untouched", swarm_mate.current_hp, 100.0)
	_check_int("one of the three is gone", census.count_alive(), 2)

func _test_burstback_death_blast() -> void:
	var bug := EntityModel.new(load("res://content/enemies/burstback.tres") as EnemyData)
	bug.faction = WorldTypes.Faction.ENEMIES
	var centre := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var halfway := _sided(Vector2(120, 0), WorldTypes.Faction.PLAYERS)
	var outside := _sided(Vector2(241, 0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, centre, halfway, outside])
	var lit: Array = []
	bug.fuse_lit.connect(func(fuse: BlastFuse) -> void: lit.append(fuse))
	_hit(bug, 1.0)
	_check("a wounded Burstback holds its charge", centre.current_hp, 100.0)
	_hit(bug, 1000.0)
	_check_int("only Burstback died", census.count_alive(), 3)
	# Dying LIGHTS it: nothing is hurt until the fuse burns down, which is the
	# warning that makes a burst beside the player fair.
	_check_int("its death lights one fuse", lit.size(), 1)
	_check("nobody is hurt while it swells", centre.current_hp, 100.0)
	var fuse := lit[0] as BlastFuse
	_check("the fuse knows the radius it will hurt", fuse.radius, 240.0)
	fuse.advance(0.59)
	_check("still nobody just before it goes", centre.current_hp, 100.0)
	fuse.advance(0.02)
	_check("Burstback deals full damage at the centre", centre.current_hp, 97.0)
	_check("Burstback damage tapers halfway out", halfway.current_hp, 98.0)
	_check("Burstback spares players beyond 240", outside.current_hp, 100.0)

## The fuse in general: lit by detonate, resolved once, by whoever advances it.
func _test_a_fused_blast_waits_and_goes_off_once() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var player := _sided(Vector2(40.0, 0.0), WorldTypes.Faction.PLAYERS)
	# Kept in a local: entities hold their census WEAKLY.
	var census := _census_of([bug, player])
	var blast := _make_blast(10.0)
	blast.fuse_time = 0.5
	var lit: Array = []
	var resolved: Array = []
	bug.fuse_lit.connect(func(fuse: BlastFuse) -> void: lit.append(fuse))
	bug.blast_resolved.connect(func(_e: BlastEvent) -> void: resolved.append(1))

	_check_bool("a fused detonate returns no event yet", bug.detonate(blast, Vector2.ZERO) == null, true)
	_check_int("it lights a fuse", lit.size(), 1)
	_check_int("and announces no explosion", resolved.size(), 0)
	var fuse := lit[0] as BlastFuse
	fuse.advance(0.25)
	_check("half burnt", fuse.progress(), 0.5)
	_check("no damage while it burns", player.current_hp, 100.0)
	var event := fuse.advance(0.3)
	_check_bool("it goes off when it burns down", event != null, true)
	_check("and hurts what is inside", player.current_hp, 90.0)
	_check_int("announced through blast_resolved like any blast", resolved.size(), 1)
	_check_bool("never twice", fuse.advance(1.0) == null, true)
	_check("so the damage lands once", player.current_hp, 90.0)
	_check_bool("and it lets go of its source", fuse.source == null, true)
	_check_int("the census saw it all", census.count_alive(), 2)

## A stroked blast catches what lies ON its strokes and nothing else, turned to
## its aim - and a fuse carries that aim to the moment it goes off.
## A creature that reacts to its attacks crouches before one - lower and wider -
## stretches as it leaves, and is back to itself once it has settled. Only the
## Reaperclaw does, at the 0.1 the user picked.
func _test_the_cast_squash_crouches_then_stretches() -> void:
	var bug := EnemyData.new()
	_check_bool("no reaction by default", bug.cast_scale(-0.05) == Vector2.ONE, true)
	bug.cast_squash = 0.1
	var crouch := bug.cast_scale(-0.01)
	_check_bool("just before the attack it is lower", crouch.y < 0.95, true)
	_check_bool("and wider", crouch.x > 1.0, true)
	var rise := bug.cast_scale(0.0)
	_check_bool("as it leaves it is taller", rise.y > 1.1, true)
	_check_bool("and thinner", rise.x < 1.0, true)
	_check_bool("it starts from rest", bug.cast_scale(-EnemyData.CAST_WINDUP).is_equal_approx(Vector2.ONE), true)
	_check_bool("and settles back to rest", bug.cast_scale(EnemyData.CAST_SETTLE).is_equal_approx(Vector2.ONE), true)
	_check_bool("far from any attack it is itself", bug.cast_scale(INF) == Vector2.ONE, true)
	for path in ["reaperclaw", "lyrehorn", "scuttleback"]:
		var data := load("res://content/enemies/%s.tres" % path) as EnemyData
		_check("%s's cast squash" % path, data.cast_squash, 0.1 if path == "reaperclaw" else 0.0)

## A killed creature tips over 60 degrees and is gone when it gets there. The
## Burstback has an ending of its own and must not get both.
func _test_a_killed_creature_tips_over_and_shrinks() -> void:
	_check("whole the moment it dies", EnemyData.death_size(0.0), 1.0)
	_check("and upright", EnemyData.death_turn(0.0), 0.0)
	_check("most of it is left halfway through", EnemyData.death_size(EnemyData.DEATH_TIME * 0.5), 0.75)
	_check("nothing is left at the end", EnemyData.death_size(EnemyData.DEATH_TIME), 0.0)
	_check("turned sixty degrees by then", rad_to_deg(EnemyData.death_turn(EnemyData.DEATH_TIME)), 60.0)
	_check("a late frame turns it no further", rad_to_deg(EnemyData.death_turn(9.0)), 60.0)
	for path in ["scuttleback", "lyrehorn", "stiltfang", "burstback"]:
		var data := load("res://content/enemies/%s.tres" % path) as EnemyData
		_check_bool("%s tips over" % path, data.tips_over(), path != "burstback")

## A tapered stroke is wide at its heel and a point at its tip, and it hurts
## exactly as wide as it is drawn: the same step off the line is inside the
## blade at the heel and outside it near the tip.
func _test_a_tapered_stroke_ends_in_a_point() -> void:
	var blast := BlastData.new()
	blast.strokes = [PackedVector2Array([Vector2(0.0, 0.0), Vector2(200.0, 0.0)])]
	blast.stroke_width = 40.0
	blast.stroke_taper = 1.0
	var widths := blast.widths_along(blast.strokes[0], 1.0)
	_check("the heel is the full width", widths[0], 40.0)
	_check("the tip is a point", widths[1], 0.0)
	_check_bool("15 off the line at the heel is cut", blast.covers(Vector2(10.0, 15.0), 1.0, Vector2.RIGHT), true)
	_check_bool("15 off the line near the tip is not", blast.covers(Vector2(180.0, 15.0), 1.0, Vector2.RIGHT), false)
	_check_bool("on the line near the tip still is", blast.covers(Vector2(180.0, 1.0), 1.0, Vector2.RIGHT), true)
	blast.stroke_taper = 0.0
	_check_bool("untapered, the tip is as wide as the heel", blast.covers(Vector2(180.0, 15.0), 1.0, Vector2.RIGHT), true)
	var marks := load("res://content/weapons/scythe_marks.tres") as WeaponData
	for strike in marks.strikes:
		_check("every scythe mark ends in a point", strike.stroke_taper, 1.0)
	# Variant B: both red, and each strike its OWN resource, so its colour and
	# its charge time can be changed without touching the other.
	_check_bool("the two strikes are separate resources", marks.strikes[0] != marks.strikes[1], true)
	for strike in marks.strikes:
		_check_bool("a scythe mark is red", strike.flash_color.is_equal_approx(Color("ef3136")), true)
		_check("a scythe mark charges for 0.7 s", strike.fuse_time, 0.7)

func _test_a_stroked_blast_cuts_along_its_aim() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var on_line := _sided(Vector2(0.0, 80.0), WorldTypes.Faction.PLAYERS)
	var beside := _sided(Vector2(80.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, on_line, beside])
	var slash := _make_blast(10.0)
	slash.strokes = [PackedVector2Array([Vector2(-100.0, 0.0), Vector2(100.0, 0.0)])]
	slash.stroke_width = 30.0
	_check("its reach is the furthest point plus half a stroke", slash.radius_for(bug), 115.0)

	# Laid with +x pointing DOWN the screen, the line runs through (0, 80).
	var event := bug.detonate(slash, Vector2.ZERO, null, null, 1.0, Vector2.DOWN)
	_check("it cuts what lies along its aim", on_line.current_hp, 90.0)
	_check("and spares what is beside the line", beside.current_hp, 100.0)
	_check_int("one victim", event.victims.size(), 1)
	_check_bool("the event keeps the aim it was laid at", event.aim == Vector2.DOWN, true)

	slash.fuse_time = 0.5
	var lit: Array = []
	bug.fuse_lit.connect(func(fuse: BlastFuse) -> void: lit.append(fuse))
	bug.detonate(slash, Vector2.ZERO, null, null, 1.0, Vector2.RIGHT)
	var fuse := lit[0] as BlastFuse
	_check_bool("a fuse remembers the aim", fuse.aim == Vector2.RIGHT, true)
	fuse.advance(1.0)
	_check("and cuts along it when it goes", beside.current_hp, 90.0)
	_check("leaving the other line alone", on_line.current_hp, 90.0)
	_check_int("the census saw it", census.count_alive(), 3)

## The Stiltfang's attack: the Reaperclaw's wave, centred on the strike point,
## laid four times in quick succession, each at a random turn.
func _test_the_stilt_marks_lay_four_waves_at_random_turns() -> void:
	var marks := load("res://content/weapons/stilt_marks.tres") as WeaponData
	var burst := marks.firing as FiringBurst
	_check_bool("it fires in bursts", burst != null, true)
	_check_int("of four", burst.shots_per_burst, 4)
	_check("a short interval apart", burst.shot_interval, 0.35)
	_check_int("one strike", marks.strikes.size(), 1)
	var wave := marks.strikes[0]
	_check_bool("turned at random", wave.random_turn, true)
	_check_bool("on a fuse", wave.fuse_time > 0.0, true)
	var lo := Vector2.INF
	var hi := -Vector2.INF
	for p in wave.strokes[0]:
		lo = lo.min(p)
		hi = hi.max(p)
	_check_bool("centred on the strike point", ((lo + hi) * 0.5).length() < 1.0, true)
	var rng := RunRandom.new(31)
	var first := wave.laid_aim(Vector2.RIGHT, rng)
	var second := wave.laid_aim(Vector2.RIGHT, rng)
	_check_bool("each lay its own turn", absf(first.angle_to(second)) > 0.01, true)
	_check("a unit direction", first.length(), 1.0)
	var scythe := (load("res://content/weapons/scythe_marks.tres") as WeaponData).strikes[0]
	_check_bool("a scythe still turns along its line", scythe.laid_aim(Vector2.DOWN, rng) == Vector2.DOWN, true)

## The authored scythe marks: a cross then a wave, each on a fuse.
func _test_the_scythe_marks_alternate_two_fused_cuts() -> void:
	var marks := load("res://content/weapons/scythe_marks.tres") as WeaponData
	_check_bool("it lays strikes", marks.delivery == WeaponData.DeliveryKind.GROUND_STRIKE, true)
	_check_int("two of them, taken in turn", marks.strikes.size(), 2)
	_check_int("the first is a cross of two cuts", marks.strikes[0].strokes.size(), 2)
	_check_int("the second one long cut", marks.strikes[1].strokes.size(), 1)
	for strike in marks.strikes:
		_check_bool("every strike warns first", strike.fuse_time > 0.0, true)
	_check_bool("and lands a little off the target", marks.strike_scatter > 0.0, true)

func _test_an_exploding_kill_goes_off_where_the_victim_was() -> void:
	var killer := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var victim := _sided(Vector2(400.0, 0.0), WorldTypes.Faction.ENEMIES, 10.0)
	var bystander := _sided(Vector2(430.0, 0.0), WorldTypes.Faction.ENEMIES)
	var census := _census_of([killer, victim, bystander])

	var effect := EffectBlast.new()
	effect.trigger = EffectBlast.Trigger.ON_KILL
	effect.blast = _make_blast(20.0)
	killer.effects.register(EffectInstance.new(effect, &"detonator"))

	_hit(victim, 50.0, killer)

	# The centre is WHERE THE EVENT HAPPENED, which for a kill is the corpse and
	# not the killer standing four hundred units away.
	_check("the neighbour caught it", bystander.current_hp, 80.0)
	_check_int("and the killer is unharmed", roundi(killer.current_hp), 100)
	_check_int("the victim is gone", census.count_alive(), 2)

func _test_a_second_copy_of_an_exploding_item_hits_harder() -> void:
	var killer := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var victim := _sided(Vector2(50.0, 0.0), WorldTypes.Faction.ENEMIES, 10.0)
	var bystander := _sided(Vector2(60.0, 0.0), WorldTypes.Faction.ENEMIES)
	var census := _census_of([killer, victim, bystander])

	var effect := EffectBlast.new()
	effect.trigger = EffectBlast.Trigger.ON_KILL
	effect.blast = _make_blast(20.0)
	# Two copies of the same item. Without the stack count reaching the blast, a
	# second one would be worth exactly nothing and the shop would still sell it.
	killer.effects.register(EffectInstance.new(effect, &"detonator", 2))

	_hit(victim, 50.0, killer)

	_check("twice the bang", bystander.current_hp, 60.0)
	_check_int("the victim is gone", census.count_alive(), 2)

func _test_elemental_damage_finally_feeds_something() -> void:
	var thrower := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var target := _sided(Vector2(20.0, 0.0), WorldTypes.Faction.ENEMIES)
	var census := _census_of([thrower, target])

	thrower.stats.add_modifier(
		StatTypes.Stat.ELEMENTAL_DAMAGE, StatTypes.Modifier.BASE, 12.0, &"hot"
	)

	# An empty scaling table means "all of my own damage type", the same rule
	# WeaponData.damage_scaling follows - and for the default ELEMENTAL that is
	# the first thing in the game to read the stat at all.
	thrower.detonate(_make_blast(8.0), Vector2.ZERO)
	_check("authored damage plus the stat", target.current_hp, 80.0)

	# An authored table replaces the default rather than adding to it, so a blast
	# that wants both says both.
	var mixed := _make_blast(8.0)
	var share := StatScaling.new()
	share.stat = StatTypes.Stat.ELEMENTAL_DAMAGE
	share.coefficient = 0.5
	mixed.damage_scaling = [share] as Array[StatScaling]
	thrower.detonate(mixed, Vector2.ZERO)
	_check("half a share of it", target.current_hp, 66.0)
	_check_int("nobody died", census.count_alive(), 2)

func _test_a_blast_goes_through_the_targets_own_defences() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var armoured := _sided(Vector2(10.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, armoured])

	armoured.stats.add_modifier(
		StatTypes.Stat.ARMOR, StatTypes.Modifier.BASE, 15.0, &"plating"
	)

	# Straight through apply_damage, so armor, dodge, resistances, lifesteal and
	# kill credit all apply to an explosion with nothing written for any of them.
	var event := bug.detonate(_make_blast(40.0), Vector2.ZERO)
	_check("armor halves it at the half point", armoured.current_hp, 80.0)
	_check("and the event reports what LANDED", event.damage_dealt, 20.0)
	_check_int("both alive", census.count_alive(), 2)

func _test_a_chain_does_not_spend_its_targets_on_corpses() -> void:
	var bug := _sided(Vector2.ZERO, WorldTypes.Faction.ENEMIES)
	var already_dead := _sided(Vector2(10.0, 0.0), WorldTypes.Faction.PLAYERS)
	var still_standing := _sided(Vector2(30.0, 0.0), WorldTypes.Faction.PLAYERS)
	var census := _census_of([bug, already_dead, still_standing])

	# The cache is built HERE, while all three are alive - and then one dies
	# without it being invalidated, which is exactly the state a chain reaction is
	# in. The census holds its answer for the whole frame, so every explosion
	# after the first one in that frame is asking a stale question. Measured in a
	# capture run as nine explosions reporting fifty victims between them.
	_check_int("all three counted while alive", census.count_alive(), 3)
	_hit(already_dead, 500.0)
	_check_int("and the cache still says so", census.count_alive(), 3)

	var blast := _make_blast(20.0)
	blast.max_targets = 1
	var event := bug.detonate(blast, Vector2.ZERO)

	_check_int("the one target was not wasted on the corpse", event.victims.size(), 1)
	_check("it went to the one still standing", still_standing.current_hp, 80.0)

	census.invalidate()
	_check_int("the census catches up on the next frame", census.count_alive(), 2)

func _test_the_authored_mortar_explodes_where_it_lands() -> void:
	var mortar := load("res://content/weapons/slag_mortar_1.tres") as WeaponData
	var charge := load("res://content/projectiles/slag_charge.tres") as ProjectileData
	_check_bool("the mortar and its charge load", mortar != null and charge != null, true)
	_check_int("the charge carries exactly one effect", charge.innate_effects.size(), 1)

	var gunner := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	var bug := _sided(Vector2(300.0, 0.0), WorldTypes.Faction.ENEMIES)
	var census := _census_of([gunner, bug])

	var weapon := WeaponModel.new(mortar)
	weapon.set_wielder(gunner)
	weapon.rng = gunner.rng

	# The mortar carries 5% crit of its own, and a crit doubles the explosion
	# along with the shot - which is correct and would make this assertion flake
	# one run in twenty. Crit has its own tests; this one is about the radius.
	weapon.stats.add_modifier(
		StatTypes.Stat.CRIT_CHANCE, StatTypes.Modifier.PERCENT, -1.0, &"test_no_crit"
	)

	# Exactly what Projectile._run_projectile_effects does on a hit: the effect
	# is executed on the SHOOTER with the impact it was handed.
	var impact := ImpactEvent.new()
	impact.shooter = gunner
	impact.position = bug.world_position
	impact.snapshot = weapon.build_shot(mortar)

	var effect := charge.innate_effects[0]
	effect.execute(gunner, EffectInstance.new(effect, charge), impact)

	# 60% of the weapon's own damage at the centre, in whole points - read off
	# the shot, so retuning the mortar does not break a test about explosions.
	# The tier scaling comes free: the share reads the WEAPON's damage, so every
	# tier explodes for its own with not one number authored twice.
	var expected := floorf(impact.snapshot.amount * 0.6)
	_check_bool("the mortar's explosion is worth something", expected >= 1.0, true)
	_check("the explosion landed on the bug", bug.current_hp, 100.0 - expected)
	_check_int("nothing died", census.count_alive(), 2)

# --- spawn requests ---------------------------------------------------------
#
# core/ cannot build anything, so what is asserted here is the REQUEST: what
# would be created, how many, and where. The building is a scene concern and is
# measured by a capture run instead.

## Records every request an entity makes. A plain Array of the requests
## themselves is safe where a BlastEvent was not: a SpawnRequest holds its
## requester WEAKLY, precisely so keeping one cannot keep a corpse alive.
func _collect_requests(entity: EntityModel) -> Array[SpawnRequest]:
	var seen: Array[SpawnRequest] = []
	entity.spawn_requested.connect(func(request: SpawnRequest) -> void: seen.append(request))
	return seen

func _make_spawn_effect(what: EntityData, how_many: int, every: float = 0.0) -> EffectSpawn:
	var effect := EffectSpawn.new()
	effect.data = what
	effect.count = how_many
	effect.interval = every
	effect.trigger = (
		EffectSpawn.Trigger.ON_INTERVAL if every > 0.0 else EffectSpawn.Trigger.ON_DEATH
	)
	return effect

func _tick(entity: EntityModel, delta: float) -> void:
	var event := TickEvent.new()
	event.delta = delta
	entity.notify(Hooks.Hook.ON_TICK, event)

func _test_a_dying_thing_can_ask_for_more_of_them() -> void:
	print("
-- spawn requests --")
	var child := EnemyData.new()
	child.display_key = "TEST_CHILD"

	var parent := _at(Vector2(120.0, -40.0), 10.0)
	var seen := _collect_requests(parent)
	parent.effects.register(EffectInstance.new(_make_spawn_effect(child, 2), &"splitter"))

	_check_int("nothing asked for while it lives", seen.size(), 0)
	_hit(parent, 50.0)

	_check_int("one request on death", seen.size(), 1)
	_check_int("for two of them", seen[0].count, 2)
	_check_bool("of the authored kind", seen[0].data == child, true)
	# Read off the model rather than passed in, so it is the position the view
	# published - which is still correct on a corpse.
	_check("where it died, x", seen[0].origin.x, 120.0)
	_check("where it died, y", seen[0].origin.y, -40.0)

func _test_a_timer_asks_once_per_interval_and_keeps_the_remainder() -> void:
	var brood := EnemyData.new()
	brood.display_key = "TEST_BROOD"

	var hive := _at(Vector2.ZERO)
	var seen := _collect_requests(hive)
	hive.effects.register(EffectInstance.new(_make_spawn_effect(brood, 3, 2.0), &"hive"))

	_tick(hive, 1.9)
	_check_int("not yet", seen.size(), 0)
	_tick(hive, 0.2)
	_check_int("once the interval is crossed", seen.size(), 1)
	_check_int("three of them", seen[0].count, 3)

	# ONE brood per crossing, never a loop draining the debt: a frame that ran
	# long would otherwise put several intervals of them down at once.
	_tick(hive, 10.0)
	_check_int("a long frame still asks once", seen.size(), 2)

	# The remainder carries, so the clock does not drift later every time.
	_tick(hive, 1.9)
	_check_int("and the leftover 0.1 counted", seen.size(), 3)

func _test_two_holders_of_one_spawn_effect_keep_separate_clocks() -> void:
	var brood := EnemyData.new()
	brood.display_key = "TEST_BROOD"

	# ONE resource, two holders - which is the trap EffectInstance exists for.
	# A timer kept on the .tres would have every hive in the wave counting the
	# same seconds and releasing together.
	var shared := _make_spawn_effect(brood, 1, 2.0)

	var first := _at(Vector2.ZERO)
	var second := _at(Vector2(500.0, 0.0))
	var first_seen := _collect_requests(first)
	var second_seen := _collect_requests(second)
	first.effects.register(EffectInstance.new(shared, &"hive"))
	second.effects.register(EffectInstance.new(shared, &"hive"))

	_tick(first, 1.5)
	_tick(second, 0.2)
	_tick(first, 0.6)

	_check_int("the one that has waited releases", first_seen.size(), 1)
	_check_int("the other has not", second_seen.size(), 0)

func _test_a_request_places_itself_around_whoever_asked() -> void:
	var context := SpawnContext.new()
	context.anchor = Vector2(300.0, 200.0)

	var scatter := SpawnScatter.new()
	scatter.radius = 40.0
	var points := scatter.positions(context, 3, RunRandom.new(7))

	_check_int("one point per member", points.size(), 3)
	# The first member sits exactly on the anchor, so a request for one lands
	# precisely where it was asked for rather than jittered off it.
	_check("the first is the anchor, x", points[0].x, 300.0)
	_check("the first is the anchor, y", points[0].y, 200.0)

	var furthest := 0.0
	for point in points:
		furthest = maxf(furthest, point.distance_to(context.anchor))
	_check_bool("and the rest are inside the radius", furthest <= 40.0001, true)

# --- the armoured enemy -----------------------------------------------------

func _test_neutral_is_nobody_s_ally_and_nobody_s_enemy() -> void:
	var players := WorldTypes.Faction.PLAYERS
	var enemies := WorldTypes.Faction.ENEMIES
	var neutral := WorldTypes.Faction.NEUTRAL

	_check_bool("the two sides are hostile", WorldTypes.are_hostile(players, enemies), true)
	_check_bool("a side is not hostile to itself", WorldTypes.are_hostile(players, players), false)
	_check_bool("a side is allied to itself", WorldTypes.are_allied(enemies, enemies), true)

	# Deliberately not the negation of each other: two neutrals are not comrades,
	# they are simply not in the fight.
	_check_bool("neutral is nobody's enemy", WorldTypes.are_hostile(neutral, players), false)
	_check_bool("neutral is nobody's ally", WorldTypes.are_allied(neutral, neutral), false)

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

# --- appearance: the walking robot ----------------------------------------

func _make_gait() -> AppearanceData:
	var look := AppearanceData.new()
	look.foot_spacing = 24.0
	look.foot_y = 28.0
	look.stride = 8.0
	look.lift = 7.0
	look.step_length = 36.0
	look.bob = 2.5
	return look

## Standing still, both feet are on the ground at their resting place WHATEVER
## the phase - so stopping mid-step never leaves a foot hanging in the air.
func _test_standing_feet_are_planted() -> void:
	print("
-- appearance: the gait --")
	var look := _make_gait()
	for phase in [0.0, 1.0, PI * 0.5, 4.0]:
		_check("left foot at rest (phase %.1f)" % phase, look.foot_offset(0, phase, 0.0).x, -12.0)
		_check("right foot at rest (phase %.1f)" % phase, look.foot_offset(1, phase, 0.0).x, 12.0)
		_check("on the floor (phase %.1f)" % phase, look.foot_offset(0, phase, 0.0).y, 28.0)
	_check("the body does not bob standing still", look.body_bob(PI * 0.5, 0.0), 0.0)

## A foot moves FORWARD while it is lifted and BACK while it is planted. The
## other way round reads as moonwalking.
func _test_a_foot_in_the_air_moves_forward() -> void:
	var look := _make_gait()
	var lifting := look.foot_offset(0, 0.0, 1.0)
	var landing := look.foot_offset(0, PI, 1.0)
	_check_bool("it leaves the floor behind where it stood", lifting.x < -12.0, true)
	_check_bool("and lands in front of it", landing.x > -12.0, true)
	_check("highest halfway through the step", look.foot_offset(0, PI * 0.5, 1.0).y, 28.0 - 7.0)

	var deepest := -INF
	for i in 64:
		deepest = maxf(deepest, look.foot_offset(0, TAU * float(i) / 64.0, 1.0).y)
	_check("never below the floor", deepest, 28.0)

## While one foot is up the other is down, which is what makes two separate
## pieces read as a pair of legs.
func _test_the_two_feet_take_turns() -> void:
	var look := _make_gait()
	var quarter := PI * 0.5
	_check_bool("foot 0 is up a quarter in", look.foot_offset(0, quarter, 1.0).y < 28.0, true)
	_check("while foot 1 is down", look.foot_offset(1, quarter, 1.0).y, 28.0)
	_check_bool("and the other way round later", look.foot_offset(1, quarter * 3.0, 1.0).y < 28.0, true)
	_check("the body rises mid-step", look.body_bob(quarter, 1.0), -2.5)

## One step per step_length travelled, so a fast chassis takes quick steps rather
## than gliding at the same cadence as a slow one.
func _test_steps_follow_distance_not_time() -> void:
	var look := _make_gait()
	_check("one step is half a cycle", look.advance_phase(0.0, 36.0), PI)
	_check("two steps come back round", look.advance_phase(0.0, 72.0), 0.0)
	_check("standing still goes nowhere", look.advance_phase(1.0, 0.0), 1.0)

## Sizes are world units and the width follows the texture, so art can be
## re-exported at any resolution without a number here changing.
func _test_a_drawn_part_keeps_its_texture_shape() -> void:
	var look := AppearanceData.new()
	look.body = PlaceholderTexture2D.new()
	(look.body as PlaceholderTexture2D).size = Vector2(100.0, 200.0)
	look.body_height = 70.0
	_check("height is authored", look.body_size().y, 70.0)
	_check("width follows the texture", look.body_size().x, 35.0)
	look.body_offset = Vector2(0.0, -12.0)
	_check("the top of the body is above the collider", look.top(), -47.0)

func _test_robot_base_layers() -> void:
	var look := load("res://content/appearances/robot_base.tres") as AppearanceData
	_check_bool("the base has both shell layers", look.body != null and look.head != null, true)
	if look.body == null or look.head == null:
		return
	_check_bool("the head is a separate texture", look.head != look.body, true)
	_check_bool("both layers use the same frame", look.head.get_size() == look.body.get_size(), true)
	_check("the assembled robot keeps its body height", look.body_size().y, 60.0)
	# Anything but a whole mipmap step is blurred when the game shrinks it.
	_check("the head is four pixels a unit", look.head.get_height() / look.body_height, 4.0)
	_check("so is the foot", look.foot.get_width() / look.foot_width, 4.0)
	_check_bool("the head has mipmaps", look.head.get_image().has_mipmaps(), true)
	_check_bool("so has the foot", look.foot.get_image().has_mipmaps(), true)

func _test_characters_with_a_look_of_their_own() -> void:
	var base := load("res://content/appearances/robot_base.tres") as AppearanceData
	for id: String in ["bank_shot", "pinball", "skewer", "bullseye", "wrecker", "brawler", "pyromaniac", "frostbite", "toxicologist", "bloodletter", "demolitionist", "tesla", "porcupine", "marathoner", "hoarder", "field_surgeon", "foreman",
			"alchemist", "trapper", "sapper", "lightning_rod", "tycoon",
			"lone_gun", "collector", "bargain_bin", "phoenix", "prototype"]:
		var character := load("res://content/characters/%s.tres" % id) as CharacterData
		var look := character.appearance
		_check_bool("%s has a head and a torso of its own" % id,
			look.head != base.head and look.body != base.body, true)
		_check_bool("%s stands in the frame of the base" % id,
			look.head.get_size() == base.head.get_size() and look.body.get_size() == base.body.get_size(), true)
		_check("%s walks like the base" % id, look.step_length, base.step_length)
		_check_bool("%s has its own feet and hands" % id,
			look.foot_tint != Color.WHITE and look.hand_tint != Color.WHITE, true)
		var slots: Array[StringName] = []
		for layer in look.layers:
			_check("%s: %s is four pixels a unit" % [id, layer.slot],
				layer.picture.get_height() / layer.height, 4.0)
			_check_bool("%s: %s has mipmaps" % [id, layer.slot], layer.picture.get_image().has_mipmaps(), true)
			_check_bool("%s: one thing on %s" % [id, layer.slot], layer.slot in slots, false)
			slots.append(layer.slot)
		_check_bool("%s has two eyes" % id, &"near_eye" in slots and &"far_eye" in slots, true)

func _worn_on(slot: StringName, lift: float = 0.0, from_copy: int = 1) -> ItemData:
	var layer := AppearanceLayer.new()
	layer.slot = slot
	layer.head_lift = lift
	layer.from_copy = from_copy
	var item := ItemData.new()
	item.worn = [layer]
	return item

func _test_bought_items_show_on_the_robot() -> void:
	var own := AppearanceLayer.new()
	own.slot = &"crown"
	var look := AppearanceData.new()
	look.layers = [own]
	var holder := EntityModel.new()
	_check_bool("nothing bought, nothing changed", look.wearing(holder.items) == look, true)

	var hat := _worn_on(&"crown")
	holder.add_item(hat)
	_check_bool("an item takes the slot of what the character came with",
		look.wearing(holder.items).layers == hat.worn, true)
	_check_bool("without touching the look others share", look.layers == [own], true)
	holder.remove_item(hat)
	_check_bool("and gives it back when it is sold", look.wearing(holder.items) == look, true)

	var spring := _worn_on(&"neck", 9.0)
	var scarf := _worn_on(&"neck")
	holder.add_item(spring)
	_check("a spring lifts the head", look.wearing(holder.items).head_lift(), 9.0)
	_check("and the top with it", look.wearing(holder.items).top(), look.top() - 9.0)
	holder.add_item(scarf)
	_check("another thing on the neck puts it back down", look.wearing(holder.items).head_lift(), 0.0)
	holder.add_item(spring)
	_check("the last bought shows, a second copy too", look.wearing(holder.items).head_lift(), 9.0)
	holder.remove_item(spring, 2)
	_check("selling it puts the head down as well", look.wearing(holder.items).head_lift(), 0.0)
	_check_bool("and shows what it covered", look.wearing(holder.items).layers.has(scarf.worn[0]), true)

	var second := _worn_on(&"front_corner", 0.0, 2)
	var version := holder.items.version
	holder.add_item(second)
	_check_bool("whoever draws it is told", holder.items.version != version, true)
	_check_bool("one copy does not show the second", look.wearing(holder.items).layers.has(second.worn[0]), false)
	holder.add_item(second)
	_check_bool("two do", look.wearing(holder.items).layers.has(second.worn[0]), true)

func _test_the_items_of_finished_builds_have_a_look() -> void:
	for id: String in [
		"ricochet_kit", "mirror_hull", "tracking_chip", "homing_core", "spare_spring",
		"waxed_rounds", "railgun_coil", "clean_exit", "dead_end", "return_stroke",
		"glass_eye", "spotting_scope", "exit_wound", "hollow_points", "overkill",
		"whetstone", "hydraulic_arm", "domino", "follow_through", "dead_weight",
		"hand_wraps", "close_quarters", "second_skin", "one_two", "title_belt",
		"hot_coil", "dry_grass", "flash_point", "pyrojoy", "firestorm",
		"damp_rag", "frost_vent", "black_ice", "frost_core", "absolute_zero",
		"leaky_canister", "weak_knees", "plague_vector", "terminal_dose", "concentrate",
		"sharp_blade", "pacemaker", "arterial_spray", "feeding_frenzy", "open_veins",
		"short_fuse", "direct_hit", "chain_detonator", "aftershock", "singularity_core",
		"soldering_iron", "static_soles", "grounding_rod", "conductor", "storm_crown",
		"tin_bucket", "scrap_shrapnel", "thorn_matrix", "juggernaut_frame", "immovable",
		"rubber_treads", "sprint_spikes", "flywheel", "mirror_plating", "slipstream",
		"coin_slot", "bounty_board", "investors_ledger", "compound_interest", "golden_heart",
		"drip_feed", "nano_paste", "overflow_valve", "stim_pump", "living_battery",
		"spare_parts", "oil_can", "tow_cable", "blueprint", "assembly_line",
		"duct_tape", "iron_gauntlet", "battering_ram", "ice_pack", "butchers_apron", "diverse_effect",
		"fresh_point", "straight_razor", "spark_plug", "road_flares", "overflowing_toxins",
		"pressure_cooker", "parking_meter", "universal_doubler",
		"scrap_plating", "machined_sights", "bent_antenna", "fridge_magnet", "first_aid_kit", "lunch_money",
		"coupon_book", "overclock_chip", "long_barrel", "belt_feed", "reinforced_chassis", "gyroscope",
		"leech_wire", "crash_pad", "training_dummy", "titan_plate", "magnum_load", "emergency_shield",
		"growth_serum", "display_case", "silver_tongue", "extra_arm", "glass_cannon", "spare_core",
		"big_game_license", "black_market_pass", "phoenix_drive", "arsenal_harness",
	]:
		var item := load("res://content/items/%s.tres" % id) as ItemData
		_check_bool("%s shows on the robot" % id, item.worn.is_empty(), false)
		for layer in item.worn:
			_check("%s is four pixels a unit" % layer.slot, layer.picture.get_height() / layer.height, 4.0)
			_check_bool("%s has mipmaps" % layer.slot, layer.picture.get_image().has_mipmaps(), true)

func _test_the_top_counts_what_is_worn() -> void:
	var look := AppearanceData.new()
	look.body_height = 60.0
	look.body_offset = Vector2(0.0, -14.0)
	var hat := AppearanceLayer.new()
	hat.offset = Vector2(0.0, -35.0)
	hat.height = 20.0
	look.layers = [hat]
	_check("a hat raises the top", look.top(), -59.0)
	hat.offset = Vector2.ZERO
	_check("a thing on the body does not", look.top(), -44.0)

func _test_a_worn_thing_can_move() -> void:
	var fan := AppearanceLayer.new()
	fan.picture = PlaceholderTexture2D.new()
	(fan.picture as PlaceholderTexture2D).size = Vector2(160.0, 80.0)
	fan.height = 20.0
	_check("a still picture is all of itself", fan.frame_region(3.0).size.x, 160.0)
	fan.frames = 4
	fan.frames_per_second = 8.0
	_check("one frame is a share of the row", fan.size().x, 10.0)
	_check("as high as before", fan.size().y, 20.0)
	_check("it starts on the first", fan.frame_region(0.0).position.x, 0.0)
	_check("moves on at its own speed", fan.frame_region(0.26).position.x, 80.0)
	_check("and comes round", fan.frame_at(0.51), 0)

func _test_what_is_on_a_limb_does_not_raise_the_top() -> void:
	var look := AppearanceData.new()
	look.body_height = 60.0
	look.body_offset = Vector2(0.0, -14.0)
	var glove := AppearanceLayer.new()
	glove.offset = Vector2(0.0, -40.0)
	look.layers = [glove]
	for place: AppearanceLayer.Place in [
		AppearanceLayer.Place.ON_HAND, AppearanceLayer.Place.ON_FOOT, AppearanceLayer.Place.ON_LEG,
	]:
		glove.place = place
		_check("the top is still the head's (%d)" % place, look.top(), -44.0)

## The squash answers the FEET: nothing at a footfall, deepest partway into the
## step, then a smaller stretch - and nothing at all standing still.
func _test_the_body_squashes_after_each_footfall() -> void:
	print("
-- appearance: body motion --")
	var look := _make_gait()
	look.squash = 0.1
	look.squash_width_share = 0.5
	look.squash_time_share = 0.4
	look.rebound = 0.5
	for landing in [0.0, PI, TAU]:
		_check("untouched at a footfall (%.2f)" % landing, look.body_scale(landing, 1.0).y, 1.0)
	var deepest := look.body_scale(PI * 0.2, 1.0)
	_check("deepest halfway through the squash", deepest.y, 0.9)
	_check("half the lost height goes into width", deepest.x, 1.05)
	_check("both feet squash alike", look.body_scale(PI * 1.2, 1.0).y, 0.9)
	_check("the rebound stretches", look.body_scale(PI * 0.7, 1.0).y, 1.05)
	_check_bool("the end of a step meets the next footfall",
		absf(look.body_scale(PI - 0.0001, 1.0).y - 1.0) < 0.001, true)
	_check("standing still never squashes", look.body_scale(PI * 0.2, 0.0).y, 1.0)
	look.squash = 0.0
	_check("0 turns it off", look.body_scale(PI * 0.2, 1.0).y, 1.0)

## Frames follow DISTANCE: one loop per cycle_length, each frame an equal share
## of it, and a creature that has not moved shows the same frame.
func _test_a_flipbook_steps_through_its_frames_by_distance() -> void:
	print("
-- flipbook --")
	var book := FlipbookData.new()
	book.frames = 4
	book.cycle_length = 100.0
	_check("first frame at the start", book.frame_at(0.0), 0.0)
	_check("a quarter of the way is frame 1", book.frame_at(book.advance_phase(0.0, 25.0)), 1.0)
	_check("three quarters is frame 3", book.frame_at(book.advance_phase(0.0, 80.0)), 3.0)
	_check("a full loop comes back round", book.frame_at(book.advance_phase(0.0, 100.0)), 0.0)
	_check("standing still holds the frame", book.advance_phase(2.0, 0.0), 2.0)
	_check("never past the last frame", book.frame_at(TAU - 0.000001), 3.0)
	var idle := (load("res://content/enemies/grub.tres") as EnemyData).flipbook
	_check("grub kicks at rest", idle.frame_at(idle.advance_phase(0.0, 0.0, 1.0)), 20.0)
	_check("grub kicks at the same pace moving", idle.frame_at(idle.advance_phase(0.0, 40.0, 1.0)), 20.0)
	_check("grub idle loops after four seconds", idle.advance_phase(0.0, 0.0, 4.0), 0.0)
	var larva := load("res://content/enemies/grub.tres") as EnemyData
	var visuals := RunRandom.new(2026)
	var control := RunRandom.new(2026)
	var seen := {}
	for i in 64:
		var picked := larva.pick_flipbook(visuals)
		seen[picked] = true
	_check_bool("grub can kick", seen.has(idle), true)
	_check_bool("grub can breathe", seen.has(load("res://content/appearances/grub_idle2.tres")), true)
	var folds := load("res://content/appearances/grub_idle3.tres") as FlipbookData
	_check_bool("grub can gather its folds", seen.has(folds), true)
	# Each look runs on its OWN clock through the one phase every look shares.
	_check_int("folds keep playing when kicks loop", folds.frame_at(folds.advance_phase(0.0, 0.0, 4.0)), 80)
	_check_int("folds loop after six seconds", folds.frame_at(folds.advance_phase(0.0, 0.0, 6.0)), 0)
	_check_int("kicks still loop after four seconds", idle.frame_at(idle.advance_phase(0.0, 0.0, 4.0)), 0)
	var plain := load("res://content/enemies/scuttleback.tres") as EnemyData
	_check("an ordinary flipbook keeps the shadow it always had", plain.flipbook.shadow_scale, 0.42)
	for worn: FlipbookData in [idle, load("res://content/appearances/grub_idle2.tres"), folds]:
		_check("every grub look casts the narrow shadow its body needs", worn.shadow_scale, 0.26)
	_check_bool("a kind with no variants wears its flipbook", plain.pick_flipbook(visuals) == plain.flipbook, true)
	_check_bool("and so does one with no dice", larva.pick_flipbook(null) == larva.flipbook, true)
	var counts := [0, 0, 0]
	var looks := [idle, load("res://content/appearances/grub_idle2.tres"), folds]
	var fair := RunRandom.new(7)
	for i in 3000:
		counts[looks.find(larva.pick_flipbook(fair))] += 1
	_check_bool("the three are about equally likely (%s)" % [counts], counts.min() > 850 and counts.max() < 1150, true)
	_check_int("idles leave combat rolls alone", visuals.randi_in(RunRandom.Stream.COMBAT, 0, 99999),
		control.randi_in(RunRandom.Stream.COMBAT, 0, 99999))

## One frame's share of the sheet, sized from that frame's aspect rather than
## the whole sheet's - otherwise a four-frame creature is drawn four times wide.
func _test_a_flipbook_frame_is_one_cell_of_the_sheet() -> void:
	var book := FlipbookData.new()
	book.sheet = PlaceholderTexture2D.new()
	(book.sheet as PlaceholderTexture2D).size = Vector2(400.0, 50.0)
	book.frames = 4
	book.height = 25.0
	_check("height is authored", book.frame_size().y, 25.0)
	_check("width follows ONE frame", book.frame_size().x, 50.0)
	_check("frame 2 starts two cells in", book.frame_region(2).position.x, 200.0)
	_check("and is one cell wide", book.frame_region(2).size.x, 100.0)

func _test_the_authored_scuttleback_is_drawable() -> void:
	var bug := load("res://content/enemies/scuttleback.tres") as EnemyData
	_check_bool("the scuttleback has a flipbook", bug.flipbook != null, true)
	if bug.flipbook != null:
		_check_bool("with a sheet", bug.flipbook.sheet != null, true)
		_check("of sixteen frames", bug.flipbook.frames, 16.0)
		_check_bool("its own sheet", bug.flipbook.sheet == load("res://art/enemies/scuttleback/walk.png"), true)

## Every species against the table in docs/enemy_list.md: health, armor, walking
## speed and bite, and which behaviour it has. Health does NOT grow with the
## wave, so a change here moves the difficulty of every wave the species is in.
func _test_every_authored_enemy_has_its_written_numbers() -> void:
	var dir := DirAccess.open("res://content/enemies")
	var files := Array(dir.get_files()).filter(func(f: String) -> bool: return f.ends_with(".tres"))
	_check_bool("there are enemies to compare", files.size() >= 2, true)
	for file in files:
		var bug := load("res://content/enemies/" + file) as EnemyData
		var label: String = file.get_basename()
		var model := EntityModel.new(bug)
		_check_bool("%s has its numbers written down" % label, NUMBERS.has(label), true)
		if not NUMBERS.has(label):
			continue
		var numbers: Array = NUMBERS[label]
		_check("%s: health" % label, model.stats.get_stat(StatTypes.Stat.MAX_HP), numbers[0])
		_check("%s: armor" % label, model.stats.get_stat(StatTypes.Stat.ARMOR), numbers[1])
		_check("%s: contact damage" % label, model.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE), numbers[3])
		# A charger's MOVEMENT_SPEED is its DASH; it WALKS at a share of it.
		var walk := model.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED)
		if bug.movement is ChargeBehavior:
			walk *= (bug.movement as ChargeBehavior).approach_speed_share
		_check("%s walks at its speed" % label, walk, numbers[2])
		# Nobody has to buy movement speed to get away from anything on foot.
		_check_bool("%s is slower on foot than an unimproved player" % label, walk < 440.0, true)
		_check_bool("%s hatches only if HATCHES says so" % label, bug.hatches(), HATCHES.has(label))
		if HATCHES.has(label):
			_check_bool("%s hatches into what HATCHES says" % label, bug.hatches_into == load(HATCHES[label]), true)
		if label in STILL:
			_check_bool("%s does not move at all" % label, bug.movement == null, true)
		elif label in WANDERS:
			_check_bool("%s wanders" % label, bug.movement is WanderBehavior, true)
		elif label in CHARGES:
			_check_bool("%s charges" % label, bug.movement is ChargeBehavior, true)
		elif label in KEEPS_DISTANCE:
			_check_bool("%s keeps its distance" % label, bug.movement is KeepDistanceBehavior, true)
		elif label in SKITTISH:
			_check_bool("%s keeps to itself" % label, bug.movement is SkittishBehavior, true)
		elif label in INTERCEPTS:
			_check_bool("%s heads the player off" % label, bug.movement is InterceptBehavior, true)
		elif label in MEANDERS:
			_check_bool("%s edges closer in straight legs" % label, bug.movement is MeanderBehavior, true)
		else:
			_check_bool("%s chases" % label, bug.movement is ChaseBehavior, true)
		_check_bool("%s has a look" % label, bug.flipbook != null, true)
		var young: Array = BROODS.get(label, [])
		var released := _released_on_death(bug)
		_check_int("%s releases what BROODS says on death" % label, released.size(), 1 if not young.is_empty() else 0)
		if not young.is_empty() and released.size() == 1:
			_check_bool("%s releases %s" % [label, young[0]], released[0].data == load(young[0]), true)
			_check_int("%s releases %d of them" % [label, young[1]], released[0].count, young[1])
		var expected: Array = ARMED.get(label, [])
		var carried := bug.carried_weapons()
		_check_int("%s carries what ARMED says" % label, carried.size(), expected.size())
		for i in mini(expected.size(), carried.size()):
			_check_bool("%s carries %s" % [label, expected[i]], carried[i] == load(expected[i]), true)

## The species that shoot, and with what. Everything else carries nothing.
const ARMED := {
	"lyrehorn": ["res://content/weapons/horn_orb.tres"],
	"reaperclaw": ["res://content/weapons/scythe_marks.tres"],
	"stiltfang": ["res://content/weapons/stilt_marks.tres"],
	"spinecaster": ["res://content/weapons/spine_volley.tres", "res://content/weapons/spine_burst.tres"],
}

## Health, armor, walking speed, contact damage.
const NUMBERS := {
	"scuttleback": [2.0, 0.0, 260.0, 1.0],
	"silkfang": [3.0, 0.0, 330.0, 1.0],
	"sicklewing": [5.0, 0.0, 420.0, 1.0],
	"archback": [14.0, 0.0, 270.0, 1.0],
	"silkpod": [6.0, 5.0, 0.0, 1.0],
	"burstback": [8.0, 0.0, 290.0, 1.0],
	"lyrehorn": [24.0, 0.0, 270.0, 1.0],
	"shinglehide": [90.0, 15.0, 240.0, 2.0],
	"spinecaster": [90.0, 0.0, 260.0, 1.0],
	"grub": [50.0, 0.0, 40.0, 1.0],
	"vaultshell": [32.0, 0.0, 230.0, 2.0],
	"ironbloom": [160.0, 20.0, 200.0, 2.0],
	"shieldbrow": [280.0, 0.0, 300.0, 3.0],
	"broodweaver": [110.0, 0.0, 90.0, 2.0],
	"reaperclaw": [320.0, 0.0, 300.0, 2.0],
	"stiltfang": [900.0, 0.0, 290.0, 3.0],
}

## The species that never move - an egg sits where it was laid.
const STILL := ["silkpod"]

## The larvae and eggs that turn into something else if nobody kills them in
## time, and what they turn into. A Grub hatches a Stiltfang; a Silkpod hatches
## a Silkfang.
const HATCHES := {
	"grub": "res://content/enemies/stiltfang.tres",
	"silkpod": "res://content/enemies/silkfang.tres",
}

## The species that hold off and shoot rather than walk into you.
const KEEPS_DISTANCE := ["lyrehorn", "spinecaster"]

## The species that stop, then dash.
const CHARGES := ["shieldbrow"]

## The species that keep to themselves and run from the player.
const SKITTISH := ["grub"]

## The species that ignore the player and cross the arena.
const WANDERS := ["sicklewing"]

## The species that make for a spot beside the player, run ahead of them - or,
## at a side_distance of 0, ON the player, so it gets in their way and touches.
const INTERCEPTS := ["reaperclaw", "stiltfang"]

## The species that drift towards the player in straight, veering legs.
const MEANDERS := ["broodweaver", "silkfang"]

## The species that release enemies when they die: what, and how many. The
## Broodweaver lays ten eggs, and what hatches from them is under HATCHES.
const BROODS := {"broodweaver": ["res://content/enemies/silkpod.tres", 10]}

## The death spawns of a creature that put ENEMIES down - its scrap is not one.
func _released_on_death(bug: EnemyData) -> Array:
	var found := []
	for effect in bug.innate_effects:
		var spawn := effect as EffectSpawn
		if spawn != null and spawn.trigger == EffectSpawn.Trigger.ON_DEATH and spawn.data is EnemyData:
			found.append(spawn)
	return found

## An interceptor walks to a spot BESIDE a standing player and stops there -
## no pacing, no circling - and once the player runs, the spot runs AHEAD of
## them, so it cuts across their path rather than trailing behind.
func _test_an_interceptor_heads_the_player_off() -> void:
	var data := load("res://content/enemies/reaperclaw.tres") as EnemyData
	var cut := data.movement as InterceptBehavior
	# No model, so no roll: the side is straight back the way it came. With a
	# bare EntityModel the roll came from an unseeded stream and the first
	# assertion passed or failed by chance.
	var host: Variant = null
	var state := MovementState.new()
	var me := Vector2(-600.0, 0.0)
	var player := Vector2.ZERO
	# A bare model has no rng, so the side is straight back the way it came.
	var going := cut.get_direction(host, state, me, player, 0.016)
	_check_bool("it walks in at a standing player", going.x > 0.99, true)
	var beside := player + cut.spot_offset(state)
	_check("its spot is beside the player", beside.distance_to(player), cut.side_distance)
	going = cut.get_direction(host, state, beside, player, 0.016)
	_check("on the spot beside a standing player it stands", going.length(), 0.0)
	# The player runs UP at 400 for a second, and the bug stands where it was.
	for i in 60:
		player += Vector2(0.0, -400.0 / 60.0)
		going = cut.get_direction(host, state, beside, player, 1.0 / 60.0)
	_check_bool("the measured run is the player's", state.target_velocity.distance_to(Vector2(0.0, -400.0)) < 20.0, true)
	var spot := player + cut.spot_offset(state)
	_check_bool("its spot is AHEAD of a running player", spot.y < player.y - 200.0, true)
	_check_bool("so it heads up, across their path", going.y < -0.9, true)
	# A sprint cannot send the spot off the screen.
	state.target_velocity = Vector2(0.0, -5000.0)
	_check_bool("the lead is capped", cut.spot_offset(state).length() <= cut.max_lead + cut.side_distance + 0.01, true)

## The Stiltfang intercepts with no side at all: its spot is the player
## themselves, run ahead of them. Standing, it walks right onto them - into
## contact; running, it cuts in front, into their path.
func _test_the_stiltfang_walks_into_the_player() -> void:
	var data := load("res://content/enemies/stiltfang.tres") as EnemyData
	var cut := data.movement as InterceptBehavior
	_check("the stiltfang wants no side", cut.side_distance, 0.0)
	var host := EntityModel.new()
	host.rng = RunRandom.new(77)
	var state := MovementState.new()
	var player := Vector2.ZERO
	var me := Vector2(0.0, 500.0)
	var going := cut.get_direction(host, state, me, player, 1.0 / 60.0)
	_check_bool("it walks straight at a standing player", going.y < -0.99, true)
	# Walked in at its speed, it ends up overlapping them: contact.
	for i in 180:
		me += cut.get_direction(host, state, me, player, 1.0 / 60.0) * 300.0 / 60.0
	_check_bool("it ends up touching a standing player", me.distance_to(player) < data.collider_radius + 24.0, true)
	# The player runs RIGHT at 440; the spot runs out in front of them.
	for i in 60:
		player += Vector2(440.0 / 60.0, 0.0)
		cut.get_direction(host, state, me, player, 1.0 / 60.0)
	var spot := player + cut.spot_offset(state)
	_check_bool("its spot is in the running player's path", spot.x > player.x + 150.0 and absf(spot.y - player.y) < 1.0, true)

## A wanderer in Brotato's arena, 2048 x 1536 round the origin.
func _wanderer_state() -> MovementState:
	var state := MovementState.new()
	state.arena = Rect2(Vector2(-1024.0, -768.0), Vector2(2048.0, 1536.0))
	return state

## Walks straight legs that each start at the player and veer aside, sometimes
## stands, sometimes strays - and still closes in on average.
func _test_a_meanderer_edges_closer_off_the_line() -> void:
	var drift := MeanderBehavior.new()
	var state := MovementState.new()
	state.arena = Rect2(-2000, -2000, 4000, 4000)
	var player := Vector2.ZERO
	# A bare test rolls the middle of every range: no veer, a 190-unit leg, no
	# pause and no stray - so the first leg is straight at the player.
	var step := drift.get_direction(null, state, Vector2(1000, 0), player, 0.0)
	_check_int("it starts walking", state.zone, MeanderBehavior.WALKING)
	_check("a leg of the middle length", state.goal.distance_to(Vector2(1000, 0)), 0.5 * (drift.leg_min + drift.leg_max))
	_check("at full pace", step.length(), 1.0)

	# Rolled for real: a long walk at the Broodweaver's 90.
	var host := EntityModel.new()
	host.rng = RunRandom.new(4242)
	var walker := MovementState.new()
	walker.arena = state.arena
	var at := Vector2(1200, 0)
	var start := at.distance_to(player)
	var legs := 0
	var veered := 0
	var too_wide := 0
	var paused_frames := 0
	var last_goal := Vector2.INF
	for frame in 1200:
		var before := walker.goal
		var dir := drift.get_direction(host, walker, at, player, 0.05)
		if walker.goal != before:
			legs += 1
			var off := absf(angle_difference((player - at).angle(), (walker.goal - at).angle()))
			if off > 0.15:
				veered += 1
			if off > drift.max_veer + 0.01:
				too_wide += 1
		if dir == Vector2.ZERO:
			paused_frames += 1
		at += dir * 90.0 * 0.05
		if at.distance_to(player) < 60.0:
			break
	_check_bool("it closes in over a minute", at.distance_to(player) < start * 0.5, true)
	_check_bool("in many legs", legs >= 8, true)
	_check_bool("most of which veer off the line", veered >= legs * 0.6, true)
	_check_bool("a few stray past the veer", too_wide > 0 and too_wide < legs * 0.5, true)
	_check_bool("and it stands now and then", paused_frames > 0, true)

	# The goal never leaves the arena.
	var edge := MovementState.new()
	edge.arena = Rect2(0, 0, 100, 100)
	drift.get_direction(null, edge, Vector2(50, 50), Vector2(5000, 50), 0.0)
	_check_bool("its leg stays inside the arena", edge.arena.grow(0.01).has_point(edge.goal), true)

## Straight legs that ignore the player and turn only near the edge flown at.
## Rests, strolls to a point near where it stood, rests again - and runs
## straight away from a player who comes close, until they are well clear.
func _test_a_skittish_creature_strolls_rests_and_flees() -> void:
	var shy := SkittishBehavior.new()
	var state := MovementState.new()
	state.arena = Rect2(-1000, -1000, 2000, 2000)
	var far := Vector2(900, 0)
	var at := Vector2.ZERO
	# A bare test rolls the middle of every range: rests 2 s, strolls 0.65 x 160.
	_check_bool("it starts resting", shy.get_direction(null, state, at, far, 0.0) == Vector2.ZERO, true)
	_check_int("resting", state.zone, SkittishBehavior.RESTING)
	_check_bool("still resting at 1.9 s", shy.get_direction(null, state, at, far, 1.9) == Vector2.ZERO, true)
	shy.get_direction(null, state, at, far, 0.2)
	_check_int("then it strolls", state.zone, SkittishBehavior.STROLLING)
	_check("to a point near where it stood", state.goal.length(), 0.65 * shy.stroll_radius)
	var step := shy.get_direction(null, state, at, far, 0.1)
	_check("walking towards it at full crawl", step.length(), 1.0)
	_check_bool("never towards the player", step.dot(far.normalized()) < 0.99, true)
	shy.get_direction(null, state, state.goal, far, 0.1)
	_check_int("arrived, it rests again", state.zone, SkittishBehavior.RESTING)

	var near := Vector2(200, 0)
	var flee := shy.get_direction(null, state, at, near, 0.1)
	_check_int("a player inside flee_distance makes it run", state.zone, SkittishBehavior.FLEEING)
	_check("straight away from them", flee.x, -1.0)
	shy.get_direction(null, state, at, Vector2(300, 0), 0.1)
	_check_int("still running between flee and calm (hysteresis)", state.zone, SkittishBehavior.FLEEING)
	shy.get_direction(null, state, at, Vector2(400, 0), 0.1)
	_check_int("calm past calm_distance - back to resting", state.zone, SkittishBehavior.RESTING)

	# Stuck on a stroll it cannot finish, it gives up rather than pushing for ever.
	var stuck := MovementState.new()
	shy.get_direction(null, stuck, at, far, 0.0)
	shy.get_direction(null, stuck, at, far, 2.1)
	shy.get_direction(null, stuck, at, far, shy.stroll_timeout + 0.1)
	_check_int("a stroll that never arrives is given up", stuck.zone, SkittishBehavior.RESTING)

	# The goal never leaves the arena.
	var edge := MovementState.new()
	edge.arena = Rect2(0, 0, 100, 100)
	shy.get_direction(null, edge, Vector2(95, 95), far, 0.0)
	shy.get_direction(null, edge, Vector2(95, 95), far, 2.1)
	_check_bool("its stroll stays in the arena", edge.arena.grow(0.01).has_point(edge.goal), true)

func _test_a_wanderer_crosses_the_arena_ignoring_the_player() -> void:
	print("\n-- wandering --")
	var wander := WanderBehavior.new()
	var host := EntityModel.new()
	var state := _wanderer_state()
	var at := Vector2.ZERO

	var first := wander.get_direction(host, state, at, Vector2(500.0, 0.0), 0.016)
	_check("it flies at full share", first.length(), 1.0)
	_check_bool("a leg's margin is within the authored maximum",
		state.edge_margin >= 0.0 and state.edge_margin <= wander.max_edge_margin, true)

	# The player moving does not bend the leg.
	var again := wander.get_direction(host, state, at, Vector2(-900.0, 400.0), 0.016)
	_check("the player does not steer it", again.dot(first), 1.0)

	# Fly the leg out and count the turns: every leg ends inside the arena, near
	# an edge it was flying at, and the next always heads away from that edge.
	var turns := 0
	var away_every_time := true
	var inside := true
	var step := 300.0 * 0.016
	for i in 20000:
		var before := state.aim
		var going := wander.get_direction(host, state, at, Vector2.ZERO, 0.016)
		if state.aim != before:
			turns += 1
			# Turned at the right or left edge: the new leg must head back in.
			if at.x > 0.0 and absf(at.x) >= 1024.0 * 0.85 and going.x > 0.0:
				away_every_time = false
			if at.x < 0.0 and absf(at.x) >= 1024.0 * 0.85 and going.x < 0.0:
				away_every_time = false
		at += going * step
		# One step of overshoot is the most a leg can carry past a margin rolled
		# near zero; in the game the arena clamp takes it back.
		if not state.arena.grow(step + 0.001).has_point(at):
			inside = false
	_check_bool("it keeps turning round, leg after leg", turns >= 20, true)
	_check_bool("never leaving the arena by more than a step", inside, true)
	_check_bool("and always turning back from the edge that ended a leg", away_every_time, true)

## Two wanderers sharing one .tres fly their own legs.
func _test_wanderers_fly_their_own_legs() -> void:
	var wander := WanderBehavior.new()
	var host := EntityModel.new()
	var one := _wanderer_state()
	var two := _wanderer_state()
	wander.get_direction(host, one, Vector2.ZERO, Vector2.ZERO, 0.016)
	wander.get_direction(host, two, Vector2.ZERO, Vector2.ZERO, 0.016)
	_check_bool("two wanderers pick their own legs", one.aim != two.aim, true)

func _charger() -> ChargeBehavior:
	var charge := ChargeBehavior.new()
	charge.trigger_distance = 350.0
	charge.windup_time = 0.5
	charge.charge_length = 500.0
	charge.approach_speed_share = 0.5
	return charge

## A model whose MOVEMENT_SPEED - the dash speed - is `speed`.
func _dasher(speed: float) -> EntityModel:
	var dasher := EntityModel.new()
	dasher.stats.add_modifier(StatTypes.Stat.MOVEMENT_SPEED, StatTypes.Modifier.BASE, speed, self)
	return dasher

## Chase, stop, dash straight for the authored length, and straight back into
## the chase with no recovery.
func _test_a_charger_stops_then_dashes_then_chases() -> void:
	print("\n-- charging --")
	var charge := _charger()
	var state := MovementState.new()
	var host := _dasher(600.0)
	var step := 0.05

	var walk := charge.get_direction(host, state, Vector2(1000.0, 0.0), Vector2.ZERO, step)
	_check("far away it walks at the target", walk.normalized().x, -1.0)
	_check("at its approach share", walk.length(), 0.5)
	_check_bool("and is not committed", state.committed, false)

	var stop := charge.get_direction(host, state, Vector2(300.0, 0.0), Vector2.ZERO, step)
	_check("near enough it stops dead", stop.length(), 0.0)
	_check_int("to wind up", state.zone, ChargeBehavior.Phase.WINDUP)
	_check_bool("committed, so the crowd cannot drift it", state.committed, true)

	# The target moves during the wind-up: the dash goes where it is at the END.
	var stood := step  # the frame that stopped it was already standing
	var dash := Vector2.ZERO
	for i in 100:
		dash = charge.get_direction(host, state, Vector2(300.0, 0.0), Vector2(300.0, 300.0), step)
		if dash.length() > 0.0:
			break
		stood += step
	_check_bool("it stands for the wind-up, to within a frame",
		absf(stood - charge.windup_time) <= step + 0.0001, true)
	_check("then dashes at where the target is when the stop ends", dash.normalized().dot(Vector2.DOWN), 1.0)
	_check("at full speed", dash.length(), 1.0)

	# Not re-aimed: the target jumps behind it and the dash carries on.
	var carry := charge.get_direction(host, state, Vector2(300.0, 30.0), Vector2(300.0, -900.0), step)
	_check("the dash is not re-aimed", carry.normalized().dot(Vector2.DOWN), 1.0)

	# Distance actually covered: every frame that asked for the dash, at 600.
	var covered := (dash.length() + carry.length()) * 600.0 * step
	for i in 100:
		var going := charge.get_direction(host, state, Vector2(300.0, 30.0), Vector2(300.0, -900.0), step)
		if state.zone != ChargeBehavior.Phase.DASH:
			break
		covered += going.length() * 600.0 * step
	_check_bool("it dashes charge_length at its speed, to within a frame",
		absf(covered - charge.charge_length) <= 600.0 * step + 0.0001, true)
	_check_int("then chases again", state.zone, ChargeBehavior.Phase.CHASE)
	_check_bool("no longer committed", state.committed, false)

	var after := charge.get_direction(host, state, Vector2(300.0, 30.0), Vector2(300.0, -900.0), step)
	_check("with no recovery - it walks at once", after.length(), 0.5)

## With a recovery it walks at the target after a dash, however near, and only
## winds up again once the recovery has run out.
func _test_a_charger_recovers_by_chasing() -> void:
	var charge := _charger()
	charge.recovery_time = 1.0
	var state := MovementState.new()
	var host := _dasher(600.0)
	var step := 0.05
	charge.get_direction(host, state, Vector2(300.0, 0.0), Vector2.ZERO, step)
	for i in 200:
		charge.get_direction(host, state, Vector2(300.0, 0.0), Vector2.ZERO, step)
		if state.zone == ChargeBehavior.Phase.CHASE:
			break
	_check_int("the dash ended", state.zone, ChargeBehavior.Phase.CHASE)
	var walked := 0.0
	var first := Vector2.ZERO
	for i in 100:
		var going := charge.get_direction(host, state, Vector2(100.0, 0.0), Vector2.ZERO, step)
		if i == 0:
			first = going
		if state.zone != ChargeBehavior.Phase.CHASE:
			break
		walked += step
	_check("right beside the target it walks at it", first.normalized().x, -1.0)
	_check("at its approach share", first.length(), 0.5)
	# The frame the dash ends already spends one step of it.
	_check_bool("for the recovery, to within two frames", absf(walked - charge.recovery_time) <= 2.0 * step + 0.0001, true)
	_check_int("then winds up again", state.zone, ChargeBehavior.Phase.WINDUP)

## Two chargers sharing one .tres keep their own phase - it lives on the enemy.
func _test_chargers_keep_their_own_phase() -> void:
	var charge := _charger()
	var host := _dasher(600.0)
	var near := MovementState.new()
	var far := MovementState.new()
	charge.get_direction(host, near, Vector2(100.0, 0.0), Vector2.ZERO, 0.05)
	charge.get_direction(host, far, Vector2(2000.0, 0.0), Vector2.ZERO, 0.05)
	_check_int("the near one winds up", near.zone, ChargeBehavior.Phase.WINDUP)
	_check_int("the far one is still chasing", far.zone, ChargeBehavior.Phase.CHASE)

func _keeper() -> KeepDistanceBehavior:
	var keep := KeepDistanceBehavior.new()
	keep.hold_distance = 450.0
	keep.hold_slack = 80.0
	keep.retreat_distance = 280.0
	keep.circle_speed_share = 0.5
	keep.retreat_speed_share = 1.0
	return keep

## Three zones by distance - walk in, hold, flee - with the way OUT of holding
## widened by the slack, so an enemy on the boundary does not flicker.
func _test_a_shooter_walks_in_holds_and_flees() -> void:
	print("\n-- keeping distance --")
	var keep := _keeper()
	var state := MovementState.new()
	var target := Vector2.ZERO

	var walk := keep.get_direction(null, state, Vector2(1000.0, 0.0), target, 0.016)
	_check("far away it walks straight at the target", walk.x, -1.0)
	_check("at full speed", walk.length(), 1.0)
	_check_int("and says so", state.zone, KeepDistanceBehavior.Zone.APPROACH)

	state.heading = Vector2(0.0, 1.0)
	var hold := keep.get_direction(null, state, Vector2(450.0, 0.0), target, 0.016)
	_check_int("at the hold distance it holds", state.zone, KeepDistanceBehavior.Zone.HOLD)
	_check("circling at its share of speed", hold.length(), 0.5)
	_check("round the target, not towards it", absf(hold.normalized().dot(Vector2.RIGHT)), 0.0)

	keep.get_direction(null, state, Vector2(510.0, 0.0), target, 0.016)
	_check_int("a small step back is inside the slack", state.zone, KeepDistanceBehavior.Zone.HOLD)
	keep.get_direction(null, state, Vector2(540.0, 0.0), target, 0.016)
	_check_int("past the slack it walks in again", state.zone, KeepDistanceBehavior.Zone.APPROACH)

	var flee := keep.get_direction(null, state, Vector2(0.0, 200.0), target, 0.016)
	_check_int("too close and it flees", state.zone, KeepDistanceBehavior.Zone.RETREAT)
	_check("straight away along the line from the target", flee.normalized().dot(Vector2.DOWN), 1.0)
	_check("at its retreat share", flee.length(), 1.0)

	keep.circle_speed_share = 0.0
	state = MovementState.new()
	var stand := keep.get_direction(null, state, Vector2(400.0, 0.0), target, 0.016)
	_check("with no circle share it stands", stand.length(), 0.0)

## Which way round is chosen on ENTERING the hold, from the way the enemy was
## already sliding - and chosen again the next time it walks in.
func _test_a_shooter_chooses_its_circle_on_every_arrival() -> void:
	var keep := _keeper()
	var state := MovementState.new()
	var target := Vector2.ZERO
	var at := Vector2(450.0, 0.0)
	var round_one_way := Vector2.RIGHT.orthogonal()

	keep.get_direction(null, state, Vector2(900.0, 0.0), target, 0.016)
	state.heading = round_one_way
	keep.get_direction(null, state, at, target, 0.016)
	_check("it keeps sliding the way it was going", state.turn, 1.0)

	# Still holding: the heading changing does not flip it mid-circle.
	state.heading = -round_one_way
	keep.get_direction(null, state, at, target, 0.016)
	_check("and does not turn back while it holds", state.turn, 1.0)

	# The target steps away, the enemy walks in, and arrives sliding the other way.
	keep.get_direction(null, state, Vector2(700.0, 0.0), target, 0.016)
	state.heading = -round_one_way
	keep.get_direction(null, state, at, target, 0.016)
	_check("a new arrival chooses again", state.turn, -1.0)

	# Heading straight in, it is a coin - but always one of the two.
	var straight := MovementState.new()
	keep.get_direction(null, straight, Vector2(900.0, 0.0), target, 0.016)
	straight.heading = Vector2.LEFT
	keep.get_direction(EntityModel.new(), straight, at, target, 0.016)
	_check("walking straight in it still picks a side", absf(straight.turn), 1.0)

## The authored Lyrehorn holds inside its own orb's reach.
func _test_the_authored_lyrehorn_holds_within_reach() -> void:
	var lyrehorn := load("res://content/enemies/lyrehorn.tres") as EnemyData
	var keep := lyrehorn.movement as KeepDistanceBehavior
	_check_bool("the lyrehorn keeps its distance", keep != null, true)
	if keep == null:
		return
	var reach := WeaponModel.new(lyrehorn.carried_weapons()[0]).stats.get_stat(StatTypes.Stat.RANGE)
	_check_bool("and holds where its orb reaches", keep.hold_distance < reach, true)
	_check_bool("and flees only from closer than that", keep.retreat_distance < keep.hold_distance, true)

## An enemy's shot is the PLAYER'S damage system pointed the other way: the same
## WeaponModel builds it from the weapon's stats and the wielder's, and it lands
## through the same apply_damage, so the player's armor answers it exactly as it
## answers contact damage. Nothing about the orb knows which side it is on.
func _test_the_horn_orb_hits_through_the_shared_damage_system() -> void:
	print("\n-- the horn orb --")
	var orb := load("res://content/weapons/horn_orb.tres") as WeaponData
	var species := load("res://content/enemies/lyrehorn.tres") as EnemyData
	var lyrehorn := EntityModel.new(species)
	# What main.gd's spawner does with the armaments.
	for armament in species.carried_weapons():
		_check_bool("the lyrehorn has room for its orb", lyrehorn.add_weapon(armament), true)
	_check_int("and is armed with it", lyrehorn.weapons.size(), 1)

	var weapon := WeaponModel.new(orb)
	weapon.set_wielder(lyrehorn)
	weapon.rng = lyrehorn.rng
	var shot := weapon.build_shot(orb)
	_check_bool("it is a ranged shot", shot.damage_type == StatTypes.DamageType.RANGED, true)
	_check("for the orb's own 2", shot.to_damage_event(0.0, 1.0).amount, 2.0)

	var player := _sided(Vector2.ZERO, WorldTypes.Faction.PLAYERS)
	player.stats.add_modifier(StatTypes.Stat.ARMOR, StatTypes.Modifier.FLAT, 15.0, &"test_armor")
	shot.crit_chance = 0.0
	player.apply_damage(shot.to_damage_event(0.0, 1.0))
	# Armor 15 is exactly half by armor / (armor + 15), and 1 is a whole point.
	_check("and the player's armor halves it", player.current_hp, 99.0)

	var charged := orb.projectile
	_check_bool("it charges", charged.charge_time > 0.0, true)
	_check_bool("for less than its interval, so no attack is skipped",
		charged.charge_time < orb.firing.base_interval, true)
	_check_bool("and flies until it leaves the screen", charged.expires_off_screen, true)

## A charge swells from its start size to full and stays there, and attack speed
## shortens it exactly as it shortens the interval.
func _test_a_charged_shot_grows_then_holds() -> void:
	var shot := ProjectileData.new()
	shot.charge_time = 1.0
	shot.charge_start_scale = 0.2
	_check("starts small", shot.charge_scale(0.0, 1.0), 0.2)
	_check_bool("grows past halfway by half time", shot.charge_scale(0.5, 1.0) > 0.6, true)
	_check("is full at the end", shot.charge_scale(1.0, 1.0), 1.0)
	_check("and never overshoots", shot.charge_scale(5.0, 1.0), 1.0)
	_check("double attack speed halves the charge", shot.charge_duration(2.0), 0.5)
	shot.charge_time = 0.0
	_check("no charge time means it flies at once", shot.charge_duration(1.0), 0.0)
	_check("and is drawn at full size", shot.charge_scale(0.0, 0.0), 1.0)

## A weapon's point is authored in the direction the creature's ART faces and
## mirrors with the creature, exactly as the picture does - or a lyrehorn facing
## the other way would grow its orb behind its own abdomen.
func _test_an_armament_point_mirrors_with_the_creature() -> void:
	var horns := Armament.new()
	horns.position = Vector2(-27.0, -44.0)
	_check("art faces left, facing left: as drawn", horns.placed(-1.0, true).x, -27.0)
	_check("art faces left, facing right: swapped", horns.placed(1.0, true).x, 27.0)
	_check("art faces right, facing right: as drawn", horns.placed(1.0, false).x, -27.0)
	_check("art faces right, facing left: swapped", horns.placed(-1.0, false).x, 27.0)
	_check("and never up or down", horns.placed(1.0, true).y, -44.0)

	# Two weapons, two places: the order is what ties each to its own point.
	var mouth := Armament.new()
	mouth.weapon = _make_weapon("MOUTH", 1, 0, 1.0)
	var tail := Armament.new()
	tail.weapon = _make_weapon("TAIL", 1, 0, 1.0)
	var beast := EnemyData.new()
	beast.armaments = [mouth, tail]
	var carried := beast.carried_weapons()
	_check_int("both are carried", carried.size(), 2)
	_check_bool("in authored order", carried[0] == mouth.weapon and carried[1] == tail.weapon, true)

## A larva walks until its clip has to start, stands through the clip, and the
## new creature is born on the release frame at exactly hatch_time - the part
## of the clip before the release is still time in which it can be killed.
func _test_a_larva_hatches_on_its_clock() -> void:
	var grub := load("res://content/enemies/grub.tres") as EnemyData
	_check_bool("the grub hatches", grub.hatches(), true)
	var lead := grub.hatch_lead()
	_check("the clip leads the birth by its release frame", lead, 20.0 / 20.0)
	var born := grub.hatch_time
	_check_int("it walks before the clip", grub.hatch_frame(born - lead - 0.01), -1)
	_check_int("the clip starts on its first frame", grub.hatch_frame(born - lead), 0)
	_check_bool("not yet hatched just before the release", grub.is_hatched(born - 0.01), false)
	_check_bool("hatched on the release", grub.is_hatched(born), true)
	_check_int("which is the release frame", grub.hatch_frame(born), grub.hatch_release_frame)
	var length := grub.hatch_clip.clip_length()
	_check_bool("the skin keeps falling after the birth", grub.hatch_finished(born + 0.1), false)
	_check_bool("and is gone when the clip ends", grub.hatch_finished(born - lead + length), true)

	var never := EnemyData.new()
	never.hatch_time = 5.0
	_check_bool("nothing to hatch into never hatches", never.hatches(), false)
	_check_bool("whatever its age", never.is_hatched(100.0), false)
	_check_int("and shows no clip", never.hatch_frame(4.5), -1)

	# A hatch time shorter than the clip's lead starts the clip at birth of the
	# larva rather than before it existed, and is born on the release from there.
	var quick := grub.duplicate() as EnemyData
	quick.hatch_time = 0.5
	_check_int("a hatch sooner than the lead starts the clip at once", quick.hatch_frame(0.0), 0)
	_check_bool("and is born on the release", quick.is_hatched(lead), true)

## A clutch laid together does not hatch together: every egg rolls its own
## moment between hatch_time and hatch_time_max when it is born, and the clock
## functions take that moment. A creature with no range hatches at hatch_time.
func _test_a_clutch_hatches_at_its_own_moments() -> void:
	var pod := load("res://content/enemies/silkpod.tres") as EnemyData
	var rng := RunRandom.new(7)
	var earliest := INF
	var latest := -INF
	for i in 60:
		var at := pod.roll_hatch_time(rng)
		earliest = minf(earliest, at)
		latest = maxf(latest, at)
	_check_bool("never before hatch_time", earliest >= pod.hatch_time, true)
	_check_bool("never after hatch_time_max", latest <= pod.hatch_time_max, true)
	_check_bool("and spread across the range", latest - earliest > 1.0, true)
	_check("with no rng it hatches at hatch_time", pod.roll_hatch_time(null), pod.hatch_time)

	var lead := pod.hatch_lead()
	_check_bool("not hatched before its own moment", pod.is_hatched(3.49, 3.5), false)
	_check_bool("hatched on it", pod.is_hatched(3.5, 3.5), true)
	_check_int("on the release frame", pod.hatch_frame(3.5, 3.5), pod.hatch_release_frame)
	_check_int("its clip starts its lead earlier", pod.hatch_frame(3.5 - lead, 3.5), 0)
	_check_bool("though hatch_time alone would have had it out", pod.is_hatched(3.0), true)

	var grub := load("res://content/enemies/grub.tres") as EnemyData
	_check("a creature with no range rolls hatch_time", grub.roll_hatch_time(rng), grub.hatch_time)

## A larva that hatches LEAVES rather than dies: no death effects - so no drop -
## no died signal, and afterwards it takes no damage and nobody is credited.
func _test_leaving_is_not_dying() -> void:
	var grub := EntityModel.new(load("res://content/enemies/grub.tres") as EnemyData)
	var spawned: Array = []
	grub.spawn_requested.connect(func(request: SpawnRequest) -> void: spawned.append(request))
	var deaths: Array = [0]
	grub.died.connect(func() -> void: deaths[0] += 1)
	grub.leave()
	_check_bool("it is out of the fight", grub.is_alive, false)
	_check_int("without dying", deaths[0], 0)
	_check_int("so its scrap is not dropped", spawned.size(), 0)
	var hit := DamageEvent.new()
	hit.amount = 50.0
	grub.apply_damage(hit)
	_check_int("and a hit afterwards kills nothing", deaths[0], 0)
	_check_int("nor drops anything", spawned.size(), 0)

	# Killed in time it dies the ordinary way and drops its scrap.
	var killed := EntityModel.new(load("res://content/enemies/grub.tres") as EnemyData)
	var drops: Array = []
	killed.spawn_requested.connect(func(request: SpawnRequest) -> void: drops.append(request))
	var blow := DamageEvent.new()
	blow.amount = 999.0
	killed.apply_damage(blow)
	_check_bool("a grub killed in time dies", killed.is_alive, false)
	_check_int("and drops its scrap", drops.size(), 1)

## The Lyrehorn is a BODY and a HEAD on one walk clock, and its orb rides the
## head: grown between the horns wherever this frame's drawing put them, and let
## go on the frame the horns do, whatever charge the orb is authored with.
func _test_the_lyrehorn_is_a_layered_body() -> void:
	var lyrehorn := load("res://content/enemies/lyrehorn.tres") as EnemyData
	var look := lyrehorn.flipbook as LayeredFlipbookData
	_check_bool("the lyrehorn is drawn in layers", look != null, true)
	if look == null:
		return
	_check_int("its layout reads cleanly", look.layout_problems().size(), 0)
	_check_bool("its orb rides the head", lyrehorn.armaments[0].follows_head, true)

	var picture := look.picture()
	var everywhere := true
	for walk in look.frames:
		for attack in [-1, 0, look.release_frame()]:
			var point := look.anchor(walk, attack)
			# Between the horns means above the head, and the head is above the collider.
			if point.y >= -lyrehorn.collider_radius or not picture.has_point(point):
				everywhere = false
	_check_bool("the orb sits above the body and inside the picture on every frame", everywhere, true)
	_check_bool("and moves with the walk", look.anchor(0).distance_to(look.anchor(8)) > 1.0, true)

	var charge := lyrehorn.armaments[0].weapon.projectile.charge_time
	var release := look.release_frame()
	_check_int("an attack starts on its first frame", look.attack_frame(0.0, charge), 0)
	_check_int("the charge holds the frames before the release",
		look.attack_frame(charge - 0.001, charge), release - 1)
	_check_int("the horns let go when the orb does", look.attack_frame(charge, charge), release)
	_check_int("a shorter charge brings the release forward",
		look.attack_frame(charge * 0.5, charge * 0.5), release)
	_check_int("then the head goes back to walking",
		look.attack_frame(look.attack_length(charge), charge), -1)
	_check_int("and shows the idle head before its first attack", look.attack_frame(-1.0, charge), -1)

	var tint := lyrehorn.armaments[0].weapon.projectile.tint
	_check_bool("the orb is red, as the horns glow", tint.r > 0.6 and tint.g < 0.3 and tint.b < 0.3, true)


func _test_the_authored_robot_is_drawable() -> void:
	var look := load("res://content/appearances/robot_base.tres") as AppearanceData
	_check_bool("the robot loads", look != null, true)
	if look == null:
		return
	_check_bool("it has a body", look.body != null, true)
	_check_bool("it has feet", look.foot != null, true)
	_check_bool("it has hands", look.hand != null, true)
	_check_bool("a finger for a barrel", look.hand_for(WeaponLook.Hold.TRIGGER) == look.hand_trigger, true)
	_check_bool("a palm for a load", look.hand_for(WeaponLook.Hold.SUPPORT) == look.hand_support, true)
	_check_bool("a fist for a handle", look.hand_for(WeaponLook.Hold.HANDLE) == look.hand, true)
	_check_bool("and none for what is not held", look.hand_for(WeaponLook.Hold.NONE) == null, true)
	_check_bool("only a handle turns the fist", look.hand_turn_for(WeaponLook.Hold.HANDLE) != 0.0 \
		and look.hand_turn_for(WeaponLook.Hold.SIDE) == 0.0, true)
	var plain := AppearanceData.new()
	plain.hand = look.hand
	_check_bool("a look with one hand holds everything in it",
		plain.hand_for(WeaponLook.Hold.TRIGGER) == look.hand, true)
	_check_bool("at that hand's own size",
		plain.hand_size_for(WeaponLook.Hold.TRIGGER) == plain.hand_size(), true)
	var standard := load("res://content/characters/standard_unit.tres") as CharacterData
	_check_bool("and the standard unit is that robot with a number on it",
		standard.appearance.foot == look.foot and standard.appearance.head != look.head \
			and standard.appearance.head.get_size() == look.head.get_size(), true)

## "Picks one of two at random each time": uniform, repeats allowed, on the
## COMBAT stream so a seed replays the same choices.
func _test_armaments_that_take_turns_pick_at_random() -> void:
	var creature := EnemyData.new()
	var rng := RunRandom.new(77)
	var seen := [0, 0]
	var repeats := 0
	var last := -1
	for i in 400:
		var pick := creature.next_turn(2, rng)
		seen[pick] += 1
		if pick == last:
			repeats += 1
		last = pick
	_check_bool("both attacks come up", seen[0] > 150 and seen[1] > 150, true)
	_check_bool("the same one may come twice running", repeats > 100, true)
	_check_int("one armament always has the turn", creature.next_turn(1, rng), 0)
	var again := RunRandom.new(77)
	var replay := RunRandom.new(77)
	var same := true
	for i in 50:
		same = same and creature.next_turn(2, again) == creature.next_turn(2, replay)
	_check_bool("a seed replays the same choices", same, true)

## The user's spec, asserted against the authored files: a +/-25 degree volley of
## three and a burst of three, both winding up for the clip's 0.8 s and taking
## turns, each with its own clip, leaving from the bell.
func _test_the_spinecaster_is_what_was_decided() -> void:
	var bug := load("res://content/enemies/spinecaster.tres") as EnemyData
	_check_bool("the spinecaster's attacks take turns", bug.armaments_take_turns, true)
	_check_int("it has two", bug.armaments.size(), 2)
	var volley: WeaponData = bug.armaments[0].weapon
	var burst: WeaponData = bug.armaments[1].weapon
	_check_bool("the volley is a cone", volley.spread is SpreadCone, true)
	_check_int("of three", (volley.spread as SpreadCone).count, 3)
	_check("plus or minus 25 degrees", EntityModel.new(volley).stats.get_stat(StatTypes.Stat.SPREAD_ANGLE), 25.0)
	_check_bool("the burst is a burst", burst.firing is FiringBurst, true)
	_check_int("of three", (burst.firing as FiringBurst).shots_per_burst, 3)
	_check_bool("aimed, not spread", burst.spread is SpreadSingle, true)
	for armament: Armament in bug.armaments:
		var clip := armament.clip
		_check_bool("%s has a clip" % armament.weapon.display_key, clip != null, true)
		# Both clips release their first spine on frame 16 at 20 fps.
		_check("%s winds up to the first release" % armament.weapon.display_key,
			armament.weapon.attack_lead, 16.0 / clip.frames_per_second)
		_check_bool("%s fires spines" % armament.weapon.display_key,
			armament.weapon.projectile.shape == ProjectileData.Shape.SPINE, true)
	# The burst's later spines leave on frames 21 and 26: five frames apart.
	_check("the burst's spines come five clip frames apart",
		(burst.firing as FiringBurst).shot_interval, 5.0 / bug.armaments[1].clip.frames_per_second)

## The Burstback's warning and explosion are its own drawn clips: the pressure
## clip stretched over the fuse, then the embers once at 20 fps, and its blast
## draws nothing of its own on top.
func _test_the_burstback_plays_its_death_clips() -> void:
	var bug := load("res://content/enemies/burstback.tres") as EnemyData
	var fuse := bug.fuse_clip
	var burst := bug.burst_clip
	_check_bool("the burstback has a fuse clip", fuse != null and fuse.sheet != null, true)
	_check_bool("and a burst clip", burst != null and burst.sheet != null, true)
	_check_int("the fuse clip is 12 frames", fuse.frames, 12)
	_check_int("it starts on its first frame", fuse.frame_at_share(0.0), 0)
	_check_int("halfway through the fuse it is halfway through", fuse.frame_at_share(0.5), 6)
	_check_int("its last frame shows only at the very end", fuse.frame_at_share(0.99), 11)
	_check_int("and holds there", fuse.frame_at_share(1.0), 11)
	_check("the embers last 0.7 s", burst.clip_length(), 0.7)
	var blast: BlastData = null
	for effect in bug.innate_effects:
		if effect is EffectBlast:
			blast = (effect as EffectBlast).blast
	_check_bool("its blast has a fuse to play the clip over", blast.fuse_time > 0.0, true)
	_check_bool("and draws no flash over the embers", blast.shows_flash, false)
