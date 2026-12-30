class_name EffectTurnBack
extends DynamicEffect

## The holder's shots turn back ONCE at the end of their range, with the piercing
## they have left, and may hit everybody again. They end where they were fired.
## Which shots can: ProjectileData.can_turn_back().

func get_hooks() -> Array:
	return [Hooks.Hook.ON_RANGE_END]

func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
	var impact := event as ImpactEvent
	if impact != null:
		impact.turn_back = true

func describe(_inst: EffectInstance) -> String:
	return "At the end of its range a projectile turns back once and can hit everybody again"
