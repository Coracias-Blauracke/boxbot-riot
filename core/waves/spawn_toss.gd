class_name SpawnToss
extends SpawnScatter

## Thrown out of whoever asked, along an arc, to land around them - the
## Broodweaver's eggs. Placed exactly as SpawnScatter places, so where they LAND
## is the same axis as everything else; this only adds how they get there.
##
## A tossed creature does not exist until it has landed (TossArrival): it cannot
## be shot in the air, cannot hurt anybody, and a hatch clock starts on the
## ground. The user's call, after a preview of a low quick arc, a high one and a
## high one that hops once on landing - they picked the last.
##
## Only ENEMIES fly. A pickup asked for with this pattern lands at once, where it
## would have landed: scrap in the air would be money nobody can collect yet.

@export_group("Flight")
## Seconds from the thrower to the ground.
@export var flight_time: float = 0.55
## How high the arc peaks, in world units above the floor, halfway through.
@export var arc_height: float = 90.0
## How high it hops once on touching down. 0 lands without a hop.
@export var bounce_height: float = 14.0
## Seconds the hop lasts.
@export var bounce_time: float = 0.22
## How much it flattens on each touch-down, as a share of its height.
@export var landing_squash: float = 0.18

func _init() -> void:
	radius = 130.0
