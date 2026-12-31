class_name EntryLines

## What a weapon, an item or a character SAYS about itself, as lines a card can
## draw - and nothing about how they are drawn.
##
## Derived from the authored numbers, never written per item: a hand-written
## description drifts from the numbers the moment somebody retunes one, and at a
## few hundred items it drifts silently. Kept apart from ShopPanel because it
## touches no Node and is therefore the half that can be tested headless.

enum Tone { PLAIN, DIM, GOOD, BAD }

## One word or number. `stat` puts that stat's icon with it; a CHIP boxes the
## two together, which is how "50% of your ranged damage" is written: 50% and a
## picture.
class Part extends RefCounted:
	var text: String = ""
	var tone: Tone = Tone.PLAIN
	var stat: int = -1
	var chip: bool = false

	func _init(p_text: String, p_tone: Tone = Tone.PLAIN, p_stat: int = -1, p_chip: bool = false) -> void:
		text = p_text
		tone = p_tone
		stat = p_stat
		chip = p_chip

## Either a row of parts, or one paragraph of prose.
class Line extends RefCounted:
	var parts: Array[Part] = []
	var prose: String = ""

static func build(entry: ShopEntryData, sheet: StatSheet) -> Array[Line]:
	var lines: Array[Line] = []
	if entry == null:
		return lines

	if entry is WeaponData:
		_add_weapon(lines, entry as WeaponData, sheet)
		return lines

	var character := entry as CharacterData
	if character != null and not character.description_key.is_empty():
		lines.append(_prose(TranslationServer.translate(character.description_key)))

	for modifier in entry.modifiers():
		if modifier != null:
			lines.append(_modifier_line(modifier, sheet))
	_add_effects(lines, entry.effects(), entry)
	var item := entry as ItemData
	if item != null and item.max_copies > 0:
		lines.append(_row("Limit", str(item.max_copies)))
	return lines

# --- a chassis in the lobby ------------------------------------------------

## What a chassis TRADES, and nothing else: its prose, the stats that differ
## from the roster's baseline, and its abilities. A panel then says "tougher,
## slower, one weapon fewer" rather than listing six numbers of which four are
## the same on every character.
##
## Deliberately NOT computed from effective stat values. A holder's PERCENT is
## applied to their WEAPONS - Riveter's -15% RANGED_DAMAGE sits on a base of
## zero and would compare equal to the baseline - so the comparison is between
## the authored POOLS, which is also where the sign the player cares about is.
static func build_trades(character: CharacterData, baseline: CharacterData, sheet: StatSheet) -> Array[Line]:
	var lines: Array[Line] = []
	if character == null or sheet == null:
		return lines
	if not character.description_key.is_empty():
		lines.append(_prose(TranslationServer.translate(character.description_key)))

	var mine := _Pools.new(character)
	var theirs := _Pools.new(baseline)
	var spoken := lines.size()
	# In the STAT SHEET's order: a stat authored later appears here without any
	# screen being touched.
	for meta in sheet.visible_sorted():
		for change: Array in [
			[StatTypes.Modifier.FLAT, mine.additive_of(meta.stat) - theirs.additive_of(meta.stat)],
			[StatTypes.Modifier.PERCENT, mine.percent_of(meta.stat) - theirs.percent_of(meta.stat)],
		]:
			var delta: float = change[1]
			if is_zero_approx(delta):
				continue
			var modifier := StatModifier.new()
			modifier.stat = meta.stat
			modifier.modifier_type = change[0]
			modifier.value = delta
			lines.append(_modifier_line(modifier, sheet))
	_add_effects(lines, character.effects(), character)

	if lines.size() == spoken:
		# The baseline itself, and every future chassis that trades nothing. An
		# empty block reads as a screen that failed to load.
		var line := Line.new()
		line.parts.append(Part.new("No trades - the standard frame", Tone.DIM))
		lines.append(line)
	return lines

## One chassis's authored modifiers, gathered per stat.
##
## BASE and FLAT are summed because both are in the stat's own unit and both
## move it by adding; PERCENT is kept apart because it scales instead. That is
## the same split WeaponModel makes when a holder's stats reach a weapon, and
## keeping it here means a -15% and a +15 never cancel into nothing.
##
## MULT is deliberately absent. Its neutral is 1.0, so a difference of two
## multipliers is not a quantity of the stat and cannot be rendered as one -
## nothing authored uses it on a character, and folding it in would be a lie the
## day something does.
class _Pools:
	var _additive: Dictionary = {}
	var _percent: Dictionary = {}

	func _init(character: CharacterData) -> void:
		if character == null:
			return

		var modifiers := character.base_stats.duplicate()
		modifiers.append_array(character.slot_modifiers())

		for modifier in modifiers:
			if modifier == null:
				continue
			if modifier.modifier_type == StatTypes.Modifier.PERCENT:
				_percent[modifier.stat] = percent_of(modifier.stat) + modifier.value
			elif modifier.modifier_type != StatTypes.Modifier.MULT:
				_additive[modifier.stat] = additive_of(modifier.stat) + modifier.value

	func additive_of(stat: StatTypes.Stat) -> float:
		var value: float = _additive.get(stat, 0.0)
		return value

	func percent_of(stat: StatTypes.Stat) -> float:
		var value: float = _percent.get(stat, 0.0)
		return value

# --- weapons ---------------------------------------------------------------

static func _add_weapon(lines: Array[Line], weapon: WeaponData, sheet: StatSheet) -> void:
	# What a machine hits with is its own weapon's.
	var machine := weapon.summon.weapon if weapon.summon != null else null
	var hitting := machine if machine != null else weapon
	lines.append(_damage_line(hitting))
	if weapon.firing != null:
		lines.append(_row("Attack every", "%ss" % number(snappedf(weapon.attack_interval(), 0.01))))
	if weapon.heat_per_shot > 0.0:
		var capacity := _own_base(weapon, StatTypes.Stat.HEAT_CAPACITY)
		lines.append(_prose("Overheats after %d shots" % ceili(capacity / weapon.heat_per_shot)))
	if weapon.delivery == WeaponData.DeliveryKind.MELEE_SWEEP and not weapon.melee_combo.is_empty():
		# A blade's RANGE is a multiplier on the swing's own reach, not a distance.
		lines.append(_row("Range", number(roundf(
			weapon.melee_combo[0].reach * _own_base(weapon, StatTypes.Stat.RANGE) / Weapon.MELEE_RANGE_NEUTRAL
		))))

	for modifier in hitting.modifiers():
		if modifier == null or modifier.stat == hitting.own_damage_stat():
			continue
		if modifier.stat == StatTypes.Stat.RANGE and hitting.delivery in NO_DISTANCE:
			continue
		var meta := sheet.metadata_for(modifier.stat) if sheet != null else null
		# Heat and spread are kept off every stat list, and a card is one.
		if meta == null or not meta.visible_in_ui:
			continue
		var value := (
			meta.format_value(modifier.value) if modifier.modifier_type == StatTypes.Modifier.BASE
			else meta.format_modifier(modifier.modifier_type, modifier.value)
		)
		lines.append(_row(TranslationServer.translate(meta.display_key), value))

	for scaling in weapon.stat_inheritance:
		# Its own damage is the chip on the first line already.
		if scaling == null or scaling.stat == weapon.own_damage_stat():
			continue
		var line := _row("Uses only", "")
		line.parts.append(_share(scaling))
		lines.append(line)

	for text in _delivery_text(weapon):
		lines.append(_prose(text))
	_add_effects(lines, weapon.effects(), weapon)
	if machine != null:
		for text in _delivery_text(machine):
			lines.append(_prose(text))
		_add_effects(lines, machine.effects(), machine)
	# What the shot does where it lands is authored on the PROJECTILE, but the
	# player is buying the weapon.
	if weapon.projectile != null:
		_add_effects(lines, weapon.projectile.innate_effects, weapon)

## Deliveries whose RANGE is a multiplier or means nothing, not a distance.
const NO_DISTANCE: Array = [
	WeaponData.DeliveryKind.MELEE_SWEEP, WeaponData.DeliveryKind.ORBIT,
]

## From this much a blow throws an enemy away. Less only makes it stagger, as every
## heavy weapon does, and is not worth a line.
const KNOCKS_BACK := 600.0

## What the weapon does that no stat and no effect says: at whom it aims, how
## its shot flies, or what it is when it is not a shot.
static func _delivery_text(weapon: WeaponData) -> Array[String]:
	var texts: Array[String] = []
	var aim := weapon.targeting.describe() if weapon.targeting != null else ""
	if not aim.is_empty():
		texts.append(aim)
	if weapon.falloff_end > weapon.falloff_start:
		texts.append("Full damage within %s, %s%% beyond %s" % [
			number(weapon.falloff_start), number(weapon.falloff_multiplier * 100.0), number(weapon.falloff_end)
		])
	if weapon.delivery == WeaponData.DeliveryKind.MELEE_SWEEP and not weapon.melee_combo.is_empty() \
			and weapon.melee_combo.all(func(blow: SwingPattern) -> bool: return blow != null and blow.knockback >= KNOCKS_BACK):
		texts.append("Knocks enemies back")
	match weapon.delivery:
		WeaponData.DeliveryKind.PROJECTILE:
			if weapon.projectile != null:
				texts.append_array(_flight_text(weapon.projectile))
		WeaponData.DeliveryKind.BEAM:
			if weapon.elemental:
				texts.append("Hits the instant it fires")
			else:
				texts.append("A beam: hits the instant it fires")
		WeaponData.DeliveryKind.ORBIT:
			if weapon.orbit != null:
				texts.append("%d blades circle you" % weapon.orbit.count if weapon.orbit.count > 1 else "A weight circles you")
		WeaponData.DeliveryKind.SUMMON:
			if weapon.summon != null:
				texts.append(weapon.summon.describe())
	if weapon.thrown != null and weapon.thrown_ahead > 0.0:
		texts.append("A blow that lands sends a bar straight ahead for %d%% damage" % roundi(weapon.thrown_share * 100.0))
	elif weapon.thrown != null:
		texts.append("A blow that lands throws a spike at a random other enemy for %d%% damage" % roundi(weapon.thrown_share * 100.0))
	for strike in weapon.strikes:
		if strike == null:
			continue
		if weapon.strikes_at_self:
			texts.append("Pulses round you for " + strike.describe(1, weapon))
		elif weapon.delivery == WeaponData.DeliveryKind.MELEE_SWEEP:
			texts.append("Slams for " + strike.describe(1, weapon))
		else:
			texts.append("Strikes the ground for " + strike.describe(1, weapon))
		if not is_zero_approx(strike.push):
			texts.append("Pulls enemies in" if strike.push < 0.0 else "Throws enemies back")
		# A cycle of the same blow in other shapes reads as one.
		break
	return texts

static func _flight_text(shot: ProjectileData) -> Array[String]:
	var texts: Array[String] = []
	if shot.homing_turn > 0.0:
		texts.append("Seeks its target")
	if shot.returns:
		texts.append("Comes back, hitting again")
	if shot.wall_bounces > 0:
		texts.append("Rebounds off walls %d times" % shot.wall_bounces)
	if shot.rest_time > 0.0:
		texts.append("Lies in wait for %ss" % number(shot.rest_time))
	if shot.split_into != null and shot.split_count > 0:
		texts.append("Bursts into %d fragments for %d%% damage" % [shot.split_count, roundi(shot.split_share * 100.0)])
	if shot.damage_retained_on_bounce > 1.0:
		texts.append("+%d%% damage per ricochet" % roundi((shot.damage_retained_on_bounce - 1.0) * 100.0))
	if shot.damage_retained_on_pierce > 1.0:
		texts.append("+%d%% damage per enemy pierced, up to +%d%%" % [
			roundi((shot.damage_retained_on_pierce - 1.0) * 100.0), roundi((ProjectileData.MOST_RETAINED - 1.0) * 100.0)
		])
	if not is_zero_approx(shot.knockback):
		texts.append("Pulls enemies in" if shot.knockback < 0.0 else "Knocks enemies back")
	return texts

## "Damage 5x4 [50% (icon)] [10% (icon)]": what the weapon hits for on its own,
## how many times in one attack, and which of the holder's stats feed it.
static func _damage_line(weapon: WeaponData) -> Line:
	var own := weapon.own_damage_stat()
	var amount := _own_base(weapon, own)
	var count := weapon.hits_per_attack()
	var line := _row("Damage", number(amount) + ("x%d" % count if count > 1 else ""))

	# An empty table means "all of my own damage type" - see damage_scaling.
	if weapon.damage_scaling.is_empty():
		line.parts.append(Part.new("100%", Tone.GOOD, own, true))
	for scaling in weapon.damage_scaling:
		if scaling != null and not is_zero_approx(scaling.coefficient):
			line.parts.append(_share(scaling))
	return line

static func _own_base(weapon: WeaponData, stat: StatTypes.Stat) -> float:
	var total := 0.0
	for modifier in weapon.modifiers():
		if (
			modifier != null and modifier.stat == stat
			and modifier.modifier_type in [StatTypes.Modifier.BASE, StatTypes.Modifier.FLAT]
		):
			total += modifier.value
	return total

static func _share(scaling: StatScaling) -> Part:
	return Part.new(
		number(scaling.coefficient * 100.0) + "%",
		Tone.GOOD if scaling.coefficient > 0.0 else Tone.BAD, scaling.stat, true
	)

# --- pieces ----------------------------------------------------------------

## Green when it helps and red when it hurts, and which is which is the stat's
## own answer rather than the sign's: less spread is an improvement.
static func _modifier_line(modifier: StatModifier, sheet: StatSheet) -> Line:
	var meta := sheet.metadata_for(modifier.stat) if sheet != null else null
	var line := Line.new()
	if meta == null:
		line.parts = [Part.new(str(modifier.value), Tone.PLAIN, modifier.stat)]
		return line
	line.parts = [
		Part.new(
			meta.format_modifier(modifier.modifier_type, modifier.value),
			Tone.GOOD if meta.is_improvement(modifier.value) else Tone.BAD, modifier.stat
		),
		Part.new(TranslationServer.translate(meta.display_key)),
	]
	return line

static func _add_effects(lines: Array[Line], effects: Array[DynamicEffect], source: Variant) -> void:
	for effect in effects:
		if effect != null:
			# One stack, because one copy is what a card sells.
			lines.append(_prose(effect.describe(EffectInstance.new(effect, source, 1))))

static func _row(label: String, value: String) -> Line:
	var line := Line.new()
	line.parts.append(Part.new(label, Tone.DIM))
	if not value.is_empty():
		line.parts.append(Part.new(value))
	return line

static func _prose(text: String) -> Line:
	var line := Line.new()
	line.prose = text
	return line

static func number(value: float) -> String:
	return ("%.2f" % value).rstrip("0").trim_suffix(".")
