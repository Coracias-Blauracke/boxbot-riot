class_name OrbitData
extends Resource

## Blades that circle the wielder and cut whatever they pass, for an ORBIT
## weapon. The firing interval is how soon one creature may be cut again.

@export var count: int = 2
## Distance from the wielder's centre to the centre of a blade.
@export var radius: float = 130.0
@export var turns_per_second: float = 0.6
## Half the width of one blade: what is drawn and what cuts.
@export var blade_radius: float = 22.0
@export var knockback: float = 0.0
## Radians a second each blade turns about its own middle. Looks only.
@export var spin: float = 9.0

## Where blade `index` is `seconds` into the turning, off the wielder's centre.
## `scale` is the weapon's reach, `phase` keeps two such weapons apart.
func offset_of(index: int, seconds: float, scale: float = 1.0, phase: float = 0.0) -> Vector2:
	var angle := phase + TAU * (float(index) / float(maxi(1, count)) + seconds * turns_per_second)
	return Vector2.from_angle(angle) * radius * scale
