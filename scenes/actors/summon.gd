class_name Summon
extends Node2D

## A machine a SUMMON weapon set down - see SummonData. It carries an ordinary
## Weapon whose wielder is the PLAYER, so it aims from where it stands and
## everything it does is the player's.

const GROUP := &"summons"

## How fast one that FOLLOWS goes round its owner, radians a second.
const HOVER := 0.8

var data: SummonData
var _owner: Actor
var _weapon: Weapon
var _left: float = 0.0
var _hover: float = 0.0
var _facing: float = 0.0

func setup(p_data: SummonData, p_owner: Actor, at: Vector2) -> void:
	data = p_data
	_owner = p_owner
	_left = p_data.lifetime
	_hover = randf() * TAU
	position = at
	z_index = 1 if p_data.motion != SummonData.Motion.FOLLOWS else 8
	add_to_group(GROUP)
	_weapon = Weapon.new()
	_weapon.handless = true
	_weapon.bind(p_data.weapon, p_owner)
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
	if position != before:
		_facing = (position - before).angle()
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
	var dark := data.tint.darkened(0.6)
	match data.motion:
		SummonData.Motion.STANDS:
			# Three splayed feet and a round head.
			for i in 3:
				draw_line(Vector2.ZERO, Vector2.from_angle(PI * 0.5 + TAU * float(i) / 3.0) * size * 1.25, dark, 6.0, true)
			draw_circle(Vector2.ZERO, size * 0.8, data.tint)
		SummonData.Motion.FOLLOWS:
			draw_circle(Vector2(0.0, size * 1.6), size * 0.55, Color(0.0, 0.0, 0.0, 0.18))
			for side: float in [-1.0, 1.0]:
				draw_line(Vector2.ZERO, Vector2(side * size, 0.0), dark, 4.0, true)
				draw_arc(Vector2(side * size, 0.0), size * 0.45, 0.0, TAU, 16, data.tint, 3.0, true)
			draw_circle(Vector2.ZERO, size * 0.5, data.tint)
		SummonData.Motion.HUNTS:
			draw_set_transform(Vector2.ZERO, _facing)
			draw_rect(Rect2(-size, -size * 0.75, size * 2.0, size * 0.35), dark)
			draw_rect(Rect2(-size, size * 0.4, size * 2.0, size * 0.35), dark)
			draw_rect(Rect2(-size * 0.8, -size * 0.5, size * 1.6, size), data.tint)
			draw_set_transform(Vector2.ZERO)
	# How much longer it lasts.
	var share := clampf(_left / maxf(0.01, data.lifetime), 0.0, 1.0)
	draw_arc(Vector2.ZERO, size * 1.35, -PI * 0.5, -PI * 0.5 + TAU * share, 28, Color(data.tint.lightened(0.4), 0.45), 2.0, true)
