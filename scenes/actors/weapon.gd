class_name Weapon
extends Node2D

## ONE scene for every weapon - guns, melee, beams. The differences live in the
## four resources on WeaponData, not in subclasses.
##
## Fully automatic, like the genre expects: the weapon picks its own target and
## fires on its own. There is no trigger, which also means input latency over
## Remote Play never touches combat.

const PROJECTILE_SCENE := preload("res://scenes/projectiles/projectile.tscn")

var model: WeaponModel
var data: WeaponData
var wielder: Actor

## DEBUG. Scales the weapon's whole sense of time - swing animation and rate of
## fire together, so the rhythm stays coherent - without slowing the world. Set
## below 1.0 to watch a swing frame by frame; 1.0 is normal play.
var time_scale: float = 1.0

## How fast an attack may still be aimed DURING its windup, before it commits.
## Deliberately high: the windup is the aiming phase, so tracking there is
## nearly free regardless of what the swing allows once the blade is live.
const WINDUP_TRACKING_RATE := 1440.0

## With nothing in range for this long a player's weapon goes back to pointing
## the way its holder faces. The wait keeps it from dipping between two targets.
const REST_DELAY := 0.4
const REST_RATE := 720.0
var _idle_for: float = 0.0

var _target: Actor
## 1 while the gun faces right, -1 while it is mirrored to face left.
var _side: float = 1.0
## Seconds since this weapon last attacked; INF until it has.
var _since_attack: float = INF

## Whether the wielder lets this weapon start an attack. A creature whose
## armaments take turns (EnemyData.armaments_take_turns) holds every weapon but
## the one whose turn it is; anything already under way still finishes.
var trigger_allowed: bool = true

## An attack this weapon started has ENDED - its last shot is gone, burst
## included. What a creature taking turns waits for before picking the next.
signal attack_finished(weapon: Weapon)

## Weapon seconds since the current attack began - the start of its lead-in, or
## its first shot when it has none - or -1 before the first. Keeps counting
## after the attack; the wielder decides how long its clip lasts.
var _attack_elapsed: float = -1.0
## ATTACK_SPEED when the attack began, which is how fast its clip plays. Fixed
## for the attack, so a stat changing mid-clip cannot make the picture jump.
var _attack_rate: float = 1.0

## The charged shot this weapon is still growing, if any. A weapon does not
## start a second one on top of it - the same rule a swing has - so a charge
## that outlasts the interval costs rate of fire rather than stacking orbs on
## one muzzle. The validator warns about that case.
var _charging: Projectile

## Held by a machine rather than in a fist, so no hand is drawn on it.
var handless: bool = false

## The machines a SUMMON weapon has out, oldest first.
var _summons: Array[Summon] = []

# --- orbit state ------------------------------------------------------------
var _orbit_time: float = 0.0
## Where on the circle its blades start, which keeps two such weapons apart.
var orbit_phase: float = 0.0
## Seconds until each creature may be cut again, by its model.
var _orbit_rest: Dictionary = {}

# --- melee swing state -----------------------------------------------------
var _swing: SwingPattern
var _swing_snapshot: ShotSnapshot
var _swing_time: float = 0.0
## Seconds of windup, strike and return, fixed when the swing starts so an
## attack-speed change mid-swing cannot make the clock jump.
var _swing_phases: Vector3 = Vector3.ZERO
var _swing_mirrored: bool = false
var _swing_hits: Array[EntityModel] = []
var _swing_pass: int = 0
var _next_contact: int = 0
var _target_depth: float = INF
## Who the blow under way is for. Never replaced once the blade is live: a blow
## that turned to the next bug whenever its own died cleared everything round the
## wielder in one attack.
var _swing_target: Actor
## Whether the blow under way has let its shot go, see WeaponData.thrown.
var _has_thrown := false

func _init() -> void:
	# The drawings are four pixels a unit, so a weapon can be shown at 4K and on
	# a shop card; at 1080p that is a lot of shrinking.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func bind(p_data: WeaponData, p_wielder: Actor) -> void:
	data = p_data
	wielder = p_wielder
	model = WeaponModel.new(p_data)
	model.set_wielder(p_wielder.model)
	model.rng = p_wielder.model.rng

func _physics_process(delta: float) -> void:
	if model == null or data == null or wielder == null:
		return
	_since_attack += delta

	# A downed wielder's weapons stop dead, mid-swing included. They are fully
	# automatic and acquire their own targets, so without this a corpse keeps
	# firing, keeps earning currency and keeps clearing the wave it just lost.
	if wielder.model != null and not wielder.model.is_alive:
		_cancel_swing()
		return

	# One multiplier drives both the animation and the firing pattern, so a
	# slowed weapon does not start overlapping its own swings.
	delta *= time_scale

	model.cool(delta)
	_tick_own_effects(delta)
	if data.delivery == WeaponData.DeliveryKind.ORBIT:
		_advance_orbit(delta)
		queue_redraw()
		return
	_target = _acquire_target()

	# The windup is still aiming, at whatever is nearest; once the blade is live
	# the blow belongs to ONE target. Freezing the aim at the decision instead of
	# at the strike made every attack lead a target that had since moved.
	var winding := _swing != null and _swing.phase_of(_swing_clock()) == SwingPattern.Phase.WINDUP
	if winding and _target != null:
		_swing_target = _target
	var aimed_at := _target if _swing == null or winding else _held_target()
	if aimed_at != null:
		var rate := INF
		if winding or (_swing == null and data.delivery == WeaponData.DeliveryKind.MELEE_SWEEP):
			rate = WINDUP_TRACKING_RATE
		elif _swing != null:
			rate = _swing.tracking_rate(_swing_clock())
		if rate > 0.0:
			var desired := _aim_at(aimed_at.global_position - global_position)
			rotation = desired if is_inf(rate) else rotate_toward(rotation, desired, deg_to_rad(rate) * delta)
	_idle_for = _idle_for + delta if aimed_at == null and not _is_attacking() else 0.0
	if _idle_for > REST_DELAY and wielder is Character:
		_turn_to_rest(delta)

	if _swing != null:
		_advance_swing(delta)

	# The lead-in sits between wanting to attack and pulling the trigger. With
	# none authored, step_lead hands the wish straight through.
	var lead := model.lead_duration(data)
	var was_leading := model.lead_clock >= 0.0
	var mid_burst := model.burst_remaining > 0
	# A blow is never cut short, and the pause before the next starts at its end.
	model.cooldown_held = _swing != null
	var trigger := model.step_lead(lead, delta, _target != null and trigger_allowed and _swing == null)
	if _attack_elapsed >= 0.0:
		_attack_elapsed += delta
	if model.lead_clock >= 0.0 and not was_leading:
		_start_attack_clock()

	var shots := data.firing.advance(model, delta, trigger)
	if shots > 0 and lead <= 0.0 and not mid_burst:
		_start_attack_clock()
	for i in shots:
		_fire()
		_since_attack = 0.0
	if shots > 0:
		model.end_lead()
		if not model.is_attacking():
			attack_finished.emit(self)

	queue_redraw()

# --- the barrel ------------------------------------------------------------

## The angle that puts the barrel on something `towards` away, turning the gun
## over on the way when it has crossed to the other side.
func _aim_at(towards: Vector2) -> float:
	# Not at dead vertical, or a target straight above would flip it every frame.
	if absf(towards.x) > absf(towards.y) * 0.05:
		_side = signf(towards.x)
	var look := gun_look()
	return look.aim(towards, _side) if look != null else towards.angle()

## Whether an attack is still under way, its aim its own until it is over.
func _is_attacking() -> bool:
	return _swing != null or model.is_attacking() \
		or (is_instance_valid(_charging) and _charging.is_charging())

## Level, the way the holder faces - or, for a machine's gun, the way it already
## points. It is mirrored on its way past the vertical, so it is never drawn
## upside down.
func _turn_to_rest(delta: float) -> void:
	var side := _side if handless else wielder.facing()
	rotation = rotate_toward(rotation, 0.0 if side > 0.0 else PI, deg_to_rad(REST_RATE) * delta)
	var across := cos(rotation)
	if absf(across) > 0.05:
		_side = signf(across)

## The drawing of something held out and AIMED. A blade's look follows its swing
## and an orbit's goes round, so neither has a barrel to turn.
func gun_look() -> WeaponLook:
	if data.delivery in [WeaponData.DeliveryKind.MELEE_SWEEP, WeaponData.DeliveryKind.ORBIT]:
		return null
	return data.look

## From the fist to where a shot leaves, before the gun is turned. A weapon with
## no look - a creature's, which IS a point on its body - has none.
func _barrel() -> Vector2:
	var look := gun_look()
	if look == null:
		return Vector2.ZERO
	return Vector2(look.barrel().x, look.barrel().y * _side)

func muzzle_position() -> Vector2:
	return global_position + _barrel().rotated(global_rotation)

## The back of the barrel's line, level with the fist.
func _breech_position() -> Vector2:
	return global_position + Vector2(0.0, _barrel().y).rotated(global_rotation)

# --- targeting -------------------------------------------------------------

func _acquire_target() -> Actor:
	var enemies := get_tree().get_nodes_in_group(wielder.hostile_group)
	if enemies.is_empty() or data.targeting == null:
		return null

	var positions := PackedVector2Array()
	var models: Array = []
	var actors: Array[Actor] = []

	for node in enemies:
		var enemy := node as Actor
		if enemy == null or enemy.model == null or not enemy.model.is_alive:
			continue
		positions.append(enemy.global_position)
		models.append(enemy.model)
		actors.append(enemy)

	# Deliberately the WEAPON's position, not the wielder's centre. Weapons on
	# opposite sides of the mount then cover different directions on their own,
	# which turned out to feel good - do not "fix" this to use the character.
	var index := data.targeting.select(global_position, positions, models, targeting_range())
	return actors[index] if index >= 0 else null

## Slight overshoot on the acquisition range: the windup takes time and a melee
## target is normally closing, so committing exactly at maximum reach would let
## it arrive just after the blow has already passed.
const MELEE_TARGET_TOLERANCE := 1.12

## A pulse waits until something is this far inside it.
const PULSE_TARGET_SHARE := 0.9

## A melee weapon must not target further than it can physically hit. Using the
## raw RANGE stat made the sword commit to swings at 95 units when its blade
## only covered 57, so it repeatedly cut thin air.
func targeting_range() -> float:
	if data.delivery == WeaponData.DeliveryKind.MELEE_SWEEP:
		return melee_reach() * MELEE_TARGET_TOLERANCE
	if data.delivery == WeaponData.DeliveryKind.ORBIT and data.orbit != null:
		return data.orbit.radius * _reach_scale() + data.orbit.blade_radius
	if data.strikes_at_self and not data.strikes.is_empty() and data.strikes[0] != null:
		return data.strikes[0].radius_for(wielder.model, model) * PULSE_TARGET_SHARE
	return model.combined_stat(StatTypes.Stat.RANGE)

## Furthest any swing in the combo can actually connect, hitbox included.
func melee_reach() -> float:
	var reach_scale := _reach_scale()
	var furthest := 0.0
	for swing in data.melee_combo:
		if swing != null:
			furthest = maxf(furthest, swing.forward_reach() * reach_scale + swing.hitbox_radius)
	return furthest

## For melee, RANGE acts as a multiplier on the authored reach, neutral at
## MELEE_RANGE_NEUTRAL. That number is 200 rather than 100 because RANGE is a
## DISTANCE for every gun and every flat bonus, and all distances were doubled
## when the game moved to Brotato's units: a melee weapon's own RANGE doubled with
## them, so the neutral had to as well or every blade would have reached twice as
## far AND been authored twice as long.
const MELEE_RANGE_NEUTRAL := 200.0

func _reach_scale() -> float:
	return maxf(0.1, model.combined_stat(StatTypes.Stat.RANGE) / MELEE_RANGE_NEUTRAL)

# --- firing ----------------------------------------------------------------

func _fire() -> void:
	# Never restart a swing that is still running. The cooldown fix should keep
	# this from happening, but a weapon whose swing outlasts its own interval
	# would otherwise cancel itself mid-blow every time.
	if data.delivery == WeaponData.DeliveryKind.MELEE_SWEEP and _swing != null:
		return
	if is_instance_valid(_charging) and _charging.is_charging():
		return

	# ONE snapshot per shot, shared by every projectile - that is what makes all
	# eight pellets of a shotgun crit or not crit together.
	var shot := model.build_shot(data)

	var aim := Vector2.RIGHT.rotated(rotation)
	var spread := model.combined_stat(StatTypes.Stat.SPREAD_ANGLE)
	var pattern := data.spread if data.spread != null else null
	var directions := (
		pattern.directions(aim, spread, model.rng)
		if pattern != null
		else PackedVector2Array([aim])
	)

	match data.delivery:
		WeaponData.DeliveryKind.PROJECTILE:
			_fire_projectiles(shot, directions)
		WeaponData.DeliveryKind.MELEE_SWEEP:
			_start_swing(shot)
		WeaponData.DeliveryKind.GROUND_STRIKE:
			_strike(aim)
		WeaponData.DeliveryKind.BEAM:
			for direction in directions:
				_fire_beam(shot, direction)
		WeaponData.DeliveryKind.SUMMON:
			_deploy()

	model.add_heat(data.heat_per_shot)

	model.counters.add(CounterTypes.Counter.BULLETS_FIRED, directions.size())

	var holder := wielder.model
	if holder != null:
		holder.counters.add(CounterTypes.Counter.BULLETS_FIRED, directions.size())
		holder.notify_through(model, Hooks.Hook.ON_WEAPON_FIRED, shot)

	var recoil := data.recoil + model.combined_stat(StatTypes.Stat.RECOIL)
	if recoil > 0.0:
		wielder.impulse -= aim * recoil

## How many enemies this one shot goes through.
func _piercing_of(shot: ShotSnapshot) -> int:
	return roundi(model.combined_stat(StatTypes.Stat.PIERCING)) + shot.extra_pierce

func _fire_projectiles(shot: ShotSnapshot, directions: PackedVector2Array) -> void:
	if data.projectile == null:
		push_warning("Weapon: PROJECTILE delivery with no projectile data")
		return

	var scene: PackedScene = data.projectile_scene if data.projectile_scene != null else PROJECTILE_SCENE
	var pierce := _piercing_of(shot)
	var bounce := roundi(model.combined_stat(StatTypes.Stat.BOUNCING))
	var speed_multiplier := model.combined_stat(StatTypes.Stat.PROJECTILE_SPEED)
	var charge := data.projectile.charge_duration(model.combined_stat(StatTypes.Stat.ATTACK_SPEED))
	var aim := Vector2.RIGHT.rotated(rotation)

	for direction in directions:
		var projectile := scene.instantiate() as Projectile
		projectile.launch(
			data.projectile, shot, direction, pierce, bounce, speed_multiplier,
			wielder.world, wielder.hostile_group, wielder.attack_layer, wielder.attack_mask,
			model.combined_stat(StatTypes.Stat.RANGE), data.kick
		)
		projectile.dress(data.shot_size, data.shot_trail)
		projectile.ricochet(model.combined_stat(StatTypes.Stat.BOUNCE_SEEK), model.combined_stat(StatTypes.Stat.BOUNCE_KEEP))
		if charge > 0.0:
			# Each pellet keeps its angle off the aim, so a charged spread still
			# fans out around wherever the aim is when it lets go.
			projectile.hold(self, charge, aim.angle_to(direction))
			_charging = projectile
		# Out of the end of the barrel - unless it flies some other way than the
		# barrel points, or the barrel pokes through the arena wall, where it
		# would end before it began.
		var from := muzzle_position()
		if direction.dot(aim) > 0.5 and (wielder.world == null or wielder.world.is_inside(from)):
			projectile.leave_barrel(_barrel().x)
		else:
			from = _breech_position()
		projectile.global_position = from
		# Parented to the level, not the weapon: a bullet must not follow the
		# barrel once it has left it. A charging one follows the weapon by
		# asking where it is every frame, and stops asking when it launches.
		wielder.get_parent().add_child(projectile)

## A beam lands now, on everything along its line that PIERCING lets it reach.
func _fire_beam(shot: ShotSnapshot, direction: Vector2) -> void:
	if data.beam == null:
		return
	var targets := _living_enemies()
	var positions := PackedVector2Array()
	var radii := PackedFloat32Array()
	for enemy in targets:
		positions.append(enemy.global_position)
		radii.append(enemy.data.collider_radius)
	var reach := model.combined_stat(StatTypes.Stat.RANGE)
	var limit := 1 + _piercing_of(shot)
	# It hits from the fist outwards, so nothing is safe beside the barrel, and is
	# drawn from the end of it.
	var from := _breech_position()
	var struck := data.beam.hits(from, direction, reach, positions, radii, limit)
	var length := reach
	for i in struck.size():
		var enemy := targets[struck[i]]
		var distance := maxf(0.0, (enemy.global_position - from).dot(direction))
		if struck.size() >= limit:
			length = distance
		var damage := shot.to_damage_event(distance, pow(data.beam.damage_retained, float(i)))
		damage.pierced = i
		damage.pierces_left = limit - 1 - i
		enemy.model.apply_damage(damage)
	var flash := BeamFlash.new()
	flash.setup(
		PackedVector2Array([
			from + direction * minf(_barrel().x if direction.dot(Vector2.from_angle(rotation)) > 0.5 else 0.0, length),
			from + direction * length,
		]),
		data.beam.width, data.beam.tint, data.beam.jagged, data.beam.show_time
	)
	wielder.get_parent().add_child(flash)

func _living_enemies() -> Array[Actor]:
	var found: Array[Actor] = []
	for node in get_tree().get_nodes_in_group(wielder.hostile_group):
		var enemy := node as Actor
		if enemy != null and enemy.model != null and enemy.model.is_alive:
			found.append(enemy)
	return found

func _deploy() -> void:
	if data.summon == null or data.summon.weapon == null:
		return
	_summons.assign(_summons.filter(func(held: Variant) -> bool: return is_instance_valid(held)))
	var most := data.summon.most_alive(wielder.model)
	while _summons.size() >= most:
		_summons.pop_front().queue_free()
	var summon := Summon.new()
	summon.setup(data.summon, wielder, global_position, data.summon.lasting(wielder.model))
	_summons.append(summon)
	wielder.get_parent().add_child(summon)

func _exit_tree() -> void:
	for summon: Variant in _summons:
		if is_instance_valid(summon):
			(summon as Summon).queue_free()
	_summons.clear()
	# However it leaves: sold, merged, or with the machine that carried it.
	var holder := model.get_wielder() if model != null else null
	if holder != null:
		holder.let_go(model)

## The clock a weapon's own effects run on - a warm-up that wears off, say.
func _tick_own_effects(delta: float) -> void:
	if not model.listens_for(Hooks.Hook.ON_TICK) or wielder.model == null:
		return
	var tick := TickEvent.new()
	tick.delta = delta
	tick.weapon = model
	model.effects.dispatch(wielder.model, Hooks.Hook.ON_TICK, tick)

## Lays the next strike in the cycle on the floor at the target, a random
## distance off it up to strike_scatter, turned to face away from the wielder -
## so a slash mark always runs the way the creature is facing its prey.
##
## No ShotSnapshot is passed on: the blast builds its own from this weapon, as
## any blast with a weapon does, and rolls its own crit when it lands.
## Seconds from this weapon's attack, for a body that reacts to it: positive
## for as long as the last one is recent, otherwise minus the time to the next
## while it has a target and is about to fire, and INF when neither - the
## view's question, so it reads the model's cooldown rather than changing it.
func _start_attack_clock() -> void:
	_attack_elapsed = 0.0
	_attack_rate = model.combined_stat(StatTypes.Stat.ATTACK_SPEED)

## How far into its current attack this weapon is, in CLIP seconds - weapon
## seconds times the attack speed the attack began at, so a clip authored at
## speed 1 plays faster exactly as the lead-in got shorter. -1 before the first.
func attack_clip_seconds() -> float:
	if _attack_elapsed < 0.0:
		return -1.0
	return _attack_elapsed * maxf(0.05, _attack_rate)

func attack_clock(recent: float, ahead: float) -> float:
	if _since_attack < recent:
		return _since_attack
	if _target != null and model != null and model.cooldown > 0.0 and model.cooldown <= ahead:
		return -model.cooldown
	return INF

func _strike(aim: Vector2) -> void:
	if data.strikes.is_empty() or wielder == null or wielder.model == null:
		return
	var blast := data.strikes[model.strike_index % data.strikes.size()]
	model.strike_index += 1
	if blast == null:
		return

	var at := global_position + aim * model.combined_stat(StatTypes.Stat.RANGE)
	if _target != null and is_instance_valid(_target):
		at = _target.global_position
	if data.strikes_at_self:
		at = wielder.global_position
	# The mark is turned along the line from the wielder to its TARGET, taken
	# before the scatter: turned towards the scattered spot instead, it came out
	# up to ~25 degrees off the line the player can see between the two.
	var facing := at - wielder.global_position
	facing = facing.normalized() if facing.length() > 0.001 else aim
	if data.strike_scatter > 0.0:
		# Square root of a uniform share, so the landing spots fill the disc
		# evenly instead of crowding its middle.
		var off := sqrt(model.rng.randf_in(RunRandom.Stream.COMBAT, 0.0, 1.0)) * data.strike_scatter
		at += Vector2.RIGHT.rotated(model.rng.randf_in(RunRandom.Stream.COMBAT, 0.0, TAU)) * off

	wielder.model.detonate(blast, at, model, null, 1.0, blast.laid_aim(facing, model.rng))

## Which way a charged shot leaving `from` should fly: at the target as it is
## NOW, or along the weapon's last aim when it has lost its target. Null while
## the wielder cannot fire at all, which tells the shot to fizzle.
func aim_from(from: Vector2) -> Variant:
	if wielder == null or wielder.model == null or not wielder.model.is_alive:
		return null
	if _target != null and is_instance_valid(_target):
		var towards := _target.global_position - from
		if towards.length() > 0.001:
			return towards.normalized()
	return Vector2.RIGHT.rotated(rotation)

# --- melee -----------------------------------------------------------------

## Diagnostic: "-" idle, "w" winding up, "!" live blade, "r" returning.
func debug_swing_state() -> String:
	if _swing == null:
		return "-"
	var s := _swing_clock()
	if _swing.is_active(s):
		return "!"
	return "w" if _swing.phase_of(s) == SwingPattern.Phase.WINDUP else "r"

func _swing_clock() -> float:
	return _swing.clock_at(_swing_time, _swing_phases)

func _start_swing(shot: ShotSnapshot) -> void:
	var combo := data.melee_combo
	if combo.is_empty():
		push_warning("Weapon: MELEE_SWEEP delivery with no swing in melee_combo")
		return

	# The combo advances per attack, so "slash, slash, heavy thrust" is authored
	# in the list rather than coded as a state machine.
	var attack_index := model.counters.get_value(CounterTypes.Counter.MELEE_SWINGS)
	_swing = combo[attack_index % combo.size()]
	# Lock the leading edge for this blow, even if tracking crosses vertical.
	_swing_mirrored = _side < 0.0
	_swing_snapshot = shot
	_swing_time = 0.0
	_swing_pass = 0
	_next_contact = 0
	_target_depth = INF
	_swing_target = _target
	_update_swing_depth(0.0)
	_swing_phases = _swing.phase_durations(model.combined_stat(StatTypes.Stat.ATTACK_SPEED))
	_swing_hits.clear()
	_has_thrown = false

	model.counters.add(CounterTypes.Counter.MELEE_SWINGS)
	if wielder.model != null:
		wielder.model.counters.add(CounterTypes.Counter.MELEE_SWINGS)

## How fast a blow already under way slides nearer or further, in units a second.
## Quicker than a bug and a player running apart, so it never falls behind ONE
## target; slow enough that a target dying does not throw the weapon across to
## the next one in a single frame.
const DEPTH_TRACKING_RATE := 900.0
## What flies off a bug being ground.
const GRIND_SPARK := Color("ffc861")

## The blow's own target while it lives, or null.
func _held_target() -> Actor:
	if not is_instance_valid(_swing_target) or _swing_target.model == null or not _swing_target.model.is_alive:
		return null
	return _swing_target

## Keeps the last distance when the target dies: the blow finishes where it was.
func _update_swing_depth(delta: float) -> void:
	var held := _held_target()
	if _swing.contact_count() == 0 or held == null:
		return
	var reach_scale := _reach_scale()
	var wanted := global_position.distance_to(held.global_position) / reach_scale
	if is_inf(_target_depth):
		_target_depth = wanted
	else:
		_target_depth = move_toward(_target_depth, wanted, DEPTH_TRACKING_RATE * delta / reach_scale)

func _swing_offset(s: float) -> Vector2:
	return _swing.offset_at(s, _swing_mirrored, _target_depth) * _reach_scale()

func _advance_swing(delta: float) -> void:
	_update_swing_depth(delta)
	var previous := _swing_time
	var before_contact := _swing_clock() < _swing.contact_clock()
	_swing_time += delta

	# Sub-frame sampling. A fast swing moves the hitbox tens of pixels between
	# frames and a thin enemy would fall straight through the gap. Sampled in
	# SECONDS and converted, because the phase clock is not linear in time
	# across a phase boundary.
	var samples := _swing.sweep_samples
	for i in samples:
		var s := _swing.clock_at(lerpf(previous, _swing_time, float(i + 1) / float(samples)), _swing_phases)
		# Visit exact contact times even if one physics step spans several.
		# A diagonal can already have hit something before reaching its centre.
		while _next_contact < _swing.contact_count() and _swing.contact_clock(_next_contact) <= s:
			_sample_pass(_swing.contact_clock(_next_contact), _next_contact)
			_next_contact += 1
		if not _swing.pulses_only() and _swing.is_active(s):
			var second := _swing.motion == SwingPattern.Motion.CROSS_CUT and s >= 1.6
			_sample_pass(s, 1 if second else 0)

	if before_contact and _swing_clock() >= _swing.contact_clock():
		_slam()

	if _swing.is_finished(_swing_clock()):
		_cancel_swing()

func _sample_pass(s: float, index: int) -> void:
	if _swing_pass != index:
		_swing_hits.clear()
		_swing_pass = index
	_check_swing_overlap(s)

## A melee weapon with strikes sets the next one off where its blow landed.
func _slam() -> void:
	if data.strikes.is_empty():
		return
	var blast := data.strikes[model.strike_index % data.strikes.size()]
	model.strike_index += 1
	var aim := Vector2.RIGHT.rotated(rotation)
	var at := global_position + aim * _swing.forward_reach() * _reach_scale()
	if _swing.contact_count() > 0:
		at = global_position + _swing_offset(_swing.contact_clock()).rotated(rotation)
	wielder.model.detonate(blast, at, model, _swing_snapshot, 1.0, aim)

# --- orbit -------------------------------------------------------------------

## A player's blades go round the player; a machine's go round the machine.
func _orbit_centre() -> Vector2:
	return global_position if handless else wielder.global_position

func _advance_orbit(delta: float) -> void:
	var orbit := data.orbit
	if orbit == null:
		return
	rotation = 0.0
	_orbit_time += delta * maxf(0.05, model.combined_stat(StatTypes.Stat.ATTACK_SPEED))
	for held: EntityModel in _orbit_rest.keys():
		_orbit_rest[held] -= delta
		if _orbit_rest[held] <= 0.0:
			_orbit_rest.erase(held)
	var centre := _orbit_centre()
	var scale_now := _reach_scale()
	for enemy in _living_enemies():
		if _orbit_rest.has(enemy.model):
			continue
		var touch := orbit.blade_radius + enemy.data.collider_radius
		for i in orbit.count:
			var blade := centre + orbit.offset_of(i, _orbit_time, scale_now, orbit_phase)
			if blade.distance_squared_to(enemy.global_position) > touch * touch:
				continue
			_orbit_rest[enemy.model] = data.firing.interval_for(model)
			enemy.model.apply_damage(model.build_shot(data).to_damage_event())
			enemy.impulse += (enemy.global_position - centre).normalized() * orbit.knockback
			break

func _draw_orbit() -> void:
	for i in data.orbit.count:
		var at := _orbit_centre() - global_position \
			+ data.orbit.offset_of(i, _orbit_time, _reach_scale(), orbit_phase)
		var size := data.look.rim_scale(data.orbit.blade_radius)
		draw_set_transform(at, _orbit_time * data.orbit.spin, Vector2(size, size))
		draw_texture_rect(data.look.picture, data.look.placed(), false)
	draw_set_transform(Vector2.ZERO)

## Drops a swing wherever it is. Used both when one finishes and when the
## wielder goes down - a swing left half-finished would otherwise resume from a
## stale angle the moment they are revived.
func _cancel_swing() -> void:
	_swing = null
	_swing_target = null
	_swing_snapshot = null
	_swing_hits.clear()

func _check_swing_overlap(s: float) -> void:
	if _swing.max_targets > 0 and _swing_hits.size() >= _swing.max_targets:
		return

	var centre := global_position + _swing_offset(s).rotated(rotation)
	var radius := _swing.hitbox_radius

	for node in get_tree().get_nodes_in_group(wielder.hostile_group):
		var enemy := node as Actor
		if enemy == null or enemy.model == null or not enemy.model.is_alive:
			continue
		if _swing_hits.has(enemy.model):
			continue

		var hit_range := radius + enemy.data.collider_radius
		if centre.distance_squared_to(enemy.global_position) > hit_range * hit_range:
			continue

		_land_swing_hit(enemy, centre)
		if _swing.max_targets > 0 and _swing_hits.size() >= _swing.max_targets:
			return

func _land_swing_hit(enemy: Actor, from: Vector2) -> void:
	# Cleave taper: each additional enemy in the same swing takes a share of
	# what the previous one did. Above 1.0 it rewards hitting a crowd instead.
	var retained := pow(_swing.cleave_retained, float(_swing_hits.size()))
	_swing_hits.append(enemy.model)

	var damage := _swing_snapshot.to_damage_event(0.0, retained)
	enemy.model.apply_damage(damage)
	if data.thrown != null and not _has_thrown:
		_has_thrown = true
		_throw_from(enemy)

	if _swing.knockback > 0.0:
		var away := enemy.global_position - from
		if _swing.contact_count() > 0:
			away = enemy.global_position - wielder.global_position
		enemy.impulse += away.normalized() * _swing.knockback

	if _swing.motion == SwingPattern.Motion.GRIND:
		var spark := ImpactSpark.new()
		var ahead := Vector2.RIGHT.rotated(rotation)
		spark.setup(from + ahead * _swing.hitbox_radius * 0.7, ahead, GRIND_SPARK, 11.0)
		# Over the tool as well as the bug, or the blade hides it.
		spark.z_index = wielder.z_index + 1
		wielder.get_parent().add_child(spark)

## Lets the blow's shot go from `struck`, which it leaves alone.
func _throw_from(struck: Actor) -> void:
	var towards := Vector2.RIGHT.rotated(rotation)
	var reach := data.thrown_ahead * _reach_scale()
	if data.thrown_ahead <= 0.0:
		var others := _living_enemies().filter(func(enemy: Actor) -> bool: return enemy != struck)
		if others.is_empty():
			return
		var target: Actor = others[model.rng.randi_in(RunRandom.Stream.COMBAT, 0, others.size() - 1)]
		towards = target.global_position - struck.global_position
		reach = INF
	var projectile := PROJECTILE_SCENE.instantiate() as Projectile
	projectile.launch(
		data.thrown, _swing_snapshot.scaled(data.thrown_share), towards,
		_piercing_of(_swing_snapshot), roundi(model.combined_stat(StatTypes.Stat.BOUNCING)),
		model.combined_stat(StatTypes.Stat.PROJECTILE_SPEED),
		wielder.world, wielder.hostile_group, wielder.attack_layer, wielder.attack_mask, reach
	)
	projectile.ricochet(model.combined_stat(StatTypes.Stat.BOUNCE_SEEK), model.combined_stat(StatTypes.Stat.BOUNCE_KEEP))
	projectile.leave_alone(struck.model)
	projectile.global_position = struck.global_position
	wielder.get_parent().add_child(projectile)

## Seconds the flash at the barrel lasts. Three frames: long enough to be seen,
## short enough that a gun firing ten times a second flickers, not glows.
const FLASH_TIME := 0.05

## `at` is the end of the barrel, wherever the kick has it.
func _draw_muzzle_flash(at: Vector2) -> void:
	if data == null or data.kick <= 0.0 or _since_attack >= FLASH_TIME:
		return
	var size := (0.5 + data.kick * 0.022) * lerpf(1.0, 0.45, _since_attack / FLASH_TIME)
	BrassArt.draw_flash(self, at, size)

## A weapon with no look is a creature's, which the creature's own picture shows.
func _draw() -> void:
	if data == null or data.look == null:
		return
	if data.delivery == WeaponData.DeliveryKind.ORBIT:
		if wielder != null and wielder.model != null and wielder.model.is_alive and data.orbit != null:
			_draw_orbit()
		return
	var heat := model.heat_ratio() if model != null else 0.0
	var tint := Color.WHITE.lerp(Color(1.0, 0.5, 0.4), heat)

	if data.delivery == WeaponData.DeliveryKind.MELEE_SWEEP:
		if _swing != null:
			var s := _swing_clock()
			_draw_blade(_swing_offset(s), _swing.tilt_at(s, _swing_mirrored), tint)
		elif not data.melee_combo.is_empty() and data.melee_combo[0] != null:
			# Where the swing starts and ends, so the blade does not jump on
			# either side of an attack.
			_draw_blade(Vector2.RIGHT * data.melee_combo[0].rest_distance * _reach_scale(), 0.0, tint)
		return

	if _is_out_flying():
		return
	# The hand goes back with the gun it holds.
	var back := Vector2.LEFT * data.kick_offset(_since_attack)
	draw_set_transform(back, 0.0, Vector2(1.0, _side))
	draw_texture_rect(data.look.picture, data.look.placed(), false, tint)
	draw_set_transform(Vector2.ZERO)
	_draw_hand(back, 0.0, _side)
	_draw_muzzle_flash(back + _barrel())

## A drone hovers where a weapon would be held until it is sent off, and there is
## only the one: while it is out, nothing is left beside its owner.
func _is_out_flying() -> bool:
	if data.summon == null or data.summon.motion != SummonData.Motion.FOLLOWS:
		return false
	return _summons.any(func(held: Variant) -> bool: return is_instance_valid(held))

## `centre` is the middle of the blow and `tilt` the way the blade points. The
## fist is where the drawing's grip is, so it carries the blade through the cut.
func _draw_blade(centre: Vector2, tilt: float, tint: Color) -> void:
	# By the FIRST blow of a combo, or the fist would jump along the handle
	# between two of different sizes.
	var first := data.melee_combo[0]
	var grip := data.look.blade_grip(centre, Vector2.from_angle(tilt), first.tip_distance())
	# A cut leads with the edge, which is drawn on the underside; a stab keeps
	# the drawing the right way up.
	var over := -1.0 if _swing_mirrored else 1.0
	# A grind lasts long enough for its target to cross to the other side.
	if _swing == null or _swing.motion in [SwingPattern.Motion.THRUST, SwingPattern.Motion.GRIND]:
		over = _side
	elif _swing.turns_over_at(_swing_clock()):
		over = -over
	draw_set_transform(grip, tilt, Vector2(1.0, over))
	draw_texture_rect(data.look.picture, data.look.placed(), false, tint)
	draw_set_transform(Vector2.ZERO)
	_draw_hand(grip, tilt, over)

# --- the hand ----------------------------------------------------------------
#
# THE GRIP IS WHERE THE HAND IS. A gun's grip is this node's origin, which is
# the point WeaponMount gives it, so the barrel extends out of the fist. A blade's grip travels with the swing, so the fist carries the blade
# through the cut rather than the blade flying past a hand that stays put.
#
# A drawn weapon is placed so ITS grip lands on this point (WeaponLook.grip).

func _appearance() -> AppearanceData:
	if wielder == null or wielder.data == null:
		return null
	return wielder.data.appearance

## `along` is the way the weapon points at the grip, in this node's frame, and
## `mirror` is -1 when the weapon is drawn turned over, or the hand would hang
## upside down on it.
func _draw_hand(at: Vector2, along: float, mirror: float) -> void:
	var look := _appearance()
	if look == null or handless:
		return
	var picture := look.hand_for(data.look.hold)
	if picture == null:
		return
	var size := look.hand_size_for(data.look.hold)
	var placed := Transform2D(along, at)
	var flipped := Transform2D(Vector2(1.0, 0.0), Vector2(0.0, mirror), Vector2.ZERO)
	var turned := Transform2D(look.hand_turn_for(data.look.hold), data.look.hand_offset)
	draw_set_transform_matrix(placed * flipped * turned)
	draw_texture_rect(picture, Rect2(-size * 0.5, size), false, look.hand_tint)
	RobotFigure.draw_on_limb(
		self, wielder.worn_look(), AppearanceLayer.Place.ON_HAND, placed * flipped * turned, wielder.layer_clocks
	)
	draw_set_transform_matrix(Transform2D.IDENTITY)
