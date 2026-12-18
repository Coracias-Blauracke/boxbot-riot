class_name WorldData
extends EntityData

## An arena definition. The map is an EntityData like everything else, which is
## what makes "+30% map size" an ordinary StatModifier rather than a special
## case wired through its own system.

## Half-extents at MAP_SIZE == 1.0, in world units.
@export var base_extents: Vector2 = Vector2(1024.0, 768.0)

@export var default_shape: WorldTypes.MapShape = WorldTypes.MapShape.RECTANGLE

## The floors a run on this arena may be drawn on, one picked when the run
## starts, each with the mounds enemies dig out of on it (output/floors/ and
## output/enemies/spawn_mounds/ generate them). An authored LIST rather than a scan
## of art/floors/, for the reason the shop holds its pools: a stray image in a
## folder must not join the draw. Empty keeps the flat placeholder colour.
@export var floors: Array[FloorData] = []

## The floor one run is drawn on. Rolled on the VISUALS stream, so which floor
## comes up never shifts a gameplay roll; a fixed seed replays the same floor.
func pick_floor(rng: RunRandom) -> FloorData:
	if floors.is_empty() or rng == null:
		return null
	return rng.pick(RunRandom.Stream.VISUALS, floors) as FloorData
