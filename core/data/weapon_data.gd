class_name WeaponData
extends EntityData

## ONE weapon definition covering guns, melee, beams and summons. The four
## resources below are independent axes; a weapon is a point in that space
## rather than a class:
##
##   pistol   = Instant + Projectile + Single
##   shotgun  = Instant + Projectile + Cone(8)
##   minigun  = Windup  + Projectile + Cone(1)
##   laser    = Channel + Beam       + Single
##   sword    = Instant + MeleeSweep + -
##
## Combinations nobody planned for - a channelled shotgun, a spinning-up melee
## flurry - fall out for free, because the axes do not know about each other.

enum DeliveryKind {
	PROJECTILE,
	MELEE_SWEEP,
	BEAM,
	SUMMON,
	## A blast laid on the floor at the target, a little off it - see `strikes`.
	GROUND_STRIKE,
	## Blades circling the wielder - see `orbit`.
	ORBIT,
}

@export_group("Axes")
@export var firing: FiringPattern
@export var spread: SpreadPattern
@export var targeting: TargetSelector
@export var delivery: DeliveryKind = DeliveryKind.PROJECTILE

@export_group("Lead-in")
## Seconds a weapon COMMITS to an attack before its first shot, at ATTACK_SPEED
## 1 - the wind-up a creature's attack clip plays through. 0 fires the moment
## the cooldown allows, which is every weapon that existed before this.
##
## It is taken INSIDE the firing interval rather than added to it: the lead-in
## starts that long before the cooldown runs out, so the shots keep the authored
## rate. Attack speed shortens it exactly as it shortens the interval. Once
## started it finishes - like a burst - and aims at the target as it is when it
## lets go, so the wind-up is the player's warning and moving during it works.
##
## Not a projectile's charge_time: a charge holds ONE shot on the muzzle and the
## weapon fires nothing else until it lets go, so a burst cannot charge. This
## holds the whole attack, whatever its firing pattern.
@export var attack_lead: float = 0.0

@export_group("Delivery payload")
## Used when delivery is PROJECTILE.
@export var projectile: ProjectileData
@export var projectile_scene: PackedScene

## Used when delivery is BEAM: a line that lands the instant it is fired, RANGE
## long, through as many as PIERCING allows.
@export var beam: BeamData

## Used when delivery is ORBIT.
@export var orbit: OrbitData

## Used when delivery is SUMMON.
@export var summon: SummonData

## Used when delivery is MELEE_SWEEP. More than one entry makes a combo: each
## attack advances through the list, so "slash, slash, heavy thrust" is authored
## rather than coded. One entry simply repeats.
@export var melee_combo: Array[SwingPattern] = []

## A shot a MELEE_SWEEP lets go when it lands: ONE a blow, however many the blow
## hits, at a random other enemy anywhere in the arena. PIERCING and BOUNCING of
## the weapon are the shot's.
@export var thrown: ProjectileData
## The shot's share of the blow's damage. It takes over the blow's crit.
@export var thrown_share: float = 0.5
## How far it flies straight on along the blow instead, from whoever the blow
## landed on; the wielder's RANGE lengthens it as it does the blow. 0 is the
## random other enemy.
@export var thrown_ahead: float = 0.0

## Used when delivery is GROUND_STRIKE: the blasts it lays, one per attack,
## cycling through the list in order - so "a cross, then a long wave" is two
## entries. Each lands on the target, turned to face away from the wielder, and
## should carry a fuse: the fuse is the mark on the floor the player reads.
##
## A MELEE weapon with strikes SLAMS: each swing sets the next one off where the
## blow lands.
@export var strikes: Array[BlastData] = []

## The strikes go off round the WIELDER instead of at the target: a pulse.
@export var strikes_at_self: bool = false

## How far off the target a strike may land, in world units. Not always dead
## centre, so side-stepping in small steps can walk into it.
@export var strike_scatter: float = 0.0

@export_group("Heat")
## 0 disables heat entirely, which is how most weapons will be configured.
## Capacity and dissipation are stats, so items can widen or vent them.
@export var heat_per_shot: float = 0.0

@export_group("Family")
## The next tier up, or null on the top tier.
##
## A CHAIN rather than a shared family id plus a tier number: the chain cannot
## disagree with itself. An id-and-tier scheme has to answer what happens when
## two weapons claim the same family at the same tier, or when a tier is missing
## from the middle, and both are states a validator has to invent rules for.
## Following a pointer has neither problem.
##
## Two carried copies of a weapon with an upgrade can be merged into one of the
## next tier, which frees a slot. Null here means "top of the chain": the weapon
## is still perfectly good, it simply cannot be merged any further.
@export var upgrades_into: WeaponData

@export_group("Classes")
## Which weapon classes this counts toward. PLURAL on purpose: a bayonet is a
## blade and a gun, and it should raise both counts rather than forcing a choice
## the fiction does not have.
##
## Tags are StringNames matched against WeaponClassData.tag. A tag naming no
## authored class is inert rather than an error, so a weapon can be tagged
## before its class exists - the validator warns about it.
@export var tags: Array[StringName] = []

@export_group("Scaling")
## Which of the WIELDER's stats feed this weapon's damage, and how much of each.
##
## EMPTY MEANS "all of my own damage type", which is what every weapon authored
## before this did implicitly. Listing anything replaces that default outright
## rather than adding to it: a weapon that wants full ranged damage AND a share
## of max HP lists both, because a list that silently keeps something you did
## not write is a list nobody can read.
##
## This is the balance lever for fast weapons. A flat damage bonus applies PER
## HIT, so its value scales with rate of fire; without a coefficient the fastest
## weapon in the game wins by more the longer a run goes on. It is also what
## makes a weapon that scales off MAX_HP or MOVEMENT_SPEED expressible with no
## code at all.
##
## Only STATS can appear here. "The lower your health, the harder you hit" reads
## current_hp, which is state rather than a stat, and belongs in a
## CALCULATE_DAMAGE effect where it can change between shots.
@export var damage_scaling: Array[StatScaling] = []

## How much of the wielder's OTHER combat stats reaches this weapon.
##
## Unlisted stats transfer in FULL. Before this existed they did not transfer at
## all - only damage did - which quietly made four authored items decorative.
##
## Note this is a different question from damage_scaling above: that one adds a
## number to one shot, this one changes a stat that firing intervals, spread,
## range and projectile speed are all read from.
@export var stat_inheritance: Array[StatScaling] = []

## The weapon's hits are ELEMENTAL: its own damage is authored as
## ELEMENTAL_DAMAGE and grows with the wielder's, whatever delivers it.
@export var elemental: bool = false

@export_group("Damage falloff")
## Distance in world units at which damage starts dropping, and where it bottoms
## out. A strong balance lever: it stops shotguns being good at every range.
@export var falloff_start: float = 0.0
@export var falloff_end: float = 0.0
@export_range(0.0, 1.0) var falloff_multiplier: float = 1.0

@export_group("Look")
## The drawing held in the fist, shared by the family's tiers. Null draws a plain
## barrel - which is still most of them.
@export var look: WeaponLook

@export_group("Feel")
## Push applied to the wielder on firing. Almost always 0; a shotgun that shoves
## you backwards turns recoil into a movement option.
@export var recoil: float = 0.0

## How hard a shot LOOKS, in world units: how far the gun jumps back in the hand,
## and what its muzzle flash and the spark where it lands are sized by. One
## number so a heavy gun is heavy at both ends. It moves nobody and hurts nobody -
## that is `recoil` and damage. 0 draws none of it.
@export var kick: float = 0.0

## How big its shot is drawn, 1 being a pistol's, and how long a tail the shot
## leaves, in world units. For a TRACER, the one round every gun shares; a shot
## with a shape of its own is drawn by that. Neither touches what the shot hits.
@export var shot_size: float = 1.0
@export var shot_trail: float = 64.0

## Seconds for the gun to settle back into the hand after a shot.
const KICK_TIME := 0.14

## How far back the gun sits `since` seconds after a shot. All of it at once,
## then settling: a kick that eased in would read as the gun being pulled.
func kick_offset(since: float) -> float:
	var left := 1.0 - clampf(since / KICK_TIME, 0.0, 1.0)
	return kick * left * left

# --- acquisition -----------------------------------------------------------
#
# The one purchasable with a CAPACITY. That capacity is the WEAPON_SLOTS stat,
# so "this character carries eight" and "this item grants a slot" stay ordinary
# modifiers and neither ShopManager nor this file ever learns they exist - the
# same arrangement SHOP_SLOTS already has.
#
# A weapon's own base_stats belong to the WEAPON, not to the wielder: Weapon
# builds a WeaponModel from this resource. So acquiring one deliberately pushes
# nothing into the buyer's StatsManager, which is exactly where it differs from
# an item.

## Seconds from one attack to the next at neutral attack speed. A gun's firing
## interval says it outright; a melee weapon's is only the pause after the blow,
## so the blow itself is added, averaged over the combo.
func attack_interval() -> float:
	if firing == null:
		return 0.0
	if delivery != DeliveryKind.MELEE_SWEEP or melee_combo.is_empty():
		return firing.base_interval
	var motion := 0.0
	for blow in melee_combo:
		if blow != null:
			motion += blow.windup_time + blow.strike_time + blow.return_time
	return firing.base_interval + motion / melee_combo.size()

## How many times one attack deals the written damage: pellets, the shots of a burst,
## and the cuts or pulses of a blow. Blows of a combo are attacks of their own.
func hits_per_attack() -> int:
	var hits := spread.projectile_count() if spread != null else 1
	var burst := firing as FiringBurst
	if burst != null:
		hits *= maxi(1, burst.shots_per_burst)
	if delivery == DeliveryKind.MELEE_SWEEP and not melee_combo.is_empty() and melee_combo[0] != null:
		hits *= maxi(1, melee_combo[0].contact_count())
	return hits

## The damage stat this weapon is about when damage_scaling says nothing else.
func own_damage_stat() -> StatTypes.Stat:
	if elemental:
		return StatTypes.Stat.ELEMENTAL_DAMAGE
	return (
		StatTypes.Stat.MELEE_DAMAGE if delivery == DeliveryKind.MELEE_SWEEP
		else StatTypes.Stat.RANGED_DAMAGE
	)

func own_damage_type() -> StatTypes.DamageType:
	if elemental:
		return StatTypes.DamageType.ELEMENTAL
	return (
		StatTypes.DamageType.MELEE if delivery == DeliveryKind.MELEE_SWEEP
		else StatTypes.DamageType.RANGED
	)

## Whether this weapon and OTHER are the same FAMILY - one is reachable from
## the other along upgrades_into, in either direction, so tier I and tier III
## of one chain answer true and two different chains never do.
##
## Walked rather than stored, for the reason the chain exists at all: a family
## id written on every tier could disagree with the chain. The walk is capped
## because a loop is refused by the validator, not made impossible.
func shares_family_with(other: WeaponData) -> bool:
	if other == null:
		return false
	return _reaches(other) or other._reaches(self)

func _reaches(target: WeaponData) -> bool:
	var step: WeaponData = self
	for guard in 16:
		if step == null:
			return false
		if step == target:
			return true
		step = step.upgrades_into
	return false

## A free slot, or a full rack this purchase would merge into. See
## EntityModel.can_take_weapon for why the second case has to exist.
func can_be_acquired_by(host: Variant) -> bool:
	return (host as EntityModel).can_take_weapon(self)

func can_be_sold() -> bool:
	return true

func owned_quantity(host: Variant) -> int:
	return (host as EntityModel).weapon_count(self)

func acquire(host: Variant) -> void:
	(host as EntityModel).take_weapon(self)

func release(host: Variant) -> void:
	(host as EntityModel).remove_weapon(self)
