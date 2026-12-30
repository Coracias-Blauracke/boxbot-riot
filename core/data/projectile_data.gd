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

## Vanishes at the end of the RANGE of the weapon that fired it, wherever that
## is - every ordinary shot of the player's. Without it a miss crosses the whole
## arena and kills something nobody was aiming at. A shot that has BOUNCED is let
## off: flying on is what a ricochet is for, and `lifetime` ends it instead.
@export var expires_at_range: bool = false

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
##   TRACER - the round every gun shares: a brass bullet with a tail (ShotTrail), sized by
##           the WEAPON (WeaponData.shot_size, shot_trail) and all one colour (BrassArt).
##   SPINE - a thorn `length` long along its flight, collider_radius wide at the
##           waist: tip forward, blunt heel behind. The Spinecaster's.
##   PUFF   - a cloud that swells and thins out along its flight: flame, spray.
##   SAW    - a toothed disc, spinning.
##   WRENCH - a bent throwing iron `length` long, tumbling.
## 5 was a rocket of its own, before every gun shot the same round.
enum Shape { ORB, SPINE, TRACER, PUFF, SAW, WRENCH = 6 }
@export var shape: Shape = Shape.ORB
## Drawn length of a SPINE or a WRENCH, in world units. The HIT is still the collider's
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

@export_group("Flight")
## Degrees a second it may turn towards the nearest enemy it has not hit. 0 flies
## straight.
@export var homing_turn: float = 0.0
## Comes back to whoever threw it from the end of its range, hitting again.
@export var returns: bool = false
## Times it rebounds off the arena wall. A shot with any of these does not end at
## its range: `lifetime` does that.
@export var wall_bounces: int = 0
## Seconds it lies where its range ended, waiting to be stepped on. A mine.
@export var rest_time: float = 0.0
## Its impact effects also run at the end of its flight, hit or no hit: a grenade
## against a rocket.
@export var bursts_at_end: bool = false
## Seconds between runs of its impact effects IN FLIGHT. 0 is never.
@export var pulse_interval: float = 0.0
## Speed given to whatever it hits, along its flight; negative pulls it back.
@export var knockback: float = 0.0

@export_group("Fragments")
## What it breaks into, thrown all round, once it is spent.
@export var split_into: ProjectileData
@export var split_count: int = 0
## Each fragment's share of the damage.
@export var split_share: float = 0.5

@export_group("Impact")
## Kept when the projectile passes through an enemy, so piercing shots taper off
## instead of mowing down a whole line at full power. 1.0 disables the taper.
@export var damage_retained_on_pierce: float = 1.0
@export var damage_retained_on_bounce: float = 1.0

## The most a shot can grow to, as a share of what it was fired with. Without it
## a gain on every enemy passed is exponential.
const MOST_RETAINED := 2.0

## What a shot is worth after one more enemy passed, or one more ricochet.
static func retained_after(so_far: float, share: float) -> float:
	return minf(so_far * share, MOST_RETAINED)

## Whether an effect may turn it back at the end of its range. Not what comes
## back anyway, what goes off or lies down where its throw ends, nor what its
## range never ends: a homing shot, one off the walls, a fragment.
func can_turn_back() -> bool:
	return expires_at_range and not returns and wall_bounces <= 0 and rest_time <= 0.0 and not bursts_at_end

## How far this shot flies when fired by a weapon reaching `weapon_range`; INF
## when its range is not what ends it.
func flight_limit(weapon_range: float, has_bounced: bool = false) -> float:
	return weapon_range if expires_at_range and not has_bounced and wall_bounces <= 0 else INF

## How much of the path behind it one physics step's hit has to cover: whatever
## the shot moved that its own circle does not, never reaching back past where it
## was fired from. Without it a fast shot steps over a small creature.
func sweep_length(step: float, travelled: float) -> float:
	return clampf(step, 0.0, maxf(0.0, travelled))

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
