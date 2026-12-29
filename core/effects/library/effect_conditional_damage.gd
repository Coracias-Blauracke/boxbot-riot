class_name EffectConditionalDamage
extends DynamicEffect

## GENERIC: your blows change against some targets, or while you are in some
## state. Runs where both sides are known, before armor, which is what lets it
## ignore a share of armor as well.

enum Condition {
	ALWAYS,
	TARGET_UNHURT,
	TARGET_BELOW,    ## below `threshold` of its health
	TARGET_NEAR,     ## within `threshold` units
	TARGET_FAR,      ## beyond `threshold` units
	TARGET_ARMORED,
	TARGET_TOUGH,    ## at least `threshold` max HP
	SELF_BELOW,      ## the holder below `threshold` of their health
	SELF_UNHURT,
	CRITICAL,
	BOUNCED,         ## landed by a shot that has bounced
	NOT_BOUNCED,     ## anything else, a blow or a blast included
}

@export var condition: Condition = Condition.ALWAYS
@export var threshold: float = 0.0

@export_group("Reward")
@export var bonus: float = 0.0
@export var flat: float = 0.0
@export_range(0.0, 1.0) var armor_ignored: float = 0.0

func get_hooks() -> Array:
	return [Hooks.Hook.ON_OUTGOING_DAMAGE]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var damage := event as DamageEvent
	# A status tick is not a blow, or every such item would be a status item.
	if damage == null or damage.target == null or not damage.is_hit():
		return
	if not _holds(host as EntityModel, damage):
		return
	damage.amount = damage.amount * (1.0 + bonus * inst.stacks) + flat * inst.stacks
	if armor_ignored > 0.0 and damage.armor > 0.0:
		damage.armor *= pow(1.0 - armor_ignored, inst.stacks)

func _holds(host: EntityModel, damage: DamageEvent) -> bool:
	var target := damage.target
	match condition:
		Condition.TARGET_UNHURT:
			return target.current_hp >= target.get_max_hp() - 0.001
		Condition.TARGET_BELOW:
			return target.current_hp < target.get_max_hp() * threshold
		Condition.TARGET_NEAR:
			return host.world_position.distance_to(target.world_position) <= threshold
		Condition.TARGET_FAR:
			return host.world_position.distance_to(target.world_position) >= threshold
		Condition.TARGET_ARMORED:
			return damage.armor > 0.0
		Condition.TARGET_TOUGH:
			return target.get_max_hp() >= threshold
		Condition.SELF_BELOW:
			return host.current_hp < host.get_max_hp() * threshold
		Condition.SELF_UNHURT:
			return host.current_hp >= host.get_max_hp() - 0.001
		Condition.CRITICAL:
			return damage.is_crit
		Condition.BOUNCED:
			return damage.bounces > 0
		Condition.NOT_BOUNCED:
			return damage.bounces <= 0
		_:
			return true

func describe(inst: EffectInstance) -> String:
	var parts: Array[String] = []
	if not is_zero_approx(bonus):
		parts.append("%+d%% damage" % roundi(bonus * 100.0 * inst.stacks))
	if not is_zero_approx(flat):
		parts.append("%+d damage" % roundi(flat * inst.stacks))
	if armor_ignored > 0.0:
		parts.append("ignores %d%% of armor" % roundi((1.0 - pow(1.0 - armor_ignored, inst.stacks)) * 100.0))
	var text := ", ".join(parts)
	# "+20% damage TO enemies", but "ignores 35% of armor ON enemies".
	if is_zero_approx(bonus) and is_zero_approx(flat):
		return text.left(1).to_upper() + text.substr(1) + _condition_text().replace(" to ", " on ")
	return text + _condition_text()

func _condition_text() -> String:
	match condition:
		Condition.TARGET_UNHURT:
			return " to unhurt enemies"
		Condition.TARGET_BELOW:
			return " to enemies below %d%% HP" % roundi(threshold * 100.0)
		Condition.TARGET_NEAR:
			return " to enemies within %d" % roundi(threshold)
		Condition.TARGET_FAR:
			return " to enemies beyond %d" % roundi(threshold)
		Condition.TARGET_ARMORED:
			return " to armored enemies"
		Condition.TARGET_TOUGH:
			return " to enemies with %d+ max HP" % roundi(threshold)
		Condition.SELF_BELOW:
			return " while you are below %d%% HP" % roundi(threshold * 100.0)
		Condition.SELF_UNHURT:
			return " while you are at full HP"
		Condition.CRITICAL:
			return " on critical hits"
		Condition.BOUNCED:
			return " after a bounce"
		Condition.NOT_BOUNCED:
			return " before a bounce"
		_:
			return ""
