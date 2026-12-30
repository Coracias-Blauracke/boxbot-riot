class_name EffectStatPerValue
extends DynamicEffect

## GENERIC: "gain X for every N of <something true right now>". The live twin
## of EffectStatPerCounter: what it reads goes down as well as up, so it is
## recomputed on every tick and the whole contribution replaced.
##
## A CONDITION is the same thing with max_steps 1: "while you have stood still
## for a second" is one step of STILL_SECONDS.

enum Source {
	ENEMIES_ALIVE,
	ENEMIES_NEAR,        ## within `radius`
	MISSING_HP_PERCENT,  ## 0 to 100
	SCRAP_HELD,
	STAT,                ## `read_stat`, never one this effect feeds
	WEAPONS_CARRIED,
	DIFFERENT_WEAPONS,
	FREE_WEAPON_SLOTS,
	WEAPONS_OF_CLASS,    ## carrying `weapon_tag`
	ITEMS_HELD,
	WAVE_SECONDS,
	STILL_SECONDS,
	MOVING_SECONDS,
	UNHURT_SECONDS,
	COUNTER,             ## `counter`, for one that starts again every wave
}

@export var source: Source = Source.ENEMIES_ALIVE
@export var step: float = 1.0

## 0 is no limit. A STAT source must have one: two effects feeding each other's
## stat would otherwise climb without end.
@export var max_steps: int = 0
@export var radius: float = 300.0
@export var read_stat: StatTypes.Stat = StatTypes.Stat.ARMOR
@export var weapon_tag: StringName = &""
@export var counter: CounterTypes.Counter = CounterTypes.Counter.STEPS_TAKEN

@export_group("Reward")
@export var stat: StatTypes.Stat = StatTypes.Stat.ATTACK_SPEED
@export var modifier_type: StatTypes.Modifier = StatTypes.Modifier.PERCENT
@export var value_per_step: float = 0.01

## Below this much movement in a second the holder is standing still.
const STILL_SPEED := 20.0

func get_hooks() -> Array:
	return [Hooks.Hook.ON_TICK, Hooks.Hook.ON_WAVE_STARTED]

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var holder := host as EntityModel
	if holder == null:
		return
	if event is WaveEvent:
		inst.set_state(&"clock", 0.0)
		inst.set_state(&"at", holder.world_position)
		inst.set_state(&"hp", holder.current_hp)
		return
	var tick := event as TickEvent
	if tick == null:
		return
	_advance_clock(holder, inst, tick)

	var steps := floori(_read(holder, inst, tick) / step + 0.0001) if step > 0.0 else 0
	steps = maxi(0, steps)
	if max_steps > 0:
		steps = mini(steps, max_steps)
	var value := value_per_step * float(steps * inst.stacks)
	if is_equal_approx(value, inst.get_state(&"applied", 0.0)):
		return
	inst.set_state(&"applied", value)
	holder.stats.replace_from_source(stat, modifier_type, value, inst)

## The four sources that are a length of time share one clock, reset by
## whatever breaks the streak.
func _advance_clock(holder: EntityModel, inst: EffectInstance, tick: TickEvent) -> void:
	if not tick.in_combat:
		inst.set_state(&"clock", 0.0)
		return
	var broken := false
	match source:
		Source.STILL_SECONDS, Source.MOVING_SECONDS:
			var before: Vector2 = inst.get_state(&"at", holder.world_position)
			var moved := before.distance_to(holder.world_position) > STILL_SPEED * tick.delta
			inst.set_state(&"at", holder.world_position)
			broken = moved == (source == Source.STILL_SECONDS)
		Source.UNHURT_SECONDS:
			broken = holder.current_hp < float(inst.get_state(&"hp", holder.current_hp)) - 0.001
			inst.set_state(&"hp", holder.current_hp)
		Source.WAVE_SECONDS:
			pass
		_:
			return
	inst.set_state(&"clock", 0.0 if broken else float(inst.get_state(&"clock", 0.0)) + tick.delta)

func _read(holder: EntityModel, inst: EffectInstance, tick: TickEvent) -> float:
	match source:
		Source.ENEMIES_ALIVE:
			return float(tick.census.count_hostile(holder)) if tick.census != null else 0.0
		Source.ENEMIES_NEAR:
			if tick.census == null:
				return 0.0
			return float(tick.census.count_hostile(holder, radius))
		Source.MISSING_HP_PERCENT:
			return 100.0 * (1.0 - holder.current_hp / maxf(1.0, holder.get_max_hp()))
		Source.SCRAP_HELD:
			return float(holder.get_currency())
		Source.STAT:
			return holder.stats.get_stat(read_stat)
		Source.WEAPONS_CARRIED:
			return float(holder.weapons.size())
		Source.DIFFERENT_WEAPONS:
			# Families: two tiers of one weapon are no two weapons.
			var seen: Array[WeaponData] = []
			for weapon in holder.weapons:
				if not seen.any(weapon.shares_family_with):
					seen.append(weapon)
			return float(seen.size())
		Source.FREE_WEAPON_SLOTS:
			return float(maxi(0, holder.weapon_slots() - holder.weapons.size()))
		Source.WEAPONS_OF_CLASS:
			return float(holder.weapon_tag_count(weapon_tag))
		Source.ITEMS_HELD:
			return float(holder.items.count())
		Source.COUNTER:
			return float(holder.counters.get_value(counter))
		_:
			return float(inst.get_state(&"clock", 0.0))

func describe(inst: EffectInstance) -> String:
	var reward := stat_text(stat, modifier_type, value_per_step * inst.stacks)
	if max_steps == 1:
		return "%s %s" % [reward, _condition_text()]
	var text := "%s for every %s" % [reward, _subject_text()]
	if max_steps > 0:
		text += ", up to %s" % stat_text(stat, modifier_type, value_per_step * max_steps * inst.stacks)
	return text

func _condition_text() -> String:
	var amount := number_text(step)
	match source:
		Source.STILL_SECONDS:
			return "after standing still for %ss" % amount
		Source.MOVING_SECONDS:
			return "after moving for %ss" % amount
		Source.UNHURT_SECONDS:
			return "after %ss without being hurt" % amount
		Source.MISSING_HP_PERCENT:
			return "while below %s%% HP" % number_text(100.0 - step)
		_:
			return "with at least %s" % _subject_text()

func _subject_text() -> String:
	var amount := number_text(step)
	var lead := "" if is_equal_approx(step, 1.0) else amount + " "
	match source:
		Source.ENEMIES_ALIVE:
			return lead + ("living enemy" if lead.is_empty() else "living enemies")
		Source.ENEMIES_NEAR:
			return "%s within %d" % [lead + ("enemy" if lead.is_empty() else "enemies"), roundi(radius)]
		Source.MISSING_HP_PERCENT:
			return amount + "% of HP missing"
		Source.SCRAP_HELD:
			return lead + "scrap held"
		Source.STAT:
			var shown := step * 100.0 if StatTypes.SHARES.has(read_stat) else step
			return "%s%s %s" % [
				number_text(shown), "%" if StatTypes.SHARES.has(read_stat) else "",
				tr("STAT_%s" % StatTypes.Stat.keys()[read_stat])
			]
		Source.WEAPONS_CARRIED:
			return lead + ("weapon" if lead.is_empty() else "weapons")
		Source.DIFFERENT_WEAPONS:
			return lead + ("different weapon" if lead.is_empty() else "different weapons")
		Source.FREE_WEAPON_SLOTS:
			return lead + ("empty weapon slot" if lead.is_empty() else "empty weapon slots")
		Source.WEAPONS_OF_CLASS:
			return "%s%s weapon%s" % [
				lead, tr("CLASS_%s" % String(weapon_tag).to_upper()), "" if lead.is_empty() else "s"
			]
		Source.ITEMS_HELD:
			return lead + ("item" if lead.is_empty() else "items")
		Source.WAVE_SECONDS:
			return amount + "s of the wave"
		Source.STILL_SECONDS:
			return amount + "s standing still"
		Source.MOVING_SECONDS:
			return amount + "s on the move"
		Source.UNHURT_SECONDS:
			return amount + "s without being hurt"
		_:
			return "%s %s" % [amount, counter_text(counter)]
