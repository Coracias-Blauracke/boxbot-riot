class_name FlipbookData
extends Resource

## A body drawn as ONE picture that cycles through frames as it moves - a
## creature whose legs are painted rather than assembled, the opposite of
## AppearanceData's floating parts.
##
## The frames sit side by side in one sheet of equal cells, because that is what
## an image generator hands over and what tools/prepare_art.gd writes back
## (`256/4`). One texture rather than an array of them, so a new creature is one
## file and one number.
##
## Frames advance with DISTANCE travelled, not time, for the reason the robot's
## steps do: a faster creature scuttles quicker instead of skating along on the
## same cadence, and a creature pinned against a wall stops moving its legs.
## The math lives here, in core/, so it is testable headless.

@export var sheet: Texture2D
## How many equal frames the sheet holds, left to right.
@export var frames: int = 1
## Which way the creature faces IN THE TEXTURE. The view mirrors it to the
## direction of travel.
@export var art_faces_left: bool = false
## Drawn height in world units. Width follows the aspect of ONE frame.
@export var height: float = 40.0
## Where the centre of the picture sits relative to the collider's centre.
@export var offset: Vector2 = Vector2.ZERO
## Multiplied into every frame.
@export var tint: Color = Color.WHITE
## Distance travelled per full loop through every frame.
@export var cycle_length: float = 120.0

## The size of ONE frame in world units.
func frame_size() -> Vector2:
	if sheet == null or frames <= 0 or sheet.get_height() <= 0:
		return Vector2(height, height)
	var aspect := (float(sheet.get_width()) / float(frames)) / float(sheet.get_height())
	return Vector2(height * aspect, height)

## The part of the sheet frame `index` occupies, in texture pixels.
func frame_region(index: int) -> Rect2:
	var count := maxi(1, frames)
	var width := float(sheet.get_width()) / float(count) if sheet != null else 0.0
	var height_px := float(sheet.get_height()) if sheet != null else 0.0
	return Rect2(width * float(posmod(index, count)), 0.0, width, height_px)

## Where the loop is after travelling `distance` world units. Runs 0..TAU, the
## same convention as AppearanceData's gait, so the view keeps one phase.
func advance_phase(phase: float, distance: float) -> float:
	return fposmod(phase + distance / maxf(1.0, cycle_length) * TAU, TAU)

## Which frame shows at this phase.
func frame_at(phase: float) -> int:
	var count := maxi(1, frames)
	return mini(count - 1, int(fposmod(phase, TAU) / TAU * float(count)))

## The highest point of the drawn picture, relative to the collider's centre.
func top() -> float:
	return offset.y - height * 0.5
