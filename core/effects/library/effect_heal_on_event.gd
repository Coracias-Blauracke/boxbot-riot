class_name EffectHealOnEvent
extends EffectOnEvent

## GENERIC: when something happens, heal - by an amount, by a share of max HP,
## or both.

@export_group("Reward")
@export var amount: float = 1.0
@export_range(0.0, 1.0) var share_of_max: float = 0.0
## Stacks already increase the amount. Share the trigger budget across copies.
@export var successful_heals_per_wave := 0

func _own_hooks() -> Array:
	return [Hooks.Hook.ON_WAVE_STARTED] if successful_heals_per_wave > 0 else []

func _keep_books(_host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	if successful_heals_per_wave > 0 and event is WaveEvent and not event.ended:
		inst.set_state(&"successful_heals", 0)
		inst.set_state(&"seen", 0)

func _reward(host: EntityModel, inst: EffectInstance, _event: EventPayload) -> void:
	var used := int(inst.get_state(&"successful_heals", 0))
	if successful_heals_per_wave > 0 and used >= successful_heals_per_wave:
		return
	var applied := host.heal((amount + host.get_max_hp() * share_of_max) * float(inst.stacks), host)
	if successful_heals_per_wave > 0 and applied > 0.0:
		inst.set_state(&"successful_heals", used + 1)

func describe(inst: EffectInstance) -> String:
	var parts: Array[String] = []
	if amount > 0.0:
		parts.append("%s HP" % number_text(amount * inst.stacks))
	if share_of_max > 0.0:
		parts.append("%s%% of max HP" % number_text(share_of_max * 100.0 * inst.stacks))
	var description := _when(inst) + "heal " + " and ".join(parts)
	if successful_heals_per_wave > 0:
		description += " (up to %d heals per wave)" % successful_heals_per_wave
	return description
