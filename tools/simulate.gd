extends SceneTree

## Balance simulations: plays whole runs with a bot, many at once, and prints a
## ranking. It costs nothing but time on this computer.
##
##   Godot --headless --path . --script res://tools/simulate.gd -- --list
##   Godot --headless --path . --script res://tools/simulate.gd -- --group=weapons --seeds=10
##
##   --group=weapons     Standard Unit with a rack of ONE family, per family
##   --group=classes     the same with one weapon CLASS, its set bonus included
##   --group=characters  every character with its own start and the whole shop
##   --group=idle        the player who does not play: stands still, or buys nothing
##   --group=all         the default, and may be a list: weapons,classes
##   --only=NAME,NAME    just these scenarios of the group, by their names in the list
##   --bonuses=off       weapon classes grant nothing, so a weapon is judged alone
##   --style=hunt        approach enemies. Also try orbit, collector and play
##   --bench=flow --rate=4  one fixed benchmark per scenario (no shop)
##   --stop-after=N      stop after N waves with normal deaths
##   --seeds=N           runs per scenario, each on its own seed (10)
##   --first=N           the first of those seeds (1), to try a change on fresh ones
##   --parallel=N        runs at once (8)
##   --unkillable=N      nobody dies and a run stops after wave N, ranked by how
##                       many enemies are ALIVE on average: the only way to see
##                       a weapon that is too strong in the hands of a clumsy bot
##   --list              print what WOULD run and stop
##
## One thing differs between two rows of a group and nothing else does: the same
## seeds, the same bot, the same shop rules. It exits non-zero when a scenario
## breaks its own expectation (see IDLE), so it can guard a change to the waves.

const RUNNER := "res://tools/simulated_run.gd"
const SHOP := "res://content/shop/default_shop.tres"
const CLASSES := "res://content/weapons/classes/default_classes.tres"
const ROSTER := "res://content/characters/default_characters.tres"
const RESULTS := "user://simulations"
const GROUPS: Array[String] = ["weapons", "classes", "characters", "idle"]

## A run nobody plays must be lost. The numbers are the most waves it may
## survive on average: standing on one spot, and walking but buying nothing.
const IDLE := {"still": 2.0, "no_weapon": 3.0, "no_shop": 4.0, "three_weapons": 7.0}

## A row this many waves off its group's middle is called out.
const OUTLIER := 4.0

## Seconds after which a run is given up on, and what an average one takes on
## one of eight processes - the second only feeds the estimate.
const TIMEOUT := 600.0
const TYPICAL_SECONDS := 55.0

class Job:
	var scenario: Dictionary
	var run_seed: int
	var path: String
	var pid: int = -1
	var started: float = 0.0

var _groups: Array[String] = GROUPS.duplicate()
var _only: PackedStringArray = []
var _bonuses := "on"
var _seeds := 10
var _first := 1
var _parallel := 8
var _unkillable := 0
var _style := "play"
var _extra := {}
var _list_only := false

var _scenarios: Array[Dictionary] = []
var _waiting: Array[Job] = []
var _running: Array[Job] = []
var _done := 0
var _total := 0
var _started := 0.0
var _folder := ""

func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		var pair := argument.trim_prefix("--").split("=")
		var value := pair[1] if pair.size() == 2 else ""
		match pair[0]:
			"list": _list_only = true
			"only": _only = value.split(",")
			"bonuses": _bonuses = value
			"seeds": _seeds = maxi(1, int(value))
			"first": _first = maxi(1, int(value))
			"parallel": _parallel = clampi(int(value), 1, OS.get_processor_count())
			"style": _style = value
			"stop-after", "bench", "rate", "shopping": _extra[pair[0]] = value
			"unkillable": _unkillable = maxi(0, int(value))
			"group":
				if value != "all":
					_groups.assign(value.split(","))
			_:
				printerr("Unknown option: " + argument)
				quit(2)
				return
	for group in _groups:
		if not GROUPS.has(group):
			printerr("Unknown group '%s', expected one of %s" % [group, ", ".join(GROUPS)])
			quit(2)
			return
		_add_group(group)

	_total = _scenarios.size() * _seeds
	_print_plan()
	if _list_only or _total == 0:
		quit(0 if _total > 0 else 2)
		return
	_queue_jobs()

func _add_group(group: String) -> void:
	match group:
		"weapons":
			for weapon in (load(SHOP) as ShopData).weapon_pool:
				if weapon.tier == 1:
					var family := weapon.resource_path.get_file().get_basename().trim_suffix("_1")
					_add(group, family, {"family": family})
		"classes":
			for weapon_class in (load(CLASSES) as WeaponClassSet).classes:
				_add(group, String(weapon_class.tag), {"class": String(weapon_class.tag)})
		"characters":
			for character in (load(ROSTER) as CharacterSet).characters:
				var id := character.resource_path.get_file().get_basename()
				_add(group, id, {"character": id})
		"idle":
			for style: String in IDLE:
				_add(group, style, {"style": style})

func _add(group: String, id: String, options: Dictionary) -> void:
	if _only.is_empty() or _only.has(id):
		options["bonuses"] = _bonuses
		options.merge(_extra)
		if not options.has("style"):
			options["style"] = _style
		options["unkillable"] = str(_unkillable)
		_scenarios.append({"group": group, "name": id, "options": options, "results": []})

func _print_plan() -> void:
	for group in _groups:
		var names: Array[String] = []
		for scenario in _scenarios:
			if scenario["group"] == group:
				names.append(scenario["name"])
		print("%-11s %3d scenarios: %s" % [group, names.size(), ", ".join(names)])
	print("%d scenarios x %d seeds = %d runs, %d at a time, roughly %d minutes" % [
		_scenarios.size(), _seeds, _total, _parallel,
		ceili(float(_total) * TYPICAL_SECONDS / float(_parallel) / 60.0),
	])

func _queue_jobs() -> void:
	_folder = ProjectSettings.globalize_path(RESULTS).path_join(
		Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	)
	DirAccess.make_dir_recursive_absolute(_folder)
	# Seed by seed, so stopping halfway leaves every row with some runs.
	for run_seed in range(_first, _first + _seeds):
		for scenario in _scenarios:
			var job := Job.new()
			job.scenario = scenario
			job.run_seed = run_seed
			job.path = _folder.path_join("%s_%s_%d.json" % [scenario["group"], scenario["name"], run_seed])
			_waiting.append(job)
	_started = _now()

func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0

func _process(_delta: float) -> bool:
	if _folder == "":
		return false
	for job in _running.duplicate():
		if OS.is_process_running(job.pid) and _now() - job.started < TIMEOUT:
			continue
		if OS.is_process_running(job.pid):
			OS.kill(job.pid)
		_running.erase(job)
		_collect(job)
	while _running.size() < _parallel and not _waiting.is_empty():
		_start(_waiting.pop_front())
	if _running.is_empty() and _waiting.is_empty():
		_folder = _finish()
		return true
	OS.delay_msec(100)
	return false

func _start(job: Job) -> void:
	var arguments := PackedStringArray([
		"--headless", "--fixed-fps", "30", "--path", ProjectSettings.globalize_path("res://"),
		"--script", RUNNER, "--", "--seed=%d" % job.run_seed, "--result=" + job.path,
	])
	var options: Dictionary = job.scenario["options"]
	for option: String in options:
		arguments.append("--%s=%s" % [option, options[option]])
	job.started = _now()
	job.pid = OS.create_process(OS.get_executable_path(), arguments)
	_running.append(job)

func _collect(job: Job) -> void:
	_done += 1
	var result: Variant = null
	if FileAccess.file_exists(job.path):
		result = JSON.parse_string(FileAccess.get_file_as_string(job.path))
	if result is Dictionary:
		(job.scenario["results"] as Array).append(result)
	else:
		printerr("  no result from %s, seed %d" % [job.scenario["name"], job.run_seed])
	if _done % 10 == 0 or _done == _total:
		var left := (_now() - _started) / float(_done) * float(_total - _done)
		print("  %d of %d runs, about %d min left" % [_done, _total, ceili(left / 60.0)])

# --- the report --------------------------------------------------------------

func _finish() -> String:
	var failures: Array[String] = []
	var table := PackedStringArray(["group,name,runs,win_rate,waves,lowest_hp,damage_taken,dealt,kills,earned,alive"])
	for group in _groups:
		var rows: Array[Dictionary] = []
		for scenario in _scenarios:
			if scenario["group"] == group:
				rows.append(_summary(scenario))
		if rows.is_empty():
			continue
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if _unkillable > 0:
				return a["alive"] < b["alive"]
			return a["waves"] > b["waves"] if a["wins"] == b["wins"] else a["wins"] > b["wins"])
		var middle: float = rows[floori(rows.size() * 0.5)]["waves"]

		print("\n%s\n%-20s %5s %7s %8s %7s %8s %8s %6s" % [group.to_upper(), "", "wins", "waves", "dealt", "kills", "earned", "hurt", "alive"])
		for row in rows:
			var note := ""
			if row["runs"] < _seeds:
				note = "  only %d runs" % row["runs"]
				failures.append("%s is missing runs" % row["name"])
			if group == "idle" and _unkillable == 0 and not _extra.has("bench") and not _extra.has("stop-after"):
				if row["waves"] > float(IDLE[row["name"]]):
					note += "  TOO EASY, at most %.0f waves" % float(IDLE[row["name"]])
					failures.append("%s survives too long" % row["name"])
			elif absf(row["waves"] - middle) >= OUTLIER:
				note += "  far %s the rest" % ("above" if row["waves"] > middle else "below")
			print("%-20s %4.0f%% %7.1f %8.0f %7.0f %8.0f %8.0f %6.1f%s" % [
				row["name"], row["wins"] * 100.0, row["waves"], row["dealt"], row["kills"], row["earned"], row["damage_taken"], row["alive"], note,
			])
			table.append("%s,%s,%d,%.2f,%.1f,%.2f,%.0f,%.0f,%.0f,%.0f,%.2f" % [
				group, row["name"], row["runs"], row["wins"], row["waves"], row["lowest_hp"],
				row["damage_taken"], row["dealt"], row["kills"], row["earned"], row["alive"],
			])

	var report := _folder.path_join("report.csv")
	var file := FileAccess.open(report, FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(table) + "\n")
		file.close()
	print("\n%d runs in %d min. Saved to %s" % [_done, ceili((_now() - _started) / 60.0), report])
	print("Human review required. Check visible density and shop progression in the per-wave JSON.")
	for failure in failures:
		printerr("  FAIL  " + failure)
	quit(1 if not failures.is_empty() else 0)
	return ""

func _summary(scenario: Dictionary) -> Dictionary:
	var results: Array = scenario["results"]
	var row := {"name": scenario["name"], "runs": results.size(), "wins": 0.0}
	for result: Dictionary in results:
		row["wins"] += 1.0 / float(results.size()) if result["won"] else 0.0
	for field: String in ["waves", "lowest_hp", "damage_taken", "dealt", "kills", "earned", "alive"]:
		var total := 0.0
		for result: Dictionary in results:
			total += float(result[field])
		row[field] = total / float(maxi(1, results.size()))
	return row
