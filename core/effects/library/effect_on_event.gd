@abstract
class_name EffectOnEvent
extends DynamicEffect

## The OCCASION half of "when X happens, Y": what sets it off, how often it
## actually does, and how many times a wave. A subclass supplies only the
## reward, so every occasion works with every reward and neither knows of the
## other - the split EffectBlast makes between a shape and a trigger.

enum Occasion {
	KILL,
	CRIT,
	HURT,            ## a blow that landed, even when armor took all of it
	DODGE,
	HEAL,
	WAVE_STARTED,
	WAVE_ENDED,
	SHOP_OPENED,
	PURCHASE,
	SALE,
	REROLL,
	STATUS_APPLIED,
	INTERVAL,        ## every `interval` seconds of combat
	STEP,
	ATTACK,          ## a weapon going off, however many shots it lets go
	HIT,             ## one blow landing; a status tick is not one
	PICKUP,
}

const HOOK_FOR: Dictionary = {
	Occasion.KILL: Hooks.Hook.ON_KILL,
	Occasion.CRIT: Hooks.Hook.ON_CRIT,
	Occasion.HURT: Hooks.Hook.ON_DAMAGE_TAKEN,
	Occasion.DODGE: Hooks.Hook.ON_DAMAGE_TAKEN,
	Occasion.HEAL: Hooks.Hook.ON_HEAL,
	Occasion.WAVE_STARTED: Hooks.Hook.ON_WAVE_STARTED,
	Occasion.WAVE_ENDED: Hooks.Hook.ON_WAVE_ENDED,
	Occasion.SHOP_OPENED: Hooks.Hook.ON_SHOP_OPENED,
	Occasion.PURCHASE: Hooks.Hook.ON_ITEM_BOUGHT,
	Occasion.SALE: Hooks.Hook.ON_ITEM_SOLD,
	Occasion.REROLL: Hooks.Hook.ON_REROLL,
	Occasion.STATUS_APPLIED: Hooks.Hook.ON_STATUS_APPLIED,
	Occasion.INTERVAL: Hooks.Hook.ON_TICK,
	Occasion.STEP: Hooks.Hook.ON_STEP,
	Occasion.ATTACK: Hooks.Hook.ON_WEAPON_FIRED,
	Occasion.HIT: Hooks.Hook.ON_DAMAGE_DEALT,
	Occasion.PICKUP: Hooks.Hook.ON_PICKUP,
}

const ONCE: Dictionary = {
	Occasion.KILL: "kill",
	Occasion.CRIT: "critical hit",
	Occasion.HURT: "hit you take",
	Occasion.DODGE: "dodge",
	Occasion.HEAL: "heal",
	Occasion.WAVE_STARTED: "wave start",
	Occasion.WAVE_ENDED: "wave survived",
	Occasion.SHOP_OPENED: "shop visit",
	Occasion.PURCHASE: "purchase",
	Occasion.SALE: "sale",
	Occasion.REROLL: "reroll",
	Occasion.STATUS_APPLIED: "status you apply",
	Occasion.STEP: "step",
	Occasion.ATTACK: "attack",
	Occasion.HIT: "hit",
	Occasion.PICKUP: "scrap you collect",
}

@export var occasion: Occasion = Occasion.KILL

## Rolled after `every` has counted, so "one in ten" and "every tenth" are two
## different items.
@export_range(0.0, 1.0) var chance: float = 1.0

## Only every Nth occasion counts. 1 is all of them.
@export var every: int = 1

## Seconds between two goes of the INTERVAL occasion.
@export var interval: float = 5.0

## 0 is no limit.
@export var limit_per_wave: int = 0

## Extra hooks a reward needs for its own bookkeeping, such as a buff's clock.
func _own_hooks() -> Array:
	return []

## The reward. `event` is whatever the occasion carried.
@abstract func _reward(host: EntityModel, inst: EffectInstance, event: EventPayload) -> void

## Called for the hooks named by _own_hooks, before the occasion is looked at.
func _keep_books(_host: EntityModel, _inst: EffectInstance, _event: EventPayload) -> void:
	pass

func get_hooks() -> Array:
	var hooks: Array = [HOOK_FOR[occasion]]
	for hook in _own_hooks():
		if not hooks.has(hook):
			hooks.append(hook)
	if limit_per_wave > 0 and not hooks.has(Hooks.Hook.ON_WAVE_STARTED):
		hooks.append(Hooks.Hook.ON_WAVE_STARTED)
	return hooks

func execute(host: Variant, inst: EffectInstance, event: EventPayload) -> void:
	var holder := host as EntityModel
	if holder == null:
		return
	_keep_books(holder, inst, event)
	if limit_per_wave > 0 and event is WaveEvent:
		inst.set_state(&"this_wave", 0)
	if not _is_the_occasion(holder, inst, event):
		return
	# Its own reward may cause its own occasion - a burst on a crit that crits.
	if inst.get_state(&"busy", false):
		return

	var seen: int = int(inst.get_state(&"seen", 0)) + 1
	inst.set_state(&"seen", seen)
	if every > 1 and seen % every != 0:
		return
	if limit_per_wave > 0 and int(inst.get_state(&"this_wave", 0)) >= limit_per_wave * inst.stacks:
		return
	if chance < 1.0 and not holder.rng.chance(RunRandom.Stream.COMBAT, chance):
		return

	inst.set_state(&"this_wave", int(inst.get_state(&"this_wave", 0)) + 1)
	inst.set_state(&"busy", true)
	_reward(holder, inst, event)
	inst.set_state(&"busy", false)

## The hook alone does not say which occasion it is: a dodge and a wound arrive
## through the same one, and a buff listens to the tick for its clock.
func _is_the_occasion(host: EntityModel, inst: EffectInstance, event: EventPayload) -> bool:
	match occasion:
		Occasion.INTERVAL:
			var tick := event as TickEvent
			if tick == null or not tick.in_combat or not host.is_alive or interval <= 0.0:
				return false
			var waited: float = float(inst.get_state(&"waited", 0.0)) + tick.delta
			inst.set_state(&"waited", fmod(waited, interval))
			return waited >= interval
		Occasion.HURT:
			var blow := event as DamageEvent
			return blow != null and blow.target == host and not blow.dodged \
				and (blow.blocked or blow.final_amount() > 0.0)
		Occasion.DODGE:
			var missed := event as DamageEvent
			return missed != null and missed.target == host and missed.dodged
		Occasion.KILL:
			return event is DamageEvent
		Occasion.HIT:
			var hit := event as DamageEvent
			return hit != null and hit.source == host and hit.is_hit()
		Occasion.CRIT, Occasion.ATTACK:
			return event is ShotSnapshot
		Occasion.HEAL:
			var heal := event as HealEvent
			return heal != null and heal.target == host
		Occasion.WAVE_STARTED, Occasion.WAVE_ENDED:
			return _is_wave_edge(event)
		Occasion.PURCHASE, Occasion.SALE, Occasion.REROLL:
			return event is PriceEvent
		Occasion.STATUS_APPLIED:
			return event is StatusEvent
		Occasion.PICKUP:
			return event is PickupEvent
		_:
			return not (event is TickEvent or event is WaveEvent)

## A reward that listens to the other edge of the wave for its books must not
## pay out on it.
## The weapon an event came from, when it came from one.
func weapon_behind(event: EventPayload) -> WeaponModel:
	if event is DamageEvent:
		return (event as DamageEvent).weapon as WeaponModel
	if event is ShotSnapshot:
		return (event as ShotSnapshot).weapon as WeaponModel
	if event is TickEvent:
		return (event as TickEvent).weapon as WeaponModel
	return null

func _is_wave_edge(event: EventPayload) -> bool:
	var wave := event as WaveEvent
	return wave != null and wave.ended == (occasion == Occasion.WAVE_ENDED)

## "Every 5th kill, 20% chance: "
func _when(inst: EffectInstance) -> String:
	var text := ""
	if occasion == Occasion.INTERVAL:
		text = "Every %ss" % number_text(interval)
	elif every > 1:
		text = "Every %d %ss" % [every, ONCE[occasion]]
		if occasion == Occasion.HURT:
			text = "Every %d hits you take" % every
		elif occasion == Occasion.PICKUP:
			text = "Every %d scrap pickups" % every
		elif occasion == Occasion.STATUS_APPLIED:
			text = "Every %d statuses you apply" % every
	else:
		text = "Each %s" % ONCE[occasion]
	if chance < 1.0:
		text += ", %s%% chance" % number_text(chance * 100.0)
	if limit_per_wave > 0:
		text += " (%d a wave)" % (limit_per_wave * inst.stacks)
	return text + ": "

## Whoever is on the other side of the event, or null when there is nobody.
func _other_party(host: EntityModel, event: EventPayload) -> EntityModel:
	var blow := event as DamageEvent
	if blow != null:
		return blow.source if blow.target == host else blow.target
	var status := event as StatusEvent
	return status.target if status != null else null

## Every living hostile within `radius` of the holder, nearest first.
func _hostiles_near(host: EntityModel, radius: float) -> Array[EntityModel]:
	var found: Array[EntityModel] = []
	var census := host.get_census()
	if census == null:
		return found
	for entity in census.entities_within(host.world_position, radius, host):
		if entity.is_alive and WorldTypes.are_hostile(host.faction, entity.faction):
			found.append(entity)
	found.sort_custom(func(a: EntityModel, b: EntityModel) -> bool:
		return a.world_position.distance_squared_to(host.world_position) \
			< b.world_position.distance_squared_to(host.world_position))
	return found
