class_name SwingPattern
extends Resource

## The shape of ONE melee attack: three phases, each a straight move between
## two poses.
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
	## Cuts from one side, through the front, to the other side - swords, saws.
	## Value 0 is serialised in content, so it stays first.
	SWEEP,
	## Stabs straight out to full reach and back - spears, drills, fists.
	THRUST,
	## Once all the way round the wielder at full reach.
	SPIN,
}

enum Phase { WINDUP, STRIKE, RETURN, DONE }

@export var motion: Motion = Motion.SWEEP

@export_group("Shape")
## Furthest the attack goes, before the RANGE stat. A thrust's tip reaches
## exactly this; a sweep's chord is sized from it by the two shares below.
@export var reach: float = 120.0
@export var hitbox_radius: float = 28.0
## Where the weapon sits, along the aim, when it is not attacking.
@export var rest_distance: float = 20.0
## How far the weapon is drawn BACK during the windup. Small on purpose: this is
## a flinch before the blow, not a telegraph - an enemy needs a telegraph, a
## player's own weapon only needs to look like it was thrown.
@export var recoil: float = 24.0

@export_group("Sweep")
## How far the blade itself turns either side of the aim at the two ends of the
## cut. Near 180 means it starts almost pointing backwards and spins through the
## front, which is what makes the cut read as a cut rather than a slide.
@export_range(0.0, 180.0) var sweep_degrees: float = 162.0
## The point of the cut, straight ahead, as a share of reach.
@export_range(0.0, 1.0) var sweep_forward_share: float = 0.75
## How far to either side the cut starts and ends, as a share of reach.
@export_range(0.0, 1.0) var sweep_side_share: float = 0.5

@export_group("Timing")
## Seconds at ATTACK_SPEED 1.0.
@export var windup_time: float = 0.08
## The live phase. A sweep spends half of it on each side of the cut.
@export var strike_time: float = 0.2
@export var return_time: float = 0.15
## How much harder attack speed shortens the RETURN than the rest. At 3.0, +100%
## attack speed halves the windup and strike but quarters the return - a fast
## weapon gets back into position quickly rather than playing the whole swing
## at double speed like a film on fast-forward.
@export var return_speed_weight: float = 3.0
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

@export_group("Hit rules")
## 0 means a swing may hit everything it touches.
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
## Windup and strike divide by the speed. The return divides by
## `1 + weight * (speed - 1)` once the speed is above neutral, so bonus speed
## goes mostly into recovering. Below neutral everything slows alike, or a
## slowed weapon would get a FASTER return than strike.
func phase_durations(attack_speed: float) -> Vector3:
	var speed := maxf(0.05, attack_speed)
	var return_divisor := speed
	if speed > 1.0:
		return_divisor = 1.0 + return_speed_weight * (speed - 1.0)
	return Vector3(
		maxf(0.0, windup_time) / speed,
		maxf(0.001, strike_time) / speed,
		maxf(0.0, return_time) / return_divisor
	)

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
		return true
	return damage_on_return and s >= 2.0 and s < 3.0

# --- poses ---------------------------------------------------------------------

## Where the blade is, relative to the mount, in the AIM frame (+x is the aim).
## Mirroring flips the side a sweep starts from.
func offset_at(s: float, mirrored: bool) -> Vector2:
	var pose := _pose_at(s)
	return Vector2(pose.x, -pose.y if mirrored else pose.y)

## Which way the blade itself points, in the aim frame.
func tilt_at(s: float, mirrored: bool) -> float:
	var tilt := _pose_at(s).z
	return -tilt if mirrored else tilt

## How far ahead of the mount the blade can actually connect, before RANGE and
## before the hitbox radius. A sweep's furthest point is its tip, not its reach.
func forward_reach() -> float:
	if motion != Motion.SWEEP:
		return reach
	return reach * sweep_forward_share

## The pose as (x, y, tilt). Each phase is a move from one key pose to the next.
func _pose_at(s: float) -> Vector3:
	var rest := Vector3(rest_distance, 0.0, 0.0)
	var drawn := Vector3(rest_distance - recoil, 0.0, 0.0)
	var progress := clampf(s - floor(s), 0.0, 1.0)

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

	if motion == Motion.SPIN:
		# Starts and ends behind the wielder, so the front is cut in the middle.
		var angle := lerpf(-PI, PI, progress)
		var behind := Vector3(-reach, 0.0, -PI)
		match phase_of(s):
			Phase.WINDUP:
				return rest.lerp(behind, _expo_out(progress))
			Phase.STRIKE:
				return Vector3(cos(angle) * reach, sin(angle) * reach, angle)
			Phase.RETURN:
				return Vector3(-reach, 0.0, PI).lerp(rest, _expo_out(progress))
		return rest

	# SWEEP: side -> straight ahead -> other side, the blade spinning through the
	# front as it goes. Linear in the live phase, because a cut that eases into
	# its own midpoint visibly hesitates exactly where it should be fastest.
	var side := reach * sweep_side_share
	var turn := deg_to_rad(sweep_degrees)
	var start := Vector3(rest_distance - recoil, -side, -turn)
	var point := Vector3(reach * sweep_forward_share, 0.0, 0.0)
	var finish := Vector3(rest_distance - recoil, side, turn)

	match phase_of(s):
		Phase.WINDUP:
			return rest.lerp(start, _expo_out(progress))
		Phase.STRIKE:
			if progress < 0.5:
				return start.lerp(point, progress * 2.0)
			return point.lerp(finish, (progress - 0.5) * 2.0)
		Phase.RETURN:
			return finish.lerp(rest, _expo_out(progress))
	return rest

## Very fast start, long brake. Reaches exactly 1 at 1, so a phase always ends
## on its key pose.
func _expo_out(x: float) -> float:
	if x >= 1.0:
		return 1.0
	return 1.0 - pow(2.0, -10.0 * x)
