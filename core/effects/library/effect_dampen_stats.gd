class_name EffectDampenStats
extends DynamicEffect

## GENERIC: what the holder collects of some stats counts for less, so that 10
## Ranged Damage is worth 7, or for more, so that it is worth 13, or for nothing.
## Not a percent modifier: a holder's percent also scales the weapon in hand, and
## this is about what they pick up. What the chassis itself brings is BASE and
## stays: somebody with one weapon slot keeps that one.

@export var stats: Array[StatTypes.Stat] = []
@export_range(0.0, 1.0) var share_lost: float = 0.3
## Instead of share_lost, when above zero.
@export var share_gained: float = 0.0

func get_hooks() -> Array:
	# After a purchase too, or a slot would be there until the next frame.
	return [Hooks.Hook.ON_TICK, Hooks.Hook.ON_ITEM_BOUGHT]

func execute(host: Variant, inst: EffectInstance, _event: EventPayload) -> void:
	var holder := host as EntityModel
	var taken: Dictionary = inst.get_state(&"taken", {})
	var wanted := {}
	for stat in stats:
		var pool := holder.stats.get_pool_breakdown(stat)
		# Without what it took last time, or it would take a little more every tick.
		var collected: float = pool[StatTypes.Modifier.FLAT] - float(taken.get(stat, 0.0))
		wanted[stat] = maxf(0.0, collected) * _change(inst)
	if wanted == taken:
		return
	holder.stats.remove_all_from_source(inst)
	for stat: StatTypes.Stat in wanted:
		holder.stats.add_modifier(stat, StatTypes.Modifier.FLAT, wanted[stat], inst)
	inst.set_state(&"taken", wanted)

## What is added to every point collected, below zero when points are lost.
func _change(inst: EffectInstance) -> float:
	return share_gained * inst.stacks if share_gained > 0.0 else -minf(1.0, share_lost * inst.stacks)

func describe(inst: EffectInstance) -> String:
	var lines: Array[String] = []
	for stat in stats:
		lines.append(tr("STAT_" + String(StatTypes.Stat.keys()[stat])))
	var last: String = lines.pop_back() if lines.size() > 1 else ""
	var much := "%d%% %s" % [roundi(absf(_change(inst)) * 100.0), "more" if share_gained > 0.0 else "less"]
	return "%s you collect count%s %s" % [
		", ".join(lines) + (" and " + last if not last.is_empty() else ""), "s" if last.is_empty() and not lines[0].ends_with("s") else "",
		"for nothing" if _change(inst) <= -1.0 else much]
