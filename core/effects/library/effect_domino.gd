class_name EffectDomino
extends DynamicEffect

## Whoever a melee blow hits falls on the nearest enemy behind them, seen from the
## holder. An echo, so one tile knocks over one more and no row.

@export var share: float = 0.5
## How far behind, from middle to middle.
@export var radius: float = 160.0

func get_hooks() -> Array:
	return [Hooks.Hook.ON_DAMAGE_DEALT]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var first := event as DamageEvent
	var holder := host as EntityModel
	if first == null or holder == null or first.target == null or first.echoed or not first.is_blow():
		return
	var census := holder.get_census()
	if census == null:
		return
	var at := first.target.world_position
	var away := holder.world_position.direction_to(at)
	var in_front: Array[EntityModel] = [first.target]
	for entity in census.entities_within(at, radius):
		# Within 60 degrees of straight behind.
		if at.direction_to(entity.world_position).dot(away) < 0.5:
			in_front.append(entity)
	var behind := census.nearest_hostile(at, radius, holder, in_front)
	if behind == null:
		return
	var blow := DamageEvent.new()
	blow.source = holder
	blow.weapon = first.weapon
	blow.attack_id = first.attack_id
	blow.amount = first.sent * share * inst.stacks
	blow.damage_type = first.damage_type
	blow.is_crit = first.is_crit
	blow.echoed = true
	behind.apply_damage(blow)

func describe(inst: EffectInstance) -> String:
	return "Whoever a melee blow hits falls on the nearest enemy behind them for %d%% of the blow" % roundi(share * 100.0 * inst.stacks)
