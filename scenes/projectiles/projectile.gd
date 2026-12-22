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
var _capsule: CapsuleShape2D
var _distance: float = 0.0
var _lifetime: float = 2.0
var _seen_on_screen: bool = false

## Damage kept so far, through every creature passed and every ricochet.
var _retained: float = 1.0
var _bounces: int = 0
var _wall_bounces_left: int = 0
var _until_pulse: float = 0.0
var _returning: bool = false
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
	if data != null and data.homing_turn > 0.0 and not _returning:
		_home_in(delta)

	var step := direction * speed * delta
	position += step
	_distance += step.length()
	_sweep(step.length())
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
	_retained *= data.damage_retained_on_bounce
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
	elif data != null and data.rest_time > 0.0 and _rest_left < 0.0:
		_rest_left = data.rest_time
		_capsule.height = _capsule.radius * 2.0
		_shape.position.x = 0.0
		queue_redraw()
	else:
		_end()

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
		if struck != null:
			fragment._already_hit.append(struck)
		fragment.position = position
		get_parent().add_child.call_deferred(fragment)

func _sweep(step: float) -> void:
	var behind := data.sweep_length(step, _distance) if data != null else 0.0
	_capsule.height = _capsule.radius * 2.0 + behind
	_shape.position.x = -behind * 0.5
	# The tracer's tail is still coming out of the barrel.
	if data != null and data.shape == ProjectileData.Shape.TRACER and _distance - step < data.length:
		queue_redraw()

## The part of the world the camera shows, in world coordinates.
func _visible_area() -> Rect2:
	return get_canvas_transform().affine_inverse() * get_viewport_rect()

func _charge(delta: float) -> void:
	var weapon := _holder.get_ref() as Weapon
	if weapon == null:
		queue_free()
		return

	global_position = weapon.global_position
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
	spark.setup(at, direction, data.tint, 6.0 + _kick * 0.7)
	get_parent().add_child.call_deferred(spark)

## `at` is where it landed, which for a fast shot is behind its own nose.
func _hit(target: EntityModel, at: Vector2) -> void:
	# Damage tapers as the projectile passes through, so a piercing shot does
	# not mow down a whole line at full power.
	var damage := snapshot.to_damage_event(_distance, _retained)
	damage.bounces = _bounces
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
			if data != null:
				_retained *= data.damage_retained_on_pierce
			return
		if bounce_left > 0:
			bounce_left -= 1
			_bounce()
			return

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

## Turns towards another target rather than reflecting off geometry - a ricochet
## that seeks is far more useful in a horde game than a physically accurate one.
func _bounce() -> void:
	var best := _nearest_enemy(INF)
	if best == null:
		_break_up(null)
		queue_free()
		return

	_bounces += 1
	if data != null:
		_retained *= data.damage_retained_on_bounce
	direction = (best.global_position - global_position).normalized()
	rotation = direction.angle()
	_reach = data.flight_limit(_reach, true) if data != null else INF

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
const ANIMATED: Array = [ProjectileData.Shape.PUFF, ProjectileData.Shape.SAW, ProjectileData.Shape.WRENCH, ProjectileData.Shape.ROCKET]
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
			ProjectileData.Shape.ROCKET:
				_draw_rocket()
				return
			ProjectileData.Shape.WRENCH:
				_draw_wrench()
				return
	if data != null and data.shape == ProjectileData.Shape.TRACER:
		_draw_tracer()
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

func _draw_rocket() -> void:
	var half := data.length * 0.5
	var wide := data.collider_radius
	var burn := 0.7 + 0.3 * sin(_distance * 0.09)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-half, -wide * 0.6), Vector2(-half - data.length * 0.7 * burn, 0.0), Vector2(-half, wide * 0.6),
	]), Color(1.0, 0.62, 0.2, 0.9))
	var body := PackedVector2Array([
		Vector2(half, 0.0), Vector2(half * 0.45, wide), Vector2(-half * 0.6, wide), Vector2(-half, wide * 1.7),
		Vector2(-half, -wide * 1.7), Vector2(-half * 0.6, -wide), Vector2(half * 0.45, -wide),
	])
	draw_colored_polygon(body, data.tint)
	body.append(body[0])
	draw_polyline(body, data.tint.darkened(0.6), 2.0, true)

func _draw_wrench() -> void:
	draw_set_transform(Vector2.ZERO, _distance * TURN_PER_UNIT)
	var half := data.length * 0.5
	var bend := PackedVector2Array([Vector2(-half, half * 0.5), Vector2(0.0, -half * 0.35), Vector2(half, half * 0.5)])
	draw_polyline(bend, data.tint.darkened(0.6), 13.0, true)
	draw_polyline(bend, data.tint, 8.0, true)
	draw_set_transform(Vector2.ZERO)

## A bright capsule with a dark rim, its nose where the hit is. It grows out of
## the barrel rather than starting behind it.
func _draw_tracer() -> void:
	var radius := data.collider_radius * _scale
	var tail := Vector2(-minf(maxf(0.0, data.length - radius * 2.0), _distance), 0.0)
	_draw_capsule(tail, radius + 2.0, data.tint.darkened(0.6))
	_draw_capsule(tail, radius, data.tint)
	_draw_capsule(tail * 0.6, radius * 0.45, data.tint.lightened(0.7))

func _draw_capsule(tail: Vector2, radius: float, colour: Color) -> void:
	draw_circle(Vector2.ZERO, radius, colour)
	if tail == Vector2.ZERO:
		return
	draw_circle(tail, radius, colour)
	draw_line(tail, Vector2.ZERO, colour, radius * 2.0)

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
