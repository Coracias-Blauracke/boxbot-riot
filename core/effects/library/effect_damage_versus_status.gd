class_name EffectDamageVersusStatus
extends DynamicEffect

## GENERIC: "+10% damage to burning enemies", "+10% damage to anything carrying
## two or more statuses".
##
## Hooks ON_OUTGOING_DAMAGE rather than CALCULATE_DAMAGE, because it has to see
## WHO is being hit and CALCULATE_DAMAGE fires once per shot before any target
## exists. That distinction is what lets one shotgun blast roll crit once and
## still check each pellet's victim separately here.

## Empty means "match on the count instead", using minimum_status_count.
@export var status_id: StringName = &""

## Matches a target carrying at least this many statuses of any kind. Ignored
## when status_id is set.
@export var minimum_status_count: int = 0

@export_group("Reward")
## Fraction added to the damage. 0.1 is +10%.
@export var bonus: float = 0.1
## Points for every stack of `status_id`, and the most that adds up to.
@export var flat_per_stack: float = 0.0
@export var most_flat: float = 0.0

func get_hooks() -> Array:
	return [Hooks.Hook.ON_OUTGOING_DAMAGE]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var damage := event as DamageEvent
	# A status tick is not a blow, or a bonus against the burning would feed the fire.
	if damage == null or damage.target == null or not damage.is_hit():
		return

	var matches := (
		damage.target.statuses.get_all().size() >= minimum_status_count
		if status_id.is_empty()
		else damage.target.statuses.has(status_id)
	)
	if not matches:
		return

	damage.amount *= 1.0 + bonus * float(inst.stacks)
	damage.amount += minf(most_flat, flat_per_stack * damage.target.statuses.get_stacks(status_id)) * inst.stacks

func describe(inst: EffectInstance) -> String:
	if not is_zero_approx(flat_per_stack):
		return "%+d damage for every %s on the target, up to %+d" % [
			roundi(flat_per_stack * inst.stacks), status_id, roundi(most_flat * inst.stacks)
		]
	var subject := (
		"enemies with %d+ statuses" % minimum_status_count
		if status_id.is_empty()
		else "enemies with %s" % status_id
	)
	return "%+d%% damage to %s" % [roundi(bonus * 100.0 * inst.stacks), subject]
