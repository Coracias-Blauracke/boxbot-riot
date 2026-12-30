class_name EffectSecondLife
extends DynamicEffect

## GENERIC: a killing blow does not kill. Each copy works once - once a run, or
## once a wave.

@export_range(0.01, 1.0) var hp_share: float = 0.5
@export var every_wave: bool = false

func get_hooks() -> Array:
	return [Hooks.Hook.BEFORE_DEATH, Hooks.Hook.ON_WAVE_STARTED]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	if event is WaveEvent:
		if every_wave:
			inst.set_state(&"used", 0)
		return
	var used: int = int(inst.get_state(&"used", 0))
	if used >= inst.stacks:
		return
	inst.set_state(&"used", used + 1)
	event.cancelled = true
	var holder := host as EntityModel
	holder.set_hp(StatTypes.whole_share(holder.get_max_hp(), hp_share))

func describe(inst: EffectInstance) -> String:
	var times := "once" if inst.stacks == 1 else "%d times" % inst.stacks
	return "Survives a killing blow with %d%% HP, %s a %s" % [
		roundi(hp_share * 100.0), times, "wave" if every_wave else "run"
	]
