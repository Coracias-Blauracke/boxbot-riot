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
## Walk frames advance with distance travelled, for the reason the robot's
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
## Distance travelled per full loop through every frame. Ignored by a timed
## loop, which plays by the clock instead.
@export var cycle_length: float = 120.0
## Plays the loop by the CLOCK, at frames_per_second, instead of by distance
## travelled - moving or standing, the same pace. For a creature whose painted
## motion is not a gait, such as the Grub's idle.
@export var timed_loop: bool = false
## Playback rate for timed loops and one-shot clips.
@export var frames_per_second: float = 20.0
## How wide the shadow under the picture is: its radius as a share of the
## frame's width. 0.42 suits a body that fills its frame; a creature drawn with
## space round it in the cell wants less, or the shadow spreads past the body.
@export_range(0.0, 0.5) var shadow_scale: float = 0.42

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
func advance_phase(phase: float, distance: float, delta: float = 0.0) -> float:
	if timed_loop:
		return fposmod(phase + delta * TAU / clip_length(), TAU)
	return fposmod(phase + distance / maxf(1.0, cycle_length) * TAU, TAU)

## Which frame shows at this phase.
func frame_at(phase: float) -> int:
	var count := maxi(1, frames)
	return mini(count - 1, int(fposmod(phase, TAU) / TAU * float(count)))

## How long the sheet lasts played once as a clip, in clip seconds - at attack
## speed 1. A faster attack plays the same frames in less time.
func clip_length() -> float:
	return float(maxi(1, frames)) / maxf(0.001, frames_per_second)

## The frame a clip shows `seconds` into it, holding the last frame at the end.
## Picked by elapsed time rather than stepped frame by frame, so a long game
## frame skips sheet frames instead of slowing the clip down.
func clip_frame(seconds: float) -> int:
	if seconds <= 0.0:
		return 0
	return mini(maxi(1, frames) - 1, int(floor(seconds * frames_per_second)))

## The frame `share` (0..1) of the way through, for a clip STRETCHED over a
## span of time it was not drawn for - a death fuse whatever its fuse_time. The
## last frame shows only at the very end.
func frame_at_share(share: float) -> int:
	var count := maxi(1, frames)
	return clampi(int(floor(count * share)), 0, count - 1)

## The whole drawn picture relative to the collider's centre, in world units,
## for the creature facing the way its art does.
func picture() -> Rect2:
	var size := frame_size()
	return Rect2(offset - size * 0.5, size)

## The highest point of the drawn picture, relative to the collider's centre.
func top() -> float:
	return picture().position.y
