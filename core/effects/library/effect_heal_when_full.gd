class_name EffectHealWhenFull
extends DynamicEffect

## GENERIC: a heal that finds nothing to mend still counts as one, so whatever
## answers a heal goes on answering at full health.

func get_hooks() -> Array:
	return [Hooks.Hook.CALCULATE_HEAL]

func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
	var heal := event as HealEvent
	if heal != null:
		heal.counts_when_full = true

func describe(_inst: EffectInstance) -> String:
	return "Healing at full health still counts as a heal"
