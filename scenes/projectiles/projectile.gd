class_name Projectile
extends Area2D

## A fired projectile. Deliberately lightweight: it carries the shot snapshot
## rather than owning a model, so a shotgun blast spawns eight of these without
## allocating eight sets of managers.
##
## The snapshot is SHARED with every other projectile from the same shot, which
## is what makes all eight pellets crit together.

var data: ProjectileData
var snapshot: ShotSnapshot
var shooter: EntityModel
var world: WorldModel

## Which group this shot may seek when it bounces. Set by launch() from the
## wielder, so an enemy ricochet chases players rather than other bugs.
var hostile_group: StringName = &"enemies"

var direction: Vector2 = Vector2.RIGHT
var speed: float = 840.0

var pierce_left: int = 0
var bounce_left: int = 0

## Where the wielder's range ends this shot. INF for one its range never ends.
var _reach: float = INF
## WeaponData.kick of the gun that fired it, which sizes the spark it leaves.
var _kick: float = 0.0
## WeaponData.shot_size and shot_trail of that gun: how a TRACER is drawn.
var _size: float = 1.0
var _trail_length: float = 0.0
var _trail: ShotTrail
## How much barrel is behind it when it starts - see leave_barrel().
var _barrel: float = 0.0
var _capsule: CapsuleShape2D
var _distance: float = 0.0
var _lifetime: float = 2.0
var _seen_on_screen: bool = false

## Damage kept so far, through every creature passed and every ricochet.
var _retained: float = 1.0
var _bounces: int = 0
## Enemies it has been through.
var _pierced: int = 0
var _wall_bounces_left: int = 0
var _until_pulse: float = 0.0
var _returning: bool = false
## Sent back by an effect, once in its life; `_turning` until the next step.
var _turned: bool = false
var _turning: bool = false
## Seconds left of lying in wait, or -1 while it flies.
var _rest_left: float = -1.0

# --- charging ----------------------------------------------------------------
## The weapon a charging shot belongs to. While set, the shot sits on the weapon,
## grows, and can hit nothing; cleared at launch. A WeakRef because the weapon
## can be sold, or its wielder freed, mid-charge.
var _holder: WeakRef
var _charge_elapsed: float = 0.0
var _charge_duration: float = 0.0
## This shot's angle off the weapon's aim, kept so a charged spread still fans.
var _charge_spread: float = 0.0
## Drawn size as a share of full; 1 except while charging.
var _scale: float = 1.0
## One projectile must not hit the same enemy twice on the way through.
var _already_hit: Array[EntityModel] = []
## Chances of the weapon that let it go, see Ricochet.
var _seek_chance: float = 0.0
var _keep_chance: float = 0.0
## Flying back at whoever fired it, to bounce off them.
var _homeward: Actor = null

@onready var _shape: CollisionShape2D = $CollisionShape2D

func launch(
	p_data: ProjectileData,
	p_snapshot: ShotSnapshot,
	p_direction: Vector2,
	p_pierce: int,
	p_bounce: int,
	speed_multiplier: float,
	p_world: WorldModel = null,
	p_hostile_group: StringName = &"enemies",
	p_layer: int = Actor.LAYER_PLAYER_HITBOX,
	p_mask: int = Actor.LAYER_ENEMY_HURTBOX,
	p_range: float = INF,
	p_kick: float = 0.0
) -> void:
	data = p_data
	snapshot = p_snapshot
	shooter = p_snapshot.source
	world = p_world
	direction = p_direction.normalized()
	pierce_left = p_pierce
	bounce_left = p_bounce
	speed = p_data.speed * p_data.speed_scale * speed_multiplier
	_lifetime = p_data.lifetime
	_reach = p_data.flight_limit(p_range)
	_wall_bounces_left = p_data.wall_bounces
	_until_pulse = p_data.pulse_interval
	_kick = p_kick

	# Whose side this shot is on, in both vocabularies: layers for what it can
	# collide with, and a group for what it may seek when it bounces.
	hostile_group = p_hostile_group
	collision_layer = p_layer
	collision_mask = p_mask

## How big a TRACER is drawn and how long a tail it leaves. Looks only: what it
## hits is still its collider.
func dress(size: float, trail: float) -> void:
	_size = size
	_trail_length = trail

## How its bounces go: the chance of the nearest target instead of a random one,
## and the chance that a bounce is not used up.
func ricochet(seek: float, keep: float) -> void:
	_seek_chance = seek
	_keep_chance = minf(keep, StatTypes.CAPS[StatTypes.Stat.BOUNCE_KEEP])

## Somebody it goes past as if it had hit them already.
func leave_alone(target: EntityModel) -> void:
	_already_hit.append(target)

## Starts this shot `length` in front of the fist, at the end of the barrel. It
## still ends where the wielder's range does and hurts by the distance from the
## fist, and its first step reaches back down the barrel: a bug pressed up
## against the robot stands nearer than the end of a long gun.
func leave_barrel(length: float) -> void:
	_barrel = length
	_reach = maxf(1.0, _reach - length)

## Makes this a CHARGED shot: it waits on `weapon` for `duration`
## seconds, growing, and only then flies. Called before it enters the tree.
func hold(weapon: Weapon, duration: float, spread_angle: float) -> void:
	_holder = weakref(weapon)
	_charge_duration = duration
	_charge_spread = spread_angle
	_scale = data.charge_scale(0.0, duration) if data != null else 1.0
	# Nothing to hit while it grows: an orb that touches a player standing at
	# the creature's head would be contact damage wearing a projectile's face.
	monitoring = false
	monitorable = false

func is_charging() -> bool:
	return _holder != null

func _ready() -> void:
	# A capsule along the flight, lying on its side: a plain circle until the
	# shot moves, then stretched back over the ground its last step covered.
	_capsule = CapsuleShape2D.new()
	_capsule.radius = data.collider_radius if data != null else 8.0
	_capsule.height = _capsule.radius * 2.0
	_shape.shape = _capsule
	_shape.rotation = PI / 2.0
	area_entered.connect(_on_area_entered)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	if _holder != null:
		_charge(delta)
		return

	if _rest_left >= 0.0:
		_rest_left -= delta
		if _rest_left <= 0.0:
			_end()
		return

	if _returning and not _come_back():
		return
	if _turning:
		_turn()
		if is_queued_for_deletion():
			return
	if data != null and data.homing_turn > 0.0 and not _returning:
		_home_in(delta)

	if _trail == null and _trail_length > 0.0 and data != null and data.shape == ProjectileData.Shape.TRACER:
		_trail = ShotTrail.new()
		_trail.setup(global_position, _size, _trail_length, speed)
		get_parent().add_child(_trail)

	var step := direction * speed * delta
	position += step
	if _trail != null:
		_trail.reach(global_position)
	_distance += step.length()
	_sweep(step.length())
	if _homeward != null and _passed_shooter(step):
		return
	if data != null and data.shape in ANIMATED:
		queue_redraw()

	if data != null and data.pulse_interval > 0.0:
		_until_pulse -= delta
		if _until_pulse <= 0.0:
			_until_pulse += data.pulse_interval
			_run_projectile_effects(_impact(null, global_position))

	if _distance >= _reach:
		_reach_the_end()
		return

	if data == null or data.lifetime > 0.0:
		_lifetime -= delta
		if _lifetime <= 0.0:
			_end()
			return

	# Enemies are clamped inside the arena, so a projectile past the wall can
	# never hit anything again - and drawing it outside the floor looks wrong.
	if world != null and not world.is_inside(global_position):
		if _wall_bounces_left > 0:
			_rebound()
		elif data != null and data.returns and not _returning:
			_reach_the_end()
		else:
			global_position = world.clamp_to_bounds(global_position)
			if not _sent_back():
				_end()
				return

	if data != null and data.expires_off_screen:
		var on_screen := _visible_area().grow(data.collider_radius).has_point(global_position)
		if on_screen:
			_seen_on_screen = true
		elif _seen_on_screen:
			queue_free()

# --- the ways a flight goes on, or ends -----------------------------------------

## How far a homing shot looks for something to turn towards.
const HOMING_SIGHT := 520.0

func _home_in(delta: float) -> void:
	var prey := _nearest_enemy(HOMING_SIGHT)
	if prey == null:
		return
	var wanted := (prey.global_position - global_position).angle()
	rotation = rotate_toward(direction.angle(), wanted, deg_to_rad(data.homing_turn) * delta)
	direction = Vector2.from_angle(rotation)

## Turns for the hand that threw it. False once it is back, or there is no hand.
func _come_back() -> bool:
	if shooter == null or not shooter.is_alive:
		queue_free()
		return false
	var home := shooter.world_position - global_position
	if home.length() < 40.0:
		queue_free()
		return false
	direction = home.normalized()
	rotation = direction.angle()
	return true

func _rebound() -> void:
	_wall_bounces_left -= 1
	_bounces += 1
	_retained = ProjectileData.retained_after(_retained, data.damage_retained_on_bounce)
	var kept := world.clamp_to_bounds(global_position)
	var out := global_position - kept
	if absf(out.x) > 0.0:
		direction.x = -direction.x
	if absf(out.y) > 0.0:
		direction.y = -direction.y
	global_position = kept
	rotation = direction.angle()
	# A wall is a fresh start: what it passed on the way out it may hit again.
	_already_hit.clear()

func _reach_the_end() -> void:
	if data != null and data.returns and not _returning:
		_returning = true
		_reach = INF
		_already_hit.clear()
	elif _sent_back():
		return
	elif data != null and data.rest_time > 0.0 and _rest_left < 0.0:
		_rest_left = data.rest_time
		_capsule.height = _capsule.radius * 2.0
		_shape.position.x = 0.0
		queue_redraw()
	else:
		_end()

## Asks the shooter's effects whether it flies back the way it came, to where it
## was fired. Never twice, and never after a bounce, which has no range to end.
func _sent_back() -> bool:
	if _turned or _bounces > 0 or data == null or not data.can_turn_back():
		return false
	if shooter == null or not shooter.listens_for(Hooks.Hook.ON_RANGE_END):
		return false
	var impact := _impact(null, global_position)
	shooter.notify(Hooks.Hook.ON_RANGE_END, impact)
	if not impact.turn_back:
		return false
	_turned = true
	# Only at the next step: what the last one passed is still being reported.
	_turning = true
	# A step more than the way back: nothing its last step reaches is hit, and who
	# stands at the muzzle is who chases the shooter.
	_reach = _distance * 2.0 + speed * get_physics_process_delta_time()
	_lifetime = maxf(_lifetime, _distance / maxf(speed, 1.0) + 0.2)
	return true

func _turn() -> void:
	_turning = false
	direction = -direction
	rotation = direction.angle()
	_already_hit.clear()
	# Whoever it is still inside of does not enter it again.
	for area in get_overlapping_areas():
		_on_area_entered(area)

## The end of a flight that hit nothing last.
func _end() -> void:
	if data != null and data.bursts_at_end:
		_run_projectile_effects(_impact(null, global_position))
	_break_up(null)
	queue_free()

## Throws the fragments. `struck` is what it broke on, which they leave alone.
func _break_up(struck: EntityModel) -> void:
	if data == null or data.split_into == null or data.split_count <= 0:
		return
	var part := snapshot.scaled(data.split_share)
	var turn := randf() * TAU / float(data.split_count) if struck == null else direction.angle()
	for i in data.split_count:
		var fragment := (load(scene_file_path) as PackedScene).instantiate() as Projectile
		fragment.launch(
			data.split_into, part, Vector2.from_angle(turn + TAU * (float(i) + 0.5) / float(data.split_count)),
			0, 0, 1.0, world, hostile_group, collision_layer, collision_mask, INF, _kick * 0.5
		)
		fragment.dress(_size * 0.7, _trail_length * 0.5)
		if struck != null:
			fragment.leave_alone(struck)
		fragment.position = position
		get_parent().add_child.call_deferred(fragment)

func _sweep(step: float) -> void:
	var behind := data.sweep_length(step, _distance) if data != null else 0.0
	if _distance <= step:
		behind += _barrel
	_capsule.height = _capsule.radius * 2.0 + behind
	_shape.position.x = -behind * 0.5

## The part of the world the camera shows, in world coordinates.
func _visible_area() -> Rect2:
	return get_canvas_transform().affine_inverse() * get_viewport_rect()

func _charge(delta: float) -> void:
	var weapon := _holder.get_ref() as Weapon
	if weapon == null:
		queue_free()
		return

	global_position = weapon.muzzle_position()
	_charge_elapsed += delta
	_scale = data.charge_scale(_charge_elapsed, _charge_duration)
	queue_redraw()
	if _charge_elapsed < _charge_duration:
		return

	# Aimed NOW, not when the charge began: the growing shot is the warning, and
	# where the player stands when it lets go is what it was warning about.
	var aim: Variant = weapon.aim_from(global_position)
	if aim == null:
		queue_free()
		return
	direction = (aim as Vector2).rotated(_charge_spread)
	rotation = direction.angle()
	_holder = null
	_scale = 1.0
	set_deferred(&"monitoring", true)
	set_deferred(&"monitorable", true)

func _on_area_entered(area: Area2D) -> void:
	# Two creatures reached in one step both report in, and a shot that is spent
	# on the first must not hit the second.
	if is_queued_for_deletion():
		return
	var actor := area.get_parent() as Actor
	if actor == null or actor.model == null or not actor.model.is_alive:
		return
	if _already_hit.has(actor.model):
		return
	_already_hit.append(actor.model)

	_hit(actor.model, _contact_with(actor))

## Where on its flight the shot met `actor`: the near side of the body, on the
## line it flew. Its nose is up to a whole step further on by now.
func _contact_with(actor: Actor) -> Vector2:
	var radius := actor.data.collider_radius if actor.data != null else 0.0
	var along := (actor.global_position - global_position).dot(direction) - radius
	return global_position + direction * minf(0.0, along)

## Added deferred: it is asked for inside a physics callback.
func _spark(at: Vector2) -> void:
	var spark := ImpactSpark.new()
	# Pellets land together, and nine full stars would hide what they hit.
	spark.setup(at, direction, data.tint, (6.0 + _kick * 0.7) * minf(1.0, pow(_size, 2.5)))
	get_parent().add_child.call_deferred(spark)

## `at` is where it landed, which for a fast shot is behind its own nose.
func _hit(target: EntityModel, at: Vector2) -> void:
	# Damage tapers as the projectile passes through, so a piercing shot does
	# not mow down a whole line at full power.
	var damage := snapshot.to_damage_event(_distance + _barrel, _retained)
	damage.bounces = _bounces
	damage.pierced = _pierced
	damage.pierces_left = pierce_left
	var dealt := target.apply_damage(damage)
	if data != null and not is_zero_approx(data.knockback):
		target.shove(direction * data.knockback)
	if _kick > 0.0:
		_spark(at)

	var impact := _impact(target, at)
	impact.damage_dealt = dealt

	# Dispatched on the shooter: explosions and chains belong to whoever fired.
	if shooter != null:
		shooter.notify(Hooks.Hook.ON_IMPACT, impact)
	_run_projectile_effects(impact)

	# Effects may have granted extra passes.
	pierce_left = impact.pierce_left
	bounce_left = impact.bounce_left

	if not impact.consume_projectile:
		if pierce_left > 0:
			pierce_left -= 1
			_pierced += 1
			if data != null:
				_retained = ProjectileData.retained_after(_retained, data.damage_retained_on_pierce)
			return
		if bounce_left > 0 and shooter != null:
			if not shooter.rng.chance(RunRandom.Stream.COMBAT, _keep_chance):
				bounce_left -= 1
			_bounces += 1
			pierce_left += impact.pierce_after_bounce
			if data != null:
				_retained = ProjectileData.retained_after(_retained, data.damage_retained_on_bounce)
			_bounce_from(at, impact.may_return_to_shooter)
			return

	if _trail != null:
		_trail.finish(at)
	_break_up(target)
	queue_free()

func _impact(target: EntityModel, at: Vector2) -> ImpactEvent:
	var impact := ImpactEvent.new()
	impact.shooter = shooter
	impact.target = target
	impact.snapshot = snapshot
	impact.position = at
	impact.direction = direction
	impact.distance_travelled = _distance
	impact.pierce_left = pierce_left
	impact.bounce_left = bounce_left
	impact.bounces = _bounces
	return impact

## Off to another target in a straight line. With nobody left it still bounces,
## anywhere at all, and leaves the arena.
func _bounce_from(at: Vector2, off_shooter: bool) -> void:
	var targets := _targets(off_shooter)
	var spots := PackedVector2Array()
	for actor in targets:
		spots.append(actor.global_position)
	var nearest := shooter.rng.chance(RunRandom.Stream.COMBAT, _seek_chance)
	var chosen := Ricochet.pick(spots, at, nearest, shooter.rng)
	_homeward = null
	_turning = false
	if chosen < 0:
		direction = Vector2.from_angle(randf() * TAU)
	else:
		direction = (spots[chosen] - at).normalized()
		if targets[chosen].model == shooter:
			_homeward = targets[chosen]
	# From where it struck, which for a fast shot is behind its own nose.
	global_position = at
	rotation = direction.angle()
	if data != null:
		_reach = data.flight_limit(_reach, true)
		_lifetime = Ricochet.lifetime(data.lifetime, speed, world.get_size() if world != null else Vector2.ZERO)

## Everybody it may fly at next: enemies it has not hit, and perhaps its shooter.
func _targets(off_shooter: bool) -> Array[Actor]:
	var found: Array[Actor] = []
	for node in get_tree().get_nodes_in_group(hostile_group):
		var enemy := node as Actor
		if enemy != null and enemy.model != null and enemy.model.is_alive and not _already_hit.has(enemy.model):
			found.append(enemy)
	if off_shooter and shooter.is_alive:
		for node in get_tree().get_nodes_in_group(Actor.GROUP_FOR[shooter.faction]):
			var actor := node as Actor
			if actor != null and actor.model == shooter:
				found.append(actor)
	return found

## Whether this step reached the shooter it was flying back at. If so it bounces
## off them for free, and may hit everybody again.
func _passed_shooter(step: Vector2) -> bool:
	if not is_instance_valid(_homeward) or not _homeward.model.is_alive:
		_homeward = null
		return false
	var spot := _homeward.global_position
	var nearest := Geometry2D.get_closest_point_to_segment(spot, global_position - step, global_position)
	if nearest.distance_to(spot) > _homeward.data.collider_radius + _capsule.radius:
		return false
	_already_hit.clear()
	_bounce_from(nearest, false)
	return true

## The nearest living enemy this shot has not been through, within `sight`.
func _nearest_enemy(sight: float) -> Actor:
	var best: Actor = null
	var best_distance := sight * sight
	for node in get_tree().get_nodes_in_group(hostile_group):
		var enemy := node as Actor
		if enemy == null or enemy.model == null or not enemy.model.is_alive or _already_hit.has(enemy.model):
			continue
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy
	return best

## However it went - spent, out of range, out of the arena, the wave over - its
## tail must not be left hanging in the air.
func _exit_tree() -> void:
	if _trail != null and is_instance_valid(_trail):
		_trail.finish(global_position)

func _run_projectile_effects(impact: ImpactEvent) -> void:
	if data == null or shooter == null:
		return
	for effect in data.innate_effects:
		if effect == null:
			continue
		# Shared instance per definition; per-projectile state travels on the
		# event rather than in the instance.
		effect.execute(shooter, EffectInstance.new(effect, data), impact)

## A thorn in local space, tip along +x, authored 38 long and 10 wide and scaled
## to the data's length and collider width. The shape the user picked from a
## preview of the Spinecaster's shot.
const SPINE_OUTLINE := [Vector2(22, 0), Vector2(-2, 5), Vector2(-16, 3), Vector2(-16, -3), Vector2(-2, -5)]
const SPINE_LENGTH := 38.0
const SPINE_HALF_WIDTH := 5.0
const SPINE_EDGE := Color("2b1e18")
const SPINE_RIDGE := Color("b89a6c")

## The shapes that change while they fly.
const ANIMATED: Array = [ProjectileData.Shape.PUFF, ProjectileData.Shape.SAW, ProjectileData.Shape.WRENCH]
const TURN_PER_UNIT := 0.03

func _draw() -> void:
	if data != null:
		match data.shape:
			ProjectileData.Shape.SPINE:
				_draw_spine()
				return
			ProjectileData.Shape.PUFF:
				_draw_puff()
				return
			ProjectileData.Shape.SAW:
				draw_saw(self, Vector2.ZERO, data.collider_radius * _scale, _distance * TURN_PER_UNIT, data.tint)
				return
			ProjectileData.Shape.TRACER:
				BrassArt.draw_round(self, _size * _scale)
				return
			ProjectileData.Shape.WRENCH:
				_draw_wrench()
				return
	var radius := (data.collider_radius if data != null else 8.0) * _scale
	var colour := data.tint if data != null else Color(1.0, 0.9, 0.5)
	draw_circle(Vector2.ZERO, radius, colour)
	# A dark rim, so a bright shot still has an edge over a bright floor.
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, colour.darkened(0.55), 2.0)

## A disc with teeth, shared with the blades of an ORBIT weapon.
static func draw_saw(canvas: CanvasItem, at: Vector2, radius: float, turn: float, tint: Color) -> void:
	const TEETH := 9
	var outline := PackedVector2Array()
	for i in TEETH * 2:
		var reach := radius if i % 2 == 0 else radius * 0.74
		outline.append(at + Vector2.from_angle(turn + PI * float(i) / float(TEETH)) * reach)
	canvas.draw_colored_polygon(outline, tint)
	outline.append(outline[0])
	canvas.draw_polyline(outline, tint.darkened(0.6), 2.0, true)
	canvas.draw_circle(at, radius * 0.28, tint.darkened(0.5))

## Swells and thins as it goes, so a stream of them reads as a jet.
func _draw_puff() -> void:
	var along := clampf(_distance / _reach, 0.0, 1.0) if _reach < INF else 0.5
	var radius := data.collider_radius * lerpf(0.45, 1.25, along)
	draw_circle(Vector2.ZERO, radius, Color(data.tint, lerpf(0.75, 0.12, along)))
	draw_circle(Vector2.ZERO, radius * 0.5, Color(data.tint.lightened(0.45), lerpf(0.8, 0.0, along)))

func _draw_wrench() -> void:
	draw_set_transform(Vector2.ZERO, _distance * TURN_PER_UNIT)
	var half := data.length * 0.5
	var bend := PackedVector2Array([Vector2(-half, half * 0.5), Vector2(0.0, -half * 0.35), Vector2(half, half * 0.5)])
	draw_polyline(bend, data.tint.darkened(0.6), 13.0, true)
	draw_polyline(bend, data.tint, 8.0, true)
	draw_set_transform(Vector2.ZERO)

## Drawn along +x: the node is turned to its flight, so the tip leads.
func _draw_spine() -> void:
	var along := (data.length if data.length > 0.0 else SPINE_LENGTH) / SPINE_LENGTH * _scale
	var across := data.collider_radius / SPINE_HALF_WIDTH * _scale
	var outline := PackedVector2Array()
	for point: Vector2 in SPINE_OUTLINE:
		outline.append(Vector2(point.x * along, point.y * across))
	draw_colored_polygon(outline, data.tint)
	var closed := outline.duplicate()
	closed.append(outline[0])
	draw_polyline(closed, SPINE_EDGE, 2.0, true)
	draw_line(Vector2(-12.0 * along, 0.0), Vector2(14.0 * along, 0.0), SPINE_RIDGE, 1.5, true)
