class_name EffectGuard
extends DynamicEffect

## GENERIC: takes something off the blows you receive - a number of them
## stopped outright each wave, one stopped every so many seconds, a flat amount
## off each, or a ceiling on any single one.

@export var blocks_per_wave: int = 0

## Seconds for one more block to be ready. 0 never recharges.
@export var recharge: float = 0.0
@export var flat_reduction: float = 0.0

## The most one blow may take, as a share of max HP. 0 is no ceiling.
@export_range(0.0, 1.0) var ceiling_share: float = 0.0

func get_hooks() -> Array:
	return [Hooks.Hook.TAKE_DAMAGE, Hooks.Hook.ON_WAVE_STARTED, Hooks.Hook.ON_TICK]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	if event is WaveEvent:
		inst.set_state(&"ready", blocks_per_wave * inst.stacks + (1 if recharge > 0.0 else 0))
		inst.set_state(&"waited", 0.0)
		return
	if event is TickEvent:
		_recharge(inst, event as TickEvent)
		return
	var blow := event as DamageEvent
	if blow == null or not blow.is_hit():
		return
	var ready: int = int(inst.get_state(&"ready", 0))
	if ready > 0:
		inst.set_state(&"ready", ready - 1)
		blow.cancelled = true
		return
	if flat_reduction > 0.0:
		# Never below one: a blow that lands for nothing reads as a bug.
		blow.amount = maxf(minf(blow.amount, 1.0), blow.amount - flat_reduction * inst.stacks)
	if ceiling_share > 0.0:
		blow.amount = minf(blow.amount, (host as EntityModel).get_max_hp() * ceiling_share)

func _recharge(inst: EffectInstance, tick: TickEvent) -> void:
	if recharge <= 0.0 or not tick.in_combat or int(inst.get_state(&"ready", 0)) > 0:
		return
	var waited: float = float(inst.get_state(&"waited", 0.0)) + tick.delta * inst.stacks
	if waited >= recharge:
		inst.set_state(&"ready", 1)
		waited = 0.0
	inst.set_state(&"waited", waited)

func describe(inst: EffectInstance) -> String:
	var parts: Array[String] = []
	if blocks_per_wave > 0:
		var blocks := blocks_per_wave * inst.stacks
		parts.append(
			"Blocks the first hit of a wave" if blocks == 1
			else "Blocks the first %d hits of a wave" % blocks
		)
	if recharge > 0.0:
		parts.append("Blocks one hit every %ss" % number_text(recharge / inst.stacks))
	if flat_reduction > 0.0:
		parts.append("Hits on you deal %s less" % number_text(flat_reduction * inst.stacks))
	if ceiling_share > 0.0:
		parts.append("No hit takes more than %d%% of your max HP" % roundi(ceiling_share * 100.0))
	return ", ".join(parts)
