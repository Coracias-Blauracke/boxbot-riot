class_name EffectChain
extends DynamicEffect

## Every hit JUMPS on to more enemies, each time to the nearest one it has not
## touched. Lightning, mostly.
##
## What a jump lands is marked as an echo, so it carries the weapon's statuses
## and never starts a chain of its own.

@export var jumps: int = 2
## How far one jump reaches, from the creature it leaves.
@export var radius: float = 200.0
## Share of the first hit each jump deals, not compounding.
@export var share: float = 0.6
@export var tint: Color = Color(0.55, 0.85, 1.0)

func get_hooks() -> Array:
	return [Hooks.Hook.ON_DAMAGE_DEALT]

func execute(host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
	var first := event as DamageEvent
	var holder := host as EntityModel
	if first == null or holder == null or first.target == null or first.echoed or not first.is_hit():
		return
	var census := holder.get_census()
	if census == null:
		return
	var struck: Array[EntityModel] = [first.target]
	var path := PackedVector2Array([first.target.world_position])
	for jump in jumps:
		var next := _nearest(holder, census, path[path.size() - 1], struck)
		if next == null:
			break
		struck.append(next)
		path.append(next.world_position)
		var blow := DamageEvent.new()
		blow.source = holder
		blow.weapon = first.weapon
		blow.amount = first.sent * share
		blow.damage_type = first.damage_type
		blow.is_crit = first.is_crit
		blow.echoed = true
		next.apply_damage(blow)
	if path.size() > 1:
		holder.arc_struck.emit(path, tint)

func _nearest(holder: EntityModel, census: WorldCensus, from: Vector2, struck: Array[EntityModel]) -> EntityModel:
	var best: EntityModel = null
	var best_distance := INF
	for entity in census.entities_within(from, radius, holder):
		if not entity.is_alive or struck.has(entity) or not WorldTypes.are_hostile(holder.faction, entity.faction):
			continue
		var distance := entity.world_position.distance_squared_to(from)
		if distance < best_distance:
			best_distance = distance
			best = entity
	return best

func describe(_inst: EffectInstance) -> String:
	return "Hits jump to %d more enem%s for %d%% damage" % [
		jumps, "y" if jumps == 1 else "ies", roundi(share * 100.0)
	]
