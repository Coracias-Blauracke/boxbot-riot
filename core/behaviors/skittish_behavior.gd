class_name SkittishBehavior
extends MovementBehavior

## Keeps to itself and runs from the player. The Grub's: a larva that is no
## threat while it lives and wants only to be left alone long enough to hatch.
##
## Three phases, per enemy in MovementState:
## - RESTING: stands still for a random rest_min..rest_max seconds;
## - STROLLING: walks to a random point within stroll_radius of where it is,
##   inside the arena, then rests again. A stroll that has not arrived after
##   stroll_timeout gives up - the crowd can push it off its line for ever;
## - FLEEING: whenever the nearest player comes within flee_distance it walks
##   straight away from them, and calms down only past calm_distance. The gap
##   between the two is a hysteresis, or a larva on the boundary would turn
##   round every frame.
##
## It never walks AT the player, which is the difference from every chaser. At
## the Grub's crawl it is still easily caught - fleeing buys it time, not
## safety - and backed into the arena wall it simply stops, cornered.

## Closer than this, it runs.
@export var flee_distance: float = 260.0
## It runs until the player is this far, then goes back to resting.
@export var calm_distance: float = 360.0
## How far one stroll may go from where it starts.
@export var stroll_radius: float = 160.0
## How long it stands between strolls, rolled anew for every rest.
@export var rest_min: float = 1.0
@export var rest_max: float = 3.0
## A stroll that has not arrived after this many seconds is given up.
@export var stroll_timeout: float = 6.0

const NEW := 0
const RESTING := 1
const STROLLING := 2
const FLEEING := 3

## Within this of its goal, a stroll has arrived.
const ARRIVED := 8.0

func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, target_position: Vector2, delta: float
) -> Vector2:
	var away := self_position - target_position
	var distance := away.length()

	if distance < flee_distance or (state.zone == FLEEING and distance < calm_distance):
		state.zone = FLEEING
		if distance < 0.001:
			return Vector2.RIGHT
		return away / distance

	if state.zone == FLEEING or state.zone == NEW:
		_rest(host, state)

	state.clock -= delta
	if state.zone == RESTING:
		if state.clock <= 0.0:
			_stroll(host, state, self_position)
		return Vector2.ZERO

	var way := state.goal - self_position
	if way.length() <= ARRIVED or state.clock <= 0.0:
		_rest(host, state)
		return Vector2.ZERO
	return way.normalized()

func _rest(host: Variant, state: MovementState) -> void:
	state.zone = RESTING
	state.clock = _roll(host, rest_min, rest_max)

func _stroll(host: Variant, state: MovementState, at: Vector2) -> void:
	state.zone = STROLLING
	state.clock = stroll_timeout
	var reach := _roll(host, 0.3, 1.0) * stroll_radius
	var goal := at + Vector2.RIGHT.rotated(_roll(host, 0.0, TAU)) * reach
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
