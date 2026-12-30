class_name EffectRandomStatusOnHit
extends EffectApplyStatusOnHit

## GENERIC: a hit tries to cause ONE of several statuses, each as likely. The
## one is drawn before the chance is rolled, so the chance is that of a hit
## causing anything at all.

@export var statuses: Array[StatusEffect] = []

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	if not statuses.is_empty():
		super(host, inst, event)

func _choose(host: EntityModel) -> StatusEffect:
	return statuses[host.rng.randi_in(RunRandom.Stream.COMBAT, 0, statuses.size() - 1)]

func _name() -> String:
	var names := PackedStringArray()
	for each in statuses:
		names.append(each.status_id)
	return " or ".join([", ".join(names.slice(0, -1)), names[-1]]) if names.size() > 1 else "".join(names)
