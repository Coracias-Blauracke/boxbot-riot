class_name TossArrival
extends RefCounted

## One creature thrown along an arc: what it is, where it leaves from, where it
## lands, and the clock that says how high it is and when it is down.
##
## The BurrowArrival shape again: core/ holds the clock and the arithmetic, the
## view (TossMark) draws it and advances it once a frame, so pausing the tree
## pauses the throw. The creature does not exist until it LANDS - after the hop,
## not on the first touch - so it cannot be shot in the air or hurt anybody, and
## nothing it does on a clock (a hatch) has started yet.

var enemy: EnemyData = null
## Where it leaves from and where its body will stand: collider centres.
var from: Vector2 = Vector2.ZERO
var to: Vector2 = Vector2.ZERO
var flight_time: float = 0.55
var arc_height: float = 90.0
var bounce_height: float = 0.0
var bounce_time: float = 0.0
var landing_squash: float = 0.0
var elapsed: float = 0.0
var landed: bool = false

## How long a squash lasts after each touch-down.
const SQUASH_TIME := 0.15

func _init(p_enemy: EnemyData, p_from: Vector2, p_to: Vector2, toss: SpawnToss) -> void:
	enemy = p_enemy
	from = p_from
	to = p_to
	if toss != null:
		flight_time = maxf(0.001, toss.flight_time)
		arc_height = toss.arc_height
		bounce_height = toss.bounce_height
		bounce_time = toss.bounce_time if toss.bounce_height > 0.0 else 0.0
		landing_squash = toss.landing_squash

## Seconds from the throw until the creature exists.
func landing_time() -> float:
	return flight_time + bounce_time

## Advances the clock. True exactly once: on the call that crosses landing_time,
## so a long frame cannot skip the landing.
func advance(delta: float) -> bool:
	if landed:
		return false
	elapsed += delta
	if elapsed >= landing_time():
		landed = true
		return true
	return false

## The point on the floor under it now - its shadow - sliding from `from` to `to`.
func ground() -> Vector2:
	return from.lerp(to, clampf(elapsed / flight_time, 0.0, 1.0))

## How high above the floor it is now: a parabola peaking at arc_height halfway
## through the flight, then the hop.
func lift() -> float:
	if elapsed < flight_time:
		var s := clampf(elapsed / flight_time, 0.0, 1.0)
		return 4.0 * arc_height * s * (1.0 - s)
	var after := elapsed - flight_time
	if bounce_time > 0.0 and after < bounce_time:
		var h := after / bounce_time
		return 4.0 * bounce_height * h * (1.0 - h)
	return 0.0

## Its height as a share of its drawn height: below 1 for an instant after each
## touch-down, easing back, and 1 in the air.
func squash() -> float:
	if landing_squash <= 0.0 or elapsed < flight_time:
		return 1.0
	var after := elapsed - flight_time
	var since := after - bounce_time if bounce_time > 0.0 and after >= bounce_time else after
	if since >= SQUASH_TIME:
		return 1.0
	return 1.0 - landing_squash * exp(-since * 18.0)
