class_name EffectFreePierceOnKill
extends DynamicEffect

## An enemy the holder's projectile kills costs it no piercing. Only for one that
## still has some: a spent shot stops on whoever it kills. Beams have no impact
## and are left out.

func get_hooks() -> Array:
	return [Hooks.Hook.ON_IMPACT]

func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
	var impact := event as ImpactEvent
	if impact == null or impact.target == null or impact.target.is_alive or impact.pierce_left <= 0:
		return
	impact.pierce_left += 1

func describe(_inst: EffectInstance) -> String:
	return "An enemy your projectile kills does not use up its piercing"
