class_name WeaponLook
extends Resource

## What a weapon held in a fist LOOKS like, and the two points on the drawing
## the game needs: where the fist closes and where a shot leaves.
##
## A BLADE's muzzle is its tip. A blade that CIRCLES its wielder, and a machine
## standing on the floor, have their middle for a grip.
##
## One per FAMILY, shared by its tiers. Every number is in WORLD UNITS measured
## from the picture's TOP LEFT, with the barrel pointing RIGHT, and is
## independent of the texture's resolution. For everything on sale they come out
## of the generators in output/weapons/, which know where they drew them, and are written
## here by tools/build_weapons.gd - nobody measures one by hand.

## How a hand takes it. APPEND-ONLY, and the same words as in parts.cjs.
enum Hold {
	TRIGGER,  ## a grip hanging down off it, a finger along the barrel
	HANDLE,   ## a fist round a handle that lies the way it points
	SUPPORT,  ## carried on an open palm
	SIDE,     ## a fist round something upright, a shield or a bottle
	NONE,     ## no hand: a glove is one, a drone flies, a blade circles
}

@export var picture: Texture2D
## How long the picture is drawn. Its height follows the texture's shape.
@export var length: float = 40.0
@export var grip: Vector2 = Vector2.ZERO
@export var muzzle: Vector2 = Vector2.ZERO
@export var hold: Hold = Hold.TRIGGER
## Where the hand goes, off the grip. The grip is what the weapon turns on; a
## palm under a load is lower than that.
@export var hand_offset: Vector2 = Vector2.ZERO

## The most a gun turns aside to put its barrel on the target, as the sine of
## the angle. Something standing against the grip would otherwise swing it
## right round.
const MOST_TURN := 0.6

func size() -> Vector2:
	if picture == null or picture.get_width() <= 0:
		return Vector2(length, length)
	return Vector2(length, length * float(picture.get_height()) / float(picture.get_width()))

## Where the picture goes when the fist is at the origin.
func placed() -> Rect2:
	return Rect2(-grip, size())

## From the fist to the end of the barrel.
func barrel() -> Vector2:
	return muzzle - grip

## Where the fist goes for a blade whose blow lands within `hit_radius` of
## `centre`: the tip ends where the hurt does.
func blade_grip(centre: Vector2, along: Vector2, hit_radius: float) -> Vector2:
	return centre + along * (hit_radius - barrel().x)

## How much to draw it up or down for its rim to be `radius` from its middle.
func rim_scale(radius: float) -> float:
	return radius / maxf(1.0, barrel().x)

## The angle that puts something `towards` away from the fist on the line of the
## BARREL, which runs above the fist: pointing the fist at it instead would send
## every shot past it by that much. `side` is -1 for a gun mirrored to face left.
func aim(towards: Vector2, side: float) -> float:
	var off := barrel().y * side / maxf(1.0, towards.length())
	return towards.angle() - asin(clampf(off, -MOST_TURN, MOST_TURN))
