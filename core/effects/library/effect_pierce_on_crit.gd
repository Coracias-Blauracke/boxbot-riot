class_name EffectPierceOnCrit
extends DynamicEffect

## A critical shot goes through more enemies, whatever weapon lets it go: a
## projectile, a beam, or the one a blow throws. The blow itself has no piercing.

@export var amount: int = 1

func get_hooks() -> Array:
	return [Hooks.Hook.ON_CRIT]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var shot := event as ShotSnapshot
	if shot != null:
		shot.extra_pierce += amount * inst.stacks

func describe(inst: EffectInstance) -> String:
	var more := amount * inst.stacks
	return "A critical shot goes through %s more enem%s" % ["one" if more == 1 else str(more), "y" if more == 1 else "ies"]
