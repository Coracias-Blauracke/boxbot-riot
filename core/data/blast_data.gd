class_name BlastData
extends Resource

## An area attack: one centre, one radius, everything inside it takes a hit.
##
## THE ONE DESCRIPTION OF AN EXPLOSION IN THE GAME. A bug that bursts when it
## dies, an item that detonates whatever you kill and a grenade that goes off on
## impact are the same four numbers with different values, so they are one
## resource and one resolver rather than three implementations that drift.
##
## Deliberately NOT a DynamicEffect. An effect answers WHEN something happens;
## this answers WHAT happens, and the two are separate axes for the same reason
## FiringPattern is separate from delivery: one EffectBlast with a trigger covers
## every occasion, and one BlastData covers every shape, so the pair of them
## multiply instead of adding.
##
## Godot caches .tres globally, so nothing here may hold runtime state. resolve()
## therefore writes everything it learns onto the BlastEvent it returns and
## touches no field of its own - the same rule EffectInstance exists to enforce.

## Whose side of the fight a blast reaches, relative to whoever set it off.
##
## Authored rather than assumed, which is how "does a bursting bug hurt other bugs"
## became a field instead of an argument. It ships on HOSTILE - a horde that
## partly kills itself is a real design lever and an unmeasurable one, and
## turning it on later is this one line.
enum Reach {
	HOSTILE,     ## the other side only. What an explosion normally means.
	ALLIED,      ## own side only - a healing pulse, a bug that feeds its swarm.
	EVERYTHING,  ## friendly fire, the source itself always excluded.
}

@export_group("Shape")

## World units at AREA_SIZE 1.0. The character is 12 units across, so 90 is a
## little over seven bodies wide.
@export var radius: float = 180.0

## Empty is a DISC of `radius`, which is what an explosion is. Otherwise the
## blast is these STROKES instead: polylines in world units at AREA_SIZE 1.0,
## each `stroke_width` thick, laid out with +x pointing along the blast's AIM -
## so a slash mark is drawn once and turns to face wherever it was thrown from.
## Anything whose centre lies on a stroke is caught, at full damage: a cut has no
## centre to taper from, so edge_damage_share does not apply.
##
## Generic on purpose. Crossed crescents, a long wave, a claw rake or a crack in
## the floor are all the same field with other points.
@export var strokes: Array[PackedVector2Array] = []

## How wide every stroke is, in world units at AREA_SIZE 1.0 - at its START.
@export var stroke_width: float = 40.0

## How much a stroke narrows from its first point to its last, along its length:
## 0 is one width throughout, 1 ends in a POINT. A scythe's cut is wide where
## the blade bites and runs out to its tip, so a stroke is authored from the
## heel to the tip. The hurt follows the drawn width exactly.
@export_range(0.0, 1.0) var stroke_taper: float = 0.0

## Whether a strike is laid at a RANDOM turn instead of along the line from its
## wielder to its target. A scythe's cut comes FROM the mantis; the Stiltfang
## lays the same wave four times over the player, each a different way, so the
## way out is never the same twice.
@export var random_turn: bool = false

## Share of the damage still dealt at the very edge, interpolated linearly from
## the full amount at the centre. 1.0 is a flat blast that ignores distance.
##
## The taper is what makes an explosion a POSITION question rather than a radius
## question: standing at the rim has to be worth something, or the only decision
## a blast poses is whether you are inside it.
@export_range(0.0, 1.0, 0.05) var edge_damage_share: float = 0.5

## How many it may catch. 0 is everything inside, which is the normal case; a cap
## takes the NEAREST, because "the three closest" is the only reading a player
## can predict from where they are standing.
@export var max_targets: int = 0

@export_group("Damage")

## Damage at the centre before any stat is added.
@export var base_damage: float = 0.0

## Which stats feed it, and how much of each - the same table WeaponData uses,
## and the same one class for the same reason.
##
## Every entry contributes that stat's VALUE times its coefficient. There is
## deliberately no "own damage type" special case here: a blast has no weapon of
## its own to take a share of the holder's bonuses INTO, so the question that
## rule answers does not arise.
##
## Empty means all of the source's own damage type, which for the default
## ELEMENTAL is what finally makes ELEMENTAL_DAMAGE mean something.
@export var damage_scaling: Array[StatScaling] = []

@export var damage_type: StatTypes.DamageType = StatTypes.DamageType.ELEMENTAL

@export var reach: Reach = Reach.HOSTILE

## Speed given to whatever it catches, straight away from the centre. Negative
## PULLS it in.
@export var push: float = 0.0

@export_group("Timing")

## Seconds between being set off and going off. 0 is an instant, which is what
## an explosion normally is.
##
## Above 0 it is a WARNING: when the blast is a corpse's, the view plays the
## creature's EnemyData.fuse_clip on the corpse, and only then does anything get
## hurt. That is what makes a bug that bursts on death fair in a horde. The
## player's weapons aim themselves, so the player does not choose when it dies -
## and an instant burst right beside them would be damage with no move that
## helps, the same unfairness the spawn clearance rule exists to prevent.
@export var fuse_time: float = 0.0

## Seconds the blast STAYS where it went off, hurting whoever stands in it every
## `linger_interval`: a puddle, a cloud, a patch of fire. 0 is over at once.
@export var linger_time: float = 0.0
@export var linger_interval: float = 0.5

@export_group("Presentation")

## Read by the view off this resource rather than copied onto the event: a blast
## is authored content and this is one of its authored properties, exactly like
## EntityData.sprite.
@export var flash_color: Color = Color(1.0, 0.72, 0.3)

## Whether the view draws the FLASH - the disc growing to the hurt radius, the
## white-hot core and the chips. Off, the blast draws NOTHING of its own: the
## Burstback's, whose EnemyData.burst_clip already paints its flash and sparks.
## A blast that is off with no clip to stand in for it goes off unseen, which the
## validator warns about.
@export var shows_flash: bool = true


## Which stat carries a blast's damage when nothing is authored, by damage type.
## TRUE_DAMAGE is absent on purpose - it means "a flat number nothing scales",
## so a scaling stat for it would contradict its own name.
const OWN_DAMAGE_STAT: Dictionary = {
	StatTypes.DamageType.MELEE: StatTypes.Stat.MELEE_DAMAGE,
	StatTypes.DamageType.RANGED: StatTypes.Stat.RANGED_DAMAGE,
	StatTypes.DamageType.ELEMENTAL: StatTypes.Stat.ELEMENTAL_DAMAGE,
	StatTypes.DamageType.BLEED: StatTypes.Stat.BLEED_DAMAGE,
	StatTypes.DamageType.POISON: StatTypes.Stat.POISON_DAMAGE,
	StatTypes.DamageType.BURN: StatTypes.Stat.BURN_DAMAGE,
}

## Works out who is inside, hurts them, and reports what happened.
##
## Called through EntityModel.detonate() rather than directly, so that every
## explosion announces itself the same way; this half is kept here because it is
## the DATA's business how far it reaches and how hard it hits.
##
## `weapon` is the WeaponModel that set it off, when one did: its combined_stat
## is then what the blast reads, so a weapon that withholds crit or area through
## stat_inheritance withholds it here too. `inherited` is the shot that triggered
## it, whose crit outcome this one takes rather than rolling again.
##
## `power` multiplies the authored damage, and is where an effect's stack count
## arrives - a second copy of an exploding item has to be worth something.
## How far it reaches for this source, AREA_SIZE included - what a fuse draws
## before the blast has happened, and what resolve() then uses.
func radius_for(source: EntityModel, weapon: WeaponModel = null) -> float:
	var scale := area_scale(source, weapon)
	if strokes.is_empty():
		return maxf(0.0, radius * scale)
	# A stroked blast reaches as far as its furthest point plus half a stroke:
	# the circle the census is asked about, before the exact test.
	var furthest := 0.0
	for stroke in strokes:
		for point in stroke:
			furthest = maxf(furthest, point.length())
	return maxf(0.0, (furthest + stroke_width * 0.5) * scale)

## AREA_SIZE as this blast feels it - 1.0 with no source.
func area_scale(source: EntityModel, weapon: WeaponModel = null) -> float:
	if source == null:
		return 1.0
	return maxf(0.0, _stat(source, weapon, StatTypes.Stat.AREA_SIZE))

## The strokes as they land: scaled, and turned so +x lies along `aim`. Offsets
## from the centre, ready to draw or to test against.
func placed_strokes(scale: float, aim: Vector2) -> Array[PackedVector2Array]:
	var angle := aim.angle() if aim.length_squared() > 0.0 else 0.0
	var placed: Array[PackedVector2Array] = []
	for stroke in strokes:
		var turned := PackedVector2Array()
		for point in stroke:
			turned.append((point * scale).rotated(angle))
		placed.append(turned)
	return placed

## The width at every point of a placed stroke, tapering by distance along it
## rather than by point count, so unevenly spaced points still taper evenly.
## The aim a strike is laid at: `facing` - the wielder-to-target line - or,
## with `random_turn`, any direction at all, rolled on the COMBAT stream.
func laid_aim(facing: Vector2, rng: RunRandom) -> Vector2:
	if not random_turn or rng == null:
		return facing
	return Vector2.RIGHT.rotated(rng.randf_in(RunRandom.Stream.COMBAT, 0.0, TAU))

func widths_along(stroke: PackedVector2Array, scale: float) -> PackedFloat32Array:
	var widths := PackedFloat32Array()
	widths.resize(stroke.size())
	var full := stroke_width * scale
	var total := 0.0
	for i in range(1, stroke.size()):
		total += stroke[i].distance_to(stroke[i - 1])
	var run := 0.0
	for i in stroke.size():
		if i > 0:
			run += stroke[i].distance_to(stroke[i - 1])
		var along := run / total if total > 0.0 else 0.0
		widths[i] = full * (1.0 - stroke_taper * along)
	return widths

## Whether an offset from the centre lies on any stroke, at the stroke's width
## where it passes closest.
func covers(offset: Vector2, scale: float, aim: Vector2) -> bool:
	for stroke in placed_strokes(scale, aim):
		var widths := widths_along(stroke, scale)
		if stroke.size() == 1 and offset.distance_to(stroke[0]) <= widths[0] * 0.5:
			return true
		for i in range(1, stroke.size()):
			var a := stroke[i - 1]
			var b := stroke[i]
			var length_squared := a.distance_squared_to(b)
			var u := 0.0
			if length_squared > 0.0:
				u = clampf((offset - a).dot(b - a) / length_squared, 0.0, 1.0)
			var half := lerpf(widths[i - 1], widths[i], u) * 0.5
			if offset.distance_to(a.lerp(b, u)) <= half:
				return true
	return false

func resolve(
	source: EntityModel,
	at: Vector2,
	weapon: WeaponModel = null,
	inherited: ShotSnapshot = null,
	power: float = 1.0,
	aim: Vector2 = Vector2.RIGHT
) -> BlastEvent:
	var event := BlastEvent.new()
	event.blast = self
	event.source = source
	event.weapon = weapon
	event.centre = at
	event.aim = aim
	event.damage_type = damage_type
	event.power = power

	if source == null:
		return event

	event.radius = radius_for(source, weapon)
	event.area_scale = area_scale(source, weapon)

	var shot := _build_shot(source, weapon, inherited, power)
	event.amount = shot.amount
	event.is_crit = shot.is_crit

	# The census is how core/ does geometry at all. An entity that has none - a
	# model built for a test, or one whose run has gone away - simply hurts
	# nobody, rather than the caller having to check first.
	var census := source.get_census()
	if census == null or event.radius <= 0.0:
		return event

	var caught := _targets(source, census, at, event.radius)
	# A cut has no centre to be near.
	var middle := _nearest(caught, at) if strokes.is_empty() else null
	for target in caught:
		var share := 1.0
		if strokes.is_empty():
			share = _share_at(at.distance_to(target.world_position), event.radius)
		elif not covers(target.world_position - at, event.area_scale, aim):
			continue
		var blow := shot.to_damage_event(0.0, share)
		blow.from_blast = true
		blow.blast_centre = target == middle
		event.damage_dealt += target.apply_damage(blow)
		if not is_zero_approx(push):
			target.shove((target.world_position - at).normalized() * push)
		event.victims.append(target)

	return event

## Everything the blast may legitimately hurt, nearest first when it has to
## choose. Sorted only when a cap makes the order matter - a full-radius blast
## hits the same set whatever order it walks it in, and sorting a hundred
## entities per explosion for nothing is the sort of cost that only shows up
## once there are a hundred.
func _targets(
	source: EntityModel, census: WorldCensus, at: Vector2, reach_radius: float
) -> Array[EntityModel]:
	var found: Array[EntityModel] = []
	for candidate in census.entities_within(at, reach_radius, source):
		# The census answers from a cache held for the whole frame, which is what
		# makes twenty questions cost one walk - but a CHAIN of explosions all
		# happens inside one frame, so by the second one that answer already lists
		# the dead. apply_damage refuses a corpse anyway, so the damage was never
		# wrong; what was wrong is that a capped blast spent its three targets on
		# things that were already gone.
		if not candidate.is_alive:
			continue
		if _reaches(source, candidate):
			found.append(candidate)

	if max_targets <= 0 or found.size() <= max_targets:
		return found

	found.sort_custom(
		func(a: EntityModel, b: EntityModel) -> bool:
			return (
				a.world_position.distance_squared_to(at)
				< b.world_position.distance_squared_to(at)
			)
	)
	return found.slice(0, max_targets)

func _nearest(caught: Array[EntityModel], at: Vector2) -> EntityModel:
	var nearest: EntityModel = null
	for target in caught:
		if nearest == null or target.world_position.distance_squared_to(at) < nearest.world_position.distance_squared_to(at):
			nearest = target
	return nearest

func _reaches(source: EntityModel, target: EntityModel) -> bool:
	match reach:
		Reach.EVERYTHING:
			return true
		Reach.ALLIED:
			return WorldTypes.are_allied(source.faction, target.faction)
		_:
			return WorldTypes.are_hostile(source.faction, target.faction)

## Linear from full at the centre to edge_damage_share at the rim.
func _share_at(distance: float, reach_radius: float) -> float:
	if reach_radius <= 0.0:
		return 1.0
	return lerpf(1.0, edge_damage_share, clampf(distance / reach_radius, 0.0, 1.0))

## Phase 1 of damage for a blast: everything the SOURCE contributes, frozen once
## for the whole explosion.
##
## A ShotSnapshot rather than a shape of its own, because that is exactly what it
## is - one attack that lands on many targets, which is the same thing a shotgun
## blast is. Reusing it means the crit rolls once for the whole explosion, the
## falloff arithmetic is the one already written, and CALCULATE_DAMAGE effects
## reach a blast without knowing blasts exist.
func _build_shot(
	source: EntityModel, weapon: WeaponModel, inherited: ShotSnapshot, power: float
) -> ShotSnapshot:
	var shot := ShotSnapshot.new()
	shot.source = source
	shot.weapon = weapon
	shot.damage_type = damage_type
	shot.amount = _damage_from(source, weapon) * power
	shot.crit_chance = _stat(source, weapon, StatTypes.Stat.CRIT_CHANCE)
	shot.crit_multiplier = _crit_multiplier(source, weapon)

	# The weapon's own effects first, then the wielder's - the order build_shot
	# uses, so a blast and a bullet are modified in the same sequence.
	if weapon != null:
		weapon.pipeline(Hooks.Hook.CALCULATE_DAMAGE, shot)
	source.pipeline(Hooks.Hook.CALCULATE_DAMAGE, shot)

	if inherited != null:
		shot.inherit_crit(inherited)
	else:
		shot.roll_crit(source.rng, weapon, source)
	return shot

## A weapon carries the game's default doubling as a base of its own, so with one
## in the picture there is nothing to add. WITHOUT one, the blast is the weapon,
## and reading the source's bare CRIT_MULTIPLIER would find the neutral 1.0 - a
## crit worth nothing, quietly making CRIT_CHANCE inert on every exploding item.
##
## Multiplied rather than added, which is how WeaponModel.combined_stat shares a
## multiplicative stat: a holder at 1.5 gets x3, on a gun and on a grenade alike.
func _crit_multiplier(source: EntityModel, weapon: WeaponModel) -> float:
	if weapon != null:
		return weapon.combined_stat(StatTypes.Stat.CRIT_MULTIPLIER)
	return (
		StatTypes.DEFAULT_CRIT_MULTIPLIER
		* source.stats.get_stat(StatTypes.Stat.CRIT_MULTIPLIER)
	)

func _damage_from(source: EntityModel, weapon: WeaponModel) -> float:
	if damage_scaling.is_empty():
		if not OWN_DAMAGE_STAT.has(damage_type):
			return base_damage
		var own: StatTypes.Stat = OWN_DAMAGE_STAT[damage_type]
		return base_damage + _stat(source, weapon, own)

	var total := base_damage
	for scaling in damage_scaling:
		if scaling != null:
			total += _stat(source, weapon, scaling.stat) * scaling.coefficient
	return total

## A stat as the blast experiences it. Through the WEAPON when one set it off, so
## its inheritance table applies, and off the source directly otherwise.
func _stat(source: EntityModel, weapon: WeaponModel, stat: StatTypes.Stat) -> float:
	if weapon != null:
		return weapon.combined_stat(stat)
	return source.stats.get_stat(stat)

## "20 damage in a 260 radius", or "60% of Ranged Damage in a 160 radius" for a
## blast with no damage of its own, which would otherwise promise a flat 0.
## On a WEAPON it takes a share of whatever that weapon deals, so its card says that
## and not which stat: with Ranged Damage named, a machine or a Pulse Emitter would
## look as if the holder's fed it.
func describe(stacks: int = 1, weapon: WeaponData = null) -> String:
	var shares := PackedStringArray()
	if base_damage > 0.0 or damage_scaling.is_empty():
		shares.append("%d damage" % roundi(base_damage * stacks))
	for scaling in damage_scaling:
		if scaling == null or is_zero_approx(scaling.coefficient):
			continue
		if weapon != null and scaling.stat == weapon.own_damage_stat():
			shares.append("%d%% of its damage" % roundi(scaling.coefficient * 100.0))
		elif weapon == null or not weapon.damage_scaling.any(func(fed: StatScaling) -> bool: return fed.stat == scaling.stat):
			shares.append("%d%% of %s" % [
				roundi(scaling.coefficient * 100.0),
				tr("STAT_%s" % StatTypes.Stat.keys()[scaling.stat])
			])
	var text := "%s in a %d radius" % [" + ".join(shares), roundi(radius)]
	if fuse_time > 0.0:
		text += ", after %ss" % ("%.2f" % fuse_time).rstrip("0").trim_suffix(".")
	if linger_time > 0.0:
		text += ", again every %.1fs for %.1fs" % [linger_interval, linger_time]
	return text
