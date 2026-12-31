@abstract
class_name DynamicEffect
extends Resource

## Base for every effect: character abilities, item effects, statuses, special
## weapon behaviour. ONE mechanism for all of them - which is what lets an
## effect written for a character work on an item and vice versa, unchanged.
##
## The resource is shared, read-only CONFIGURATION. Runtime state belongs
## exclusively in EffectInstance (`inst.state`), never in fields of this
## resource - Godot caches .tres globally and the state would leak between
## holders.

## Pipeline order; lower runs first. Order must not depend on the order in which
## items were acquired, so that results stay deterministic.
@export var priority: int = 0

## Who the effect applies to. Matters in co-op.
@export var scope: Hooks.Scope = Hooks.Scope.SELF

## Which hooks this effect responds to.
##
## Deliberately a method rather than an @export field: the set of hooks is a
## property of the effect's CODE, not of its configuration. A designer must not
## be able to wire a currency effect to ON_CRIT, because it would not work anyway.
## Generic effects that genuinely need a configurable trigger override this and
## return their own exported field.
@abstract func get_hooks() -> Array

## `host` is untyped on purpose - typing it creates a cyclic dependency
## DynamicEffect <-> EntityModel that the GDScript parser handles badly.
## In practice you always receive an EntityModel.
@abstract func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void

## Description for the UI - may take the stack count into account.
func describe(_inst: EffectInstance) -> String:
	return ""

# --- shared wording --------------------------------------------------------

## "+5% Attack Speed", "-2 Armor". The unit comes from StatTypes, because this
## layer cannot read the metadata the screens use; the validator checks that
## the two agree.
func stat_text(stat: StatTypes.Stat, modifier_type: StatTypes.Modifier, value: float) -> String:
	var name := tr("STAT_%s" % StatTypes.Stat.keys()[stat])
	if modifier_type == StatTypes.Modifier.MULT:
		return "x%s %s" % [number_text(value), name]
	var sign := "-" if value < 0.0 else "+"
	if modifier_type == StatTypes.Modifier.PERCENT or StatTypes.SHARES.has(stat):
		return "%s%s%% %s" % [sign, number_text(absf(value) * 100.0), name]
	return "%s%s %s" % [sign, number_text(absf(value)), name]

## At most two decimals and never a trailing zero.
func number_text(value: float) -> String:
	var text := "%.2f" % value
	return text.rstrip("0").trim_suffix(".")

## What a counter counts, as it reads after "for every 20".
func counter_text(counter: CounterTypes.Counter) -> String:
	const NAMES: Dictionary = {
		CounterTypes.Counter.BULLETS_FIRED: "shots fired",
		CounterTypes.Counter.MELEE_SWINGS: "swings",
		CounterTypes.Counter.ENEMIES_KILLED: "kills",
		CounterTypes.Counter.CRITS_LANDED: "critical hits",
		CounterTypes.Counter.DAMAGE_DEALT: "damage dealt",
		CounterTypes.Counter.DAMAGE_TAKEN: "damage taken this wave",
		CounterTypes.Counter.STEPS_TAKEN: "steps this wave",
		CounterTypes.Counter.STATUS_APPLIED: "statuses applied",
		CounterTypes.Counter.ITEMS_BOUGHT: "items bought",
		CounterTypes.Counter.REROLLS_USED: "rerolls",
		CounterTypes.Counter.WAVES_SURVIVED: "waves survived",
		CounterTypes.Counter.DODGES: "dodges this wave",
		CounterTypes.Counter.CURRENCY: "scrap held",
		CounterTypes.Counter.CURRENCY_EARNED: "scrap earned",
		CounterTypes.Counter.BURN_DAMAGE_DEALT: "burn damage dealt",
		CounterTypes.Counter.ENEMIES_POISONED: "enemies poisoned for the first time",
		CounterTypes.Counter.WEAPONS_BOUGHT: "weapons bought",
		CounterTypes.Counter.KILLS_THIS_WAVE: "kills this wave",
	}
	return NAMES.get(counter, "?")
