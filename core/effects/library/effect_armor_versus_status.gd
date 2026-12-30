class_name EffectArmorVersusStatus
extends DynamicEffect

## More armor against hits of whoever carries enough of a status.

@export var status_id: StringName = &"poison"
@export var from_stacks: int = 1
@export var armor: float = 5.0

func get_hooks() -> Array:
	return [Hooks.Hook.TAKE_DAMAGE]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var blow := event as DamageEvent
	if blow != null and blow.source != null and blow.source.statuses.get_stacks(status_id) >= from_stacks:
		blow.armor += armor * inst.stacks

func describe(inst: EffectInstance) -> String:
	var much := "%s" % status_id if from_stacks <= 1 else "%d or more %s" % [from_stacks, status_id]
	return "+%s Armor against enemies with %s" % [number_text(armor * inst.stacks), much]
