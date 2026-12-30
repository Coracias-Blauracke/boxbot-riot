class_name DamageEvent
extends EventPayload

## Damage resolves in TWO phases, owned by two different entities:
##
##  PHASE 1 - CALCULATE_DAMAGE at the SOURCE, once per shot.
##            Weapon stats plus wielder stats, the crit roll, multipliers.
##            The result is frozen into a ShotSnapshot.
##
##  PHASE 2 - TAKE_DAMAGE at the TARGET, once per impact.
##            Armor, resistances, shields, "takes +20% from bleed".
##
## This class is the phase 2 payload. Note what is NOT here: pierce and bounce
## counters live on the projectile, because they are projectile state rather
## than damage state, and one snapshot may feed many projectiles.

var source: EntityModel = null
var target: EntityModel = null
var weapon: EntityModel = null

var amount: float = 0.0
var damage_type: StatTypes.DamageType = StatTypes.DamageType.MELEE
var is_crit: bool = false

## Reduction computed in phase 2, kept separate so the UI can show
## "blocked X" rather than just the final number. After apply_damage it also
## carries the rounding to whole points (StatTypes.whole_damage), which makes it
## slightly NEGATIVE when a hit under 1 is raised to the minimum of 1, or when a
## player's armor rolls the point it left over.
var absorbed: float = 0.0

## The target's defences, SEEDED from their stats before TAKE_DAMAGE runs and
## resolved after it - the same shape StatusEvent.chance uses, and for the same
## reason. An effect that wants to say "you cannot dodge fire" or "+8 armor
## against melee" adjusts a number on the event; the model does the rolling and
## the arithmetic. Neither the effect nor the model has to know about the other.
var dodge_chance: float = 0.0
var armor: float = 0.0

## Set when the dodge roll took the hit away, so the view can say "MISS" rather
## than drawing a zero.
var dodged: bool = false

## Set when a player's armor took the whole of a hit. It landed all the same, so
## what answers a blow still answers it.
var blocked: bool = false

## Whether this is a HIT rather than damage over time. Dodge applies only to
## hits: dodging a tick of bleeding reads as nonsense and would quietly make
## every status scale with the dodge stat.
## Landed by an effect of the hit before it - a jump of lightning - and not by
## the weapon itself. Whatever turns one hit into several leaves an echo alone.
var echoed: bool = false

## Damage the kill did not need, once this hit has killed.
var excess: float = 0.0
## What is left of a hit the source's effects have already changed, so they do
## not get to change it twice.
var settled: bool = false

## How many times the shot had ricocheted when it landed.
var bounces: int = 0
## How many enemies the shot had been through before this one.
var pierced: int = 0
## How many more it may still go through, or -1 for what is no shot: a blow, a
## blast, a jump of lightning.
var pierces_left: int = -1

## An arc of lightning: a jump of a weapon's hit, or what an item strikes with.
var is_arc: bool = false
## Landed by something that goes off with a radius.
var from_blast: bool = false
## The one of all it caught that stood nearest its centre.
var blast_centre: bool = false

## The amount as it was sent, before either side's effects had their say.
var sent: float = 0.0
## Optional measurement only. A single shot can produce many damage events.
var attack_id: int = 0

func is_hit() -> bool:
	return damage_type in [
		StatTypes.DamageType.MELEE,
		StatTypes.DamageType.RANGED,
		StatTypes.DamageType.ELEMENTAL,
	]

## A blow struck by hand, and what passes it on: not a shot it lets go, nor the
## floor that comes up round it.
func is_blow() -> bool:
	return damage_type == StatTypes.DamageType.MELEE and pierces_left < 0 and not from_blast

func final_amount() -> float:
	return maxf(0.0, amount - absorbed)
