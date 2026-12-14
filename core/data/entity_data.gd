class_name EntityData
extends ShopEntryData

## Shared data base for EVERYTHING that exists in the world: characters,
## enemies, bosses, weapons, turrets, destructible obstacles, and the map model.
##
## This follows directly from the "every object carries the full stat set"
## decision: if a pistol has MELEE_DAMAGE and a rock has MOVEMENT_SPEED, then
## they are entities of the same kind and can share the same machinery.
##
## Extending ShopEntryData means an enemy carries a `tier` and a `base_price` it
## never uses, which is the SAME trade as an arena carrying MELEE_DAMAGE and is
## made for the same reason: one shape that every consumer can read beats a
## narrower one that half of them have to special-case. It is also what lets a
## weapon be sold in a shop and a character be described in the owned strip
## through exactly the same code path.
##
## display_key and icon come from the base. They used to be declared here AND on
## ItemData, which is the duplication that made the owned strip flatten the two
## by hand.

@export_group("Presentation")
@export var sprite: Texture2D
@export var collider_radius: float = 16.0
## How big the body is DRAWN, which in this genre is bigger than what it hits
## with: a Brotato potato is about 64 px of picture around a 48 px collider, so a
## graze reads as a near miss rather than a hit nobody saw land. 0 draws at the
## collider, for anything whose picture and hitbox are meant to be the same.
@export var visual_radius: float = 0.0
## A body made of drawn parts - torso, walking feet, hands at the weapons. Null
## keeps the placeholder circle, which is what every enemy still uses. It is a
## PICTURE only: the collider above is what anything hits.
@export var appearance: AppearanceData
## A body drawn as one animated picture - a creature with painted legs. Used
## when there is no `appearance`; with neither, the placeholder circle.
@export var flipbook: FlipbookData

## The radius to draw at - `visual_radius`, or the collider when none is given.
func drawn_radius() -> float:
	return visual_radius if visual_radius > 0.0 else collider_radius

@export_group("Logic")
@export var base_stats: Array[StatModifier] = []

## Innate abilities. Same type as item effects - a character ability and an item
## effect are exactly the same thing, differing only in their source.
@export var innate_effects: Array[DynamicEffect] = []

func modifiers() -> Array[StatModifier]:
	return base_stats

func effects() -> Array[DynamicEffect]:
	return innate_effects
