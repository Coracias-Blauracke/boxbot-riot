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

var _distance: float = 0.0
var _lifetime: float = 2.0
var _seen_on_screen: bool = false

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
	p_mask: int = Actor.LAYER_ENEMY_HURTBOX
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
	var circle := CircleShape2D.new()
	circle.radius = data.collider_radius if data != null else 8.0
	_shape.shape = circle
	area_entered.connect(_on_area_entered)
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	if _holder != null:
		_charge(delta)
		return

	var step := direction * speed * delta
	position += step
	_distance += step.length()

	if data == null or data.lifetime > 0.0:
		_lifetime -= delta
		if _lifetime <= 0.0:
			queue_free()
			return

	# Enemies are clamped inside the arena, so a projectile past the wall can
	# never hit anything again - and drawing it outside the floor looks wrong.
	if world != null and not world.is_inside(global_position):
		queue_free()
		return

	if data != null and data.expires_off_screen:
		var on_screen := _visible_area().grow(data.collider_radius).has_point(global_position)
		if on_screen:
			_seen_on_screen = true
		elif _seen_on_screen:
			queue_free()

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
	var actor := area.get_parent() as Actor
	if actor == null or actor.model == null or not actor.model.is_alive:
		return
	if _already_hit.has(actor.model):
		return
	_already_hit.append(actor.model)

	_hit(actor.model)

func _hit(target: EntityModel) -> void:
	# Damage tapers as the projectile passes through, so a piercing shot does
	# not mow down a whole line at full power.
	var retained := pow(data.damage_retained_on_pierce, float(_already_hit.size() - 1)) if data != null else 1.0
	var damage := snapshot.to_damage_event(_distance, retained)
	var dealt := target.apply_damage(damage)

	var impact := ImpactEvent.new()
	impact.shooter = shooter
	impact.target = target
	impact.snapshot = snapshot
	impact.position = global_position
	impact.direction = direction
	impact.distance_travelled = _distance
	impact.pierce_left = pierce_left
	impact.bounce_left = bounce_left
	impact.damage_dealt = dealt

	# Dispatched on the shooter: explosions and chains belong to whoever fired.
	if shooter != null:
		shooter.notify(Hooks.Hook.ON_IMPACT, impact)
	_run_projectile_effects(impact)

	# Effects may have granted extra passes.
	pierce_left = impact.pierce_left
	bounce_left = impact.bounce_left

	if impact.consume_projectile:
		queue_free()
		return

	if pierce_left > 0:
		pierce_left -= 1
		return

	if bounce_left > 0:
		bounce_left -= 1
		_bounce()
		return

	queue_free()

## Turns towards another target rather than reflecting off geometry - a ricochet
## that seeks is far more useful in a horde game than a physically accurate one.
func _bounce() -> void:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(hostile_group):
		var enemy := node as Actor
		if enemy == null or enemy.model == null or _already_hit.has(enemy.model):
			continue
		var distance := global_position.distance_squared_to(enemy.global_position)
		if distance < best_distance:
			best_distance = distance
			best = enemy

	if best == null:
		queue_free()
		return

	direction = (best.global_position - global_position).normalized()
	rotation = direction.angle()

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

func _draw() -> void:
	if data != null and data.shape == ProjectileData.Shape.SPINE:
		_draw_spine()
		return
	var radius := (data.collider_radius if data != null else 8.0) * _scale
	var colour := data.tint if data != null else Color(1.0, 0.9, 0.5)
	draw_circle(Vector2.ZERO, radius, colour)
	# A dark rim, so a bright shot still has an edge over a bright floor.
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, colour.darkened(0.55), 2.0)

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
