class_name BlastZone
extends RefCounted

## A blast that goes off again and again on one spot: a puddle, a cloud, a patch
## of fire. BlastData.linger_time says how long and linger_interval how often.
##
## The clock is here and the picture is ZoneMark, the BlastFuse split again: the
## damage lands through the one door every explosion uses, and pausing the tree
## pauses the puddle.
##
## Holds its source strongly for BlastFuse's reason, and drops it when it ends.

var blast: BlastData = null
var source: EntityModel = null
var centre: Vector2 = Vector2.ZERO
var radius: float = 0.0
var left: float = 0.0

var _weapon: WeaponModel = null
var _inherited: ShotSnapshot = null
var _power: float = 1.0
var _until_next: float = 0.0

func _init(
	from: EntityModel, what: BlastData, at: Vector2,
	weapon: WeaponModel = null, inherited: ShotSnapshot = null, power: float = 1.0
) -> void:
	source = from
	blast = what
	centre = at
	_weapon = weapon
	_inherited = inherited
	_power = power
	left = what.linger_time
	radius = what.radius_for(from, weapon)
	_until_next = what.linger_interval

func is_over() -> bool:
	return left <= 0.0

## Burns the clock down and hurts whoever stands in it each time it comes round.
func advance(delta: float) -> void:
	if is_over():
		return
	left -= delta
	_until_next -= delta
	while _until_next <= 0.0 and source != null:
		_until_next += maxf(0.05, blast.linger_interval)
		blast.resolve(source, centre, _weapon, _inherited, _power)
	if is_over():
		source = null
		_weapon = null
		_inherited = null
