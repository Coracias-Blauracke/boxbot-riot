class_name EffectTierOdds
extends DynamicEffect

## GENERIC: the shop shows higher tiers more often. It multiplies weights the
## wave curve has already opened, so a tier that is not on yet stays off.

@export var from_tier: int = 3
@export var bonus: float = 0.25

func get_hooks() -> Array:
	return [Hooks.Hook.ROLL_SHOP_ITEMS]

func execute(_host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var roll := event as ShopRollEvent
	if roll == null:
		return
	for index in range(from_tier - 1, roll.tier_weights.size()):
		roll.tier_weights[index] *= maxf(0.0, 1.0 + bonus * inst.stacks)

func describe(inst: EffectInstance) -> String:
	if bonus * inst.stacks <= -1.0:
		return "Nothing of tier %d and above in the shop" % from_tier
	return "%+d%% odds of tier %d and above in the shop" % [roundi(bonus * 100.0 * inst.stacks), from_tier]
