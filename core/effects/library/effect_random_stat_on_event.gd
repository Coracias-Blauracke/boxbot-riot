class_name EffectRandomStatOnEvent
extends EffectOnEvent

## GENERIC: when something happens, gain ONE of the listed modifiers at random,
## for the rest of the run.

@export_group("Reward")
@export var options: Array[StatModifier] = []

func _reward(host: EntityModel, inst: EffectInstance, _event: EventPayload) -> void:
	if options.is_empty():
		return
	for copy in inst.stacks:
		var gained := host.rng.pick(RunRandom.Stream.SHOP, options) as StatModifier
		host.stats.add_modifier(gained.stat, gained.modifier_type, gained.value, inst)

func describe(inst: EffectInstance) -> String:
	var names: Array[String] = []
	for option in options:
		if option != null:
			names.append(stat_text(option.stat, option.modifier_type, option.value))
	return "%sgain %d at random: %s" % [_when(inst), inst.stacks, ", ".join(names)]
