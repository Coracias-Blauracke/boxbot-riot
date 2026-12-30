class_name Summon
extends Node2D

## A machine a SUMMON weapon set down - see SummonData. It carries an ordinary
## Weapon whose wielder is the PLAYER, so it aims from where it stands and
## everything it does is the player's.

const GROUP := &"summons"

## How fast one that FOLLOWS goes round its owner, radians a second.
const HOVER := 0.8

## One that STANDS is towed only from this far away, so that a fort stays a fort.
const TOW_SLACK := 250.0

var data: SummonData
var _owner: Actor
var _weapon: Weapon
var _left: float = 0.0
var _lasts: float = 0.0
var _hover: float = 0.0
## -1 while it goes left: machines are drawn facing right.
var _side: float = 1.0

func setup(p_data: SummonData, p_owner: Actor, at: Vector2, lasts: float) -> void:
	data = p_data
	_owner = p_owner
	_left = lasts
	_lasts = lasts
	_hover = randf() * TAU
	position = at
	z_index = 1 if p_data.motion != SummonData.Motion.FOLLOWS else 8
	add_to_group(GROUP)
	_weapon = Weapon.new()
	_weapon.handless = true
	_weapon.bind(p_data.weapon, p_owner)
	_weapon.model.on_a_machine = true
	add_child(_weapon)

func _physics_process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0 or not is_instance_valid(_owner) or not _owner.model.is_alive:
		queue_free()
		return
	var before := position
	match data.motion:
		SummonData.Motion.FOLLOWS:
			_hover += HOVER * delta
			var spot := _owner.global_position + Vector2.from_angle(_hover) * data.follow_distance
			position = position.move_toward(spot, data.speed * delta)
		SummonData.Motion.HUNTS:
			_hunt(delta)
		SummonData.Motion.STANDS:
			var tow := _owner.model.stats.get_stat(StatTypes.Stat.MACHINE_TOW)
			if tow > 0.0 and position.distance_to(_owner.global_position) > TOW_SLACK:
				position = position.move_toward(_owner.global_position, tow * delta)
	if absf(position.x - before.x) > absf(position.y - before.y) * 0.1:
		_side = signf(position.x - before.x)
	queue_redraw()

## Goes for whatever is nearest it, and stops where its weapon reaches.
func _hunt(delta: float) -> void:
	var nearest: Actor = null
	var best := INF
	for node in get_tree().get_nodes_in_group(_owner.hostile_group):
		var enemy := node as Actor
		if enemy == null or enemy.model == null or not enemy.model.is_alive:
			continue
		var gap := position.distance_to(enemy.global_position)
		if gap < best:
			best = gap
			nearest = enemy
	if nearest != null and best > _weapon.targeting_range() * 0.6:
		position = position.move_toward(nearest.global_position, data.speed * delta)

func _draw() -> void:
	var size := data.size
	if data.look != null:
		var drawn := data.look.placed()
		# One that flies has its shadow further down, on the floor.
		var floor_y := drawn.end.y + (size * 0.7 if data.motion == SummonData.Motion.FOLLOWS else -4.0)
		draw_set_transform(Vector2(0.0, floor_y), 0.0, Vector2(1.0, 0.35))
		draw_circle(Vector2.ZERO, drawn.size.x * 0.42, Color(0.0, 0.0, 0.0, 0.3))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(_side, 1.0))
		draw_texture_rect(data.look.picture, drawn, false)
		draw_set_transform(Vector2.ZERO)
	# How much longer it lasts.
	var share := clampf(_left / maxf(0.01, _lasts), 0.0, 1.0)
	draw_arc(Vector2.ZERO, size * 1.35, -PI * 0.5, -PI * 0.5 + TAU * share, 28, Color(data.tint.lightened(0.4), 0.45), 2.0, true)
