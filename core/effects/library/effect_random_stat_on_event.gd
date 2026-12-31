class_name EffectRandomStatOnEvent
extends EffectOnEvent

## GENERIC: when something happens, gain one of the listed modifiers at random, or
## several, for the rest of the run.

@export_group("Reward")
@export var options: Array[StatModifier] = []
## How many are drawn, each from the whole list, so one may come twice.
@export var draws: int = 1

func _reward(host: EntityModel, inst: EffectInstance, _event: EventPayload) -> void:
	if options.is_empty():
		return
	for draw in draws * inst.stacks:
		var gained := host.rng.pick(RunRandom.Stream.SHOP, options) as StatModifier
		host.stats.add_modifier(gained.stat, gained.modifier_type, gained.value, inst)

func describe(inst: EffectInstance) -> String:
	var names: Array[String] = []
	for option in options:
		if option != null:
			names.append(stat_text(option.stat, option.modifier_type, option.value))
	return "%sgain %d at random: %s" % [_when(inst), draws * inst.stacks, ", ".join(names)]
