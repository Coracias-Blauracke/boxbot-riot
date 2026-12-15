class_name InterceptBehavior
extends MovementBehavior

## Heads for a spot BESIDE the target, and the spot runs AHEAD of it.
##
## The spot is the target's position, plus where its current movement will have
## carried it in `lead_time`, plus a fixed offset to one side. Standing still,
## that is simply a place next to the player, and the enemy walks there and
## stops - it does not pace or circle. Running, the spot moves out in front of
## them, so the enemy cuts across their path instead of trailing behind it:
## it follows and heads them off at once, which is what the user asked of the
## Reaperclaw after a fixed stop and a clockwise circle both felt lifeless.
##
## The side is chosen ONCE, the first time it sees its target: the way it
## arrived from, turned by up to `side_spread` either way. A crowd of them
## therefore takes up different places round the player instead of one stack.
##
## The target's speed is measured here, from the positions handed in frame to
## frame, so nothing in the view had to learn about it.

## How far ahead of the target the spot runs, in seconds of its movement.
@export var lead_time: float = 0.8
## The furthest ahead the spot may run, so a sprint does not send it off-screen.
@export var max_lead: float = 360.0
## How far beside the target it wants to stand.
@export var side_distance: float = 140.0
## How far, in radians, the chosen side may turn from the way it came in.
@export var side_spread: float = 1.0
## It slows over this last stretch, so it arrives rather than overshooting and
## jittering round the spot.
@export var slow_radius: float = 60.0

const NEW := 0
const TRACKING := 1

## Above this a frame's jump is a teleport - a restart, a revive - not speed.
const MAX_TARGET_SPEED := 2000.0
## How quickly the measured speed follows the real one, per second.
const VELOCITY_SMOOTHING := 6.0

func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, target_position: Vector2, delta: float
) -> Vector2:
	if state.zone == NEW:
		state.zone = TRACKING
		state.target_last = target_position
		state.target_velocity = Vector2.ZERO
		var from := self_position - target_position
		var came := from.normalized() if from.length() > 0.001 else Vector2.RIGHT
		state.aim = came.rotated(_roll(host, -side_spread, side_spread))

	if delta > 0.0:
		var measured := (target_position - state.target_last) / delta
		if measured.length() <= MAX_TARGET_SPEED:
			var follow := 1.0 - exp(-VELOCITY_SMOOTHING * delta)
			state.target_velocity = state.target_velocity.lerp(measured, follow)
	state.target_last = target_position

	var spot := target_position + spot_offset(state)
	var way := spot - self_position
	var distance := way.length()
	if distance < 1.0:
		return Vector2.ZERO
	return way / distance * clampf(distance / maxf(slow_radius, 1.0), 0.0, 1.0)

## Where the spot is, relative to the target: the lead plus the chosen side.
func spot_offset(state: MovementState) -> Vector2:
	return (state.target_velocity * lead_time).limit_length(max_lead) + state.aim * side_distance

## A roll on the COMBAT stream when there is a model to roll on; the middle of
## the range otherwise, which only a bare test ever sees.
func _roll(host: Variant, low: float, high: float) -> float:
	var entity := host as EntityModel
	if entity == null:
		return (low + high) * 0.5
	return entity.rng.randf_in(RunRandom.Stream.COMBAT, low, high)
