class_name EffectBuffOnEvent
extends EffectOnEvent

## GENERIC: when something happens, gain a stat - for some seconds, for the
## rest of the wave, or for the rest of the run.

enum Lasts {
	SECONDS,
	WAVE,
	RUN,
}

@export_group("Reward")
@export var stat: StatTypes.Stat = StatTypes.Stat.ATTACK_SPEED
@export var modifier_type: StatTypes.Modifier = StatTypes.Modifier.PERCENT
@export var value: float = 0.1
## The bonus goes to the WEAPON whose effect this is rather than to its holder:
## one gun warming up, not every gun they carry.
@export var weapon_only: bool = false
@export var lasts: Lasts = Lasts.SECONDS

## Only for SECONDS. A fresh occasion starts it over for the whole pile.
@export var duration: float = 3.0

## How many occasions pile up. 0 is no limit, which only RUN should want.
@export var max_stacks: int = 1

func _own_hooks() -> Array:
	match lasts:
		Lasts.SECONDS:
			return [Hooks.Hook.ON_TICK]
		Lasts.WAVE:
			return [Hooks.Hook.ON_WAVE_ENDED]
		_:
			return []

func _keep_books(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	if int(inst.get_state(&"piled", 0)) <= 0:
		return
	if lasts == Lasts.WAVE:
		var wave := event as WaveEvent
		if wave != null and wave.ended:
			_pile(host, inst, 0)
	elif lasts == Lasts.SECONDS and event is TickEvent:
		var left: float = float(inst.get_state(&"left", 0.0)) - (event as TickEvent).delta
		inst.set_state(&"left", left)
		if left <= 0.0:
			_pile(_buffed(host, inst), inst, 0)

func _reward(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void:
	inst.set_state(&"left", duration)
	# What is kept for the run was earned by the copies held AT THE TIME, so a
	# second copy bought late does not double everything the first one grew.
	var gained := inst.stacks if lasts == Lasts.RUN else 1
	var piled: int = int(inst.get_state(&"piled", 0)) + gained
	if max_stacks > 0:
		piled = mini(piled, max_stacks * (inst.stacks if lasts == Lasts.RUN else 1))
	_pile(_buffed(host, inst), inst, piled)

## Asked of the instance and not of the event: a hit on the holder names the
## weapon that hit them.
func _buffed(host: EntityModel, inst: EffectInstance) -> EntityModel:
	var weapon := inst.weapon.get_ref() as EntityModel if weapon_only and inst.weapon != null else null
	return weapon if weapon != null else host

func _pile(host: EntityModel, inst: EffectInstance, piled: int) -> void:
	inst.set_state(&"piled", piled)
	if piled <= 0:
		host.stats.remove_all_from_source(inst)
		return
	var copies := 1 if lasts == Lasts.RUN else inst.stacks
	host.stats.replace_from_source(stat, modifier_type, value * float(piled * copies), inst)

func describe(inst: EffectInstance) -> String:
	var text := _when(inst) + stat_text(stat, modifier_type, value * inst.stacks)
	if weapon_only:
		text += " on this weapon"
	match lasts:
		Lasts.SECONDS:
			text += " for %ss" % number_text(duration)
		Lasts.WAVE:
			text += " for the wave"
		_:
			text += " for good"
	if max_stacks > 1:
		text += ", up to %d times" % (max_stacks * (inst.stacks if lasts == Lasts.RUN else 1))
	return text
