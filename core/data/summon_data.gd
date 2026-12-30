class_name SummonData
extends Resource

## A machine a SUMMON weapon puts on the field: what it fights with, how long it
## lasts and how it gets about. The weapon it carries is an ordinary WeaponData
## held by the PLAYER, so its damage, its kills and its crits are the player's.

enum Motion {
	STANDS,   ## stays where it was set down
	FOLLOWS,  ## hovers beside its owner
	HUNTS,    ## goes after the nearest enemy
}

@export var weapon: WeaponData
@export var motion: Motion = Motion.STANDS
## One weapon keeps at most this many out; setting another down retires the oldest.
@export var max_alive: int = 1
@export var lifetime: float = 12.0
## World units a second, for the two that move.
@export var speed: float = 0.0
## How far from its owner one that FOLLOWS hovers.
@export var follow_distance: float = 90.0

## How it stands there. What turns on top of it is its weapon's own look.
@export var look: WeaponLook
## Of the ring that says how long it has left.
@export var size: float = 22.0
@export var tint: Color = Color(0.6, 0.7, 0.8)

## How many one weapon of `holder` keeps out: its own, and MACHINE_COUNT more.
func most_alive(holder: EntityModel) -> int:
	return maxi(1, max_alive + roundi(holder.stats.get_stat(StatTypes.Stat.MACHINE_COUNT)))

## Seconds one of them lasts. A weapon sets them down no faster for having more, so
## each has to last longer, or the first would be gone before the last one stands.
func lasting(holder: EntityModel) -> float:
	return lifetime * maxf(1.0, float(most_alive(holder)) / float(maxi(1, max_alive)))

const NOUN: Dictionary = {
	Motion.STANDS: "turret",
	Motion.FOLLOWS: "drone",
	Motion.HUNTS: "rover",
}

func describe() -> String:
	var text := "Deploys a %s for %ss" % [NOUN[motion], ("%.2f" % lifetime).rstrip("0").trim_suffix(".")]
	if max_alive > 1:
		text += ", up to %d at once" % max_alive
	if weapon != null and weapon.firing != null:
		text += ". It attacks every %ss" % ("%.2f" % weapon.attack_interval()).rstrip("0").trim_suffix(".")
	return text
