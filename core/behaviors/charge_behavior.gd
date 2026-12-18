class_name ChargeBehavior
extends MovementBehavior

## A charger: chases, and once near enough STOPS for a moment, then dashes in a
## straight line for a set distance, then chases again at once.
##
##   CHASE    walks at the target at approach_speed_share of its speed
##   WINDUP   stands still for windup_time - the telegraph
##   DASH     runs straight along the committed aim, at full speed, until it
##            has covered charge_length
##
## THE STOP IS THE TELEGRAPH. A thing that was moving and suddenly is not is the
## loudest signal a top-down game has, and it needs no art.
##
## THE AIM IS COMMITTED AT THE END OF THE WIND-UP, not the start, so it is where
## the player was when the stop ended - what they had the whole telegraph to
## read - and it is NOT re-aimed during the dash. A dash that tracks is a fast
## chase, and stepping aside would do nothing.
##
## MOVEMENT_SPEED IS THE DASH SPEED and walking is a share of it, because a
## behaviour's share is capped at 1 (see MovementBehavior). The other way round
## needs a behaviour allowed to exceed its own stat, and a slow status would stop
## meaning what it says.
##
## After the dash it CHASES for recovery_time before it may wind up again,
## near the target or not - so a dash that missed is followed by walking at the
## player rather than by the next stop on the spot. 0 turns straight back into
## the next wind-up.

enum Phase { CHASE, WINDUP, DASH }

## How near the target must be before it stops to charge.
@export var trigger_distance: float = 350.0
## How long it stands still before the dash.
@export var windup_time: float = 0.5
## How far the dash goes, in world units.
@export var charge_length: float = 500.0
## Walking speed as a share of MOVEMENT_SPEED, which is the dash speed.
@export_range(0.05, 1.0) var approach_speed_share: float = 0.5
## How long it chases after a dash before it may wind up again.
@export var recovery_time: float = 0.0

func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, target_position: Vector2, delta: float
) -> Vector2:
	var offset := target_position - self_position
	var toward := offset.normalized() if offset.length() > 0.001 else Vector2.RIGHT

	match state.zone:
		Phase.WINDUP:
			state.clock -= delta
			if state.clock > 0.0:
				return Vector2.ZERO
			state.aim = toward
			state.zone = Phase.DASH
			state.clock = charge_length / maxf(_speed(host), 1.0)
			return state.aim
		Phase.DASH:
			state.clock -= delta
			if state.clock > 0.0:
				return state.aim
			state.zone = Phase.CHASE
			state.committed = false
			state.clock = recovery_time

	# In the chase the clock is the recovery left; a fresh state starts at 0.
	state.zone = Phase.CHASE
	state.clock = maxf(state.clock - delta, 0.0)
	if offset.length() <= trigger_distance and state.clock <= 0.0:
		state.zone = Phase.WINDUP
		state.clock = windup_time
		state.committed = true
		return Vector2.ZERO
	return toward * approach_speed_share

## The speed the dash will run at. Read when the dash starts, so a slow that
## lands mid-dash shortens it rather than stretching it.
func _speed(host: Variant) -> float:
	var entity := host as EntityModel
	if entity == null:
		return 1.0
	return entity.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED)
