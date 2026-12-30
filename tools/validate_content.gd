extends SceneTree

## Content file validator:
##   godot --headless --path . --script res://tools/validate_content.gd
##
## At the target scale (hundreds of .tres files) Godot will NOT complain when a
## file points at a deleted effect or carries a stat outside the enum - it just
## loads null and something quietly fails to work halfway through a wave.
## This catches that in a second, before it ever reaches the game.

const CONTENT_ROOT := "res://content"

var _errors: Array[String] = []
var _warnings: Array[String] = []
var _checked: int = 0
## Filled while reading, compared by _validate_mound_release() at the end.
var _burrow_release_frames: Dictionary = {}   # path -> release_frame
var _mound_frames: Dictionary = {}            # "floor mound N" -> frame count

func _initialize() -> void:
	print("=== CONTENT VALIDATION ===\n")

	for path in _collect_resources(CONTENT_ROOT):
		_validate(path)

	_validate_mound_release()
	_validate_tags_name_real_classes()
	_validate_characters_are_reachable()
	_validate_keys_are_translated()
	_validate_source_is_english()
	_validate_prose_is_english()
	_validate_asset_names()

	for warning in _warnings:
		print("  WARN   %s" % warning)
	for error in _errors:
		printerr("  ERROR  %s" % error)

	print("\nChecked %d files: %d errors, %d warnings" % [_checked, _errors.size(), _warnings.size()])
	quit(1 if not _errors.is_empty() else 0)

## CLAUDE.md's first rule is that everything in the codebase is in English while
## the conversation around it is in Polish, and that rule was broken by eight UI
## strings before anybody noticed.
##
## PARTIAL on purpose, and worth being honest about: it catches non-ASCII, which
## means it finds any Polish word carrying a diacritic and misses one that does
## not. A word blacklist would be the other half and would go stale the day
## somebody writes a new word. Half a guard on an explicit rule still beats
## none, because the accented half is also the half that breaks fonts and
## encodings.
##
## Note it necessarily applies to this file too: an example of a bad string
## written out here would fail the check it describes.
const SOURCE_ROOTS: PackedStringArray = ["res://core", "res://scenes", "res://tools", "res://tests"]

func _validate_source_is_english() -> void:
	for root in SOURCE_ROOTS:
		for path in _collect_scripts(root):
			var text := FileAccess.get_file_as_string(path)
			for index in text.length():
				var code := text.unicode_at(index)
				if code > 127:
					_errors.append(
						"%s : non-ASCII character '%s' - the codebase is English"
						% [path, char(code)]
					)
					break

## The same rule for everything that is not code: documents, authored content
## and the art generators. Those may legitimately use typographic characters
## (an em dash, a multiplication sign), so this does not demand ASCII - it looks
## for the letters only Polish has. Two documents were written in Polish before
## this existed and nothing noticed.
const PROSE_ROOTS: PackedStringArray = ["res://docs", "res://content", "res://output"]
const PROSE_FILES: PackedStringArray = ["res://CLAUDE.md", "res://AGENTS.md"]
const PROSE_EXTENSIONS: PackedStringArray = ["md", "tres", "po", "cjs", "js", "gpl", "svg"]

## Written as code points, because this file is held to ASCII itself.
const POLISH_LETTERS: PackedInt32Array = [
	0x0105, 0x0107, 0x0119, 0x0142, 0x0144, 0x00F3, 0x015B, 0x017A, 0x017C,
	0x0104, 0x0106, 0x0118, 0x0141, 0x0143, 0x00D3, 0x015A, 0x0179, 0x017B,
]

func _validate_prose_is_english() -> void:
	var paths := PackedStringArray(PROSE_FILES)
	for root in PROSE_ROOTS:
		paths.append_array(_collect_files(root, PROSE_EXTENSIONS))
	for path in paths:
		if not FileAccess.file_exists(path):
			continue
		var text := FileAccess.get_file_as_string(path)
		for index in text.length():
			if POLISH_LETTERS.has(text.unicode_at(index)):
				_errors.append("%s : Polish letter '%s' - the repository is English"
					% [path, char(text.unicode_at(index))])
				break

## Every file and folder name under these roots is snake_case: lower case,
## digits and underscores, dots only before extensions. Generators had started
## writing `walk-side-wave.png` beside `hand_back.png`, and a name is the one
## part of an asset that every reference repeats, so drift there multiplies.
const ASSET_ROOTS: PackedStringArray = ["res://art", "res://content", "res://output"]

## Names a TOOL dictates rather than us: npm writes its lockfile under this name
## and refuses any other, so renaming it is not an option.
const NAMES_FROM_TOOLS: PackedStringArray = ["package-lock.json"]

## Folders that are installed rather than authored - the art toolchain's
## packages in output/node_modules. Gitignored, so nothing in them is ours, and
## every name and README inside belongs to somebody else.
const INSTALLED_DIRS: PackedStringArray = ["node_modules"]

func _validate_asset_names() -> void:
	# A leading dot is allowed for engine markers such as .gdignore.
	var pattern := RegEx.create_from_string("^\\.?[a-z0-9_]+(\\.[a-z0-9_]+)*$")
	for root in ASSET_ROOTS:
		for path in _collect_files(root, PackedStringArray(), true):
			if NAMES_FROM_TOOLS.has(path.get_file()):
				continue
			if pattern.search(path.get_file()) == null:
				_errors.append("%s : not snake_case - asset names are lower_case_with_underscores" % path)

## Every file under dir_path whose extension is listed (all files when the list
## is empty), plus the folders themselves when with_dirs is set.
func _collect_files(dir_path: String, extensions: PackedStringArray, with_dirs: bool = false) -> PackedStringArray:
	var found := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			if INSTALLED_DIRS.has(entry):
				entry = dir.get_next()
				continue
			if with_dirs:
				found.append(full)
			found.append_array(_collect_files(full, extensions, with_dirs))
		elif extensions.is_empty() or extensions.has(entry.get_extension()):
			found.append(full)
		entry = dir.get_next()
	dir.list_dir_end()
	return found

func _collect_scripts(dir_path: String) -> PackedStringArray:
	var found := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found

	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			found.append_array(_collect_scripts(full))
		elif entry.ends_with(".gd"):
			found.append(full)
		entry = dir.get_next()
	dir.list_dir_end()
	return found

func _collect_resources(dir_path: String) -> PackedStringArray:
	var found := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found

	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			found.append_array(_collect_resources(full))
		elif entry.ends_with(".tres"):
			found.append(full)
		entry = dir.get_next()
	dir.list_dir_end()
	return found

func _validate(path: String) -> void:
	_checked += 1
	var resource := load(path)
	if resource == null:
		_errors.append("%s : cannot be loaded" % path)
		return

	# Read GENERICALLY rather than per type. Every player-facing string in
	# content/ is a translation key on some resource, and chasing them type by
	# type means the next content type quietly opts out of being checked.
	for field in ["display_key", "description_key"]:
		var value: Variant = resource.get(field)
		if value is String and not (value as String).is_empty():
			_used_keys[value as String] = path

	if resource is ItemData:
		_validate_item(path, resource)
	elif resource is WaveTable:
		_validate_wave_table(path, resource)
	elif resource is StatSheet:
		_validate_stat_sheet(path, resource)
	elif resource is StatMetadata:
		_validate_stat_metadata(path, resource)
	elif resource is StatusEffect:
		_validate_status(path, resource)
	elif resource is ShopData:
		_validate_shop(path, resource)
	elif resource is WaveModifier:
		_validate_wave_modifier(path, resource)
	elif resource is SpawnPattern:
		_validate_spawn_pattern(path, resource)
	elif resource is WeaponLook:
		_validate_weapon_look(path, resource)
	elif resource is WeaponData:
		_validate_weapon(path, resource)
	elif resource is WeaponClassData:
		_validate_weapon_class(path, resource)
	elif resource is WeaponClassSet:
		_validate_weapon_class_set(path, resource)
	elif resource is CharacterSet:
		_validate_character_set(path, resource)
	elif resource is PickupData:
		_validate_pickup(path, resource)
	elif resource is AppearanceData:
		_validate_appearance(path, resource)
	elif resource is AppearanceLayer:
		_validate_layers(path, [resource])
	elif resource is FlipbookData:
		_validate_flipbook(path, resource)
	elif resource is CharacterData:
		_validate_character(path, resource)
	elif resource is FloorData:
		_validate_mounds(path, (resource as FloorData).mounds)
		_validate_walls(path, (resource as FloorData).walls)
	elif resource is WorldData:
		_validate_entity(path, resource)
		_validate_world(path, resource)
	elif resource is EntityData:
		_validate_entity(path, resource)
	else:
		_warnings.append("%s : unrecognised resource type (%s)" % [path, resource.get_class()])

## A floor is stretched over the arena, so a missing one draws nothing and one
## of another shape draws squashed - both load without a word.
func _validate_world(path: String, world: WorldData) -> void:
	for i in world.floor_paths.size():
		var floor_data := load(world.floor_paths[i]) as FloorData
		if floor_data == null or floor_data.texture == null:
			_errors.append("%s : floor_paths[%d] has no texture" % [path, i])
			continue
		var texture := floor_data.texture
		var image_aspect := float(texture.get_width()) / float(texture.get_height())
		var arena_aspect := world.base_extents.x / world.base_extents.y
		if absf(image_aspect - arena_aspect) > 0.01:
			_warnings.append("%s : floor_paths[%d] is %dx%d, not the arena's shape, so it draws stretched"
				% [path, i, texture.get_width(), texture.get_height()])

## Catches weapons that load fine and then silently do nothing - the delivery
## kind and its payload have to agree.
func _validate_weapon(path: String, weapon: WeaponData) -> void:
	_validate_entity(path, weapon)

	_validate_upgrade_chain(path, weapon)
	if weapon.kick < 0.0:
		_errors.append("%s : negative kick throws the gun forwards" % path)
	if weapon.shot_size <= 0.0 or weapon.shot_trail < 0.0:
		_errors.append("%s : a shot needs a positive shot_size and no negative shot_trail" % path)

	_note_tags(path, weapon.tags)

	# A null entry in either table is silently skipped at runtime, so a deleted
	# resource turns into a weapon that quietly stops caring about a stat.
	var valid_stats := StatTypes.Stat.values()
	for i in weapon.damage_scaling.size():
		var scaling: StatScaling = weapon.damage_scaling[i]
		if scaling == null:
			_errors.append("%s : damage_scaling[%d] is null (deleted resource?)" % [path, i])
		elif not valid_stats.has(scaling.stat):
			_errors.append("%s : damage_scaling[%d] names a stat outside the enum" % [path, i])

	for i in weapon.stat_inheritance.size():
		var scaling: StatScaling = weapon.stat_inheritance[i]
		if scaling == null:
			_errors.append("%s : stat_inheritance[%d] is null (deleted resource?)" % [path, i])
		elif not valid_stats.has(scaling.stat):
			_errors.append("%s : stat_inheritance[%d] names a stat outside the enum" % [path, i])

	# Withholding a MULTIPLICATIVE stat is expressed as a share of the holder's
	# deviation from neutral, so a share is a proportion. Above 1 it amplifies,
	# which is legal; below 0 on a multiplier inverts the holder's bonus into a
	# penalty, which is almost certainly a typo rather than a design.
	for scaling in weapon.stat_inheritance:
		if scaling != null and scaling.coefficient < 0.0 and StatTypes.is_multiplicative(scaling.stat):
			_warnings.append(
				"%s : inherits a NEGATIVE share of %s, so its holder's bonus becomes a penalty"
				% [path, StatTypes.Stat.keys()[scaling.stat]]
			)

	if weapon.firing == null:
		_errors.append("%s : weapon has no firing pattern, it will never attack" % path)
	if weapon.targeting == null:
		_errors.append("%s : weapon has no target selector, it will never find anything" % path)

	# A lead-in is taken inside the interval; one as long as the interval starts
	# again the moment a shot is gone and quietly lowers the rate of fire.
	if weapon.attack_lead < 0.0:
		_errors.append("%s : negative attack_lead" % path)
	elif weapon.attack_lead > 0.0 and weapon.firing != null and weapon.attack_lead >= weapon.firing.base_interval:
		_warnings.append(
			"%s : its attack winds up for %.2fs, not shorter than the %.2fs firing interval - attacks are skipped"
			% [path, weapon.attack_lead, weapon.firing.base_interval]
		)

	match weapon.delivery:
		WeaponData.DeliveryKind.PROJECTILE:
			if weapon.projectile == null:
				_errors.append("%s : PROJECTILE delivery with no projectile data" % path)
			if not weapon.melee_combo.is_empty():
				_warnings.append("%s : melee_combo set on a projectile weapon, it is ignored" % path)
			# A charged shot blocks the next one until it lets go, so a charge
			# longer than the interval quietly lowers the rate of fire - the
			# same trap as a swing that outlasts it. Attack speed shortens both
			# alike, so neutral speed is the case to check.
			if weapon.projectile != null and weapon.firing != null \
					and weapon.projectile.charge_time >= weapon.firing.base_interval:
				_warnings.append(
					"%s : its shot charges for %.2fs, not shorter than the %.2fs firing interval - attacks are skipped"
					% [path, weapon.projectile.charge_time, weapon.firing.base_interval]
				)
		WeaponData.DeliveryKind.MELEE_SWEEP:
			if weapon.melee_combo.is_empty():
				_errors.append("%s : MELEE_SWEEP delivery with an empty melee_combo" % path)
			for i in weapon.melee_combo.size():
				var swing: SwingPattern = weapon.melee_combo[i]
				if swing == null:
					_errors.append("%s : melee_combo[%d] is null" % [path, i])
				elif swing.strike_time <= 0.0:
					_errors.append("%s : melee_combo[%d] has no strike time, it is never live" % [path, i])
				elif swing.windup_time < 0.0 or swing.return_time < 0.0:
					_errors.append("%s : melee_combo[%d] has a negative phase time" % [path, i])
				elif swing.reach <= 0.0:
					_errors.append("%s : melee_combo[%d] has no reach, it can never connect" % [path, i])
		WeaponData.DeliveryKind.GROUND_STRIKE:
			if weapon.strikes.is_empty():
				_errors.append("%s : GROUND_STRIKE delivery with no strikes, it never lays one" % path)
			if weapon.strike_scatter < 0.0:
				_errors.append("%s : strike_scatter is negative" % path)
			for i in weapon.strikes.size():
				var strike: BlastData = weapon.strikes[i]
				_validate_blast(path, "strikes[%d]" % i, strike)
				# A strike with no fuse hurts the frame it is laid, under the
				# player's feet, with nothing on the floor to read first.
				# A player's own pulse warns nobody, so only what has no price is asked.
				if strike != null and strike.fuse_time <= 0.0 and weapon.base_price <= 0:
					_warnings.append("%s : strikes[%d] has no fuse, so it lands with no warning" % [path, i])
		WeaponData.DeliveryKind.BEAM:
			if weapon.beam == null or weapon.beam.width <= 0.0:
				_errors.append("%s : BEAM delivery with no beam, or one of no width" % path)
		WeaponData.DeliveryKind.ORBIT:
			if weapon.orbit == null or weapon.orbit.count <= 0 or weapon.orbit.blade_radius <= 0.0:
				_errors.append("%s : ORBIT delivery with nothing to put round the wielder" % path)
		WeaponData.DeliveryKind.SUMMON:
			_validate_summon(path, weapon)
	if weapon.delivery == WeaponData.DeliveryKind.MELEE_SWEEP:
		for i in weapon.strikes.size():
			_validate_blast(path, "strikes[%d]" % i, weapon.strikes[i])
	if weapon.projectile != null:
		_validate_flight(path, weapon.projectile)
	if weapon.thrown != null:
		_validate_flight(path, weapon.thrown)
		if weapon.delivery != WeaponData.DeliveryKind.MELEE_SWEEP:
			_errors.append("%s : only a melee blow throws something as it lands" % path)

func _validate_summon(path: String, weapon: WeaponData) -> void:
	var summon := weapon.summon
	if summon == null or summon.weapon == null:
		_errors.append("%s : SUMMON delivery with no machine, or an unarmed one" % path)
		return
	if summon.look == null:
		_errors.append("%s : its machine has no look, nobody would see it" % path)
	if summon.lifetime <= 0.0:
		_errors.append("%s : its machine has no lifetime, it is gone the frame it lands" % path)
	if summon.motion != SummonData.Motion.STANDS and summon.speed <= 0.0:
		_errors.append("%s : its machine moves at speed 0" % path)
	if summon.weapon.delivery == WeaponData.DeliveryKind.SUMMON:
		_errors.append("%s : a machine that sets down machines never stops" % path)
	else:
		_validate_weapon(path + " (its machine)", summon.weapon)

## Shots whose flight cannot end, or whose ending does nothing.
func _validate_flight(path: String, shot: ProjectileData) -> void:
	if shot.lifetime <= 0.0 and (shot.returns or shot.wall_bounces > 0 or shot.rest_time > 0.0):
		_errors.append("%s : its shot has no lifetime and may never leave the field" % path)
	if shot.rest_time > 0.0 and not shot.expires_at_range:
		_errors.append("%s : its shot lies in wait at the end of its range, and its range does not end it" % path)
	if (shot.bursts_at_end or shot.pulse_interval > 0.0) and shot.innate_effects.is_empty() and shot.split_into == null:
		_warnings.append("%s : its shot bursts or pulses with no impact effect to run" % path)
	if (shot.split_into == null) != (shot.split_count <= 0):
		_errors.append("%s : fragments need both what they are and how many" % path)
	if shot.split_into != null:
		if shot.split_into.lifetime <= 0.0 or shot.split_into.split_into != null:
			_errors.append("%s : a fragment needs a lifetime and may not break up again" % path)

func _validate_wave_table(path: String, table: WaveTable) -> void:
	if table.use_schedule:
		if table.scrap_chances.size() != table.total_waves:
			_errors.append("%s : expected one scrap chance per wave" % path)
		for probability in table.scrap_chances:
			# Above 1 is one piece for certain and a chance of a second.
			if probability < 0 or probability > 2:
				_errors.append("%s : scrap chance outside 0..2" % path)
	if table.entries.is_empty():
		_errors.append("%s : wave table has no entries" % path)
	if table.base_duration <= 0.0:
		_errors.append("%s : base_duration must be positive" % path)
	if table.spawn_events <= 0:
		_errors.append("%s : spawn_events must be positive" % path)
	if table.total_waves <= 0:
		_errors.append("%s : total_waves must be positive, the run would end at once" % path)

	var reachable_at_one := false
	for i in table.entries.size():
		var entry: WaveEntry = table.entries[i]
		if entry == null:
			_errors.append("%s : entry[%d] is null" % [path, i])
			continue
		if entry.enemy == null:
			_errors.append("%s : entry[%d] has no enemy (deleted resource?)" % [path, i])
			continue
		if table.use_schedule:
			if entry.wave_counts.size() != table.total_waves or entry.group_size < 1:
				_errors.append("%s : entry[%d] invalid schedule length or group size" % [path, i])
			if entry.opening_delay < 0.0 or entry.opening_delay >= table.base_duration - entry.end_margin:
				_errors.append("%s : entry[%d] opening_delay leaves no time to arrive" % [path, i])
			for j in entry.wave_counts.size():
				var cap := table.max_entry_cost_for(j + 1)
				if entry.wave_counts[j] < 0 or (entry.wave_counts[j] > 0 and cap > 0 and entry.cost > cap):
					_errors.append("%s : entry[%d] invalid count or forbidden species in wave %d" % [path, i, j + 1])
		if entry.weight <= 0.0:
			_errors.append("%s : entry[%d] has non-positive weight, it can never be drawn" % [path, i])
		if entry.cost <= 0.0:
			_errors.append("%s : entry[%d] has non-positive cost, it would spawn forever" % [path, i])
		if entry.max_wave > 0 and entry.max_wave < entry.min_wave:
			_errors.append("%s : entry[%d] has max_wave below min_wave, it never appears" % [path, i])
		if entry.is_available(1):
			reachable_at_one = true

	# A table with nothing available on wave one produces an empty first wave.
	if not reachable_at_one and not table.entries.is_empty():
		_errors.append("%s : no entry is available on wave 1" % path)

	# Placement is the failure that says nothing at all: with no pattern
	# anywhere the wave runs its full length and not one enemy appears.
	if table.default_pattern == null:
		var all_entries_placed := true
		for entry in table.entries:
			if entry != null and entry.pattern == null:
				all_entries_placed = false
		if not all_entries_placed:
			_errors.append("%s : no default_pattern and some entries have none either" % path)

	if table.budget_per_extra_player < 0.0 or table.events_per_extra_player < 0.0:
		_errors.append("%s : co-op scaling cannot be negative" % path)

	for i in table.modifiers.size():
		if table.modifiers[i] == null:
			_errors.append("%s : modifier[%d] is null (deleted resource?)" % [path, i])

## A modifier that matches no wave is dead content, and one that multiplies by
## zero produces an empty wave without erroring - both silent at runtime.
func _validate_wave_modifier(path: String, modifier: WaveModifier) -> void:
	if modifier.display_key.is_empty():
		_errors.append("%s : empty display_key (translation key)" % path)
	if modifier.waves.is_empty() and modifier.every_n_waves <= 0:
		_errors.append("%s : matches no wave at all" % path)
	if modifier.budget_multiplier <= 0.0:
		_errors.append("%s : budget_multiplier must be positive" % path)
	if modifier.events_multiplier <= 0.0:
		_errors.append("%s : events_multiplier must be positive" % path)
	if modifier.max_entry_cost < 0.0:
		_errors.append("%s : max_entry_cost cannot be negative" % path)
	for wave in modifier.waves:
		if wave <= 0:
			_errors.append("%s : wave numbers start at 1, got %d" % [path, wave])

func _validate_spawn_pattern(path: String, pattern: SpawnPattern) -> void:
	if pattern is SpawnRing:
		# At or below 1.0 the ring sits inside the view and enemies pop into
		# existence on screen, which reads as a bug rather than as difficulty.
		if (pattern as SpawnRing).view_margin <= 1.0:
			_errors.append("%s : view_margin must exceed 1.0 or enemies appear on screen" % path)
	elif pattern is SpawnNearPlayer:
		var ambush := pattern as SpawnNearPlayer
		if ambush.min_distance <= 0.0:
			_errors.append("%s : min_distance must be positive or the group lands on the player" % path)
		if ambush.max_distance < ambush.min_distance:
			_errors.append("%s : max_distance is below min_distance" % path)
	elif pattern is SpawnBurrow:
		_validate_burrow(path, pattern as SpawnBurrow)
	elif pattern is SpawnToss:
		_validate_toss(path, pattern as SpawnToss)
	elif pattern is SpawnInView:
		# Spawning inside the frame gives the player no approach to react to, so
		# a missing clearance is the difference between pressure and a coin flip.
		if (pattern as SpawnInView).clear_radius <= 0.0:
			_errors.append("%s : clear_radius must be positive, it spawns ON the players" % path)

## A throw that cannot be seen or never comes down loads and runs without a
## word: no flight time lands everything at once, which is the instant spawn the
## arc exists to replace, and a hop with no time never shows.
func _validate_toss(path: String, toss: SpawnToss) -> void:
	if toss.flight_time <= 0.0:
		_errors.append("%s : flight_time must be positive, or everything lands the instant it is thrown" % path)
	if toss.arc_height < 0.0 or toss.bounce_height < 0.0:
		_errors.append("%s : arc_height and bounce_height cannot be negative - the body would fly under the floor" % path)
	if toss.bounce_height > 0.0 and toss.bounce_time <= 0.0:
		_warnings.append("%s : bounce_height is set but bounce_time is 0 - the hop never shows" % path)
	if toss.landing_squash < 0.0 or toss.landing_squash >= 1.0:
		_errors.append("%s : landing_squash must be in [0, 1) - at 1 the body flattens to nothing" % path)
	if toss.radius < 0.0:
		_errors.append("%s : radius cannot be negative" % path)

## A burrow whose mound never lets anything out, or lets it out on a frame the
## mound does not have, loads fine and spawns nothing - the worst kind of quiet.
func _validate_burrow(path: String, burrow: SpawnBurrow) -> void:
	if burrow.min_distance <= 0.0:
		_errors.append("%s : min_distance must be positive or the group digs out under the player" % path)
	if burrow.max_distance < burrow.min_distance:
		_errors.append("%s : max_distance is below min_distance" % path)
	if burrow.stamp_radius < 0.0:
		_errors.append("%s : stamp_radius cannot be negative (0 turns standing on a mound off)" % path)
	if burrow.stamp_radius > 0.0 and burrow.rewind_speed <= 0.0:
		_errors.append("%s : rewind_speed must be positive, or a stood-on mound never sinks back" % path)
	if burrow.warning_time < 0.0:
		_errors.append("%s : warning_time cannot be negative (0 plays the mound at its drawn rate)" % path)
	if burrow.cluster_radius < 0.0:
		_errors.append("%s : cluster_radius cannot be negative" % path)
	if burrow.release_frame < 0:
		_errors.append("%s : release_frame cannot be negative" % path)
	_burrow_release_frames[path] = burrow.release_frame

## Every floor's mounds against every burrow: the clip is the floor's and the
## frame the creature comes out on is the pattern's, so neither file alone can
## say whether the two agree. Run once everything has been read.
func _validate_mound_release() -> void:
	for burrow_path in _burrow_release_frames:
		var release: int = _burrow_release_frames[burrow_path]
		for mound_path in _mound_frames:
			var frames: int = _mound_frames[mound_path]
			if release >= frames:
				_errors.append("%s : release_frame %d is outside %s's %d frames, so nothing ever comes out there"
					% [burrow_path, release, mound_path, frames])

## A layout that disagrees with its atlas draws a wall with holes in it. A floor
## without walls gets a plain line, which is not an error.
func _validate_walls(where: String, walls: ArenaWallsData) -> void:
	if walls == null:
		return
	for problem in walls.layout_problems():
		_errors.append("%s : walls: %s" % [where, problem])

## A floor's mounds: each needs a picture and a rate, and all of them one rate,
## or a creature comes out sooner on one heap than on the next.
func _validate_mounds(where: String, mounds: Array[FlipbookData]) -> void:
	if mounds.is_empty():
		_warnings.append("%s has no mounds, so enemies on it appear with no warning" % where)
	for index in mounds.size():
		var mound := mounds[index]
		if mound == null or mound.sheet == null:
			_errors.append("%s : mound %d has no sheet" % [where, index])
			continue
		_mound_frames["%s mound %d" % [where, index]] = mound.frames
		if mound.frames_per_second <= 0.0:
			_errors.append("%s : mound %d has no frames_per_second" % [where, index])
		elif mounds[0] != null and not is_equal_approx(mound.frames_per_second, mounds[0].frames_per_second):
			_warnings.append("%s : mound %d plays at another rate, so its creature comes out at another time" % [where, index])

func _validate_stat_metadata(path: String, meta: StatMetadata) -> void:
	if not StatTypes.Stat.values().has(meta.stat):
		_errors.append("%s : stat outside the enum (%d)" % [path, meta.stat])
	if meta.display_key.is_empty():
		_errors.append("%s : empty display_key (translation key)" % path)
	# The sheet shows this when the player rests on the row. Blank is a row that
	# explains nothing, which is worse than no row.
	if meta.visible_in_ui and meta.description_key.is_empty():
		_errors.append("%s : visible stat with no description_key" % path)

## THE rule that makes "a new stat shows up on its own" true rather than merely
## possible: every value in the enum has to be in the sheet exactly once. Add a
## stat and forget its metadata and this fails here, rather than the stat
## silently never appearing in the game.
func _validate_stat_sheet(path: String, sheet: StatSheet) -> void:
	var seen: Dictionary = {}

	for i in sheet.entries.size():
		var entry: StatMetadata = sheet.entries[i]
		if entry == null:
			_errors.append("%s : entry[%d] is null (deleted metadata?)" % [path, i])
			continue
		if seen.has(entry.stat):
			_errors.append("%s : stat %d appears twice" % [path, entry.stat])
		seen[entry.stat] = true

	for stat in StatTypes.Stat.values():
		if not seen.has(stat):
			_errors.append(
				"%s : StatTypes.Stat value %d has no metadata, it can never be displayed"
				% [path, stat]
			)

## A status with no id is refused at runtime with a push_warning nobody reads,
## and one whose duration cannot cover a single tick simply never damages
## anything - both silent.
func _validate_status(path: String, status: StatusEffect) -> void:
	if status.status_id.is_empty():
		_errors.append("%s : status_id is empty, StatusManager will refuse it" % path)
	if status.base_duration <= 0.0:
		_errors.append("%s : base_duration must be positive" % path)
	if status.max_stacks < 1:
		_errors.append("%s : max_stacks below 1 means it can never apply" % path)
	if status.tick_interval < 0.0:
		_errors.append("%s : tick_interval cannot be negative" % path)
	# A ticking status lives by its tick COUNT, where 0 is endless; base_duration
	# governs only statuses that never tick.
	if status.tick_interval > 0.0 and status.tick_count < 0:
		_errors.append("%s : negative tick_count - 0 is what never runs out" % path)

	var valid_stats := StatTypes.Stat.values()
	for i in status.scaling.size():
		var entry: StatusScaling = status.scaling[i]
		if entry == null:
			_errors.append("%s : scaling[%d] is null (deleted resource?)" % [path, i])
			continue
		if not valid_stats.has(entry.stat):
			_errors.append("%s : scaling[%d] names a stat outside the enum" % [path, i])

	if status is StatusSpreadOnDeath and (status as StatusSpreadOnDeath).spread_radius <= 0.0:
		_errors.append("%s : spread_radius must be positive or it spreads nowhere" % path)

func _validate_shop(path: String, shop: ShopData) -> void:
	if shop.pool.is_empty():
		_errors.append("%s : shop pool is empty, it can never offer anything" % path)
	if shop.offer_count <= 0:
		_errors.append("%s : offer_count must be positive" % path)
	if shop.sell_ratio < 0.0:
		_errors.append("%s : sell_ratio cannot be negative" % path)
	# At or above 1.0 an item sells for what it cost, so buy-and-sell is at worst
	# free and the whole economy stops mattering.
	if shop.sell_ratio >= 1.0:
		_errors.append("%s : sell_ratio at or above 1.0 makes selling a free undo" % path)
	if shop.price_growth < 1.0:
		_warnings.append("%s : price_growth below 1.0 makes the shop cheaper every wave" % path)
	if shop.reroll_cost_growth < 1.0:
		_warnings.append("%s : reroll_cost_growth below 1.0 makes rerolling cheaper each time" % path)

	for i in shop.pool.size():
		if shop.pool[i] == null:
			_errors.append("%s : pool[%d] is null (deleted item?)" % [path, i])

	for i in shop.weapon_pool.size():
		if shop.weapon_pool[i] == null:
			_errors.append("%s : weapon_pool[%d] is null (deleted weapon?)" % [path, i])

	# A weapon offered at a price of zero is free, and a shop that gives weapons
	# away is not a shop. Checked here rather than on the weapon, because a
	# weapon that is never sold is entitled to leave its price alone.
	for weapon in shop.weapon_pool:
		if weapon != null and weapon.base_price <= 0:
			_errors.append(
				"%s : '%s' is in the weapon pool with base_price %d"
				% [path, weapon.display_key, weapon.base_price]
			)

	# The mix is authored, so the two ends of the knob have to mean something. A
	# chance above zero with nothing to draw from silently falls back to items
	# and the setting reads as broken rather than as empty.
	if shop.weapon_offer_chance > 0.0 and shop.weapon_pool.is_empty():
		_warnings.append(
			"%s : weapon_offer_chance is %.2f but the weapon pool is empty"
			% [path, shop.weapon_offer_chance]
		)
	if shop.weapon_offer_chance <= 0.0 and not shop.weapon_pool.is_empty():
		_warnings.append(
			"%s : weapon pool has %d entries but weapon_offer_chance is 0, none can appear"
			% [path, shop.weapon_pool.size()]
		)

	# A tier with content but no weight can never be drawn - it loads fine,
	# validates fine, and is simply never seen. Weapons roll on the same curve,
	# so a tier 3 weapon in a run whose tier 3 weight is always zero is exactly
	# the same silent hole.
	var tiers_present := {}
	for item in shop.pool:
		if item != null:
			tiers_present[item.tier] = true
	for weapon in shop.weapon_pool:
		if weapon != null:
			tiers_present[weapon.tier] = true

	var late := shop.tier_weights_for(30)
	var early := shop.tier_weights_for(1)
	for tier in tiers_present:
		var index: int = tier - 1
		if index < 0 or index >= early.size():
			continue
		if early[index] <= 0.0 and late[index] <= 0.0:
			_warnings.append(
				"%s : tier %d has items but zero weight at every wave, they are unreachable"
				% [path, tier]
			)

func _validate_item(path: String, item: ItemData) -> void:
	_note_tags(path, item.tags)
	if item.display_key.is_empty():
		_errors.append("%s : empty display_key (translation key)" % path)
	if item.tier < 1 or item.tier > ShopData.TIERS:
		_errors.append("%s : tier out of range 1-%d (%d)" % [path, ShopData.TIERS, item.tier])
	if item.base_price < 0:
		_errors.append("%s : base_price cannot be negative" % path)
	if item.static_stats.is_empty() and item.dynamic_effects.is_empty():
		_warnings.append("%s : item has no effect at all" % path)

	_validate_modifiers(path, item.static_stats)
	_validate_effects(path, item.dynamic_effects)
	_validate_layers(path, item.worn)

## Merging walks `upgrades_into` until it runs out, so a chain that loops back
## on itself is an infinite one. Nothing at runtime would catch it: the game
## only ever takes ONE step along the chain, so the loop is invisible until a
## player merges their way around it for ever.
func _validate_upgrade_chain(path: String, weapon: WeaponData) -> void:
	var seen: Dictionary = {weapon: true}
	var link := weapon

	while link.upgrades_into != null:
		var next := link.upgrades_into
		if seen.has(next):
			_errors.append("%s : upgrade chain loops back on itself" % path)
			return
		seen[next] = true

		# A merge is meant to be a step UP. None of these can be checked at
		# runtime, because a weapon has no idea what it was merged from.
		if next.tier < link.tier:
			_warnings.append(
				"%s : '%s' upgrades into a LOWER tier (%d -> %d)"
				% [path, link.display_key, link.tier, next.tier]
			)
		if next.base_price <= link.base_price:
			_warnings.append(
				"%s : '%s' upgrades into something no more expensive (%d -> %d)"
				% [path, link.display_key, link.base_price, next.base_price]
			)
		# A tier that quietly drops a tag breaks set-building in the least
		# visible way possible: the player merges two blades and their blade
		# count goes DOWN by two.
		for tag in link.tags:
			if not next.tags.has(tag):
				_warnings.append(
					"%s : '%s' upgrades into something that is no longer '%s'"
					% [path, link.display_key, tag]
				)

		link = next

# --- weapon classes ---------------------------------------------------------
#
# Tags are strings matched by equality, which is an open invitation to a typo:
# a weapon tagged &"blades" instead of &"blade" loads fine, validates fine as a
# file, and simply never counts toward anything. Collected across the whole
# content tree and checked once at the end, because no single file can see it.

var _declared_tags: Dictionary = {}   # StringName -> true
var _used_tags: Dictionary = {}       # StringName -> Array[String] of paths

func _validate_weapon_class(path: String, weapon_class: WeaponClassData) -> void:
	if weapon_class.tag == &"":
		_errors.append("%s : weapon class has no tag, nothing can name it" % path)
	else:
		_declared_tags[weapon_class.tag] = true

	if weapon_class.display_key.is_empty():
		_errors.append("%s : empty display_key (translation key)" % path)
	if weapon_class.tiers.is_empty():
		_warnings.append("%s : weapon class has no tiers, holding them is worth nothing" % path)

	var seen: Dictionary = {}
	for i in weapon_class.tiers.size():
		var tier: WeaponClassTier = weapon_class.tiers[i]
		if tier == null:
			_errors.append("%s : tiers[%d] is null (deleted resource?)" % [path, i])
			continue
		if tier.required <= 0:
			_errors.append("%s : tiers[%d] requires %d weapons, so it is always on" % [path, i, tier.required])
		# Bonuses are CUMULATIVE, so two tiers at the same count both apply and
		# the file reads as though only one does.
		if seen.has(tier.required):
			_errors.append("%s : two tiers both require %d, and both will apply" % [path, tier.required])
		seen[tier.required] = true
		if tier.modifiers.is_empty() and tier.effects.is_empty():
			_warnings.append("%s : tiers[%d] grants nothing" % [path, i])
		_validate_modifiers(path, tier.modifiers)

func _validate_weapon_class_set(path: String, set_data: WeaponClassSet) -> void:
	if set_data.classes.is_empty():
		_warnings.append("%s : class set is empty, no weapon can belong to anything" % path)

	var seen: Dictionary = {}
	for i in set_data.classes.size():
		var entry: WeaponClassData = set_data.classes[i]
		if entry == null:
			_errors.append("%s : classes[%d] is null (deleted resource?)" % [path, i])
			continue
		# Two classes sharing a tag both match, so every bonus lands twice.
		if seen.has(entry.tag):
			_errors.append("%s : two classes share the tag '%s'" % [path, entry.tag])
		seen[entry.tag] = true

## A weapon and an item name their classes the same way.
func _note_tags(path: String, tags: Array[StringName]) -> void:
	for tag in tags:
		if tag == &"":
			_errors.append("%s : has an empty tag" % path)
			continue
		if not _used_tags.has(tag):
			_used_tags[tag] = []
		(_used_tags[tag] as Array).append(path)

func _validate_tags_name_real_classes() -> void:
	for tag in _used_tags:
		if _declared_tags.has(tag):
			continue
		for path in _used_tags[tag]:
			_warnings.append(
				"%s : tagged '%s', which no authored class declares, so it counts toward nothing"
				% [path, tag]
			)

## Every translation key content asks for, and where it was asked from.
const LOCALE_PATH := "res://content/locale/en.po"

var _used_keys: Dictionary = {}

## A key with no English behind it renders as ITSELF - the shop reads
## WEAPON_BOLT_DRIVER_I and nothing errors. That was the state of the whole game
## until there was a translation at all, and the failure mode of adding the
## forty-ninth weapon is exactly the same: it loads, it sells, and it has no
## name. Cheap to catch here, invisible everywhere else.
##
## Read as TEXT rather than through TranslationServer, because the validator
## must report on the file in the repo rather than on whatever the engine
## happens to have loaded for the current locale.
func _validate_keys_are_translated() -> void:
	var text := FileAccess.get_file_as_string(LOCALE_PATH)
	if text.is_empty():
		_warnings.append("%s : missing or empty, so every name on screen is a key" % LOCALE_PATH)
		return

	var translated: Dictionary = {}
	var pending := ""
	for line in text.split("\n"):
		var trimmed := line.strip_edges()
		if trimmed.begins_with("msgid \""):
			pending = trimmed.substr(7, trimmed.length() - 8)
		elif trimmed.begins_with("msgstr \"") and not pending.is_empty():
			if trimmed.length() > 9:
				translated[pending] = true
			pending = ""

	for key in _used_keys:
		if not translated.has(key):
			_warnings.append(
				"%s : '%s' has no entry in %s, so it draws as the key itself"
				% [_used_keys[key], key, LOCALE_PATH]
			)

## Every authored character, and every character some set lists. Compared at the
## END, because a set may be walked before the characters it names or after.
var _character_paths: PackedStringArray = []
var _listed_characters: Dictionary = {}

func _validate_character_set(path: String, set_data: CharacterSet) -> void:
	if set_data.is_empty():
		_errors.append("%s : character set is empty, the lobby offers no choice at all" % path)

	var seen: Dictionary = {}
	for i in set_data.characters.size():
		var entry: CharacterData = set_data.characters[i]
		if entry == null:
			_errors.append("%s : characters[%d] is null (deleted resource?)" % [path, i])
			continue

		_listed_characters[entry.resource_path] = true
		# Asked of a SET member rather than of every character file, because the
		# paragraph is a select-screen thing: a character nothing offers - a
		# fallback, a test rig - has no screen to be blank on.
		if entry.description_key.is_empty():
			_warnings.append(
				"%s : characters[%d] (%s) has no description_key, so its panel says nothing"
				% [path, i, entry.display_key]
			)
		# Two identical entries are two slots a player cannot tell apart, and the
		# select screen would show the same name twice with no way to say why.
		if seen.has(entry.resource_path):
			_warnings.append(
				"%s : characters[%d] (%s) is listed twice" % [path, i, entry.display_key]
			)
		seen[entry.resource_path] = true

## A character no set lists and no scene names is content that loads, validates
## and can never be played - which is exactly the trap the select screen exists
## to close, so it would be perverse for the validator to miss it.
##
## Scenes are read as TEXT rather than instantiated: a .tscn names its resources
## by path, the answer needed here is only "does anything mention this", and
## instantiating a scene from a headless tool drags in the whole node layer.
func _validate_characters_are_reachable() -> void:
	var scene_text := ""
	for path in _collect_scenes("res://scenes"):
		scene_text += FileAccess.get_file_as_string(path)

	for path in _character_paths:
		if _listed_characters.has(path) or scene_text.contains(path):
			continue
		_warnings.append(
			"%s : no character set lists it and no scene names it, so it cannot be played" % path
		)

func _collect_scenes(dir_path: String) -> PackedStringArray:
	var found := PackedStringArray()
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found

	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			found.append_array(_collect_scenes(full))
		elif entry.ends_with(".tscn"):
			found.append(full)
		entry = dir.get_next()
	dir.list_dir_end()
	return found

## A loadout that does not fit is the worst kind of authoring mistake: the run
## starts, the character walks around, and the weapons past the cap are simply
## not there. add_weapon refuses rather than overflowing, so nothing errors.
func _validate_character(path: String, character: CharacterData) -> void:
	_validate_entity(path, character)
	_character_paths.append(path)

	if character.weapon_slots <= 0:
		_errors.append("%s : weapon_slots must be positive, nothing can be carried" % path)

	for i in character.starting_weapons.size():
		if character.starting_weapons[i] == null:
			_errors.append("%s : starting_weapons[%d] is null (deleted weapon?)" % [path, i])

	var carried := character.starting_weapons.size()
	if carried > character.weapon_slots:
		_errors.append(
			"%s : starts with %d weapons but has %d slots, the rest are dropped in silence"
			% [path, carried, character.weapon_slots]
		)

	for i in character.starting_items.size():
		if character.starting_items[i] == null:
			_errors.append("%s : starting_items[%d] is null (deleted item?)" % [path, i])

## Something on the floor that pays nothing, or that cannot reach anybody.
##
## Both load fine and both are invisible at runtime: a pickup worth 0 is a node
## that costs frames and quietly credits nothing, and a magnet that never moves
## looks exactly like a player who did not walk close enough.
func _validate_pickup(path: String, pickup: PickupData) -> void:
	_validate_entity(path, pickup)

	if pickup.value <= 0:
		_errors.append("%s : pays %d, so collecting it does nothing" % [path, pickup.value])

	if pickup.base_magnet < 0.0:
		_warnings.append(
			"%s : has a negative base_magnet (%.1f), which is clamped to nothing"
			% [path, pickup.base_magnet]
		)

	# Reaching for something it cannot travel to. It is still collectable by
	# walking onto it, which is exactly what makes this quiet rather than broken.
	if pickup.base_magnet > 0.0 and pickup.magnet_speed <= 0.0:
		_warnings.append(
			"%s : attracts from %.0f units but moves at %.0f, so it never arrives"
			% [path, pickup.base_magnet, pickup.magnet_speed]
		)

## A body of floating parts. Everything here LOADS fine when wrong and simply
## draws wrong, which no test of the gait can see: a missing body is an invisible
## player, a step length of zero freezes the walk, and feet tucked up into the
## torso are no longer the detached feet the design is built on.
## A sheet whose width does not divide by its frame count draws every frame
## shifted a little further than the last, which reads as the creature sliding
## inside its own picture - nothing errors, it just looks wrong.
func _validate_flipbook(path: String, book: FlipbookData) -> void:
	if book.sheet == null:
		_errors.append("%s : flipbook has no sheet - the wearer would be invisible" % path)
		return
	if book.frames <= 0:
		_errors.append("%s : frames must be at least 1" % path)
		return
	if book.sheet.get_width() % book.frames != 0:
		_warnings.append("%s : sheet width %d does not divide into %d frames - frames will drift"
			% [path, book.sheet.get_width(), book.frames])
	if book is LayeredFlipbookData:
		# A layered body's size and placement come from its layout, not from
		# height and offset - and a layout that disagrees with its sheets cuts
		# them in the wrong places or lets the shot go from nowhere.
		for problem in (book as LayeredFlipbookData).layout_problems():
			_errors.append("%s : layered flipbook: %s" % [path, problem])
	elif book.height <= 0.0:
		_errors.append("%s : height must be positive" % path)
	if book.cycle_length <= 0.0:
		_errors.append("%s : cycle_length must be positive or the frames never change" % path)

## A wrong point loads and draws: the fist closes on thin air, or shots leave
## from beside the gun.
func _validate_weapon_look(path: String, look: WeaponLook) -> void:
	if look.picture == null or look.length <= 0.0:
		_errors.append("%s : needs a picture and a positive length - the weapon would be invisible" % path)
		return
	var drawn := Rect2(Vector2.ZERO, look.size())
	if not drawn.has_point(look.grip) or not drawn.has_point(look.muzzle):
		_errors.append("%s : its grip or its muzzle is outside its picture" % path)
	if look.barrel().x <= 0.0:
		_errors.append("%s : its muzzle is behind its grip - drawings point right" % path)

func _validate_appearance(path: String, look: AppearanceData) -> void:
	if look.body == null:
		_errors.append("%s : appearance has no body texture - the wearer would be invisible" % path)
		return
	if look.body_height <= 0.0:
		_errors.append("%s : body_height must be positive" % path)
	if look.step_length <= 0.0:
		_errors.append("%s : step_length must be positive or the feet never move" % path)
	if look.squash < 0.0 or look.squash >= 1.0:
		_errors.append("%s : squash must be in [0, 1) - at 1 the body flattens to nothing" % path)
	if look.squash_time_share <= 0.0 or look.squash_time_share >= 1.0:
		_errors.append("%s : squash_time_share must be inside (0, 1)" % path)
	if look.foot == null:
		_warnings.append("%s : appearance has no foot texture - the body floats with nothing under it" % path)
	elif look.foot_width <= 0.0:
		_errors.append("%s : foot_width must be positive" % path)
	else:
		var body_bottom := look.body_offset.y + look.body_height * 0.5
		var foot_top := look.foot_y - look.foot_size().y * 0.5
		if foot_top < body_bottom:
			_warnings.append(
				"%s : feet overlap the body by %.1f - they are meant to float detached below it"
				% [path, body_bottom - foot_top]
			)
	if look.hand == null:
		_warnings.append("%s : appearance has no hand texture - weapons will float unheld" % path)
	elif look.hand_height <= 0.0:
		_errors.append("%s : hand_height must be positive" % path)
	if (look.hand_trigger != null or look.hand_support != null) and look.open_hand_height <= 0.0:
		_errors.append("%s : open_hand_height must be positive" % path)
	_validate_layers(path, look.layers)

func _validate_layers(path: String, layers: Array[AppearanceLayer]) -> void:
	for layer in layers:
		if layer == null or layer.picture == null or layer.height <= 0.0 or layer.slot.is_empty():
			_errors.append("%s : a layer needs a picture, a height and a slot" % path)

func _validate_entity(path: String, entity: EntityData) -> void:
	if entity.display_key.is_empty():
		_errors.append("%s : empty display_key (translation key)" % path)
	if entity.collider_radius <= 0.0:
		_errors.append("%s : collider_radius must be positive" % path)

	_validate_modifiers(path, entity.base_stats)
	_validate_effects(path, entity.innate_effects)

	if entity is ProjectileData:
		_validate_projectile_effects(path, entity as ProjectileData)
		var shot := entity as ProjectileData
		# No lifetime and no off-screen rule leaves only the arena wall to
		# remove it - legal, but a stray shot then crosses the whole map.
		if shot.lifetime <= 0.0 and not shot.expires_off_screen:
			_warnings.append("%s : has no lifetime and does not expire off screen - only the arena wall removes it" % path)
		if shot.charge_time < 0.0:
			_errors.append("%s : negative charge_time" % path)

	if entity is EnemyData:
		_validate_armaments(path, entity as EnemyData)
		_validate_death_clips(path, entity as EnemyData)
		_validate_hatch(path, entity as EnemyData)
		_validate_movement(path, entity as EnemyData)
		_validate_flipbook_variants(path, entity as EnemyData)
		var creature := entity as EnemyData
		if creature.cast_squash > 0.0 and creature.carried_weapons().is_empty():
			_warnings.append("%s : cast_squash reacts to the creature's attacks, but it carries no weapon - it never moves" % path)

	if entity.flipbook != null and entity.appearance == null:
		_validate_flipbook_pace(path, entity, entity.flipbook)

## The other looks a creature may be born wearing (EnemyData.flipbook_variants).
## Each is drawn in place of the base flipbook for the creature's whole life, so
## it has to stand where the base stands: the same height, the same floor, the
## same facing and the same frame shape. One that differs loads and draws - as
## a larva that is suddenly bigger, floats, or walks backwards beside its
## siblings. Each is also paced like the base, and a null entry is refused,
## because a third of the spawns would be drawn as nothing.
func _validate_flipbook_variants(path: String, creature: EnemyData) -> void:
	if creature.flipbook_variants.is_empty():
		return
	var base := creature.flipbook
	if base == null or base.sheet == null:
		_errors.append("%s : flipbook_variants with no base flipbook to share a size and floor with" % path)
		return
	if base is LayeredFlipbookData:
		_errors.append("%s : flipbook_variants on a layered flipbook - its head and anchors are read off the base, so a variant would draw a creature its weapons do not sit on" % path)
		return
	for i in creature.flipbook_variants.size():
		var look := creature.flipbook_variants[i]
		if look == null or look.sheet == null:
			_errors.append("%s : flipbook_variants[%d] has no sheet - every creature that picks it is drawn as nothing" % [path, i])
			continue
		if look == base:
			_warnings.append("%s : flipbook_variants[%d] is the base flipbook again - it only doubles the base's odds" % [path, i])
		var drift := []
		if not is_equal_approx(look.height, base.height):
			drift.append("height %.1f vs %.1f" % [look.height, base.height])
		if not look.offset.is_equal_approx(base.offset):
			drift.append("offset %s vs %s" % [look.offset, base.offset])
		if look.art_faces_left != base.art_faces_left:
			drift.append("art_faces_left")
		if not is_equal_approx(look.shadow_scale, base.shadow_scale):
			drift.append("shadow_scale %.2f vs %.2f" % [look.shadow_scale, base.shadow_scale])
		if absf(look.frame_size().x - base.frame_size().x) > 0.5:
			drift.append("frame width %.1f vs %.1f" % [look.frame_size().x, base.frame_size().x])
		if not drift.is_empty():
			_warnings.append("%s : flipbook_variants[%d] does not stand where the base flipbook does (%s)" % [path, i, ", ".join(drift)])
		if creature.appearance == null:
			_validate_flipbook_pace("%s flipbook_variants[%d]" % [path, i], creature, look)

## The game draws at most this many frames a second, so a flipbook asked to
## advance faster skips frames and its loop strobes instead of walking.
const MAX_FLIPBOOK_FPS := 60.0

## A flipbook advances by DISTANCE, so how fast it plays depends on who wears
## it: speed x frames / cycle_length. A cycle short enough to keep a crawler's
## feet planted can be perfectly right on a slow bug and unwatchable on a fast
## one, which is why this is checked on the WEARER rather than on the sheet.
## Nothing at runtime would ever say so - every frame is valid, most are skipped.
##
## A TIMED loop ignores distance and plays at its own frames_per_second, so it is
## checked on that alone - and a rate of 0 is refused, because it would freeze
## the loop on its first frame without a word.
func _validate_flipbook_pace(path: String, entity: EntityData, book: FlipbookData) -> void:
	if book.timed_loop:
		if book.frames_per_second <= 0.0:
			_errors.append("%s : its flipbook is a timed loop with frames_per_second %.2f - it never moves off its first frame" % [path, book.frames_per_second])
		elif book.frames_per_second > MAX_FLIPBOOK_FPS:
			_warnings.append(
				"%s : its timed flipbook plays at %.0f frames a second - above %.0f frames are skipped; lower frames_per_second"
				% [path, book.frames_per_second, MAX_FLIPBOOK_FPS]
			)
		return
	if book.cycle_length <= 0.0:
		return
	var speed := 0.0
	for modifier in entity.base_stats:
		if modifier != null and modifier.stat == StatTypes.Stat.MOVEMENT_SPEED \
				and modifier.modifier_type in [StatTypes.Modifier.BASE, StatTypes.Modifier.FLAT]:
			speed += modifier.value
	var fps := speed * book.frames / book.cycle_length
	if fps > MAX_FLIPBOOK_FPS:
		_warnings.append(
			"%s : its flipbook would play at %.0f frames a second at speed %.0f - above %.0f frames are skipped; lengthen cycle_length or slow the wearer"
			% [path, fps, speed, MAX_FLIPBOOK_FPS]
		)


## A projectile runs its innate effects on IMPACT and only on impact.
##
## Projectile._run_projectile_effects calls execute() directly rather than going
## through a dispatcher, so it never looks at get_hooks() - which means an effect
## authored here for any other occasion loads, validates against every other
## check, and then fires at the wrong moment for the rest of the game. There is
## no dispatcher on a projectile to catch it, because a projectile deliberately
## has no EntityModel of its own.
func _validate_projectile_effects(path: String, projectile: ProjectileData) -> void:
	for i in projectile.innate_effects.size():
		var effect: DynamicEffect = projectile.innate_effects[i]
		if effect == null:
			continue
		if not effect.get_hooks().has(Hooks.Hook.ON_IMPACT):
			_errors.append(
				"%s : effect[%d] does not declare ON_IMPACT, but a projectile runs"
				% [path, i]
				+ " its effects on impact regardless - it would fire at the wrong time"
			)

## NO LOOP CHECK HERE, and that is a finding rather than an omission.
##
## A splitter bursting into splitters never ends, so this file grew a walk over
## EffectSpawn.data looking for a cycle - and the walk can never fire. Godot
## refuses to LOAD a .tres that references itself, directly or through an
## intermediate, so authored content cannot express the loop at all; the attempt
## was verified by building a splitter whose child spawned the splitter, which came back as
## four "cannot be loaded" errors before any of this ran.
##
## A check that cannot fire is worse than no check, because it reads like cover.

func _validate_modifiers(path: String, modifiers: Array) -> void:
	var valid_stats := StatTypes.Stat.values()
	var valid_types := StatTypes.Modifier.values()

	for i in modifiers.size():
		var modifier: StatModifier = modifiers[i]
		if modifier == null:
			_errors.append("%s : modifier[%d] is null (deleted resource?)" % [path, i])
			continue
		if not valid_stats.has(modifier.stat):
			_errors.append("%s : modifier[%d] has a stat outside the enum (%d)" % [path, i, modifier.stat])
		if not valid_types.has(modifier.modifier_type):
			_errors.append("%s : modifier[%d] has an unknown modifier type (%d)" % [path, i, modifier.modifier_type])
		if is_zero_approx(modifier.value):
			_warnings.append("%s : modifier[%d] has value 0 (mistake?)" % [path, i])

func _validate_effects(path: String, effects: Array) -> void:
	for i in effects.size():
		var effect: DynamicEffect = effects[i]
		if effect == null:
			_errors.append("%s : effect[%d] is null (deleted effect script?)" % [path, i])
			continue

		var hooks: Array = effect.get_hooks()
		if hooks.is_empty():
			_errors.append("%s : effect[%d] declares no hooks" % [path, i])
		for hook in hooks:
			if not Hooks.KINDS.has(hook):
				_errors.append("%s : effect[%d] declares an unknown hook (%d)" % [path, i, hook])

		if effect is EffectBlast:
			_validate_blast(path, "effect[%d]" % i, (effect as EffectBlast).blast)
		if effect is EffectOnEvent:
			_validate_on_event(path, "effect[%d]" % i, effect as EffectOnEvent)

		var live := effect as EffectStatPerValue
		if live != null:
			if live.step <= 0.0:
				_errors.append("%s : effect[%d] counts in steps of %.2f" % [path, i, live.step])
			if live.source == EffectStatPerValue.Source.STAT:
				# Two such effects reading each other's stat climb on every tick.
				if live.max_steps <= 0:
					_errors.append("%s : effect[%d] reads a stat with no max_steps" % [path, i])
				if live.read_stat == live.stat:
					_errors.append("%s : effect[%d] feeds the very stat it reads" % [path, i])

		var spawn := effect as EffectSpawn
		if spawn != null:
			if spawn.data == null:
				_errors.append("%s : effect[%d] spawns nothing at all" % [path, i])
			if spawn.count <= 0:
				_errors.append(
					"%s : effect[%d] spawns a count of %d" % [path, i, spawn.count]
				)
			if spawn.trigger == EffectSpawn.Trigger.ON_INTERVAL and spawn.interval <= 0.0:
				_errors.append(
					"%s : effect[%d] is on a timer of %.1fs, which never fires"
					% [path, i, spawn.interval]
				)

## "When X, then Y" with a half missing: it loads, sells, describes itself and
## never does a thing.
func _validate_on_event(path: String, label: String, effect: EffectOnEvent) -> void:
	if effect.chance <= 0.0:
		_errors.append("%s : %s has no chance of ever happening" % [path, label])
	if effect.every < 1:
		_errors.append("%s : %s counts every %d occasions" % [path, label, effect.every])
	if effect.occasion == EffectOnEvent.Occasion.INTERVAL and effect.interval <= 0.0:
		_errors.append("%s : %s is on a timer of %.1fs" % [path, label, effect.interval])
	if effect is EffectBlastOnEvent:
		_validate_blast(path, label, (effect as EffectBlastOnEvent).blast)
	if effect is EffectStatusOnEvent and (effect as EffectStatusOnEvent).status == null:
		_errors.append("%s : %s puts no status on anybody" % [path, label])
	if effect is EffectRandomStatOnEvent and (effect as EffectRandomStatOnEvent).options.is_empty():
		_errors.append("%s : %s has nothing to pick from" % [path, label])
	var buff := effect as EffectBuffOnEvent
	if buff != null and buff.lasts == EffectBuffOnEvent.Lasts.SECONDS and buff.duration <= 0.0:
		_errors.append("%s : %s is a buff of no length" % [path, label])

## An explosion that loads, prices, sells and goes off for nothing.
##
## Every failure here is silent at runtime: a blast with no radius catches
## nobody, and a blast with no damage catches everybody and does nothing to them.
## Neither logs anything, and both read as "the explosion is not working" long
## after whoever authored it has moved on.
func _validate_blast(path: String, label: String, blast: BlastData) -> void:
	if blast == null:
		_errors.append("%s : %s explodes with no BlastData at all" % [path, label])
		return

	if blast.strokes.is_empty() and blast.radius <= 0.0:
		_errors.append("%s : %s has a blast radius of %.1f, which reaches nobody"
			% [path, label, blast.radius])

	if not blast.strokes.is_empty():
		if blast.stroke_width <= 0.0:
			_errors.append("%s : %s has strokes but a stroke_width of %.1f, which reaches nobody"
				% [path, label, blast.stroke_width])
		for stroke in blast.strokes:
			if stroke.size() < 2:
				_errors.append("%s : %s has a stroke of %d point(s) - a stroke needs two"
					% [path, label, stroke.size()])
				continue
			# A stroke bending tighter than half its own width folds its outline
			# over itself: the mark draws, but as a pinched, overlapping blade.
			var widths := blast.widths_along(stroke, 1.0)
			for i in range(1, stroke.size() - 1):
				var bend := _turn_radius(stroke[i - 1], stroke[i], stroke[i + 1])
				if bend < widths[i] * 0.5:
					_warnings.append("%s : %s bends at point %d tighter (%.0f) than half its width (%.0f) - the mark folds over itself"
						% [path, label, i, bend, widths[i] * 0.5])
					break
		if blast.stroke_taper < 0.0 or blast.stroke_taper > 1.0:
			_errors.append("%s : %s has a stroke_taper of %.2f - it must be in [0, 1]"
				% [path, label, blast.stroke_taper])

	if blast.linger_time > 0.0 and blast.linger_interval <= 0.0:
		_errors.append("%s : %s lingers with no interval between hits" % [path, label])

	if blast.fuse_time < 0.0:
		_errors.append("%s : %s has a negative fuse_time - 0 is an instant blast"
			% [path, label])

	# An empty scaling table means "all of my own damage type", which is a real
	# number for a player carrying elemental items and exactly zero for every
	# authored enemy. Base damage of nothing on top of it is a blast that only
	# works for half the things that can hold it.
	if blast.base_damage <= 0.0 and blast.damage_scaling.is_empty():
		_warnings.append(
			"%s : %s has no base damage and no scaling, so it deals only whatever"
			% [path, label]
			+ " its source's own damage type happens to be"
		)

	for scaling in blast.damage_scaling:
		if scaling == null:
			_errors.append("%s : %s has a null entry in damage_scaling" % [path, label])
		elif not StatTypes.Stat.values().has(scaling.stat):
			_errors.append("%s : %s scales off a stat outside the enum (%d)"
				% [path, label, scaling.stat])

## A creature's weapons and where they sit.
##
## A null entry, or an entry with no weapon, is dropped by carried_weapons() in
## silence - a shooting bug that quietly stops shooting. A point outside the
## creature's own picture loads and fires perfectly well, from thin air beside
## it, which is the kind of mistake a measured-by-hand coordinate invites.
func _validate_armaments(path: String, creature: EnemyData) -> void:
	if creature.armaments_take_turns and creature.armaments.size() < 2:
		_warnings.append("%s : armaments_take_turns with fewer than two armaments - there is nobody to take turns with" % path)
	for i in creature.armaments.size():
		var armament: Armament = creature.armaments[i]
		if armament == null:
			_errors.append("%s : armaments[%d] is null (deleted resource?)" % [path, i])
			continue
		if armament.weapon == null:
			_errors.append("%s : armaments[%d] has no weapon, it never fires" % [path, i])
		_validate_clip(path, i, armament)
		var book := creature.flipbook
		if armament.follows_head:
			_validate_head_armament(path, i, creature)
		elif creature.appearance == null and book != null and book.sheet != null:
			if not book.picture().has_point(armament.position):
				_warnings.append(
					"%s : armaments[%d] sits at %s, outside the creature's picture - its shots appear from thin air"
					% [path, i, armament.position]
				)

## A hatch that cannot happen, or happens wrong. Each loads and runs without a
## word: half a hatch never hatches, a larva hatching into itself does it for
## ever, a release outside the clip is born on a frame nobody sees, and a hatch
## time shorter than the clip's lead is born late.
func _validate_hatch(path: String, creature: EnemyData) -> void:
	if creature.hatches_into == null and creature.hatch_time <= 0.0 and creature.hatch_clip == null:
		return
	if creature.hatches_into == null:
		_warnings.append("%s : hatch_time or hatch_clip set but no hatches_into - it never hatches" % path)
		return
	if creature.hatch_time <= 0.0:
		_warnings.append("%s : hatches_into set but hatch_time is 0 - it never hatches" % path)
		return
	if creature.hatch_time_max > 0.0 and creature.hatch_time_max < creature.hatch_time:
		_warnings.append("%s : hatch_time_max %.2fs is below hatch_time %.2fs - it is ignored and every one hatches at hatch_time"
			% [path, creature.hatch_time_max, creature.hatch_time])
	if creature.hatches_into == creature or creature.hatches_into.hatches_into == creature:
		_errors.append("%s : hatches into itself - one larva becomes an endless chain" % path)
	if creature.hatch_clip == null or creature.hatch_clip.sheet == null:
		_warnings.append("%s : hatches with no hatch_clip - the new creature appears with no warning" % path)
		return
	if creature.hatch_release_frame < 0 or creature.hatch_release_frame >= creature.hatch_clip.frames:
		_errors.append("%s : hatch_release_frame %d is outside the %d-frame hatch_clip"
			% [path, creature.hatch_release_frame, creature.hatch_clip.frames])
	elif creature.hatch_time < creature.hatch_lead():
		_warnings.append("%s : hatch_time %.2fs is shorter than the clip's %.2fs lead - it hatches late, at %.2fs"
			% [path, creature.hatch_time, creature.hatch_lead(), creature.hatch_lead()])

## A weapon riding a layered head. Without a layered body there is no head to
## ride and the shot leaves the collider's centre; a second one shares the one
## head; and an attack drawn longer than the gap between attacks is cut off by
## the next, so the horns snap back to the start mid-recoil.
func _validate_head_armament(path: String, index: int, creature: EnemyData) -> void:
	var book := creature.flipbook as LayeredFlipbookData
	if book == null or creature.appearance != null:
		_errors.append("%s : armaments[%d] follows_head, but the creature has no layered head to follow - it fires from its centre" % [path, index])
		return
	for j in index:
		if creature.armaments[j] != null and creature.armaments[j].follows_head:
			_warnings.append("%s : armaments[%d] and [%d] both follow the head - only the first plays its attack" % [path, j, index])
			return
	var weapon := creature.armaments[index].weapon
	if weapon == null or weapon.firing == null:
		return
	var charge := weapon.projectile.charge_time if weapon.projectile != null else 0.0
	var drawn := book.attack_length(charge)
	if drawn > weapon.firing.base_interval:
		_warnings.append("%s : armaments[%d]'s head attack lasts %.2fs, longer than the %.2fs between its attacks - the next one cuts it off" % [path, index, drawn, weapon.firing.base_interval])

## A movement behaviour whose numbers contradict each other, or its creature.
##
## Each of these loads and runs without a word. A shooter that holds beyond its
## weapon's reach stands in the open never firing; one whose flee radius is
## wider than its hold radius never holds at all, it only runs; and one that
## keeps its distance with nothing to shoot is a bug that simply avoids you.
func _validate_movement(path: String, creature: EnemyData) -> void:
	var charge := creature.movement as ChargeBehavior
	if charge != null:
		_validate_charge(path, charge)
		return
	var wander := creature.movement as WanderBehavior
	if wander != null:
		if wander.speed_share <= 0.0:
			_errors.append("%s : speed_share must be above 0 - it never moves" % path)
		if wander.max_edge_margin < 0.0 or wander.max_edge_margin >= 0.5:
			_errors.append("%s : max_edge_margin must be in [0, 0.5) - at half the arena there is nowhere left to fly to" % path)
		return
	var shy := creature.movement as SkittishBehavior
	if shy != null:
		if shy.flee_distance < 0.0 or shy.stroll_radius < 0.0 or shy.rest_min < 0.0 or shy.stroll_timeout <= 0.0:
			_errors.append("%s : flee_distance, stroll_radius and rest_min may not be negative, and stroll_timeout must be above 0" % path)
		if shy.rest_max < shy.rest_min:
			_errors.append("%s : rest_max %.2f is below rest_min %.2f" % [path, shy.rest_max, shy.rest_min])
		# Without a gap it calms down the moment it has fled, and a player
		# standing on the line turns it round every frame.
		if shy.calm_distance <= shy.flee_distance:
			_warnings.append("%s : calm_distance %.0f is not beyond flee_distance %.0f - on the line it turns round every frame" % [path, shy.calm_distance, shy.flee_distance])
		return
	var drift := creature.movement as MeanderBehavior
	if drift != null:
		if drift.leg_min <= 0.0 or drift.pause_min < 0.0 or drift.leg_timeout <= 0.0:
			_errors.append("%s : leg_min and leg_timeout must be above 0, and pause_min may not be negative" % path)
		if drift.leg_max < drift.leg_min:
			_errors.append("%s : leg_max %.0f is below leg_min %.0f" % [path, drift.leg_max, drift.leg_min])
		if drift.pause_max < drift.pause_min:
			_errors.append("%s : pause_max %.2f is below pause_min %.2f" % [path, drift.pause_max, drift.pause_min])
		# Past a right angle either way a leg can point AWAY from the player, and
		# the creature stops closing in on average - it wanders instead.
		if drift.max_veer >= PI * 0.5:
			_warnings.append("%s : max_veer %.2f reaches a right angle - its legs can lead away and it stops closing in" % [path, drift.max_veer])
		return
	var cut := creature.movement as InterceptBehavior
	if cut != null:
		if cut.side_distance < 0.0 or cut.lead_time < 0.0 or cut.max_lead < 0.0:
			_errors.append("%s : side_distance, lead_time and max_lead may not be negative" % path)
		# Beside the player must not mean touching them: inside the two
		# colliders a standing player takes contact damage from a bug at rest.
		# A side_distance of exactly 0 is the other intent, stated outright:
		# a spot ON the player, run ahead of them - the Stiltfang's.
		if cut.side_distance > 0.0 and cut.side_distance <= creature.collider_radius + 24.0:
			_warnings.append(
				"%s : side_distance %.0f is within touching distance (%.0f + a player's 24) - it parks ON the player"
				% [path, cut.side_distance, creature.collider_radius])
		return
	var keep := creature.movement as KeepDistanceBehavior
	if keep == null:
		return
	if keep.retreat_distance >= keep.hold_distance:
		_errors.append(
			"%s : retreat_distance %.0f is not below hold_distance %.0f - it flees and never holds"
			% [path, keep.retreat_distance, keep.hold_distance]
		)
	if keep.hold_slack < 0.0:
		_errors.append("%s : negative hold_slack" % path)
	var carried := creature.carried_weapons()
	if carried.is_empty():
		_warnings.append("%s : keeps its distance but carries no weapon - it only avoids you" % path)
	for weapon in carried:
		var reach := WeaponModel.new(weapon).stats.get_stat(StatTypes.Stat.RANGE)
		if keep.hold_distance > reach:
			_warnings.append(
				"%s : holds at %.0f but %s reaches only %.0f - it stands where it cannot shoot"
				% [path, keep.hold_distance, weapon.display_key, reach]
			)


## A charge that cannot happen, or that cannot be seen coming. Each loads and
## runs without a word: no trigger distance never stops, no length dashes
## nowhere, and a share of 0 stands in place for ever.
func _validate_charge(path: String, charge: ChargeBehavior) -> void:
	if charge.trigger_distance <= 0.0:
		_errors.append("%s : trigger_distance must be above 0 - it would never charge" % path)
	if charge.charge_length <= 0.0:
		_errors.append("%s : charge_length must be above 0 - the dash goes nowhere" % path)
	if charge.approach_speed_share <= 0.0:
		_errors.append("%s : approach_speed_share must be above 0 - it never walks in" % path)
	if charge.windup_time < 0.0:
		_errors.append("%s : negative windup_time" % path)
	if charge.recovery_time < 0.0:
		_errors.append("%s : negative recovery_time" % path)
	elif charge.windup_time <= 0.0:
		_warnings.append("%s : no wind-up - the stop is the only warning a charge gives" % path)

## The radius of the circle through three points - how tightly a polyline turns
## at the middle one. Straight is INF.
func _turn_radius(a: Vector2, b: Vector2, c: Vector2) -> float:
	var cross := (b - a).cross(c - b)
	if absf(cross) < 0.0001:
		return INF
	return a.distance_to(b) * b.distance_to(c) * c.distance_to(a) / (2.0 * absf(cross))

## An attack clip that cannot line up with its attack. Each of these loads and
## plays: a clip shorter than the lead-in snaps back to the walk before the shot
## it was drawn for, and one outlasting the attack's cycle is cut off by the next
## attack, which restarts it.
func _validate_clip(path: String, index: int, armament: Armament) -> void:
	var clip := armament.clip
	if clip == null:
		return
	if clip.sheet == null:
		_errors.append("%s : armaments[%d] has a clip with no sheet" % [path, index])
		return
	if clip.frames_per_second <= 0.0:
		_errors.append("%s : armaments[%d] has a clip with no frame rate" % [path, index])
		return
	var weapon := armament.weapon
	if weapon == null:
		return
	if weapon.attack_lead <= 0.0:
		_warnings.append("%s : armaments[%d] has a clip but its weapon has no attack_lead - the clip starts on the shot it was drawn to lead up to" % [path, index])
	elif clip.clip_length() < weapon.attack_lead:
		_warnings.append("%s : armaments[%d]'s clip ends (%.2fs) before its weapon's lead-in (%.2fs) - it never shows the shot" % [path, index, clip.clip_length(), weapon.attack_lead])
	if weapon.firing != null:
		var cycle := weapon.firing.base_interval
		if weapon.firing is FiringBurst:
			var burst := weapon.firing as FiringBurst
			cycle += float(maxi(0, burst.shots_per_burst - 1)) * burst.shot_interval
		if clip.clip_length() > cycle:
			_warnings.append("%s : armaments[%d]'s clip lasts %.2fs, longer than the %.2fs between its attacks - the next one cuts it off" % [path, index, clip.clip_length(), cycle])

## Death clips that cannot play, and a death blast with nothing to show for it.
## Each loads without a word: the clips play only on a FUSED death blast, so on
## any other they are art nobody ever sees; and a blast that draws no flash of
## its own goes off invisibly unless a burst clip draws it instead.
func _validate_death_clips(path: String, creature: EnemyData) -> void:
	var fused := false
	var hidden := false
	for effect in creature.innate_effects:
		var burst := effect as EffectBlast
		if burst == null or burst.blast == null or burst.trigger != EffectBlast.Trigger.ON_DEATH:
			continue
		fused = fused or burst.blast.fuse_time > 0.0
		hidden = hidden or not burst.blast.shows_flash
	for pair in [["fuse_clip", creature.fuse_clip], ["burst_clip", creature.burst_clip]]:
		var clip: FlipbookData = pair[1]
		if clip == null:
			continue
		if clip.sheet == null:
			_errors.append("%s : %s has no sheet" % [path, pair[0]])
		elif clip.frames_per_second <= 0.0:
			_errors.append("%s : %s has no frame rate" % [path, pair[0]])
		if not fused:
			_warnings.append("%s : %s plays only on a death blast with a fuse, and this creature has none - it is never seen" % [path, pair[0]])
	if hidden and creature.burst_clip == null:
		_warnings.append("%s : its death blast shows no flash and it has no burst_clip - it goes off unseen" % path)
