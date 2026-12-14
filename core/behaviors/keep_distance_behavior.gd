class_name KeepDistanceBehavior
extends MovementBehavior

## A shooter's footwork: walks in from afar, stops at a distance it can shoot
## from and stands or circles there, and backs straight off when the target
## comes too close. Three zones by distance to the target:
##
##   further than hold_distance + hold_slack   APPROACH  walks at the target
##   between retreat_distance and that         HOLD      stands, or circles
##   closer than retreat_distance              RETREAT   flees straight away
##
## It never decides WHETHER to shoot - the weapon does that on its own clock in
## every zone, so a Lyrehorn walking in and a Lyrehorn circling fire alike.
##
## THE SLACK IS A HYSTERESIS, and it is what makes the circling direction mean
## anything. The enemy enters HOLD at hold_distance but leaves it for APPROACH
## only past hold_distance + hold_slack. Without that gap an enemy standing on
## the boundary flips zone every frame, and re-chooses its direction with it.
##
## THE DIRECTION IS CHOSEN ON ENTERING HOLD, and chosen again on every new
## entry: the target stepping back far enough to send the enemy walking in
## again resets it. It continues the way the enemy was already drifting round
## the target - so a bug nudged sideways by the crowd keeps going that way
## instead of turning back through it - and only when it was moving straight in
## is it a coin flip.
##
## Two enemies circling into each other are not this behaviour's business:
## crowd separation and enemy body collision push them past one another.

enum Zone { UNDECIDED, APPROACH, HOLD, RETREAT }

## Stops approaching once this near. Must be inside the weapon's RANGE or it
## holds where it cannot shoot - the validator checks.
@export var hold_distance: float = 450.0
## How far beyond hold_distance the target must get before it walks in again.
@export var hold_slack: float = 80.0
## Closer than this it flees. Must be below hold_distance.
@export var retreat_distance: float = 280.0
## Speed share while holding. 0 stands still; above it, it circles.
@export_range(0.0, 1.0) var circle_speed_share: float = 0.5
## Speed share while fleeing. A share rather than the stat itself, because
## MOVEMENT_SPEED also sets how fast it walks in: a shooter slow enough to catch
## when it runs should not also crawl when it arrives.
@export_range(0.0, 1.0) var retreat_speed_share: float = 1.0

func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, target_position: Vector2, _delta: float
) -> Vector2:
	var away := self_position - target_position
	var distance := away.length()
	var outward := away / distance if distance > 0.001 else Vector2.RIGHT

	var zone := _zone_for(distance, state.zone)
	if zone == Zone.HOLD and state.zone != Zone.HOLD:
		state.turn = _choose_turn(host, outward, state.heading)
	state.zone = zone

	match zone:
		Zone.APPROACH:
			return -outward
		Zone.RETREAT:
			# Straight away along the line from the target, and nothing else:
			# predictable is what makes a fleeing shooter catchable.
			return outward * retreat_speed_share
		_:
			if circle_speed_share <= 0.0:
				return Vector2.ZERO
			# Tangent round the target, bent back towards hold_distance - a
			# pure tangent spirals outwards and would walk itself out of HOLD.
			var tangent := outward.orthogonal() * state.turn
			var drift := clampf((distance - hold_distance) / maxf(hold_slack, 1.0), -1.0, 1.0)
			return (tangent - outward * drift).normalized() * circle_speed_share

## The zone for this distance, given the zone it was in. Only the way OUT of
## HOLD towards the target is widened by the slack.
func _zone_for(distance: float, previous: int) -> Zone:
	if distance < retreat_distance:
		return Zone.RETREAT
	if distance <= hold_distance:
		return Zone.HOLD
	if previous == Zone.HOLD and distance <= hold_distance + hold_slack:
		return Zone.HOLD
	return Zone.APPROACH

## +1 or -1 round the target: whichever way the enemy was already sliding, and a
## coin when it was heading straight in or out.
func _choose_turn(host: Variant, outward: Vector2, heading: Vector2) -> float:
	var sideways := outward.orthogonal().dot(heading)
	if absf(sideways) > 0.05:
		return signf(sideways)
	var entity := host as EntityModel
	if entity != null and not entity.rng.chance(RunRandom.Stream.COMBAT, 0.5):
		return -1.0
	return 1.0
