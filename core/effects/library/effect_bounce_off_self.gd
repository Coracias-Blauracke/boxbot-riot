class_name EffectBounceOffSelf
extends DynamicEffect

## GENERIC: the holder's own bouncing shots may pick the HOLDER as the next target
## and bounce off them. It costs no bounce, hurts nobody and lets the shot hit
## everybody again, so against a lone boss a shot goes boss, holder, boss. In a
## crowd the holder is one name among many and hardly ever comes up.

func get_hooks() -> Array:
	return [Hooks.Hook.ON_IMPACT]

func execute(_host: Variant, _inst: EffectInstance, event: EventPayload) -> void:
	var impact := event as ImpactEvent
	if impact != null:
		impact.may_return_to_shooter = true

func describe(_inst: EffectInstance) -> String:
	return "Your bouncing shots can also bounce off you, at no cost in bounces"
