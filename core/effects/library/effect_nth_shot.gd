class_name EffectNthShot
extends DynamicEffect

## GENERIC: every Nth attack hits harder. Counted per attack rather than per
## pellet, because it runs where the shot is built and every pellet shares it.

@export var every: int = 5
@export var multiplier: float = 2.0

func get_hooks() -> Array:
	return [Hooks.Hook.CALCULATE_DAMAGE]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var shot := event as ShotSnapshot
	if shot == null or shot.weapon == null:
		return
	var seen: int = int(inst.get_state(&"seen", 0)) + 1
	inst.set_state(&"seen", seen % maxi(1, every))
	if seen >= every:
		shot.amount *= 1.0 + (multiplier - 1.0) * inst.stacks

func describe(inst: EffectInstance) -> String:
	return "One attack in %d deals x%s damage" % [
		every, number_text(1.0 + (multiplier - 1.0) * inst.stacks)
	]
