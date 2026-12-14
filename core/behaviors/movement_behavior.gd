@abstract
class_name MovementBehavior
extends Resource

## How an entity decides where to move. Swappable per enemy, exactly like
## effects are swappable per item.
##
## This is the axis that makes enemy variety combinatorial rather than
## class-based: "a walker that explodes on death" is ChaseBehavior plus a blast
## on death, with no new class anywhere.
##
## Returns a direction; speed comes from the entity's MOVEMENT_SPEED stat, so
## items and statuses affect enemies for free.
##
## THE LENGTH IS A SPEED SHARE, capped at 1. A behaviour that returns a
## unit-length vector asks for full speed, and a shorter one asks for that
## fraction of it - so "backs off more slowly than it advances" or "stops dead
## before it lunges" can be said at all. Zero means "I have no opinion", and
## leaves whatever else steers the entity (crowd separation) to move it.
##
## A behaviour that needs to REMEMBER something between frames - a zone, a
## direction to circle in - must not keep it on itself: this is a .tres, shared
## by every enemy carrying it. It keeps it in `state`, which belongs to the one
## enemy asking - see MovementState.
@abstract func get_direction(
	host: Variant, state: MovementState, self_position: Vector2, target_position: Vector2, delta: float
) -> Vector2
