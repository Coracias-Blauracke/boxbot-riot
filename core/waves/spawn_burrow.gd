class_name SpawnBurrow
extends SpawnPattern

## Dug out of the ground anywhere in the arena, a distance band away from a
## player, after a mound on the floor has warned that something is coming.
##
## It replaced SpawnRing as the default, because "just off screen" stopped being
## a place. The arena is 2048 x 1536 and the view at zoom 1 is 1920 x 1080, so
## the ring's point was usually outside the arena: clamped back to the wall it
## often landed on screen, and near a corner it fell back to a random point on
## the rim. With two players at opposite ends of the map there is no off screen
## at all. A burrow needs none - the mound IS the arrival, so on screen is fine.
##
## The players take TURNS being dug at (SpawnContext.turn), so in co-op the
## pressure is shared rather than landing wherever a roll happens to put it, and
## the clearance is enforced against EVERY player, on every member - see
## SpawnPattern._push_clear_of_players.
##
## The warning is ART, not code: the mound clips belong to the run's FLOOR
## (FloorData.mounds, one picked per creature on the VISUALS stream), because a
## mound is made of the ground it bursts out of. This pattern only says WHEN:
## the creature is born on `release_frame` of whichever clip was picked. The clock that counts it down is BurrowArrival, in core/,
## so a dropped frame cannot skip the release and pausing pauses it.

## Distance band from the player whose turn it is. The floor is what keeps
## this fair: a mound under somebody's feet gives them nothing to react to.
@export var min_distance: float = 350.0
@export var max_distance: float = 800.0

## Radius the group is scattered over once its anchor is chosen.
@export var cluster_radius: float = 80.0
## Controlled surround test, four equal approaches.
var fixed_quadrants := false

@export_group("Warning")
## The frame of the mound clip on which the creature is born. The clip plays on
## after it - the mound collapsing round the newcomer - and is removed once it
## has played out.
@export var release_frame: int = 20
## Seconds from the first frame of a mound to the creature: the frames before
## release_frame are stretched over it, so the warning can be lengthened without
## redrawing the mounds. The collapse after it keeps its drawn rate.
@export var warning_time: float = 1.5
## How close a player's centre must come to where the creature will stand to
## STAND ON the mound, which runs it backwards until it is smothered. 0 turns
## that off.
@export var stamp_radius: float = 50.0
## How fast a stood-on mound sinks back, as a share of how fast it grew: 1
## takes as long to undo as it has grown, 2 half that.
@export var rewind_speed: float = 1.0

func positions(context: SpawnContext, count: int, rng: RunRandom) -> PackedVector2Array:
	# Nobody alive to dig near - the middle of the view rather than nothing, so
	# a wave never silently stops spawning.
	if context.player_positions.is_empty():
		return _scatter(context.view_centre, count, cluster_radius, context, rng)

	var target := context.player_positions[posmod(context.turn, context.player_positions.size())]
	if fixed_quadrants:
		var centre := target + Vector2.RIGHT.rotated(context.turn * PI * 0.5) * 500.0
		return _push_clear_of_players(_scatter(centre, count, cluster_radius, context, rng), min_distance, context)
	var low := minf(min_distance, max_distance)
	var high := maxf(min_distance, max_distance)

	# A point in the band that is INSIDE the arena. Clamping an outside point to
	# the wall would pull it towards the player and under the band's floor, so it
	# is re-rolled first and clamped only if every roll fell outside - a player
	# in a corner of a small arena.
	var anchor := target
	var index := posmod(context.turn, context.player_positions.size())
	var heading := Vector2.ZERO
	if index < context.player_velocities.size():
		heading = context.player_velocities[index]
	for attempt in 8:
		var angle := rng.randf_in(RunRandom.Stream.SPAWNS, 0.0, TAU)
		# Bias some clusters across the player's route. Retry freely near walls.
		if attempt < 4 and heading.length_squared() > 100.0:
			var roll := rng.randf_in(RunRandom.Stream.SPAWNS, 0.0, 1.0)
			if roll < 0.45:
				angle = heading.angle() + rng.randf_in(RunRandom.Stream.SPAWNS, -0.5, 0.5)
				if roll >= 0.25:
					angle += PI * 0.5 if rng.chance(RunRandom.Stream.SPAWNS, 0.5) else -PI * 0.5
		var distance := rng.randf_in(RunRandom.Stream.SPAWNS, low, high)
		anchor = target + Vector2.RIGHT.rotated(angle) * distance
		if context.world == null or context.world.is_inside(anchor):
			break

	return _push_clear_of_players(_scatter(anchor, count, cluster_radius, context, rng), low, context)
