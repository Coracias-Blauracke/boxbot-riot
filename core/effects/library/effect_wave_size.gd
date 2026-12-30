class_name EffectWaveSize
extends DynamicEffect

## GENERIC: waves are bigger or smaller. More enemies is more danger and more
## scrap, so either sign is a trade.

@export var bonus: float = 0.1

func get_hooks() -> Array:
	return [Hooks.Hook.CALCULATE_WAVE]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var wave := event as WaveEvent
	if wave != null:
		wave.size_multiplier = maxf(0.2, wave.size_multiplier + bonus * inst.stacks)

func describe(inst: EffectInstance) -> String:
	return "%+d%% enemies" % roundi(bonus * 100.0 * inst.stacks)
