class_name EnemyData
extends EntityData

## An enemy definition. Bosses use this too - they are the same scene with a
## bigger collider, higher stats and a richer effect list, not a separate type.

@export var movement: MovementBehavior

@export_group("Look")
## Other flipbooks this creature may be BORN wearing instead of `flipbook`.
## Each creature picks one when it spawns - the base and every entry equally
## likely - and wears it for life, so a group arriving together does not move
## in lock-step. The Grub's three idles are the first.
##
## Each must stand where the base stands - same height, floor, facing and
## frame shape - because size, shadow and anything placed on the picture are
## measured on the base. The validator warns about one that does not, and
## refuses them on a layered base, which is drawn by another path entirely.
@export var flipbook_variants: Array[FlipbookData] = []

## The flipbook one creature is born wearing. Rolled on the VISUALS stream, so
## how many larvae spawn on which look never shifts a combat roll.
func pick_flipbook(rng: RunRandom) -> FlipbookData:
	if flipbook_variants.is_empty() or rng == null:
		return flipbook
	var index := rng.randi_in(RunRandom.Stream.VISUALS, 0, flipbook_variants.size())
	var picked := flipbook if index == 0 else flipbook_variants[index - 1]
	return picked if picked != null else flipbook

@export_group("Separation")
## Whether this one SHOVES and is shoved by other enemies.
##
## Separation below is steering and keeps a swarm spread out at a distance; this
## is the push underneath it that stops two bodies sitting inside each other when
## steering is not enough - which is what makes a crowd read as a crowd rather
## than as one dark blob.
##
## It is SOFT, not physics: two enemies that overlap are pushed straight apart,
## harder the deeper they overlap. Hard body collision did the same job and was
## removed, because move_and_slide turns a blocked enemy ALONG the other's edge -
## one bug visibly sliding round another, under a picture twice the width of
## the circle it was sliding on. A push straight apart has no edge to slide on.
##
## FALSE takes it out of the shoving in BOTH directions: it neither pushes nor
## is pushed. That is for the big ones. A boss that can be stopped by the small
## bugs it arrived with spends the fight shouldering through its own horde and
## does a fraction of what it was authored to do - and the asymmetric version,
## where it passes through them but they pile against it, is what produces "why
## is this thing stuck" bugs nobody can reproduce.
##
## It never affects the player: a player's body collides with nothing - see
## Actor, where that is now a decision rather than an oversight.
@export var collides_with_enemies: bool = true
## How hard an overlap pushes back, per second: an overlap of D units moves the
## two apart at D x this many units a second. Too soft and a pressing crowd
## sinks into itself; too stiff and the push overshoots and the crowd jitters.
@export var crowd_stiffness: float = 10.0

## Keeps a swarm from collapsing into a single point. Deliberately a property of
## the enemy rather than of its MovementBehavior - otherwise every new behaviour
## would have to reimplement crowd handling.
##
## Radius is a multiple of collider_radius; weight is relative to the pull of
## the behaviour itself, so values below 1.0 still let the enemy close in.
@export var separation_radius_scale: float = 2.6
@export var separation_weight: float = 0.9

@export_group("Contact")
## Damage dealt by simply touching the target, and how often it repeats while
## the two stay in contact.
@export var contact_damage_interval: float = 0.6
## Positive values share a brief per-victim cooldown with other swarm bodies.
@export var swarm_contact_gap := 0.0

@export_group("Armament")
## What this bug attacks WITH, beyond simply touching you.
##
## The same WeaponData a player carries, on the same WeaponModel, aimed by the
## same TargetSelector - the whole weapon stack was already side-agnostic, and
## the one thing that was not is now Actor.hostile_group. A shooting bug is therefore
## an ordinary enemy with a weapon in the list, not a second attack system.
##
## Each entry pairs a weapon with the point on the body it sits at - see
## Armament. A bug never buys, sells or merges, so its rack is fixed and every
## weapon can have a fixed place; a player's rack changes every wave, which is
## why a player's weapons stand on a ring instead.
@export var armaments: Array[Armament] = []

## Whether the armaments ATTACK IN TURN: one at a time, the next one picked at
## random - the one that just attacked included - once an attack is over. False
## lets every weapon fire on its own clock, all together, which is what a
## creature with a mouth and a tail wants.
##
## A turn passes its cooldown on (WeaponModel.take_turn_from), so a creature
## with two attacks attacks as often as one with either, not twice as often.
## The Spinecaster's volley and burst are the first; a boss's moveset is the
## same field.
@export var armaments_take_turns: bool = false

## Which of `count` armaments attacks next, for a creature whose armaments take
## turns. Uniform, on the COMBAT stream, repeats allowed: "picks one of two at
## random" was the spec, and a strict alternation would be a pattern the player
## learns in two attacks.
func next_turn(count: int, rng: RunRandom) -> int:
	if count <= 1 or rng == null:
		return 0
	return rng.randi_in(RunRandom.Stream.COMBAT, 0, count - 1)

## Whether the armament is DRAWN, and where the shot leaves from.
##
## False by default, because the default enemy is a BUG: a biter spits a glob
## out of itself, and a beetle holding a pistol is a different game. Off, the
## mount is invisible and sits at the body's centre, so the projectile leaves
## the creature rather than a rifle floating beside it.
##
## Kept as a flag rather than as two kinds of enemy, because a turret, a mech
## and a boss with a visible cannon are all things this roster will want, and
## they differ from a spitting bug in exactly this one respect. Whether an armament
## SHOWS is a property of the creature, not of the weapon.
@export var weapons_visible: bool = false

## How hard the body reacts each time one of its weapons attacks, as a share of
## its height; 0 is no reaction. It CROUCHES for CAST_WINDUP before the attack -
## lower and wider - then snaps tall and thin as the attack leaves and settles
## with a damped wobble, pivoted at its feet. A one-off reaction to an attack,
## NOT a gait bounce: a pulse on every step was removed from flipbooks for good,
## and this is not that. The Reaperclaw's 0.1 was picked by the user from a
## side-by-side preview of 0, 0.1 and 0.18. It ties a mark laid far away under
## the player back to the creature that laid it.
@export_range(0.0, 0.5) var cast_squash: float = 0.0

@export_group("Death")
## Played on the CORPSE while its death blast's fuse burns, stretched to fill
## the fuse whatever its length - frame 0 when it is lit, the last frame as it
## goes off (FlipbookData.frame_at_share). The warning a creature that bursts on
## death gives: the Burstback's sac reddens and a flame climbs out of its vent.
## Null shows nothing while the fuse burns.
@export var fuse_clip: FlipbookData
## Played ONCE where the corpse was, from the moment its fused death blast goes
## off, at the clip's own frame rate - the explosion as this creature's art draws
## it. Pair it with BlastData.shows_flash off, or the game's generic flash is
## drawn on top of it.
@export var burst_clip: FlipbookData

@export_group("Hatch")
## What this creature turns into if nobody kills it in time - the Grub's whole
## point: a slow larva that is no threat while it lives, and becomes one if it
## is left alone. Null never hatches. Killed before it hatches, it dies like
## anything else and drops what it drops; once it hatches it leaves WITHOUT
## dying, so no death effects fire and nobody is paid for it.
@export var hatches_into: EnemyData
## Seconds alive until the new creature is born - the clip's release frame
## lands exactly then, so the clip starts that much earlier and the larva is
## still killable through the part before it. 0 never hatches.
@export var hatch_time: float = 0.0
## The latest it may hatch. Above hatch_time, every creature rolls its own
## moment between the two when it is born, so a clutch laid together does not
## hatch together and the last few can still be caught. 0 - or anything not
## above hatch_time - hatches at exactly hatch_time.
@export var hatch_time_max: float = 0.0
## Played once while it hatches, at the clip's own frame rate. The larva stands
## for it, and the rest of the clip - the torn skin falling away - plays on
## after the new creature is out. Only a HATCHING larva plays it; one that is
## killed dies the ordinary way.
@export var hatch_clip: FlipbookData
## The frame of hatch_clip on which the skin tears open and the new creature
## appears.
@export var hatch_release_frame: int = 0

## Whether this creature hatches at all.
func hatches() -> bool:
	return hatches_into != null and hatch_time > 0.0

## The moment one creature of this kind hatches, rolled once when it is born -
## see hatch_time_max. Combat stream: it decides when a threat arrives.
func roll_hatch_time(rng: RunRandom) -> float:
	if hatch_time_max <= hatch_time or rng == null:
		return hatch_time
	return rng.randf_in(RunRandom.Stream.COMBAT, hatch_time, hatch_time_max)

## Seconds from the start of the hatch clip to the birth.
func hatch_lead() -> float:
	if hatch_clip == null:
		return 0.0
	return float(hatch_release_frame) / maxf(0.001, hatch_clip.frames_per_second)

## Seconds into the hatch clip at `age` seconds alive: negative before it starts.
## The clip starts hatch_lead() before the hatch, never before the larva exists.
## `at` is this creature's own rolled moment (roll_hatch_time); left out, it is
## hatch_time - and so is every one of these below.
func hatch_clip_seconds(age: float, at: float = -1.0) -> float:
	var hatch := at if at > 0.0 else hatch_time
	return age - maxf(0.0, hatch - hatch_lead())

## Whether the new creature has been born by `age` seconds alive.
func is_hatched(age: float, at: float = -1.0) -> bool:
	return hatches() and hatch_clip_seconds(age, at) >= hatch_lead()

## The hatch clip's frame at `age` seconds alive, or -1 while it walks and once
## the clip has played out.
func hatch_frame(age: float, at: float = -1.0) -> int:
	if not hatches() or hatch_clip == null:
		return -1
	var seconds := hatch_clip_seconds(age, at)
	if seconds < 0.0 or seconds >= hatch_clip.clip_length():
		return -1
	return hatch_clip.clip_frame(seconds)

## Whether everything a hatch shows is over at `age` - the new creature born and
## the clip played out - so what is left of the larva can go.
func hatch_finished(age: float, at: float = -1.0) -> bool:
	if not is_hatched(age, at):
		return false
	return hatch_clip == null or hatch_clip_seconds(age, at) >= hatch_clip.clip_length()

## How long a killed creature takes to tip over and shrink away, and how far it
## has turned by then. The same for every species: the user's pick.
const DEATH_TIME := 0.35
const DEATH_TURN := PI / 3.0

## Whether it leaves by tipping over. One with death clips of its own burns and
## bursts instead, and two endings at once would hide each other.
func tips_over() -> bool:
	return fuse_clip == null and burst_clip == null

## How far it has turned `seconds` after dying, towards the way it faced.
static func death_turn(seconds: float) -> float:
	return DEATH_TURN * clampf(seconds / DEATH_TIME, 0.0, 1.0)

## How much of its size is left: slow at first, so the turn is seen.
static func death_size(seconds: float) -> float:
	var share := clampf(seconds / DEATH_TIME, 0.0, 1.0)
	return 1.0 - share * share

## How long before an attack the crouch starts, and how long the wobble after
## it lasts - the window cast_scale() answers in.
const CAST_WINDUP := 0.18
const CAST_SETTLE := 0.9

## The body's (x, y) scale at `clock` seconds from an attack: negative while it
## is still to come, positive since it left. Width moves against height at 0.6,
## so the body keeps roughly its bulk rather than growing and shrinking.
func cast_scale(clock: float) -> Vector2:
	if cast_squash <= 0.0:
		return Vector2.ONE
	var y := 0.0
	if clock >= -CAST_WINDUP and clock < 0.0:
		var k := (clock + CAST_WINDUP) / CAST_WINDUP
		y = -cast_squash * k * k
	elif clock >= 0.0 and clock < CAST_SETTLE:
		y = cast_squash * 1.3 * exp(-clock * 6.0) * cos(clock * 18.0)
	return Vector2(1.0 - 0.6 * y, 1.0 + y)

## The weapons on their own, in authored order - what the spawner hands the
## model, and the order WeaponMount builds its nodes in, which is how each node
## finds its own point: by index, because two copies of one weapon may sit in
## two different places.
func carried_weapons() -> Array[WeaponData]:
	var carried: Array[WeaponData] = []
	for armament in armaments:
		if armament != null and armament.weapon != null:
			carried.append(armament.weapon)
	return carried

## Which way the creature's picture faces, which decides how an armament's point
## mirrors. Only a flipbook can face left; a robot of parts is drawn facing right.
func art_faces_left() -> bool:
	return appearance == null and flipbook != null and flipbook.art_faces_left

# --- rewards ---------------------------------------------------------------
#
# NOTHING HERE ANY MORE, and that is the point.
#
# An enemy used to pay its killer directly the instant it died. It now DROPS,
# through an ordinary EffectSpawn in innate_effects pointing at a PickupData -
# so what a corpse is worth, how many pieces it comes in and how far they
# scatter are all authored on the same axis as everything else, and an item that
# makes things drop more is content rather than a special case in the payout.
#
# The reward is on the PICKUP because that is what the player picks up. Keeping
# a number here as well would be two answers to one question.
