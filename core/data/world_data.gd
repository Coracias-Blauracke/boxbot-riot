class_name WorldData
extends EntityData

## An arena definition. The map is an EntityData like everything else, which is
## what makes "+30% map size" an ordinary StatModifier rather than a special
## case wired through its own system.

## Half-extents at MAP_SIZE == 1.0, in world units.
@export var base_extents: Vector2 = Vector2(1024.0, 768.0)

@export var default_shape: WorldTypes.MapShape = WorldTypes.MapShape.RECTANGLE

## The floors a run on this arena may be drawn on, FloorData files, one picked when
## the run starts. An authored LIST rather than a scan of a folder, for the reason
## the shop holds its pools: a stray file must not join the draw. Empty keeps the
## flat placeholder colour.
##
## PATHS and not resources: a floor is about 80 MB of video memory, and a list of
## resources would load every one of them to draw one.
@export_file("*.tres") var floor_paths: Array[String] = []

## The floor one run is drawn on. Rolled on the VISUALS stream, so which floor
## comes up never shifts a gameplay roll; a fixed seed replays the same floor.
func pick_floor(rng: RunRandom) -> FloorData:
	if floor_paths.is_empty() or rng == null:
		return null
	return load(rng.pick(RunRandom.Stream.VISUALS, floor_paths)) as FloorData
