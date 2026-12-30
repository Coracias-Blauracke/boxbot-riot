class_name EffectPassStatusOnKill
extends DynamicEffect

## Whoever you kill hands a share of their stacks of a status to the nearest enemy,
## rounded up. A kill by the status itself counts too.

@export var status: StatusEffect
@export var share: float = 0.5
@export var most: int = 5
@export var radius: float = 200.0

func get_hooks() -> Array:
	return [Hooks.Hook.ON_KILL]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var kill := event as DamageEvent
	var holder := host as EntityModel
	if kill == null or holder == null or kill.target == null or status == null:
		return
	var held := kill.target.statuses.get_stacks(status.status_id)
	var census := holder.get_census()
	if held <= 0 or census == null:
		return
	var next := census.nearest_hostile(kill.target.world_position, radius, holder, [kill.target])
	if next != null:
		next.apply_status(status, holder, mini(most, ceili(held * share * inst.stacks)))

func describe(inst: EffectInstance) -> String:
	return "An enemy you kill hands %d%% of its %s, up to %d, to the nearest within %d" % [
		roundi(share * 100.0 * inst.stacks), status.status_id if status != null else &"nothing", most, roundi(radius)
	]
