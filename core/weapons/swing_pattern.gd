class_name SwingPattern
extends Resource

## The shape of one melee attack, sampled on the same clock for hits and art.
##
## WINDUP pulls the weapon back, STRIKE is the only live phase, RETURN brings it
## home. That split is the whole feel. An earlier version blended all three into
## one smooth curve (`reach * sin(PI * t)` for a thrust), so the blade crept out
## as slowly as it came back, did damage on the way home, and read as a weapon
## being waved rather than driven. A stab is a SNAP outwards and an unhurried
## recovery, and the only way to say that is to give the two different clocks.
##
## Procedural rather than keyframed for the same reasons as before: at a
## hundred-odd weapons hand-authored tracks are hundreds of hours, and a
## keyframed swing cannot scale with ATTACK_SPEED or a reach item.
##
## Time is passed around as a PHASE CLOCK `s` in [0, 3]: the integer part names
## the phase, the fraction is progress through it. Phases scale differently with
## attack speed (see `phase_durations`), so a single normalised 0..1 could not
## describe a swing at more than one speed.

enum Motion {
	## Lifts over the head, cuts through the front and ends low - swords, saws.
	## Value 0 is serialised in content, so it stays first.
	SWEEP,
	## Stabs straight out to full reach and back - spears, drills, fists.
	THRUST,
	## Append only. Existing resources store the integer values above.
	## One heavy blow: raised far over the head, held there, then dropped.
	OVERHEAD,
	UPPERCUT,
	CROSS_CUT,
	GRIND,
}

enum Phase { WINDUP, STRIKE, RETURN, DONE }

## How far a grinding tool jumps back between two of its pulses.
const GRIND_KICK := 9.0
## Shares of an overhead strike: held at the top until the first, on the floor
## from the second.
const OVERHEAD_FALLS := 0.29
const OVERHEAD_LANDS := 0.62
## Furthest past the point it lands on that an overhead weapon is drawn.
const OVERHEAD_TIP := 44.0
## How much of a bonus to ATTACK_SPEED the motion itself speeds up by.
const MOTION_SPEED_SHARE := 0.5

@export var motion: Motion = Motion.SWEEP

@export_group("Shape")
## Furthest the attack goes, before the RANGE stat. A thrust's tip reaches
## exactly this; a sweep's arc is sized from it by the two shares below.
@export var reach: float = 120.0
@export var hitbox_radius: float = 28.0
## Where the weapon sits, along the aim, when it is not attacking.
@export var rest_distance: float = 20.0
## How far the weapon is drawn BACK during the windup. Small on purpose: this is
## a flinch before the blow, not a telegraph - an enemy needs a telegraph, a
## player's own weapon only needs to look like it was thrown.
@export var recoil: float = 24.0

@export_group("Sweep")
## Angle behind the aim at full windup. The follow-through ends near vertical.
@export_range(0.0, 180.0) var sweep_degrees: float = 130.0
## The point of the cut, straight ahead, as a share of reach.
@export_range(0.0, 1.0) var sweep_forward_share: float = 0.75
## Lateral scale of the overhead arc, as a share of reach.
@export_range(0.0, 1.0) var sweep_side_share: float = 0.5

@export_group("Timing")
## Seconds at ATTACK_SPEED 1.0.
@export var windup_time: float = 0.08
## The live phase. A sweep spends half of it on each side of the cut.
@export var strike_time: float = 0.2
@export var return_time: float = 0.15
## Keeps the blade live on the way home too. Off by default: a weapon that hurts
## coming back is a different weapon, and should say so.
@export var damage_on_return: bool = false

## How fast the attack keeps turning towards its target once it has begun, in
## degrees per second.
##
## High by default, so the blow follows the target and nearly never cuts air -
## that, more than any curve, is what makes auto-aimed melee feel good. Lower it
## for a heavy weapon that should commit; 0 commits fully.
@export var tracking_degrees_per_second: float = 900.0

@export_group("Grind")
## Contacts in one strike, each at the weapon's full damage.
@export_range(1, 60) var grind_pulses: int = 10
@export_range(0.0, 900.0) var grind_turn_limit: float = 155.0

@export_group("Hit rules")
## 0 means a pass may hit everything it touches.
@export var max_targets: int = 0
## Damage retained per additional enemy in one swing. Below 1.0 the swing
## tapers through a crowd; above 1.0 it rewards hitting many at once.
@export_range(0.0, 2.0) var cleave_retained: float = 1.0
@export var knockback: float = 0.0

## Sub-steps checked per frame. A fast strike moves the hitbox tens of units
## between frames, and a thin enemy falls straight through the gap - this is a
## correctness setting, not a quality one.
@export_range(1, 16) var sweep_samples: int = 4

# --- time --------------------------------------------------------------------

## Seconds spent in windup, strike and return at a given ATTACK_SPEED.
##
## The motion takes HALF of any bonus, the pause after it all of it
## (FiringPattern.interval_for). At full speed a blow stops being one: a pipe swung round in five frames is a flicker.
## Below neutral everything slows alike.
func phase_durations(attack_speed: float) -> Vector3:
	var speed := maxf(0.05, attack_speed)
	if speed > 1.0:
		speed = 1.0 + (speed - 1.0) * MOTION_SPEED_SHARE
	return Vector3(maxf(0.0, windup_time), maxf(0.001, strike_time), maxf(0.0, return_time)) / speed

## Converts seconds since the attack began into the phase clock.
func clock_at(elapsed: float, durations: Vector3) -> float:
	var remaining := maxf(0.0, elapsed)
	for i in 3:
		var length: float = durations[i]
		# The epsilon is for the subtraction below: 0.5 - 0.1 - 0.2 is a hair
		# under 0.2, which would hold a finished swing open for one more frame.
		if remaining < length - 0.000001:
			return float(i) + remaining / length
		remaining -= length
	return 3.0

func phase_of(s: float) -> Phase:
	return clampi(int(floor(s)), 0, 3) as Phase

func is_finished(s: float) -> bool:
	return s >= 3.0

## True while the blade can hurt something.
func is_active(s: float) -> bool:
	if s >= 1.0 and s < 2.0:
		if motion == Motion.CROSS_CUT:
			return s <= 1.4 or s >= 1.6
		return true
	return damage_on_return and not pulses_only() and s >= 2.0 and s < 3.0

## A THRUST is a line out and the same line back, so it never turns once live.
## A grind turns slowly while it cuts.
func tracking_rate(s: float) -> float:
	if motion == Motion.THRUST and phase_of(s) != Phase.WINDUP:
		return 0.0
	if motion == Motion.GRIND and phase_of(s) == Phase.STRIKE:
		return minf(tracking_degrees_per_second, grind_turn_limit)
	return tracking_degrees_per_second

func pulses_only() -> bool:
	return motion in [Motion.GRIND, Motion.OVERHEAD]

## Each pass gets its own hit list. Old motions use their continuous sweep only.
func contact_count() -> int:
	match motion:
		Motion.CROSS_CUT:
			return 2
		Motion.UPPERCUT, Motion.OVERHEAD:
			return 1
		Motion.GRIND:
			return clampi(grind_pulses, 1, 60)
	return 0

# --- poses ---------------------------------------------------------------------

## Where the blade is, relative to the mount, in the AIM frame (+x is the aim).
## Mirroring flips the side a sweep starts from.
func offset_at(s: float, mirrored: bool, target_depth: float = INF) -> Vector2:
	var pose := _pose_at(s, target_depth)
	return Vector2(pose.x, -pose.y if mirrored else pose.y)

## Which way the blade itself points, in the aim frame.
func tilt_at(s: float, mirrored: bool) -> float:
	var tilt := _pose_at(s).z
	return -tilt if mirrored else tilt

## True while the blade is drawn turned over. The second diagonal of a cross cut
## goes back UP, so without this it would lead with the back of the blade.
func turns_over_at(s: float) -> bool:
	return motion == Motion.CROSS_CUT and s >= 1.5 and s < 2.5

## How far ahead of the mount the blade can actually connect, before RANGE and
## before the hitbox radius. A sweep's furthest point is its tip, not its reach.
func forward_reach() -> float:
	# Leave room for the blade to follow through past the target.
	if motion == Motion.CROSS_CUT:
		return reach * 0.8
	if motion != Motion.SWEEP:
		return reach
	return reach * sweep_forward_share

## How far past the middle of the blow the weapon's tip is drawn. A blade ends
## where its hurt does; a hammer is brought down ON the bug, and what it hurts
## round itself is the ground shaking, however wide.
func tip_distance() -> float:
	return minf(hitbox_radius, OVERHEAD_TIP) if motion == Motion.OVERHEAD else hitbox_radius

## The moment the blow lands, on the phase clock. A sweep is on its target half
## way through the strike and well past it at the end.
func contact_clock(index: int = 0) -> float:
	match motion:
		Motion.SWEEP, Motion.UPPERCUT:
			return 1.5
		Motion.CROSS_CUT:
			return 1.2 if index == 0 else 1.8
		Motion.OVERHEAD:
			return 1.0 + OVERHEAD_LANDS
		Motion.GRIND:
			return 1.0 + (index + 0.5) / contact_count()
	return 2.0

## The hit centre and blade angle as (x, y, tilt).
func _pose_at(s: float, target_depth: float = INF) -> Vector3:
	var rest := Vector3(rest_distance, 0.0, 0.0)
	var drawn := Vector3(rest_distance - recoil, 0.0, 0.0)
	var progress := clampf(s - floor(s), 0.0, 1.0)

	if contact_count() > 0:
		var limit := forward_reach()
		return _directed_pose(s, rest, clampf(target_depth, minf(rest_distance, limit), limit))

	if motion == Motion.THRUST:
		var tip := Vector3(reach, 0.0, 0.0)
		match phase_of(s):
			Phase.WINDUP:
				return rest.lerp(drawn, _expo_out(progress))
			Phase.STRIKE:
				# The snap. Exponential ease-out covers most of the distance in
				# the first quarter of the phase and spends the rest braking.
				return drawn.lerp(tip, _expo_out(progress))
			Phase.RETURN:
				return tip.lerp(rest, _expo_out(progress))
		return rest

	return _overhead_sweep(s, progress, rest)

## Local +X follows the target. Positive Y points down when facing right.
## Only the strike path varies. The lift and recovery share its exact endpoints.
func _directed_pose(s: float, rest: Vector3, depth: float) -> Vector3:
	if s < 1.0:
		return rest.lerp(_strike_pose(0.0, depth), smoothstep(0.0, 1.0, s))
	if s < 2.0:
		return _strike_pose(s - 1.0, depth)
	return _strike_pose(1.0, depth).lerp(rest, smoothstep(2.0, 3.0, s))

func _strike_pose(t: float, depth: float) -> Vector3:
	var height := reach * sweep_side_share
	match motion:
		Motion.OVERHEAD:
			var ground := Vector3(depth, 0.0, 0.0)
			var top := Vector3(depth * 0.2, -height * 1.75, deg_to_rad(-112.0))
			# Still leaning back while it hangs, so the pause reads as weight.
			var held := top + Vector3(-reach * 0.05, 0.0, deg_to_rad(-12.0))
			if t < OVERHEAD_FALLS:
				return top.lerp(held, smoothstep(0.0, OVERHEAD_FALLS, t))
			if t < OVERHEAD_LANDS:
				var fall := (t - OVERHEAD_FALLS) / (OVERHEAD_LANDS - OVERHEAD_FALLS)
				return _drop(held, ground, pow(fall, 1.5))
			return ground
		Motion.UPPERCUT:
			var low := Vector3(rest_distance, height * 0.65, 0.35)
			var punch := Vector3(depth, 0.0, -PI * 0.25)
			var tangent := Vector3(0.0, height * 0.48, 0.32)
			if t < 0.5:
				return low.bezier_interpolate(Vector3(depth * 0.6, height, 0.3), punch + tangent, punch, t * 2.0)
			var high := Vector3(depth * 0.84, -height, -PI * 0.55)
			return punch.bezier_interpolate(punch - tangent, high, high, t * 2.0 - 1.0)
		Motion.CROSS_CUT:
			return _cross_cut(t, depth, height)
		Motion.GRIND:
			# Kicks back between pulses and is driven in for each: held still, a
			# running saw reads as a picture lying on the bug.
			var beat := TAU * contact_count() * t
			var kicked := GRIND_KICK * (0.5 + 0.5 * cos(beat))
			return Vector3(depth - kicked, sin(beat) * 2.5, sin(beat) * 0.06)
	return Vector3.ZERO

## Both arcs pass through the aim at full speed. Roll the wrist below
## the target during the inactive interval between the two cuts.
func _cross_cut(t: float, depth: float, height: float) -> Vector3:
	var contact := Vector3(depth, 0.0, 0.0)
	var low := Vector3(depth * 0.95, height * 0.79, 1.08)
	if t < 0.4:
		var raised := Vector3(-10.0, -height * 0.85, -1.92)
		var down := Vector3(depth * 0.52, height * 0.91, 1.74) * 0.34
		var u := smoothstep(0.0, 0.4, t) * 2.0
		if u < 1.0:
			var lead := raised + Vector3(depth * 0.38, -height * 0.17, 0.19)
			return raised.bezier_interpolate(lead, contact - down, contact, u)
		var brake := low + Vector3(depth * 0.23, -height * 0.04, -0.15)
		return contact.bezier_interpolate(contact + down, brake, low, u - 1.0)

	var rebound := Vector3(14.0, height * 0.75, 1.83)
	if t < 0.6:
		var tuck := low + Vector3(-10.0, height * 0.16, 0.23)
		var turn := rebound + Vector3(10.0, height * 0.1, 0.05)
		return low.bezier_interpolate(tuck, turn, rebound, smoothstep(0.4, 0.6, t))

	var up := Vector3(depth * 0.64, -height * 1.1, -2.14) * 0.34
	var rise := smoothstep(0.6, 1.0, t) * 2.0
	if rise < 1.0:
		var lift := rebound + Vector3(20.0, height * 0.02, -0.08)
		return rebound.bezier_interpolate(lift, contact - up, contact, rise)
	var high := Vector3(depth * 0.74, -height * 0.94, -1.48)
	var finish := high + Vector3(depth * 0.44, height * 0.02, 0.27)
	return contact.bezier_interpolate(contact + up, finish, high, rise - 1.0)

## Extend over the target before dropping vertically onto it.
func _drop(raised: Vector3, impact: Vector3, t: float) -> Vector3:
	var over := Vector3(impact.x, raised.y * 0.82, raised.z * 0.38)
	return raised.bezier_interpolate(raised, over, impact, t)

## Lift past vertical, cut through the aim and finish low beside the wielder.
## The two strike curves share a tangent so the blade never pauses on target.
func _overhead_sweep(s: float, progress: float, rest: Vector3) -> Vector3:
	var side := reach * sweep_side_share
	var turn := deg_to_rad(sweep_degrees)
	var start := Vector3(rest_distance - recoil - side * 0.28, -side * 0.69, -turn)
	var point := Vector3(forward_reach(), 0.0, 0.0)
	var finish := Vector3(rest_distance - recoil - side * 0.1, side * 0.58, turn * 0.77)
	var tangent := Vector3(0.0, side * 0.54, turn * 0.22)

	match phase_of(s):
		Phase.WINDUP:
			# Settle over the head before the live phase starts.
			var lift := smoothstep(0.0, 0.85, progress)
			return rest.bezier_interpolate(rest, Vector3(rest.x, start.y, -turn * 0.7), start, lift)
		Phase.STRIKE:
			if progress < 0.5:
				var high := Vector3(rest.x, -side * 0.8, -turn * 0.84)
				return start.bezier_interpolate(high, point - tangent, point, progress * 2.0)
			var low := Vector3(rest.x, side * 0.55, finish.z)
			return point.bezier_interpolate(point + tangent, low, finish, progress * 2.0 - 1.0)
		Phase.RETURN:
			return finish.lerp(rest, smoothstep(0.12, 1.0, progress))
	return rest

## Very fast start, long brake. Reaches exactly 1 at 1, so a phase always ends
## on its key pose.
func _expo_out(x: float) -> float:
	if x >= 1.0:
		return 1.0
	return 1.0 - pow(2.0, -10.0 * x)
