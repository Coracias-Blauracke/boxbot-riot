class_name WanderBehavior
extends MovementBehavior

## Ignores the player and crosses the arena in straight legs.
##
## Each leg flies at a random point somewhere in the arena and carries on
## THROUGH it, until it comes within a margin of the edge it is heading at. The
## margin is rolled anew for every leg, between 0 and max_edge_margin of the
## arena's size on that axis, so a crowd of them does not turn round on one
## line. Then it picks the next point and goes again.
##
## That is what makes it a different problem from everything else in the horde.
## A horde that follows is something to walk away from; this is something to
## walk AROUND, crossing ground the player thought was clear.
##
## The next point is always drawn from the arena shrunk by the LARGEST margin,
## so a new leg can never head back into the edge that ended the last one - it
## would turn round on the spot, every frame.

## The deepest a leg can end, as a share of the arena's width or height.
@export_range(0.0, 0.45) var max_edge_margin: float = 0.1
## Flying speed as a share of MOVEMENT_SPEED.
@export_range(0.05, 1.0) var speed_share: float = 1.0

const NEW := 0
const FLYING := 1

func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, _target_position: Vector2, _delta: float
) -> Vector2:
	if state.zone == NEW or _at_edge(state, self_position):
		_start_leg(host, state, self_position)
	return state.aim * speed_share

## Whether it has come within this leg's margin of an edge it is flying at.
## Only the edges it is heading TOWARDS count - one behind it never ends a leg.
func _at_edge(state: MovementState, at: Vector2) -> bool:
	var arena := state.arena
	if not arena.has_area():
		return false
	var margin := arena.size * state.edge_margin
	if state.aim.x > 0.0 and at.x >= arena.end.x - margin.x:
		return true
	if state.aim.x < 0.0 and at.x <= arena.position.x + margin.x:
		return true
	if state.aim.y > 0.0 and at.y >= arena.end.y - margin.y:
		return true
	if state.aim.y < 0.0 and at.y <= arena.position.y + margin.y:
		return true
	return false

func _start_leg(host: Variant, state: MovementState, at: Vector2) -> void:
	state.zone = FLYING
	state.edge_margin = _roll(host, 0.0, max_edge_margin)
	var arena := state.arena
	var next := at + Vector2.RIGHT.rotated(_roll(host, 0.0, TAU))
	if arena.has_area():
		var inner := arena.grow_individual(
			-arena.size.x * max_edge_margin, -arena.size.y * max_edge_margin,
			-arena.size.x * max_edge_margin, -arena.size.y * max_edge_margin)
		next = Vector2(
			_roll(host, inner.position.x, inner.end.x),
			_roll(host, inner.position.y, inner.end.y))
	var way := next - at
	state.aim = way.normalized() if way.length() > 1.0 \
		else Vector2.RIGHT.rotated(_roll(host, 0.0, TAU))

## A roll on the COMBAT stream when there is a model to roll on; the middle of
## the range otherwise, which only a bare test ever sees.
func _roll(host: Variant, low: float, high: float) -> float:
	var entity := host as EntityModel
	if entity == null:
		return (low + high) * 0.5
	return entity.rng.randf_in(RunRandom.Stream.COMBAT, low, high)
