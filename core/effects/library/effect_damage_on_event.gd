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

const ARC_TINT := Color(0.55, 0.85, 1.0)

func _reward(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	var struck: Array[EntityModel] = []
	# What picks its own targets is lightning, and ARC_TARGETS counts for it.
	var is_arc := targets > 0 and damage_type == StatTypes.DamageType.ELEMENTAL
	if targets > 0:
		var most := targets + (roundi(host.stats.get_stat(StatTypes.Stat.ARC_TARGETS)) if is_arc else 0)
		struck = _hostiles_near(host, radius).slice(0, most)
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
		blow.is_arc = is_arc
		target.apply_damage(blow)
		if is_arc:
			host.arc_struck.emit(PackedVector2Array([host.world_position, target.world_position]), ARC_TINT)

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
