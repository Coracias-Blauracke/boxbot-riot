class_name EffectOverkill
extends DynamicEffect

## Damage a kill did not need goes on to the nearest enemy, and what that one did
## not need to the next. It runs out by itself: every enemy takes its health off it.
##
## An echo, so it never starts another, and settled: the holder's bonuses are in
## the number already.

@export var radius: float = 250.0
@export var most: int = 3
@export var tint: Color = Color(0.94, 0.72, 0.33)

func get_hooks() -> Array:
	return [Hooks.Hook.ON_KILL]

func execute(host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
	var kill := event as DamageEvent
	var holder := host as EntityModel
	if kill == null or holder == null or kill.target == null or kill.echoed or not kill.is_hit():
		return
	var census := holder.get_census()
	if census == null:
		return
	var left := kill.excess
	var passed: Array[EntityModel] = [kill.target]
	var path := PackedVector2Array([kill.target.world_position])
	for jump in most:
		if left < 1.0:
			break
		var next := census.nearest_hostile(path[path.size() - 1], radius, holder, passed)
		if next == null:
			break
		passed.append(next)
		path.append(next.world_position)
		var blow := DamageEvent.new()
		blow.source = holder
		blow.weapon = kill.weapon
		blow.amount = left
		blow.damage_type = kill.damage_type
		blow.is_crit = kill.is_crit
		blow.echoed = true
		blow.settled = true
		next.apply_damage(blow)
		left = blow.excess
	if path.size() > 1:
		holder.arc_struck.emit(path, tint)

func describe(_inst: EffectInstance) -> String:
	return "Damage a kill did not need goes to the nearest enemy within %d, up to %d times" % [roundi(radius), most]
