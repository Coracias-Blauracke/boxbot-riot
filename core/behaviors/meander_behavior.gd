class_name MeanderBehavior
extends MovementBehavior

## Drifts TOWARDS the player without ever walking at them. The Broodweaver's:
## a slow mother under a heap of eggs, edging closer in fits and starts.
##
## It walks in straight LEGS. Each leg starts by aiming at the player and
## turning that aim aside by a random angle up to max_veer, either way, then
## walks leg_min..leg_max units along it (clamped to the arena). Arrived - or
## given up after leg_timeout, when the crowd keeps it off its line - it may
## stand a moment (pause_chance, pause_min..pause_max s) before the next leg.
## Now and then (stray_chance) a leg ignores the player entirely and heads in
## any direction.
##
## So on average it closes in, but every single leg is off the line to the
## player, some go nowhere useful and some stop: it reads as hesitant rather
## than hunting. Straight legs are deliberate - a curved path reads as circling,
## which the user ruled out - and the turn at each leg's end is what gives it
## the zigzag.
##
## It never decides anything about attacking: touching it hurts, like any body.

## How far one leg may turn away from the line to the player, either way.
@export_range(0.0, 3.1416) var max_veer: float = 1.1
## How long one leg is, rolled anew for every leg.
@export var leg_min: float = 120.0
@export var leg_max: float = 260.0
## A leg that has not arrived after this many seconds is given up.
@export var leg_timeout: float = 5.0
## The chance it stands still after a leg, and for how long.
@export_range(0.0, 1.0) var pause_chance: float = 0.5
@export var pause_min: float = 0.4
@export var pause_max: float = 1.2
## The chance a leg ignores the player and heads anywhere at all.
@export_range(0.0, 1.0) var stray_chance: float = 0.2

const NEW := 0
const WALKING := 1
const PAUSED := 2

## Within this of the leg's end, it has arrived.
const ARRIVED := 8.0

func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, target_position: Vector2, delta: float
) -> Vector2:
	if state.zone == NEW:
		_leg(host, state, self_position, target_position)

	state.clock -= delta
	if state.zone == PAUSED:
		if state.clock <= 0.0:
			_leg(host, state, self_position, target_position)
		else:
			return Vector2.ZERO

	var way := state.goal - self_position
	if way.length() <= ARRIVED or state.clock <= 0.0:
		if _roll(host, 0.0, 1.0) < pause_chance:
			state.zone = PAUSED
			state.clock = _roll(host, pause_min, pause_max)
			return Vector2.ZERO
		_leg(host, state, self_position, target_position)
		way = state.goal - self_position
	if way.length() < 0.001:
		return Vector2.ZERO
	return way.normalized()

func _leg(host: Variant, state: MovementState, at: Vector2, target: Vector2) -> void:
	state.zone = WALKING
	state.clock = leg_timeout
	var aim := (target - at).angle()
	if _roll(host, 0.0, 1.0) < stray_chance:
		aim = _roll(host, 0.0, TAU)
	else:
		aim += _roll(host, -max_veer, max_veer)
	var goal := at + Vector2.RIGHT.rotated(aim) * _roll(host, leg_min, leg_max)
	if state.arena.has_area():
		goal = goal.clamp(state.arena.position, state.arena.end)
	state.goal = goal

## A roll on the COMBAT stream when there is a model to roll on; the middle of
## the range otherwise, which only a bare test ever sees.
func _roll(host: Variant, low: float, high: float) -> float:
	var entity := host as EntityModel
	if entity == null:
		return (low + high) * 0.5
	return entity.rng.randf_in(RunRandom.Stream.COMBAT, low, high)
