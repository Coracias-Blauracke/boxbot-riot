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

## The creature's whole picture while this weapon attacks, or null to keep
## walking. Played ONCE from the start of the weapon's lead-in
## (WeaponData.attack_lead), sped up by attack speed exactly as the lead-in is
## shortened, so a release drawn on frame 16 of a 20 fps clip lines up with a
## 0.8 s lead-in at every speed. The creature STANDS while it plays - a clip's
## legs do not walk - turned to face its target, and walks on from the first
## frame of its walk once it ends, which is where a clip is drawn to begin and
## end.
##
## The creature's, not the weapon's, for the reason the position is: the same
## weapon in another body has another body to move.
@export var clip: FlipbookData

## Rides the creature's HEAD instead of sitting at `position`: for a creature
## drawn as a LayeredFlipbookData, the weapon stands on the point between the
## horns that the head's drawing moves frame by frame, and its attacks play the
## head's attack sheet while the legs keep walking. A charging shot follows the
## weapon, so the orb grows where the horns are rather than where they were.
## `position` is ignored. One per creature: there is one head.
@export var follows_head: bool = false

## The point for a creature facing `facing` (+1 right, -1 left) whose art faces
## left or right. Facing the way the art does, it is exactly what was authored.
func placed(facing: float, art_faces_left: bool) -> Vector2:
	var faces_left := facing < 0.0
	var mirror := 1.0 if faces_left == art_faces_left else -1.0
	return Vector2(position.x * mirror, position.y)
