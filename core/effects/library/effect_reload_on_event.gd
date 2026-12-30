class_name EffectReloadOnEvent
extends EffectOnEvent

## The weapon that did it is ready again sooner, or at once.

## How much of the pause before the next attack is gone. Once an attack, however
## often the occasion comes in it.
@export_range(0.0, 1.0) var share: float = 1.0
## Only what a blow struck by hand did.
@export var melee_only: bool = false

func _reward(_host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	var weapon := weapon_behind(event)
	if weapon == null:
		return
	var blow := event as DamageEvent
	if melee_only and (blow == null or not blow.is_blow()):
		return
	if blow != null and share < 1.0:
		var served: Dictionary = inst.get_state(&"served", {})
		if served.get(weapon.get_instance_id(), 0) == blow.attack_id:
			return
		served[weapon.get_instance_id()] = blow.attack_id
		inst.set_state(&"served", served)
	weapon.cooldown *= 1.0 - minf(1.0, share * inst.stacks)

func describe(inst: EffectInstance) -> String:
	if share >= 1.0:
		return _when(inst) + "attacks again at once"
	return "%sthe pause before the next one is %d%% shorter" % [
		"A melee blow that kills: " if melee_only and occasion == Occasion.KILL else _when(inst),
		roundi(minf(1.0, share * inst.stacks) * 100.0)]
