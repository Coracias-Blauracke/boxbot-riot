class_name EffectStatPerCounter
extends DynamicEffect

## GENERIC effect: "for every N <somethings>, gain +X to <stat>".
## One class covers a whole family of items - "every 1000 bullets fired grants
## +1% ranged damage", "every 50 kills grants +2 armor", "every 10 dodges grants
## +5% movement speed".
##
## This is the rare case where the trigger IS configuration, so `get_hooks()`
## returns an exported field instead of a fixed list.

@export var counter: CounterTypes.Counter = CounterTypes.Counter.BULLETS_FIRED
@export var step: int = 1000

@export_group("Reward")
@export var stat: StatTypes.Stat = StatTypes.Stat.RANGED_DAMAGE
@export var modifier_type: StatTypes.Modifier = StatTypes.Modifier.PERCENT
@export var value_per_step: float = 0.01

@export_group("Trigger")
@export var trigger_hooks: Array[Hooks.Hook] = []

func get_hooks() -> Array:
	if trigger_hooks.is_empty():
		return [Hooks.Hook.ON_WEAPON_FIRED]
	return trigger_hooks

func execute(host: Variant, inst: EffectInstance, _event: EventPayload) -> void:
	var total: int = host.counters.get_value(counter)
	# Whole steps only: "for every 500 earned" pays at 500, not at 499.9.
	@warning_ignore("integer_division")
	var reached: int = int(total / step) if step > 0 else 0

	# The total, not the step count, is what is remembered: buying a second copy
	# changes what the same count is worth.
	var value := value_per_step * reached * inst.stacks
	if is_equal_approx(value, inst.get_state(&"applied", 0.0)):
		return

	# Idempotent: the whole contribution is replaced, so nothing accumulates and
	# a counter that starts again takes its bonus with it.
	host.stats.replace_from_source(stat, modifier_type, value, inst)
	inst.set_state(&"applied", value)

func describe(inst: EffectInstance) -> String:
	return "%s for every %d %s" % [
		stat_text(stat, modifier_type, value_per_step * inst.stacks), step, counter_text(counter)
	]
