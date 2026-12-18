class_name FloorData
extends Resource

## One floor an arena may be drawn on, and the mounds enemies dig out of on it.
##
## The mounds belong to the FLOOR rather than to the spawn pattern because they
## are made of it: a heap of white sand bursting out of black basalt reads as a
## sticker on the map. SpawnBurrow keeps the timing (release frame, warning,
## stamping) and knows nothing about what the ground looks like.
##
## output/enemies/spawn_mounds/draw.cjs writes these files, sheets included.

## Stretched over the arena's rectangle.
@export var texture: Texture2D
## The mound clips a creature may dig out of here, one picked per creature on
## the VISUALS stream. Empty means no warning: creatures simply appear.
@export var mounds: Array[FlipbookData] = []

## The mound one creature digs out of, or null when none is authored.
func pick_mound(rng: RunRandom) -> FlipbookData:
	if mounds.is_empty():
		return null
	if rng == null:
		return mounds[0]
	return mounds[rng.randi_in(RunRandom.Stream.VISUALS, 0, mounds.size() - 1)]
