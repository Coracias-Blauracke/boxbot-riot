class_name EffectHealOnEvent
extends EffectOnEvent

## GENERIC: when something happens, heal - by an amount, by a share of max HP,
## or both.

@export_group("Reward")
@export var amount: float = 1.0
@export_range(0.0, 1.0) var share_of_max: float = 0.0

func _reward(host: EntityModel, inst: EffectInstance, _event: EventPayload) -> void:
	host.heal((amount + host.get_max_hp() * share_of_max) * float(inst.stacks), host)

func describe(inst: EffectInstance) -> String:
	var parts: Array[String] = []
	if amount > 0.0:
		parts.append("%s HP" % number_text(amount * inst.stacks))
	if share_of_max > 0.0:
		parts.append("%s%% of max HP" % number_text(share_of_max * 100.0 * inst.stacks))
	return _when(inst) + "heal " + " and ".join(parts)
