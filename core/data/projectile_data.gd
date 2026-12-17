class_name ProjectileData
extends EntityData

## A projectile is an EntityModel too, which is what makes "piercing, explosive,
## leaves a puddle" three entries in a list rather than three subclasses.
##
## Piercing and bouncing are ordinary stats (PIERCING, BOUNCING), so items that
## grant them work on every weapon at once. Everything else - explosions,
## lingering areas, chaining - hangs off ON_IMPACT as a normal DynamicEffect in
## `innate_effects`, inherited from EntityData.

@export var speed: float = 840.0
## Seconds in flight before it vanishes. 0 means no limit, which only makes
## sense together with expires_off_screen - the arena wall still removes it.
@export var lifetime: float = 2.0

## Vanishes once it has been on screen and LEAVES it, rather than at the end of
## a lifetime. For a shot the player is meant to watch cross the whole screen and
## dodge: a timer would make it disappear in plain sight, mid-dodge.
##
## "Has been on screen" matters because enemies stand just beyond the view, so a
## shot fired from there starts off screen and would be removed on launch.
@export var expires_off_screen: bool = false

## Multiplies the wielder's PROJECTILE_SPEED, so a slow heavy shell and a fast
## bullet can share the same stat.
@export var speed_scale: float = 1.0

## Drawn colour until projectiles have art. An enemy's shot wants a colour the
## player's own never use, because "is this coming at me" has to be answered
## before anything else on the screen.
@export var tint: Color = Color(1.0, 0.9, 0.5)

## What the shot is drawn as until projectiles have art. APPEND-ONLY: stored in
## .tres files as a bare integer.
##   ORB   - a disc of collider_radius, the default and every shot before SPINE.
##   SPINE - a thorn `length` long along its flight, collider_radius wide at the
##           waist: tip forward, blunt heel behind. The Spinecaster's.
enum Shape { ORB, SPINE }
@export var shape: Shape = Shape.ORB
## Drawn length of a SPINE, in world units. The HIT is still the collider's
## circle at its centre - a long thin hitbox would need a shape of its own.
@export var length: float = 0.0

@export_group("Charge")
## Seconds the shot GROWS at the muzzle before it flies, at ATTACK_SPEED 1.
## 0 fires it at once, which is every weapon that existed before this.
##
## While charging it follows the muzzle, cannot hit anything, and is aimed only
## at the moment it LAUNCHES - at where the target is then, so the player reads
## the growing shot as the warning and moves when it lets go. A wielder that dies
## mid-charge takes the shot with it, which is the counterplay for free.
@export var charge_time: float = 0.0
## Size at the start of the charge, as a share of full size.
@export_range(0.0, 1.0) var charge_start_scale: float = 0.2

@export_group("Impact")
## Kept when the projectile passes through an enemy, so piercing shots taper off
## instead of mowing down a whole line at full power. 1.0 disables the taper.
@export var damage_retained_on_pierce: float = 1.0
@export var damage_retained_on_bounce: float = 1.0

## How long the charge lasts for a weapon at this attack speed. Attack speed
## shortens it exactly as it shortens the firing interval, so a charge that fits
## inside the interval at speed 1 fits inside it at every speed.
func charge_duration(attack_speed: float) -> float:
	if charge_time <= 0.0:
		return 0.0
	return charge_time / maxf(0.05, attack_speed)

## Drawn size, as a share of full, `elapsed` seconds into a charge of `duration`.
## Eases out: it swells quickly and settles into full size, which reads as
## something filling up rather than a circle being scaled.
func charge_scale(elapsed: float, duration: float) -> float:
	if duration <= 0.0:
		return 1.0
	var t := clampf(elapsed / duration, 0.0, 1.0)
	var eased := 1.0 - (1.0 - t) * (1.0 - t)
	return lerpf(charge_start_scale, 1.0, eased)
