class_name Armament
extends Resource

## ONE weapon a creature carries, and WHERE on its body it sits.
##
## The point belongs to the CREATURE, not to the weapon. The same horn orb could
## be carried by two species whose heads are in different places, or bought by a
## player and held in a hand - so a position inside WeaponData would be right
## for at most one of them. What the creature's art says is "my horns are HERE",
## and that is what this records.
##
## (Where on a WEAPON its shot leaves - the tip of a barrel - is a different
## question that belongs to the weapon's own art, and is not answered yet.)
##
## A creature with a mouth and a tail lists two of these, each with its own
## point, and each weapon fires from where it sits. The weapon node is PLACED
## there, so nothing downstream asks where the muzzle is: a shot leaves the
## weapon, exactly as a player's does.

@export var weapon: WeaponData

## Where the weapon sits, relative to the collider's centre, in world units, for
## the creature drawn the way its ART faces. Mirrored with the creature as the
## picture is, so it is authored by reading a point straight off the drawing.
## docs/enemy_list.md says how to measure one. ZERO is the centre of the body.
@export var position: Vector2 = Vector2.ZERO

## The point for a creature facing `facing` (+1 right, -1 left) whose art faces
## left or right. Facing the way the art does, it is exactly what was authored.
func placed(facing: float, art_faces_left: bool) -> Vector2:
	var faces_left := facing < 0.0
	var mirror := 1.0 if faces_left == art_faces_left else -1.0
	return Vector2(position.x * mirror, position.y)
