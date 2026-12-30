extends SceneTree

## Writes every weapon from tools/weapon_families.gd - see the head of that file.
##
##   Godot --headless --path . --script res://tools/build_weapons.gd
##   ... -- --check    writes nothing; fails when a file is not what the table says
##
## It owns content/weapons/<family>_<1-4>.tres (content/old/weapons/ for a
## family without a `build`), content/projectiles/*_shot.tres,
## content/weapon_looks/ for the families output/weapons/ has drawn, the
## shop's weapon pool, the weapon names in en.po and the table in
## docs/weapon_list.md. A family taken out of the table takes its files with it.

const WEAPONS := "res://content/weapons/"
## Families not gone through yet, see docs/builds.md. One with a `build` is.
const OLD_WEAPONS := "res://content/old/weapons/"
const SHOTS := "res://content/projectiles/"
const SHOP := "res://content/shop/default_shop.tres"
const NAMES := "res://content/locale/en.po"
const LOOKS := "res://content/weapon_looks/"
## A folder for every family that has a drawing, written by
## output/weapons/<family>/draw.cjs.
const DRAWN := "res://art/weapons/"
## Every gun shoots brass, and the star where a round lands is this colour.
const ROUND := "efb854"
const SHORT_TAIL := 64.0
const LIST := "res://docs/weapon_list.md"
const SCRATCH := "user://build_weapons.tres"
const LIST_START := "<!-- families: written by tools/build_weapons.gd -->"
const LIST_END := "<!-- end of families -->"

const TIERS := 4
const ROMAN: Array[String] = ["I", "II", "III", "IV"]
const DAMAGE_STEP := 1.55
const PRICE_STEP := 2.2
## What a tier does to the pace of a gun that is not a STREAM of shots.
const PACE_STEP := 0.93
const STREAM := 0.4

## A swing and an orbit read RANGE as a multiplier, and this is x1.
const NEUTRAL_REACH := 200.0

const KNOWN: Array[StringName] = [
	&"id", &"note", &"tags", &"dmg", &"every", &"delay", &"price", &"range", &"crit", &"crit_x", &"el", &"share", &"also",
	&"cone", &"fan", &"ring", &"spread", &"pierce", &"bounce", &"burst", &"windup", &"lead", &"heat", &"target",
	&"shot", &"shot_id", &"beam", &"swing", &"orbit", &"machine", &"strike", &"at_self", &"pulses", &"scatter",
	&"fx", &"stats", &"stats_per_tier", &"throw", &"throw_ahead", &"falloff", &"recoil", &"kick", &"look", &"build",
]

var _check_only := false
var _changed: Array[String] = []
var _problems: Array[String] = []

func _initialize() -> void:
	_check_only = OS.get_cmdline_user_args().has("--check")
	var pool: Array[WeaponData] = []
	var names := {}
	var kept := {}
	var drawn := DirAccess.get_directories_at(DRAWN)
	for family in WeaponFamilies.all():
		for key: String in family:
			if not KNOWN.has(StringName(key)):
				_problems.append("%s : no such column '%s'" % [family["id"], key])
		var shot := _shot_of(family, names, kept)
		if not drawn.has(family["id"]):
			_problems.append("%s : nobody has drawn it, see output/weapons/" % family["id"])
		var look := _look(family["id"], drawn, kept)
		var machine_look := _look(family["id"], drawn, kept, "machine")
		var gun_look := _look(family["id"], drawn, kept, "gun")
		var next: WeaponData = null
		var chain: Array[WeaponData] = []
		for tier in range(TIERS, 0, -1):
			var weapon := _weapon(family, tier, shot)
			weapon.upgrades_into = next
			if look != null:
				weapon.look = look
				weapon.icon = look.picture
			if weapon.summon != null:
				weapon.summon.look = machine_look
				weapon.summon.weapon.look = gun_look
			var folder := WEAPONS if family.has("build") else OLD_WEAPONS
			var path := folder + "%s_%d.tres" % [family["id"], tier]
			_write_resource(weapon, path)
			kept[path] = true
			names[weapon.display_key] = "%s %s" % [_title(family["id"]), ROMAN[tier - 1]]
			chain.push_front(weapon)
			next = weapon
		pool.append_array(chain)

	for id in drawn:
		if not kept.has(LOOKS + id + ".tres"):
			_problems.append("%s : is drawn, but no such family is in the table" % id)
	# Read before the stale files go: it still names them.
	var shop := load(SHOP) as ShopData
	_drop_stale(LOOKS, RegEx.create_from_string("\\.tres$"), kept)
	for folder: String in [WEAPONS, OLD_WEAPONS]:
		_drop_stale(folder, RegEx.create_from_string("_[1-4]\\.tres$"), kept)
	_drop_stale(SHOTS, RegEx.create_from_string("_shot\\.tres$"), kept)
	shop.weapon_pool = pool
	_write_resource(shop, SHOP)
	_write_names(names)
	_write_list()

	for problem in _problems:
		printerr("  ERROR  " + problem)
	print("%d families, %d weapons, %d files %s" % [
		WeaponFamilies.all().size(), pool.size(), _changed.size(), "out of date" if _check_only else "written",
	])
	quit(1 if not _problems.is_empty() or (_check_only and not _changed.is_empty()) else 0)

# --- one weapon ----------------------------------------------------------------

static func damage_at(family: Dictionary, tier: int) -> int:
	return maxi(roundi(float(family["dmg"]) * pow(DAMAGE_STEP, tier - 1)), int(family["dmg"]) + tier - 1)

## Seconds between attacks. A blow's pause, a machine's deployment and whatever is
## already a stream stay as they are.
static func pace_at(family: Dictionary, tier: int) -> float:
	if family.has("swing"):
		return family["delay"]
	var every: float = family["every"]
	if family.has("machine") or every < STREAM:
		return every
	return snappedf(every * pow(PACE_STEP, tier - 1), 0.01)

static func price_at(family: Dictionary, tier: int) -> int:
	return roundi(float(family["price"]) * pow(PRICE_STEP, tier - 1))

func _title(id: String) -> String:
	return id.capitalize().replace("Smg", "SMG")

func _weapon(family: Dictionary, tier: int, shot: ProjectileData) -> WeaponData:
	var weapon := _armed(_grown(family, tier), damage_at(family, tier), shot)
	weapon.display_key = "WEAPON_%s_%s" % [String(family["id"]).to_upper(), ROMAN[tier - 1]]
	weapon.tier = tier
	weapon.base_price = price_at(family, tier)
	weapon.firing.base_interval = pace_at(family, tier)
	weapon.tags.assign(family.get("tags", []))
	if family.has("machine"):
		var machine: Dictionary = family["machine"]
		var summon := SummonData.new()
		summon.motion = SummonData.Motion[machine["moves"]]
		summon.max_alive = machine.get("alive", 1)
		summon.lifetime = machine["lasts"]
		summon.speed = machine.get("speed", 0)
		summon.size = machine.get("size", 24)
		summon.tint = Color(machine["tint"])
		summon.weapon = _armed(machine["weapon"], damage_at(family, tier), shot)
		summon.weapon.display_key = weapon.display_key
		summon.weapon.tier = tier
		summon.weapon.base_price = weapon.base_price
		weapon.summon = summon
	return weapon

## The row with what a tier adds to its `stats`.
func _grown(family: Dictionary, tier: int) -> Dictionary:
	if not family.has("stats_per_tier"):
		return family
	var row := family.duplicate()
	row["stats"] = (family.get("stats", {}) as Dictionary).duplicate()
	for name: String in family["stats_per_tier"]:
		row["stats"][name] = snappedf(row["stats"].get(name, 0.0) + family["stats_per_tier"][name] * (tier - 1), 0.001)
	return row

## A weapon as its row describes it, before it has a name, a tier or a price.
func _armed(row: Dictionary, damage: int, shot: ProjectileData) -> WeaponData:
	var weapon := WeaponData.new()
	weapon.collider_radius = 13.0
	weapon.elemental = row.get("el", false)
	weapon.delivery = _delivery(row)
	var own := weapon.own_damage_stat()
	var melee := weapon.delivery in [WeaponData.DeliveryKind.MELEE_SWEEP, WeaponData.DeliveryKind.ORBIT]

	_stat(weapon, own, damage)
	_stat(weapon, StatTypes.Stat.RANGE, row.get("range", NEUTRAL_REACH if melee else 0.0))
	_stat(weapon, StatTypes.Stat.CRIT_CHANCE, row.get("crit", 0.05))
	_stat(weapon, StatTypes.Stat.SPREAD_ANGLE, row.get("spread", 0.0))
	_stat(weapon, StatTypes.Stat.PIERCING, row.get("pierce", 0))
	_stat(weapon, StatTypes.Stat.BOUNCING, row.get("bounce", 0))
	_stat(weapon, StatTypes.Stat.CRIT_MULTIPLIER, row.get("crit_x", 0.0))
	if row.has("heat"):
		weapon.heat_per_shot = row["heat"][0]
		_stat(weapon, StatTypes.Stat.HEAT_CAPACITY, row["heat"][1])
		_stat(weapon, StatTypes.Stat.HEAT_DISSIPATION, row["heat"][2])
	for name: String in row.get("stats", {}):
		_stat(weapon, StatTypes.Stat[name], row["stats"][name])

	if row.has("share") or row.has("also"):
		weapon.damage_scaling.append(_scaling(own, row.get("share", 1.0)))
		for name: String in row.get("also", {}):
			weapon.damage_scaling.append(_scaling(StatTypes.Stat[name], row["also"][name]))
		# A blast does not read that table but the stat itself, as it reaches the weapon.
		if row.has("share") and _explodes(row):
			weapon.stat_inheritance.append(_scaling(own, row["share"]))

	weapon.firing = _firing(row)
	weapon.spread = _spread(row)
	weapon.targeting = _targeting(row.get("target", "near"))
	weapon.attack_lead = row.get("lead", 0.0)
	weapon.recoil = row.get("recoil", 0.0)
	weapon.kick = row.get("kick", 0.0)
	if shot != null and shot.shape == ProjectileData.Shape.TRACER:
		var drawn: Array = row.get("look", _shot_look(row))
		weapon.shot_size = drawn[0]
		weapon.shot_trail = drawn[1]
	if row.has("falloff"):
		weapon.falloff_start = row["falloff"][0]
		weapon.falloff_end = row["falloff"][1]
		weapon.falloff_multiplier = row["falloff"][2]

	match weapon.delivery:
		WeaponData.DeliveryKind.PROJECTILE:
			weapon.projectile = shot
		WeaponData.DeliveryKind.BEAM:
			var line: Dictionary = row["beam"]
			weapon.beam = BeamData.new()
			weapon.beam.width = line["width"]
			weapon.beam.tint = Color(line["tint"])
			weapon.beam.jagged = line.get("jagged", false)
			weapon.beam.show_time = line.get("show", 0.12)
		WeaponData.DeliveryKind.MELEE_SWEEP:
			for blow: Dictionary in row["swing"]:
				weapon.melee_combo.append(_swing(blow))
			if row.has("throw"):
				weapon.thrown = shot
				weapon.thrown_share = row["throw"]
				weapon.thrown_ahead = row.get("throw_ahead", 0.0)
		WeaponData.DeliveryKind.ORBIT:
			var ring: Dictionary = row["orbit"]
			weapon.orbit = OrbitData.new()
			weapon.orbit.count = ring["count"]
			weapon.orbit.radius = ring["radius"]
			weapon.orbit.turns_per_second = ring["turns"]
			weapon.orbit.blade_radius = ring["size"]
			weapon.orbit.knockback = ring.get("knock", 0)
			weapon.orbit.spin = ring.get("spin", 9.0)
	if row.has("strike"):
		weapon.strikes.append(_blast(row["strike"], own, weapon.own_damage_type(), row.get("also", {})))
		weapon.strikes_at_self = row.get("at_self", false)
		weapon.strike_scatter = row.get("scatter", 0.0)
	for entry: Array in row.get("fx", []):
		weapon.innate_effects.append(_effect(entry, own, row.get("also", {})))
	return weapon

## Whether anything about it goes off with a radius: a strike, its shot, a fragment
## of that, or an effect.
static func _explodes(row: Dictionary) -> bool:
	var shot: Dictionary = row.get("shot", {})
	var fragment: Dictionary = shot["split"][2] if shot.has("split") else {}
	return row.has("strike") or shot.has("blast") or fragment.has("blast") \
		or row.get("fx", []).any(func(entry: Array) -> bool: return String(entry[0]).begins_with("blast"))

func _delivery(row: Dictionary) -> WeaponData.DeliveryKind:
	if row.has("swing"):
		return WeaponData.DeliveryKind.MELEE_SWEEP
	if row.has("beam"):
		return WeaponData.DeliveryKind.BEAM
	if row.has("orbit"):
		return WeaponData.DeliveryKind.ORBIT
	if row.has("machine"):
		return WeaponData.DeliveryKind.SUMMON
	if row.has("strike"):
		return WeaponData.DeliveryKind.GROUND_STRIKE
	return WeaponData.DeliveryKind.PROJECTILE

## Nothing is written for a stat the row leaves at nothing.
func _stat(weapon: WeaponData, stat: StatTypes.Stat, value: float) -> void:
	if is_zero_approx(value):
		return
	var modifier := StatModifier.new()
	modifier.stat = stat
	modifier.value = value
	weapon.base_stats.append(modifier)

static func _scaling(stat: StatTypes.Stat, coefficient: float) -> StatScaling:
	var scaling := StatScaling.new()
	scaling.stat = stat
	scaling.coefficient = coefficient
	return scaling

func _firing(row: Dictionary) -> FiringPattern:
	var firing: FiringPattern
	if row.has("burst"):
		var burst := FiringBurst.new()
		burst.shots_per_burst = row["burst"][0]
		burst.shot_interval = row["burst"][1]
		firing = burst
	elif row.has("windup"):
		var windup := FiringWindup.new()
		windup.spin_up_time = row["windup"][0]
		windup.spin_down_time = row["windup"][1]
		windup.min_spin_to_fire = row["windup"][2]
		windup.rate_at_full_spin = row["windup"][3]
		firing = windup
	else:
		firing = FiringInstant.new()
	firing.base_interval = row["delay"] if row.has("swing") else row["every"]
	return firing

func _spread(row: Dictionary) -> SpreadPattern:
	if row.has("cone"):
		var cone := SpreadCone.new()
		cone.count = row["cone"]
		return cone
	if row.has("fan"):
		var fan := SpreadFan.new()
		fan.count = row["fan"]
		return fan
	if row.has("ring"):
		var ring := SpreadRing.new()
		ring.count = row["ring"]
		return ring
	return SpreadSingle.new()

func _targeting(at: String) -> TargetSelector:
	if at.begins_with("no_"):
		var clean := TargetWithoutStatus.new()
		clean.status_id = at.trim_prefix("no_")
		return clean
	match at:
		"weak", "tough":
			var health := TargetByHealth.new()
			health.mode = TargetByHealth.Mode.LOWEST if at == "weak" else TargetByHealth.Mode.HIGHEST
			return health
		"far", "crowd":
			var place := TargetByPlace.new()
			place.mode = TargetByPlace.Mode.FARTHEST if at == "far" else TargetByPlace.Mode.CROWDED
			return place
		"near":
			return TargetNearest.new()
	_problems.append("no such target '%s'" % at)
	return TargetNearest.new()

func _swing(blow: Dictionary) -> SwingPattern:
	var swing := SwingPattern.new()
	swing.motion = SwingPattern.Motion[String(blow["m"]).to_upper()]
	swing.reach = blow["reach"]
	swing.hitbox_radius = blow["size"]
	var time: Array = WeaponFamilies.MOTION_TIMES[blow["m"]]
	swing.windup_time = time[0]
	swing.strike_time = time[1]
	swing.return_time = time[2]
	swing.knockback = blow.get("knock", 0)
	swing.damage_on_return = blow.get("back", false)
	swing.cleave_retained = blow.get("cleave", 1.0)
	if swing.motion == SwingPattern.Motion.GRIND:
		swing.grind_pulses = blow.get("pulses", swing.grind_pulses)
		swing.grind_turn_limit = blow.get("turn_limit", swing.grind_turn_limit)
	return swing

## `also` is the weapon's: what feeds its damage feeds its blast, by the same share.
static func _blast(row: Dictionary, own: StatTypes.Stat, type: StatTypes.DamageType, also: Dictionary = {}) -> BlastData:
	var blast := BlastData.new()
	blast.radius = row["r"]
	blast.damage_type = type
	blast.damage_scaling.append(_scaling(own, row["share"]))
	for name: String in also:
		blast.damage_scaling.append(_scaling(StatTypes.Stat[name], also[name] * row["share"]))
	blast.edge_damage_share = row.get("edge", 0.5)
	blast.fuse_time = row.get("fuse", 0.0)
	blast.push = row.get("push", 0.0)
	if row.has("linger"):
		blast.linger_time = row["linger"][0]
		blast.linger_interval = row["linger"][1]
		# The patch is the picture.
		blast.shows_flash = false
	if row.has("tint"):
		blast.flash_color = Color(row["tint"])
	return blast

func _effect(row: Array, own: StatTypes.Stat, also: Dictionary) -> DynamicEffect:
	match row[0]:
		"status":
			var status := EffectApplyStatusOnHit.new()
			status.status = load("res://content/statuses/%s.tres" % row[1])
			status.base_chance = row[2]
			status.stacks = row[3] if row.size() > 3 else 1
			return status
		"any_status":
			var drawn := EffectRandomStatusOnHit.new()
			for id: String in row[1]:
				drawn.statuses.append(load("res://content/statuses/%s.tres" % id))
			drawn.base_chance = row[2]
			return drawn
		"vs":
			var versus := EffectDamageVersusStatus.new()
			versus.status_id = row[1]
			versus.bonus = row[2]
			return versus
		"per_stack":
			var stacked := EffectDamageVersusStatus.new()
			stacked.status_id = row[1]
			stacked.bonus = 0.0
			stacked.flat_per_stack = row[2]
			stacked.most_flat = row[3]
			return stacked
		"drink":
			var drink := EffectHealWhenHittingStatus.new()
			drink.status_id = row[1]
			drink.chance = row[2]
			drink.heal_amount = row[3]
			return drink
		"chain":
			var chain := EffectChain.new()
			chain.jumps = row[1]
			chain.radius = row[2]
			chain.share = row[3]
			return chain
		"nth":
			var nth := EffectNthShot.new()
			nth.every = row[1]
			nth.multiplier = row[2]
			return nth
		"focus":
			var focus := EffectFocusDamage.new()
			focus.bonus = row[1]
			focus.max_steps = row[2]
			return focus
		"if":
			var condition := EffectConditionalDamage.new()
			condition.condition = EffectConditionalDamage.Condition[row[1]]
			condition.threshold = row[2]
			condition.bonus = row[3]
			return condition
		"armor":
			var opener := EffectConditionalDamage.new()
			opener.armor_ignored = row[1]
			return opener
		"buff":
			var buff := EffectBuffOnEvent.new()
			buff.occasion = EffectOnEvent.Occasion[row[1]]
			buff.stat = StatTypes.Stat[row[2]]
			buff.value = row[3]
			buff.duration = row[4]
			buff.max_stacks = row[5]
			buff.weapon_only = true
			if row.size() > 6:
				buff.modifier_type = StatTypes.Modifier[row[6]]
			return buff
		"cheer":
			var cheer := EffectBuffOnEvent.new()
			cheer.occasion = EffectOnEvent.Occasion[row[1]]
			cheer.stat = StatTypes.Stat[row[2]]
			cheer.value = row[3]
			cheer.duration = row[4]
			return cheer
		"reload":
			var reload := EffectReloadOnEvent.new()
			reload.occasion = EffectOnEvent.Occasion[row[1]]
			reload.chance = row[2]
			return reload
		"heal":
			var heal := EffectHealOnEvent.new()
			heal.occasion = EffectOnEvent.Occasion[row[1]]
			heal.chance = row[2]
			heal.amount = row[3]
			return heal
		"scrap":
			var scrap := EffectCurrencyOnEvent.new()
			scrap.occasion = EffectOnEvent.Occasion[row[1]]
			scrap.chance = row[2]
			scrap.amount = row[3]
			return scrap
		"blast", "blast_nth":
			var burst := EffectBlastOnEvent.new()
			burst.occasion = EffectOnEvent.Occasion[row[1]]
			if row[0] == "blast":
				burst.chance = row[2]
			else:
				burst.every = row[2]
			burst.blast = _blast(row[3], own, StatTypes.DamageType.ELEMENTAL, also)
			burst.on_the_other = true
			return burst
	_problems.append("no such effect '%s'" % row[0])
	return null

## [size, tail] of a gun's round when the table says nothing: a gun that kicks
## harder shoots a bigger one, and one of a handful is smaller than one alone.
## The tail is short on all of them; only the table makes one long.
func _shot_look(row: Dictionary) -> Array:
	var together: float = maxf(row.get("cone", 1), maxf(row.get("fan", 1), row.get("ring", 1)))
	var size := clampf((0.4 + 0.05 * row.get("kick", 12.0)) / pow(together, 0.37), 0.7, 1.3)
	return [float("%.2f" % size), SHORT_TAIL]

# --- its look --------------------------------------------------------------------

## Null for a family nobody has drawn yet, which is held as a plain barrel.
## `part` is "machine" for how what it sets down stands, "gun" for what that
## machine turns on top of itself, and empty for what is held or circles.
func _look(id: String, drawn: PackedStringArray, kept: Dictionary, part: String = "") -> WeaponLook:
	var layout := DRAWN + id + "/%s.json" % ("layout" if part.is_empty() else part)
	if not drawn.has(id) or not FileAccess.file_exists(layout):
		return null
	var at: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(layout))
	var file := LOOKS + (id if part.is_empty() else "%s_%s" % [id, part]) + ".tres"
	var look := WeaponLook.new()
	look.picture = load(DRAWN + id + "/%s.png" % ("weapon" if part.is_empty() else part))
	if look.picture == null:
		_problems.append("%s : its picture is not imported, run --import first" % id)
	look.length = at["length"]
	look.grip = Vector2(at["grip"][0], at["grip"][1])
	look.muzzle = Vector2(at["muzzle"][0], at["muzzle"][1])
	var hold := String(at["hand"]).to_upper()
	if WeaponLook.Hold.has(hold):
		look.hold = WeaponLook.Hold[hold]
	else:
		_problems.append("%s : '%s' is no way to hold a weapon" % [layout, at["hand"]])
	look.hand_offset = Vector2(at["hand_at"][0], at["hand_at"][1])
	_write_resource(look, file)
	kept[file] = true
	return look

# --- its shot --------------------------------------------------------------------

## One file for the whole family; a machine's shot is its owner's.
func _shot_of(family: Dictionary, names: Dictionary, kept: Dictionary) -> ProjectileData:
	var row: Dictionary = family["machine"]["weapon"] if family.has("machine") else family
	if not row.has("shot"):
		return load(SHOTS + "bullet.tres")
	var own := StatTypes.Stat.ELEMENTAL_DAMAGE if row.get("el", false) else StatTypes.Stat.RANGED_DAMAGE
	var id: String = family.get("shot_id", "%s_shot" % family["id"])
	var shot := _shot(row["shot"], own, "PROJ_%s" % id.to_upper(), row.get("range", 500.0), row.get("also", {}))
	names[shot.display_key] = _title(id)
	_write_resource(shot, SHOTS + id + ".tres")
	kept[SHOTS + id + ".tres"] = true
	return shot

func _shot(row: Dictionary, own: StatTypes.Stat, key: String, reach: float, also: Dictionary) -> ProjectileData:
	var shot := ProjectileData.new()
	shot.display_key = key
	shot.collider_radius = row["size"]
	shot.speed = row["speed"]
	shot.shape = ProjectileData.Shape[row.get("shape", "ORB")]
	shot.tint = Color(row.get("tint", ROUND if shot.shape == ProjectileData.Shape.TRACER else "ffc070"))
	shot.length = row.get("length", 0)
	shot.homing_turn = row.get("homing", 0)
	shot.returns = row.get("back", false)
	shot.wall_bounces = row.get("walls", 0)
	shot.rest_time = row.get("rest", 0.0)
	shot.bursts_at_end = row.get("end", false)
	shot.pulse_interval = row.get("pulse", 0.0)
	shot.knockback = row.get("knock", 0)
	shot.charge_time = row.get("charge", 0.0)
	shot.damage_retained_on_pierce = row.get("keep_pierce", 0.8)
	shot.damage_retained_on_bounce = row.get("keep_bounce", 1.0)
	shot.expires_at_range = shot.homing_turn <= 0.0 and shot.wall_bounces <= 0
	# Twice its range is room for items that lengthen it.
	shot.lifetime = row.get("life", snappedf(reach * 2.0 / shot.speed + 0.5, 0.1))
	if row.has("blast"):
		var burst := EffectBlast.new()
		burst.trigger = EffectBlast.Trigger.ON_IMPACT
		burst.blast = _blast(row["blast"], own, StatTypes.DamageType.ELEMENTAL, also)
		shot.innate_effects.append(burst)
	if row.has("split"):
		shot.split_count = row["split"][0]
		shot.split_share = row["split"][1]
		shot.split_into = _shot(row["split"][2], own, key, reach, also)
	return shot

# --- files -----------------------------------------------------------------------

func _write_resource(resource: Resource, path: String) -> void:
	resource.take_over_path(path)
	var failed := ResourceSaver.save(resource, SCRATCH)
	if failed != OK:
		_problems.append("%s : cannot be saved, error %d" % [path, failed])
		return
	_write(path, _tidy(FileAccess.get_file_as_string(SCRATCH)))

## The engine gives every part a random id and every file a random uid, which
## would make each run rewrite each file.
func _tidy(text: String) -> String:
	text = text.replace("\r\n", "\n")
	text = RegEx.create_from_string(" uid=\"uid://[^\"]*\"").sub(text, "", true)
	var counts := {}
	for found in RegEx.create_from_string("\\[(ext|sub)_resource [^\\n]* ?id=\"([^\"]+)\"\\]").search_all(text):
		var kind := found.get_string(1)
		counts[kind] = int(counts.get(kind, 0)) + 1
		var old := found.get_string(2)
		var fresh := "%s_%d" % [kind, counts[kind]]
		var call_name := "ExtResource" if kind == "ext" else "SubResource"
		text = text.replace("id=\"%s\"]" % old, "id=\"%s\"]" % fresh)
		text = text.replace("%s(\"%s\")" % [call_name, old], "%s(\"%s\")" % [call_name, fresh])
	return text

func _write(path: String, text: String) -> void:
	if FileAccess.file_exists(path) and FileAccess.get_file_as_string(path) == text:
		return
	_changed.append(path)
	if _check_only:
		print("  out of date: " + path)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _drop_stale(folder: String, ours: RegEx, kept: Dictionary) -> void:
	for name in DirAccess.get_files_at(folder):
		if ours.search(name) == null or kept.has(folder + name):
			continue
		_changed.append(folder + name)
		print("  not in the table: " + folder + name)
		if not _check_only:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(folder + name))

## Tier names end in a numeral, which is how the old ones are found.
func _write_names(names: Dictionary) -> void:
	var text := FileAccess.get_file_as_string(NAMES)
	var old := RegEx.create_from_string(
		"msgid \"(WEAPON_[A-Z0-9_]+_(?:I|II|III|IV)|PROJ_[A-Z0-9_]+_SHOT|PROJ_SLAG_CHARGE)\"\\nmsgstr \"[^\"]*\"\\n\\n?"
	)
	text = old.sub(text, "", true).strip_edges(false, true) + "\n"
	for key: String in names:
		text += "\nmsgid \"%s\"\nmsgstr \"%s\"\n" % [key, names[key]]
	_write(NAMES, text)

func _write_list() -> void:
	var text := FileAccess.get_file_as_string(LIST)
	var from := text.find(LIST_START)
	var to := text.find(LIST_END)
	if from < 0 or to < 0:
		_problems.append(LIST + " : the markers round the table are gone")
		return
	var rows := LIST_START + "\n"
	for theme in WeaponFamilies.THEMES:
		rows += "\n### %s (%d)\n\n| family | damage, tiers I-IV | every | price I | what it is |\n|---|---|---|---|---|\n" % [
			theme[0], (theme[1] as Array).size(),
		]
		for family: Dictionary in theme[1]:
			var damage: Array[String] = []
			for tier in range(1, TIERS + 1):
				damage.append(str(damage_at(family, tier)))
			rows += "| %s | %s | %s s | %d | %s |\n" % [
				_title(family["id"]), " / ".join(damage), _pace(family), family["price"], family["note"],
			]
	_write(LIST, text.substr(0, from) + rows + "\n" + text.substr(to))

func _pace(family: Dictionary) -> String:
	var row: Dictionary = family["machine"]["weapon"] if family.has("machine") else family
	if not row.has("swing"):
		return EntryLines.number(row["every"])
	return EntryLines.number(snappedf(_weapon_pace(row), 0.01))

## A blow and the pause after it, averaged over a combo.
func _weapon_pace(row: Dictionary) -> float:
	var total := 0.0
	for blow: Dictionary in row["swing"]:
		for part: float in WeaponFamilies.MOTION_TIMES[blow["m"]]:
			total += part
	return row["delay"] + total / (row["swing"] as Array).size()
