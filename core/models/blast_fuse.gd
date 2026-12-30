class_name BlastFuse
extends RefCounted

## A blast that has been set off and has not gone off yet.
##
## Its clock lives HERE, on a plain object, rather than in a node: core/ decides
## when the explosion happens and the view only decides what the wait looks like.
## Whoever holds it calls advance() once a frame - the view's FuseWarning does,
## while it draws the warning - and the fuse resolves the blast through its source
## the moment it burns down, so the damage lands through the same door as any
## other explosion and blast_resolved still announces it.
##
## It holds its source STRONGLY, and that is safe in this direction only: the
## source never holds its fuses, so there is no cycle. It is also necessary -
## the usual source is a corpse whose node has already been freed, and the
## explosion still needs its stats and its signal. Everything is dropped the
## moment it goes off.

var blast: BlastData = null
var source: EntityModel = null
var centre: Vector2 = Vector2.ZERO

## AFTER AREA_SIZE, read when it was lit - how far it will reach.
var radius: float = 0.0
## Which way a stroked blast will lie, and at what AREA_SIZE - what a warning
## needs to draw the exact shape that is about to be hurt.
var aim: Vector2 = Vector2.RIGHT
var area_scale: float = 1.0
var duration: float = 0.0
var elapsed: float = 0.0
var gone_off: bool = false
## What goes off is the echo of another blast, see EffectBlastAgain.
var echoed: bool = false

var _weapon: WeaponModel = null
var _inherited: ShotSnapshot = null
var _power: float = 1.0

func _init(
	from: EntityModel,
	what: BlastData,
	at: Vector2,
	weapon: WeaponModel = null,
	inherited: ShotSnapshot = null,
	power: float = 1.0,
	facing: Vector2 = Vector2.RIGHT
) -> void:
	source = from
	blast = what
	centre = at
	_weapon = weapon
	_inherited = inherited
	_power = power
	duration = what.fuse_time if what != null else 0.0
	radius = what.radius_for(from, weapon) if what != null else 0.0
	area_scale = what.area_scale(from, weapon) if what != null else 1.0
	aim = facing

## 0 when lit, 1 when it goes off.
func progress() -> float:
	return 1.0 if duration <= 0.0 else clampf(elapsed / duration, 0.0, 1.0)

## Burns `delta` seconds of fuse. Returns the explosion on the call that sets it
## off and null on every other, so it can never go off twice.
func advance(delta: float) -> BlastEvent:
	if gone_off:
		return null
	elapsed += delta
	if elapsed < duration:
		return null
	gone_off = true
	var event: BlastEvent = null
	if source != null:
		event = source.detonate_now(blast, centre, _weapon, _inherited, _power, aim, echoed)
	source = null
	_weapon = null
	_inherited = null
	return event
