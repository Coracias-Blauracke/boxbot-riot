class_name EffectPierceAfterBounce
extends DynamicEffect

## Every bounce sharpens the shot: it goes through more enemies from there on. A
## bounce off the shooter gives none.

@export var amount: int = 1

func get_hooks() -> Array:
	return [Hooks.Hook.ON_IMPACT]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var impact := event as ImpactEvent
	if impact != null:
		impact.pierce_after_bounce += amount * inst.stacks

func describe(inst: EffectInstance) -> String:
	return "Every bounce gives the shot %d piercing" % (amount * inst.stacks)
