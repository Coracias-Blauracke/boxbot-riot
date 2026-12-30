class_name EffectBlastOnEvent
extends EffectOnEvent

## GENERIC: when something happens, something explodes - around the holder or
## where the other party stands. EffectBlast remains the one for deaths and
## for a projectile's own impact.

@export_group("Reward")
@export var blast: BlastData
@export var on_the_other: bool = false

func _reward(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	if blast == null:
		return
	var at := host.world_position
	if on_the_other:
		var other := _other_party(host, event)
		if other == null:
			return
		at = other.world_position
	# On a WEAPON the explosion is that weapon's: it reads the weapon's damage.
	var weapon := weapon_behind(event) if inst.source is WeaponData else null
	host.detonate(blast, at, weapon, null, float(inst.stacks))

func describe(inst: EffectInstance) -> String:
	if blast == null:
		return ""
	return "%sexplode %s for %s" % [
		_when(inst), "on the target" if on_the_other else "around you",
		blast.describe(inst.stacks, inst.source if inst.source is WeaponData else null)
	]
