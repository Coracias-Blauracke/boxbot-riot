class_name EffectFocusDamage
extends DynamicEffect

## GENERIC: every blow in a row on the SAME target lands harder than the last,
## and hitting anybody else starts over.

@export var bonus: float = 0.2
@export var max_steps: int = 5

func get_hooks() -> Array:
	return [Hooks.Hook.ON_OUTGOING_DAMAGE]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var damage := event as DamageEvent
	if damage == null or damage.target == null or not damage.is_hit():
		return
	# The id and not the target: an effect never keeps hold of an entity.
	var target := damage.target.get_instance_id()
	var steps := 0
	if int(inst.get_state(&"target", 0)) == target:
		steps = mini(int(inst.get_state(&"steps", 0)) + 1, max_steps)
	inst.set_state(&"target", target)
	inst.set_state(&"steps", steps)
	damage.amount *= 1.0 + bonus * steps * inst.stacks

func describe(inst: EffectInstance) -> String:
	return "%+d%% damage for each hit in a row on the same enemy, up to %+d%%" % [
		roundi(bonus * 100.0 * inst.stacks), roundi(bonus * 100.0 * max_steps * inst.stacks)
	]
