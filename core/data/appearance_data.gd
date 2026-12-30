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
## Optional head in the same transparent frame as the torso.
@export var head: Texture2D
@export var body_height: float = 60.0
## Where the CENTRE of the body sits relative to the collider's centre. Raised,
## because the feet stand below it and the pair should read as one figure
## standing on the collider rather than a torso sitting on top of it.
@export var body_offset: Vector2 = Vector2(0.0, -14.0)
## Multiplied into the body texture. The base art is a light neutral grey, so a
## tint recolours it cleanly - which is how two chassis can share one drawing.
@export var tint: Color = Color.WHITE
## What the plain boxes wear, in the order they are drawn.
@export var layers: Array[AppearanceLayer] = []
## How far the body dips and rises with each step.
@export var bob: float = 2.5
## How much of its height the body loses at the deepest point of the squash
## that follows each footfall. 0 turns the squash off.
@export_range(0.0, 0.5) var squash: float = 0.08
## How much of that lost height goes into WIDTH. At 1 the body keeps its area,
## which reads as soft and rubbery; at 0 it only compresses, like a piston.
@export_range(0.0, 1.0) var squash_width_share: float = 0.5
## How much of each step the squash takes, measured from the footfall. The rest
## of the step is the rebound.
@export_range(0.05, 0.95) var squash_time_share: float = 0.35
## How far the rebound overshoots into a STRETCH, as a share of the squash.
@export_range(0.0, 1.0) var rebound: float = 0.4

@export_group("Feet")
@export var foot: Texture2D
## Multiplied into the shared white foot.
@export var foot_tint: Color = Color.WHITE
## Which way the toe points IN THE TEXTURE. The view mirrors the foot to the
## direction of travel, and has to know where it starts from: the base foot was
## drawn toe-left, and assuming toe-right walked every robot heel-first.
@export var foot_art_faces_left: bool = false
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
@export var step_length: float = 72.0

@export_group("Hands")
## Drawn at every weapon's grip. Optional: an appearance without one simply
## shows the weapons floating.
@export var hand: Texture2D
## Multiplied into every one of the shared white hands.
@export var hand_tint: Color = Color.WHITE
@export var hand_height: float = 22.0
## Turns the fist onto a HANDLE, which runs the way the weapon points. The base
## art is a fist seen from the back with its knuckles running top to bottom, so it
## is turned to lie along a weapon that points to the right.
@export var hand_rotation_degrees: float = 90.0
## A finger along the barrel, and an open palm under a load. Optional: without
## one the fist does. THE MIDDLE OF THE PICTURE is where the grip goes, so their
## empty border counts.
@export var hand_trigger: Texture2D
@export var hand_support: Texture2D
@export var open_hand_height: float = 24.0

# --- size ----------------------------------------------------------------------

func body_size() -> Vector2:
	return sized(body, body_height, true)

func foot_size() -> Vector2:
	return sized(foot, foot_width, false)

func hand_size() -> Vector2:
	return sized(hand, hand_height, true)

## The hand that holds a weapon this way, and null when no hand does.
func hand_for(hold: WeaponLook.Hold) -> Texture2D:
	match hold:
		WeaponLook.Hold.NONE:
			return null
		WeaponLook.Hold.TRIGGER:
			return hand_trigger if hand_trigger != null else hand
		WeaponLook.Hold.SUPPORT:
			return hand_support if hand_support != null else hand
	return hand

func hand_size_for(hold: WeaponLook.Hold) -> Vector2:
	var picture := hand_for(hold)
	return hand_size() if picture == hand else sized(picture, open_hand_height, true)

## Radians the hand is turned on the weapon.
func hand_turn_for(hold: WeaponLook.Hold) -> float:
	return deg_to_rad(hand_rotation_degrees) if hold == WeaponLook.Hold.HANDLE else 0.0

## The highest point of the drawn body and of all it wears, relative to the collider's centre. A
## health bar goes above this rather than above the collider, which the body
## is taller than.
func top() -> float:
	var lift := head_lift()
	var highest := -body_height * 0.5 - lift
	for layer in layers:
		if layer.is_on_limb():
			continue
		highest = minf(highest, layer.top() - (lift if layer.is_on_head() else 0.0))
	return body_offset.y + highest

# --- what is worn -----------------------------------------------------------------

func head_lift() -> float:
	var lift := 0.0
	for layer in layers:
		lift = maxf(lift, layer.head_lift)
	return lift

## This look with everything bought on top of it: ONE thing to a slot, the last
## bought. Built from nothing each time, so what is sold or covered leaves no
## trace and what it covered comes back. This resource stays as it is.
func wearing(items: ItemsManager) -> AppearanceData:
	var worn: Array[AppearanceLayer] = layers.duplicate()
	for item in items.in_order_bought():
		for layer in item.worn:
			if layer == null or items.get_quantity(item) < layer.from_copy:
				continue
			worn = worn.filter(func(other: AppearanceLayer) -> bool: return other.slot != layer.slot)
			worn.append(layer)
	if worn == layers:
		return self
	var look := duplicate() as AppearanceData
	# A new array: duplicate() shares the old one with the look it came from.
	look.layers = worn
	return look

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

# --- body motion ---------------------------------------------------------------
#
# Deliberately NOT Brotato's. Brotato loops a fixed squash/stretch animation at a
# rate tied to speed, independent of anything the legs do. Here the legs are
# separate pieces you can see landing, so the body answers THEM: it squashes on
# each footfall and rebounds into a slight stretch. It is anchored at the BOTTOM
# of the body, so the torso settles onto its base like a sprung chassis rather
# than shrinking about its middle.
#
# A side-to-side rock onto the planted foot was built alongside it and removed
# at the user's request - it did not look right.
#
# A footfall is every multiple of PI: foot 0 lands at PI, foot 1 at 0 and TAU.

## 0 at a footfall, rising to 1 just before the next.
func step_progress(phase: float) -> float:
	return fposmod(phase, PI) / PI

## Positive while squashed, negative while stretched, 0 at every footfall - so
## the end of one step meets the start of the next with no jump. Peaks at
## exactly 1 halfway through the squash and at -rebound halfway through the rest.
func squash_amount(phase: float, motion: float) -> float:
	var t := step_progress(phase)
	var share := clampf(squash_time_share, 0.05, 0.95)
	var curve := 0.0
	if t < share:
		curve = sin(PI * t / share)
	else:
		curve = -rebound * sin(PI * (t - share) / (1.0 - share))
	return curve * clampf(motion, 0.0, 1.0)

## The body's scale this instant, about its bottom edge.
func body_scale(phase: float, motion: float) -> Vector2:
	var amount := squash_amount(phase, motion) * squash
	return Vector2(1.0 + amount * squash_width_share, 1.0 - amount)

static func sized(texture: Texture2D, length: float, length_is_height: bool) -> Vector2:
	if texture == null or texture.get_width() <= 0 or texture.get_height() <= 0:
		return Vector2(length, length)
	var aspect := float(texture.get_width()) / float(texture.get_height())
	if length_is_height:
		return Vector2(length * aspect, length)
	return Vector2(length, length / aspect)
