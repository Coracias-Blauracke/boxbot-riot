class_name EffectDamageOnEvent
extends EffectOnEvent

## GENERIC: when something happens, deal damage that no weapon dealt - back at
## the other party (thorns), or to the nearest few hostiles (an arc).

@export_group("Reward")
@export var damage: float = 3.0

## Adds a share of one of the holder's stats, so a reward can grow with a build.
@export var scaling: StatScaling
@export var damage_type: StatTypes.DamageType = StatTypes.DamageType.ELEMENTAL

## 0 hits only the other party; otherwise this many of the nearest hostiles.
@export var targets: int = 0
@export var radius: float = 400.0

func _reward(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	var struck: Array[EntityModel] = []
	if targets > 0:
		struck = _hostiles_near(host, radius).slice(0, targets)
	else:
		var other := _other_party(host, event)
		if other != null and other.is_alive and other != host:
			struck.append(other)
	var amount := damage
	if scaling != null:
		amount += host.stats.get_stat(scaling.stat) * scaling.coefficient
	for target in struck:
		var blow := DamageEvent.new()
		blow.source = host
		blow.amount = amount * float(inst.stacks)
		blow.damage_type = damage_type
		target.apply_damage(blow)

func describe(inst: EffectInstance) -> String:
	var text := "%sdeal %s damage" % [_when(inst), number_text(damage * inst.stacks)]
	if scaling != null:
		text += " + %s%% %s" % [
			number_text(scaling.coefficient * 100.0 * inst.stacks),
			tr("STAT_%s" % StatTypes.Stat.keys()[scaling.stat])
		]
	if targets > 0:
		return text + " to the %d nearest enemies" % targets
	return text + " to the enemy"
