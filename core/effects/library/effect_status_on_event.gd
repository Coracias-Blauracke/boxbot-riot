class_name EffectStatusOnEvent
extends EffectOnEvent

## GENERIC: when something happens, put a status on the other party, or on
## every hostile within `radius` of the holder. Always lands: what limits it is
## the occasion. "Hits may cause bleeding" is EffectApplyStatusOnHit, whose
## chance the status stats feed.

@export_group("Reward")
@export var status: StatusEffect
@export var stacks: int = 1

## 0 reaches only the other party.
@export var radius: float = 0.0

func _reward(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	if status == null:
		return
	var targets: Array[EntityModel] = []
	if radius > 0.0:
		targets = _hostiles_near(host, radius)
	else:
		var other := _other_party(host, event)
		if other != null and other.is_alive and other != host:
			targets.append(other)
	for target in targets:
		target.apply_status(status, host, stacks * inst.stacks)

func describe(inst: EffectInstance) -> String:
	var name := status.status_id if status != null else &"nothing"
	var where := "enemies within %d" % roundi(radius) if radius > 0.0 else "the enemy"
	return "%sput %d %s on %s" % [_when(inst), stacks * inst.stacks, name, where]
