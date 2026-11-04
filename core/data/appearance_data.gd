class_name AppearanceData
extends Resource

## How a body made of SEPARATE FLOATING PARTS is drawn: a torso, two feet that
## walk on their own underneath it, and a hand at every weapon's grip - the
## Rayman construction the robot design asks for.
##
## One resource per LOOK, not per character: every chassis can point at the same
## file, and a new robot is a copy with a different body texture or tint. All
## sizes are WORLD UNITS (Brotato's, one unit = one pixel at zoom 1) and are
## independent of the texture's resolution, so art can be re-exported at any
## size without a number here changing. Width always follows the texture's own
## aspect ratio.
##
## The gait is MATH rather than an AnimationPlayer, for the reason SwingPattern
## is: it scales with speed for free, and a hundred characters do not each need
## a hand-made walk cycle. It lives here, in core/, so it is testable headless;
## the view only asks it where the feet are.

@export_group("Body")
@export var body: Texture2D
@export var body_height: float = 60.0
## Where the CENTRE of the body sits relative to the collider's centre. Raised,
## because the feet stand below it and the pair should read as one figure
## standing on the collider rather than a torso sitting on top of it.
@export var body_offset: Vector2 = Vector2(0.0, -14.0)
## Multiplied into the body texture. The base art is a light neutral grey, so a
## tint recolours it cleanly - which is how two chassis can share one drawing.
@export var tint: Color = Color.WHITE
## How far the body dips and rises with each step.
@export var bob: float = 2.5

@export_group("Feet")
@export var foot: Texture2D
@export var foot_width: float = 22.0
## Distance between the two feet when standing.
@export var foot_spacing: float = 22.0
## How far below the collider's centre the feet stand.
@export var foot_y: float = 28.0
## How far a foot swings forward and back from its resting place.
@export var stride: float = 8.0
## How high a foot lifts at the top of its step.
@export var lift: float = 7.0
## Distance travelled per STEP. One full cycle - both feet - is two of them.
## Tied to distance rather than to time, so a faster chassis takes quicker steps
## instead of sliding along the floor at the same cadence.
@export var step_length: float = 36.0

@export_group("Hands")
## Drawn at every weapon's grip. Optional: an appearance without one simply
## shows the weapons floating.
@export var hand: Texture2D
@export var hand_height: float = 22.0
## Turns the hand relative to the weapon it holds. The base art is a fist seen
## from the back with its knuckles running top to bottom, so it is turned to lie
## along a weapon that points to the right.
@export var hand_rotation_degrees: float = -90.0

# --- size ----------------------------------------------------------------------

func body_size() -> Vector2:
	return _sized(body, body_height, true)

func foot_size() -> Vector2:
	return _sized(foot, foot_width, false)

func hand_size() -> Vector2:
	return _sized(hand, hand_height, true)

## The highest point of the drawn body, relative to the collider's centre. A
## health bar goes above this rather than above the collider, which the body
## is taller than.
func top() -> float:
	return body_offset.y - body_height * 0.5

# --- gait ----------------------------------------------------------------------
#
# `phase` runs 0..TAU over one full cycle: foot 0 steps in the first half, foot
# 1 in the second. `motion` is 0..1, how much the figure is walking at all - at
# 0 both feet are planted at rest whatever the phase, so stopping never freezes
# a foot in the air.

## Where the phase is after travelling `distance` world units.
func advance_phase(phase: float, distance: float) -> float:
	return fposmod(phase + distance / maxf(1.0, step_length) * PI, TAU)

## Foot `index` (0 or 1), relative to the collider's centre, for a figure facing
## RIGHT. The view mirrors x for one facing left.
##
## A foot in the air moves FORWARD and one on the ground moves BACK, relative to
## the body - that is what makes it read as walking rather than shuffling. Lift
## is clamped to the half of the cycle the foot is airborne, so a foot never
## sinks below the floor.
func foot_offset(index: int, phase: float, motion: float) -> Vector2:
	var p := phase + PI * float(index)
	var rest_x := (float(index) - 0.5) * foot_spacing
	var share := clampf(motion, 0.0, 1.0)
	return Vector2(
		rest_x - cos(p) * stride * share,
		foot_y - maxf(0.0, sin(p)) * lift * share
	)

## How far the body is raised this instant: highest mid-step, at rest between.
func body_bob(phase: float, motion: float) -> float:
	return -absf(sin(phase)) * bob * clampf(motion, 0.0, 1.0)

func _sized(texture: Texture2D, length: float, length_is_height: bool) -> Vector2:
	if texture == null or texture.get_width() <= 0 or texture.get_height() <= 0:
		return Vector2(length, length)
	var aspect := float(texture.get_width()) / float(texture.get_height())
	if length_is_height:
		return Vector2(length * aspect, length)
	return Vector2(length, length / aspect)
