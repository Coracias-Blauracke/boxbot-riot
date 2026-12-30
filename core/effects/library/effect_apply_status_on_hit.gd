class_name EffectApplyStatusOnHit
extends DynamicEffect

## GENERIC: "your melee hits have a chance to cause bleeding".
##
## One class covers the whole family - bleed on melee, poison on ranged, burn on
## anything - because the status, the damage type it triggers on and the chance
## are all authored. The chance itself is the status' own CHANCE axis, so an item
## raising BLEED_CHANCE improves every source of bleed at once rather than only
## the weapon that happened to grant it.

@export var status: StatusEffect

## Only hits of this kind trigger it. Leaving damage_types empty means any hit.
@export var damage_types: Array[StatTypes.DamageType] = []

## Never applied to a status' own tick, or bleed would reapply itself forever.
@export var stacks: int = 1

## Chance BEFORE the status' own CHANCE axis is added. 0.0 means the item grants
## nothing on its own and every point comes from stats, which is what "+10%
## chance to cause bleeding" means. Leaving it at 1.0 would make the item apply
## the status on every single hit and turn the stat into a penalty.
@export var base_chance: float = 0.0

## Only on a target that carries this one already. Empty is any target.
@export var required_status: StringName = &""

## Only a critical hit does it.
@export var only_critical: bool = false

func get_hooks() -> Array:
	return [Hooks.Hook.ON_DAMAGE_DEALT]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var damage := event as DamageEvent
	if damage == null or damage.target == null:
		return
	if not damage.target.is_alive:
		return

	# A status ticking damage must not be able to reapply itself: bleed dealing
	# BLEED damage would then refresh its own timer every tick and never end.
	if damage.damage_type == StatTypes.DamageType.BLEED:
		return
	if damage.damage_type == StatTypes.DamageType.POISON:
		return
	if damage.damage_type == StatTypes.DamageType.BURN:
		return

	if not damage_types.is_empty() and not damage_types.has(damage.damage_type):
		return

	if only_critical and not damage.is_crit:
		return

	if not required_status.is_empty() and not damage.target.statuses.has(required_status):
		return

	var chosen := _choose(host as EntityModel)
	if chosen == null:
		return

	# The roll lives in StatusManager, off the status' CHANCE axis, so this only
	# has to ask.
	damage.target.apply_status(
		chosen, host as EntityModel, _stacks(inst, chosen), -1.0, _chance(inst, chosen)
	)

## More copies are more stacks, and more chance for a status that has only one.
static func _piles_up(chosen: StatusEffect) -> bool:
	return chosen != null and chosen.max_stacks > 1

func _stacks(inst: EffectInstance, chosen: StatusEffect) -> int:
	return stacks * (inst.stacks if _piles_up(chosen) else 1)

func _chance(inst: EffectInstance, chosen: StatusEffect) -> float:
	return base_chance * (1.0 if _piles_up(chosen) else float(inst.stacks))

func _choose(_host: EntityModel) -> StatusEffect:
	return status

func _name() -> String:
	return status.status_id if status != null else &"nothing"

func describe(inst: EffectInstance) -> String:
	var who := "Critical hits" if only_critical else "Hits"
	if not required_status.is_empty():
		who += " on enemies with %s" % required_status
	var what := "%d %s" % [_stacks(inst, status), _name()]
	var chance := _chance(inst, status)
	# Only a stat raises it from nothing, so "a 0% chance" would read as broken.
	if is_zero_approx(chance):
		return "%s can cause %s" % [who, what]
	if chance >= 1.0:
		return "%s cause %s" % [who, what]
	return "%s have a %d%% base chance to cause %s" % [who, roundi(chance * 100.0), what]
