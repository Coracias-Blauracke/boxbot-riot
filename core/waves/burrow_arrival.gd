class_name BurrowArrival
extends RefCounted

## One creature digging out of the ground: what it is, where it will stand, the
## mound it digs out of and the clock that says when it is out.
##
## The BlastFuse shape again: core/ holds the clock and says WHEN, the view
## (BurrowMark) draws the mound and advances it once a frame, so pausing the
## tree pauses the dig. The creature does not exist until it is released - it
## cannot be shot through the mound, and it cannot hurt anybody either.
##
## A player STANDING ON the mound before the creature is out runs the clock
## BACKWARDS - the mound sinks back the way it grew - and one rewound to the
## start is SMOTHERED: gone, with nothing let out. The user's call: in Brotato
## standing on the X simply cancels the spawn, but a mound that has grown
## cannot just vanish, and a burst mound with nothing in it would be a lie.
## Stepping off lets it grow on from where it was. Once the creature is out,
## standing there changes nothing.

var enemy: EnemyData = null
## Where the creature's body will stand: its collider's centre.
var point: Vector2 = Vector2.ZERO
var look: FlipbookData = null
var release_frame: int = 0
## How close a player's centre must be to `point` to stand on the mound.
var stamp_radius: float = 0.0
## How fast a stood-on mound sinks back, as a share of how fast it grew.
var rewind_speed: float = 1.0
## Seconds the warning lasts. The frames before release_frame are STRETCHED
## over it whatever rate the mound was drawn at, and the collapse after it plays
## at the drawn rate - the Lyrehorn's attack is timed the same way. 0 plays the
## warning at the drawn rate too.
var warning_time: float = 0.0

var elapsed: float = 0.0
var released: bool = false
var smothered: bool = false

func _init(p_enemy: EnemyData = null, p_point: Vector2 = Vector2.ZERO,
		p_look: FlipbookData = null, p_release_frame: int = 0,
		p_stamp_radius: float = 0.0, p_rewind_speed: float = 1.0, p_warning_time: float = 0.0) -> void:
	enemy = p_enemy
	point = p_point
	look = p_look
	release_frame = p_release_frame
	stamp_radius = p_stamp_radius
	rewind_speed = p_rewind_speed
	warning_time = p_warning_time

## Seconds from the first frame of the mound to the creature.
func release_time() -> float:
	if warning_time > 0.0:
		return warning_time
	if look == null:
		return 0.0
	return float(release_frame) / maxf(0.001, look.frames_per_second)

## Seconds from the creature coming out to the mound gone: the frames after the
## release, at the rate they were drawn.
func collapse_time() -> float:
	if look == null:
		return 0.0
	return float(maxi(0, look.frames - release_frame)) / maxf(0.001, look.frames_per_second)

## Whether any of these players stands on the mound.
func stamped_by(players: PackedVector2Array) -> bool:
	if stamp_radius <= 0.0:
		return false
	for player in players:
		if player.distance_to(point) <= stamp_radius:
			return true
	return false

## Moves the clock on - or BACK, while `stamped` and the creature is not out
## yet. True exactly ONCE, on the call that crosses the release - by elapsed
## time rather than by frame, so a long frame that skips the release frame
## still releases.
func advance(delta: float, stamped: bool = false) -> bool:
	if smothered:
		return false
	delta = maxf(0.0, delta)
	if stamped and not released:
		elapsed -= delta * maxf(0.0, rewind_speed)
		if elapsed <= 0.0:
			elapsed = 0.0
			smothered = true
		return false
	elapsed += delta
	if released or elapsed < release_time():
		return false
	released = true
	return true

## Smothered, or out and the mound has finished collapsing round it.
func is_finished() -> bool:
	return smothered or released and elapsed >= release_time() + collapse_time()

## The frame of the mound showing now.
func frame() -> int:
	if look == null:
		return 0
	var warning := release_time()
	if elapsed < warning:
		return clampi(int(floor(float(release_frame) * elapsed / warning)), 0, maxi(0, release_frame - 1))
	return mini(look.frames - 1, release_frame + look.clip_frame(elapsed - warning))

## Where the creature's FEET will be - the floor the mound is drawn on, so the
## creature comes out of it rather than out of the ground beside it.
func floor_point() -> Vector2:
	if enemy == null:
		return point
	var book := enemy.flipbook
	if book is LayeredFlipbookData:
		return point + Vector2(0.0, (book as LayeredFlipbookData).shadow_centre().y)
	if book != null:
		return point + Vector2(0.0, book.offset.y + book.frame_size().y * 0.42)
	return point + Vector2(0.0, enemy.collider_radius)
