class_name EffectReloadOnEvent
extends EffectOnEvent

## The weapon that did it is ready again at once. For a weapon's own effects.

func _reward(_host: EntityModel, _inst: EffectInstance, event: EventPayload) -> void:
	var weapon := weapon_behind(event)
	if weapon != null:
		weapon.cooldown = 0.0

func describe(inst: EffectInstance) -> String:
	return _when(inst) + "attacks again at once"
