class_name EffectStatPerWorldCount
extends DynamicEffect

## GENERIC: "gain X to a stat for every enemy that currently has <status>".
##
## The count is LIVE - it rises as things catch fire and falls as they die or
## the fire goes out - so unlike EffectStatPerCounter this cannot key off a
## monotonic tally. It recomputes on ON_TICK.
##
## Recomputing every frame is affordable only because WorldCensus caches per
## generation: ten items asking the same question in one frame pay for one walk.
## Without that this would be O(items x entities) every frame.

## Empty counts every living entity instead of filtering by status.
@export var status_id: StringName = &""

## When set, counts entities carrying at least this many statuses of any kind,
## and status_id is ignored.
@export var minimum_status_count: int = 0

@export_group("Reward")
@export var stat: StatTypes.Stat = StatTypes.Stat.ATTACK_SPEED
@export var modifier_type: StatTypes.Modifier = StatTypes.Modifier.PERCENT
@export var value_per_target: float = 0.01
## How many of them count. 0 is all.
@export var most_targets: int = 0

func get_hooks() -> Array:
	return [Hooks.Hook.ON_TICK]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var tick := event as TickEvent
	if tick == null or tick.census == null:
		return

	var count := 0
	if minimum_status_count > 0:
		count = tick.census.count_with_at_least(minimum_status_count)
	elif status_id.is_empty():
		count = tick.census.count_alive()
	else:
		count = tick.census.count_with_status(status_id)

	if most_targets > 0:
		count = mini(count, most_targets)

	# Idempotent, exactly like EffectStatPerCounter: the whole contribution is
	# replaced, so a missed frame or a count that goes DOWN both self-correct.
	var value := value_per_target * float(count) * float(inst.stacks)
	if is_equal_approx(value, inst.get_state(&"applied", 0.0)):
		return
	host.stats.replace_from_source(stat, modifier_type, value, inst)
	inst.set_state(&"applied", value)

func describe(inst: EffectInstance) -> String:
	var subject := "living creature"
	if minimum_status_count > 0:
		subject = "enemy with %d+ statuses" % minimum_status_count
	elif not status_id.is_empty():
		subject = "enemy with %s" % status_id
	var text := "%s for every %s" % [
		stat_text(stat, modifier_type, value_per_target * inst.stacks), subject
	]
	if most_targets > 0:
		text += ", up to %s" % stat_text(stat, modifier_type, value_per_target * most_targets * inst.stacks)
	return text
