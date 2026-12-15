class_name BlastFlash
extends Node2D

## What an explosion is drawn as, procedurally until there is art for it: a
## white-hot core, a disc that swells to the radius that actually went off, and
## chips flung outwards - then it frees itself.
##
## The DISC is the load-bearing part and ends exactly at the hurt radius, so what
## the player sees is what was hurt. The chips are dressing, and are allowed past
## the edge because they say "it went off", not "this far". A pale shockwave
## ring running past the edge was drawn too and removed at the user's request.
##
## Script-only, with no scene file, because it has no node tree at all - no
## collider, no area, no children. A .tscn wrapping one Node2D would be a file to
## keep in step with nothing.
##
## It knows about BlastEvent and about nothing else. It never touches the model,
## the run or the actor that set it off, so an explosion looks the same whether
## a bug burst, an item detonated a corpse or a grenade landed - which is the
## point of there being one event.

## Short on purpose. An explosion is an instant, and a placeholder that lingers
## reads as a puddle - which is a different mechanic that does not exist yet.
const DURATION := 0.4

## Where the swell starts, as a share of the final radius. Not zero: a blast that
## grows from a point looks like a projectile arriving rather than something
## going off.
const START_SHARE := 0.45

## How long the white core lasts, as a share of the whole.
const CORE_SHARE := 0.3

## Chips flung out per explosion. Generous enough to read in a crowd, few enough
## that a chain of twenty blasts in one frame is still cheap to draw.
const CHIPS := 12

## Chip colours that are not the blast's own: shell flecks from the loess nest,
## so a bug bursting throws bits of bug.
const CHIP_SHADES: Array[Color] = [
	Color("#d8cbae"), Color("#aa9471"), Color("#70553e"),
]

## How long a thrown piece is in the air, longer than the flash itself: a
## piece has to be SEEN to say whose body it was, and it fades rather than
## lingering, so it never reads as something left on the floor.
const PIECE_LIFE := 0.7

## How high a piece hops on its way out, in world units - a top-down arc, so it
## reads as thrown rather than sliding across the floor.
const PIECE_HOP := 26.0

## One piece in flight: the direction it flies, how far it gets as a share of
## the radius, its size, spin and colour, and its picture when the blast has
## one. Rolled once, in setup().
var _chips: Array[Dictionary] = []

var radius: float = 180.0
var color: Color = Color(1.0, 0.72, 0.3)

var _elapsed: float = 0.0
var _shows_flash: bool = true

## A stroked blast's shape as it landed, turned and scaled; empty for a disc.
var _mark: Array[Dictionary] = []
var _pigment: Color = Color.WHITE

## Everything it needs, taken from the event and then forgotten. The event holds
## references to models, and a node that lives across frames must not keep those
## alive - the same rule that stops an effect caching a payload.
func setup(event: BlastEvent) -> void:
	# Over the bodies it caught, which are y-sorted on layer 1: an explosion is
	# not a thing standing on the floor, so it must not sort behind a bug.
	z_index = 2
	radius = event.radius
	if event.blast != null:
		color = event.blast.flash_color
		_shows_flash = event.blast.shows_flash
		if not event.blast.strokes.is_empty():
			_mark = FuseWarning.mark_geometry(event.blast, event.area_scale, event.aim)
			_pigment = FuseWarning.pigment_of(event.blast)
	global_position = event.centre

	# A view-side random: what the chips look like decides nothing, so it does
	# not belong on the run's seeded streams.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(event.centre)
	var pictures: Array[Texture2D] = []
	var piece_size := 0.0
	if event.blast != null:
		for texture in event.blast.fragments:
			if texture != null:
				pictures.append(texture)
		piece_size = event.blast.fragment_size
	# A cut throws nothing: the mark itself is the whole picture.
	var count := pictures.size() if not pictures.is_empty() else (CHIPS if _mark.is_empty() else 0)
	# A random start angle, so two bugs of one kind do not burst identically.
	var turn := rng.randf() * TAU
	for i in count:
		var chip := {
			"dir": Vector2.RIGHT.rotated(turn + TAU * (i + rng.randf_range(-0.3, 0.3)) / count),
			"reach": rng.randf_range(0.6, 1.1),
			"spin": rng.randf_range(-9.0, 9.0),
			"tilt": rng.randf() * TAU,
		}
		if pictures.is_empty():
			chip["size"] = rng.randf_range(4.0, 9.0)
			chip["colour"] = color if i % 3 == 0 else CHIP_SHADES[rng.randi() % CHIP_SHADES.size()]
		else:
			chip["texture"] = pictures[i]
			chip["size"] = piece_size * rng.randf_range(0.85, 1.15)
		_chips.append(chip)

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= _lifetime():
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if radius <= 0.0:
		return

	if not _shows_flash:
		_draw_pieces()
		return

	var t := clampf(_elapsed / DURATION, 0.0, 1.0)
	if not _mark.is_empty():
		_draw_cut(t)
		return
	var drawn := radius * lerpf(START_SHARE, 1.0, t)

	# Fades out over its whole life, so the frame it is freed on is already
	# invisible rather than popping.
	var fill := color
	fill.a = 0.35 * (1.0 - t)
	draw_circle(Vector2.ZERO, drawn, fill)

	var rim := color
	rim.a = 0.9 * (1.0 - t)
	draw_arc(Vector2.ZERO, drawn, 0.0, TAU, 32, rim, 4.0)

	# The white-hot core, gone in the first third.
	var core_t := clampf(t / CORE_SHARE, 0.0, 1.0)
	if core_t < 1.0:
		var core := Color(1.0, 0.97, 0.88, 0.95 * (1.0 - core_t))
		draw_circle(Vector2.ZERO, radius * lerpf(0.25, 0.55, core_t), core)

	_draw_pieces()

## Pieces fly out decelerating, hop on the way, spin and fade. A picture when
## the blast has fragments, a small square chip when it does not.
func _draw_pieces() -> void:
	var life := PIECE_LIFE if _has_pictures() else DURATION
	var t := clampf(_elapsed / life, 0.0, 1.0)
	var flown := _ease_out(t)
	var fade := 1.0 - pow(t, 3.0)
	for chip in _chips:
		var at: Vector2 = chip["dir"] * radius * float(chip["reach"]) * flown
		at.y -= PIECE_HOP * 4.0 * t * (1.0 - t)
		var angle: float = float(chip["tilt"]) + float(chip["spin"]) * flown
		draw_set_transform(at, angle, Vector2.ONE)
		var size: float = chip["size"]
		if chip.has("texture"):
			var texture := chip["texture"] as Texture2D
			draw_texture_rect(texture, Rect2(-size * 0.5, -size * 0.5, size, size), false,
				Color(1.0, 1.0, 1.0, fade))
		else:
			size *= 1.0 - t * 0.7
			var shade: Color = chip["colour"]
			shade.a = fade
			draw_rect(Rect2(-size * 0.5, -size * 0.5, size, size), shade)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The cut: the warning's own mark, fully charged, with a bone-coloured core
## at impact, the whole of it fading over DURATION - which belongs to the flash
## and not to the fuse, so a strike that charges longer does not linger longer.
## Flat: no glow, glints or particles.
func _draw_cut(t: float) -> void:
	var fade := pow(1.0 - t, 3.0)
	FuseWarning.draw_flat_mark(self, _mark, _pigment, 1.0, fade, 0.65 * fade)

func _has_pictures() -> bool:
	return not _chips.is_empty() and _chips[0].has("texture")

## The flash is over at DURATION; thrown pieces may stay in the air longer.
func _lifetime() -> float:
	return maxf(DURATION, PIECE_LIFE) if _has_pictures() else DURATION

func _ease_out(t: float) -> float:
	return 1.0 - pow(1.0 - t, 3.0)
