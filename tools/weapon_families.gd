class_name WeaponFamilies

## EVERY WEAPON THE PLAYER CAN BUY, one line each. tools/build_weapons.gd turns
## a line into its four tiers in content/weapons/, its shot in
## content/projectiles/, its names in content/locale/en.po, its place in the
## shop and its row in docs/weapon_list.md:
##
##   Godot --headless --path . --script res://tools/build_weapons.gd
##
## EDIT THIS TABLE, NEVER THOSE FILES: they are overwritten. A tier multiplies
## damage by 1.55 and the price by 2.2 and changes nothing else.
##
## The numbers were set by playing each one alone (tools/simulate.gd
## --group=weapons), so that a rack of any of them lasts about as many waves.
##
##   id, note            file name and name; what it is, for the list
##   dmg, every, price   tier I; seconds between attacks
##   range               a distance for what shoots; for a swing or an orbit a
##                       multiplier on its reach, 200 being x1
##   crit, crit_x        chance; extra on top of the usual x2
##   el                  its damage is ELEMENTAL
##   share, also         how much of the holder's own damage bonus it takes; other
##                       stats that feed it, {STAT: coefficient}
##   cone, fan, ring     shots an attack lets go, and how they are laid out
##   spread              degrees either side
##   pierce, bounce
##   burst [shots, gap], windup [up, down, least, rate], lead
##   heat [a shot, capacity, vented a second]
##   target              near (default), weak, tough, far, crowd
##   shot {}             a projectile of its own instead of the plain bullet
##   beam {} swing [] orbit {} machine {} strike {}   what it is instead of a gun
##   fx []               effects, by the names build_weapons.gd knows

const GUNS: Array[Dictionary] = [
	{"id": "bolt_driver", "note": "The plain pistol. Nothing wrong with it.", "dmg": 5, "every": 0.44, "price": 12, "range": 560, "crit": 0.1, "spread": 3, "kick": 12, "tags": ["gun"]},
	{"id": "rivet_repeater", "note": "Fast and light: armor stops it.", "dmg": 3, "every": 0.48, "price": 14, "range": 500, "spread": 6, "share": 0.5, "kick": 7, "tags": ["gun", "rapid"]},
	{"id": "patrol_carbine", "note": "The middle road: half the pace of a repeater, twice the bite.", "dmg": 4, "every": 0.42, "price": 14, "range": 620, "spread": 3, "share": 0.75, "kick": 9, "tags": ["gun"]},
	{"id": "battle_rifle", "note": "Slower, heavier, further.", "dmg": 12, "every": 0.64, "price": 18, "range": 700, "crit": 0.12, "spread": 1, "kick": 17, "tags": ["gun"]},
	{"id": "hand_cannon", "note": "One big round. A third of them crit.", "dmg": 11, "every": 0.47, "price": 18, "range": 520, "crit": 0.33, "spread": 2, "kick": 24, "tags": ["gun"]},
	{"id": "twin_pistols", "note": "Two rounds side by side, always.", "dmg": 3, "every": 0.82, "price": 14, "range": 500, "fan": 2, "spread": 5, "kick": 10, "tags": ["gun"]},
	{"id": "burst_carbine", "note": "Three quick ones, then a breath.", "dmg": 4, "every": 0.98, "price": 16, "range": 600, "spread": 3, "burst": [3, 0.07], "kick": 10, "tags": ["gun", "rapid"]},
	{"id": "lug_revolver", "note": "Six shots, a long reload, and the sixth hits three times as hard.", "dmg": 5, "every": 1.81, "price": 16, "range": 540, "crit": 0.1, "burst": [6, 0.17], "spread": 3, "kick": 14, "fx": [["nth", 6, 3.0]], "tags": ["gun"]},
	{"id": "belt_feeder", "note": "Spins up to three times its pace.", "dmg": 3, "every": 0.91, "price": 24, "range": 540, "spread": 9, "share": 0.4, "windup": [1.4, 1.0, 0.2, 3.0], "kick": 7, "tags": ["gun", "rapid"]},
	{"id": "heavy_stubber", "note": "Hits hard and fast until it overheats.", "dmg": 5, "every": 0.27, "price": 24, "range": 580, "spread": 7, "share": 0.5, "heat": [4, 80, 9.32], "kick": 11, "tags": ["gun", "rapid"]},
	{"id": "needle_array", "note": "A stream of pins at whatever is weakest.", "dmg": 2, "every": 0.236, "price": 26, "range": 460, "crit": 0.08, "spread": 5, "share": 0.35, "target": "weak", "kick": 5, "tags": ["gun", "rapid"]},
	{"id": "scatter_vent", "note": "Six pellets that fade with distance.", "dmg": 4, "every": 1.16, "price": 20, "range": 500, "cone": 6, "spread": 10, "falloff": [240, 480, 0.4], "kick": 20, "tags": ["gun"]},
	{"id": "sawn_pipe", "note": "Nine pellets at arm's length, and it shoves you backwards.", "dmg": 4, "every": 1.23, "price": 16, "range": 300, "cone": 9, "spread": 22, "recoil": 380, "kick": 28, "tags": ["gun"]},
	{"id": "slug_gun", "note": "A shotgun with one fat slug that knocks bugs flying.", "dmg": 12, "every": 0.55, "price": 18, "range": 480, "spread": 2, "kick": 24, "shot": {"size": 10, "length": 40, "speed": 2200, "knock": 700, "tint": "d9b36c"}, "tags": ["gun"]},
	{"id": "rear_guard", "note": "One forwards, one backwards.", "dmg": 5, "every": 0.46, "price": 14, "range": 520, "ring": 2, "spread": 3, "kick": 11, "tags": ["gun"]},
	{"id": "lawn_sprinkler", "note": "Eight rounds in every direction.", "dmg": 6, "every": 1, "price": 22, "range": 420, "ring": 8, "kick": 10, "tags": ["gun"]},
	{"id": "wide_load", "note": "A wall of five, evenly spaced.", "dmg": 4, "every": 1.25, "price": 18, "range": 520, "fan": 5, "spread": 20, "kick": 16, "tags": ["gun"]},
	{"id": "stuck_typewriter", "note": "Every hit makes it type faster, until you pause.", "dmg": 3, "every": 0.8, "price": 16, "range": 520, "spread": 5, "share": 0.6, "kick": 7, "fx": [["buff", "HIT", "ATTACK_SPEED", 0.06, 1.5, 25]], "tags": ["gun", "rapid"]},
	{"id": "nail_gun", "note": "Short range, straight through the first bug.", "dmg": 3, "every": 0.4, "price": 16, "range": 380, "spread": 4, "share": 0.5, "pierce": 1, "kick": 8, "shot": {"shape": "SPINE", "size": 4, "length": 34, "speed": 2300, "tint": "c9ced6"}, "tags": ["gun", "rapid"]},
	{"id": "last_word", "note": "A kill lets it speak again at once.", "dmg": 4, "every": 1.03, "price": 18, "range": 540, "crit": 0.1, "spread": 2, "kick": 18, "fx": [["reload", "KILL", 1.0]], "tags": ["gun"]},
]

const PRECISION: Array[Dictionary] = [
	{"id": "rail_spike", "note": "Aims at the toughest thing in sight and goes through six more.", "dmg": 26, "every": 0.8, "price": 40, "range": 880, "crit": 0.15, "spread": 0.5, "pierce": 6, "share": 1.5, "target": "tough", "kick": 26, "tags": ["gun"]},
	{"id": "long_rifle", "note": "The sniper: slow, sure, and from across the arena.", "dmg": 28, "every": 0.87, "price": 24, "range": 1000, "crit": 0.25, "share": 1.5, "pierce": 4, "kick": 28, "tags": ["gun"]},
	{"id": "overwatch_rifle", "note": "Shoots the farthest bug, harder beyond 450.", "dmg": 12, "every": 0.46, "price": 20, "range": 950, "crit": 0.1, "target": "far", "kick": 20, "fx": [["if", "TARGET_FAR", 450, 0.6]], "tags": ["gun"]},
	{"id": "first_impression", "note": "Double damage to anything still unhurt.", "dmg": 9, "every": 0.59, "price": 18, "range": 640, "crit": 0.1, "kick": 18, "fx": [["if", "TARGET_UNHURT", 0, 1.0]], "tags": ["gun"]},
	{"id": "mercy_pistol", "note": "Finishes what others started: +200% below 40% health.", "dmg": 5, "every": 0.44, "price": 14, "range": 540, "target": "weak", "spread": 2, "kick": 12, "fx": [["if", "TARGET_BELOW", 0.4, 2.0]], "tags": ["gun"]},
	{"id": "carapace_cracker", "note": "Ignores two thirds of a shell.", "dmg": 9, "every": 0.53, "price": 20, "range": 600, "crit": 0.05, "target": "tough", "kick": 20, "fx": [["armor", 0.65]], "tags": ["gun"]},
	{"id": "trophy_rifle", "note": "Big game only: +80% against anything with 40 health or more.", "dmg": 11, "every": 0.52, "price": 20, "range": 760, "crit": 0.15, "target": "tough", "kick": 22, "fx": [["if", "TARGET_TOUGH", 40, 0.8]], "tags": ["gun"]},
	{"id": "jackpot_revolver", "note": "One shot in eight pays five times over.", "dmg": 7, "every": 0.46, "price": 16, "range": 540, "crit": 0.12, "crit_x": 3.0, "spread": 3, "kick": 14, "tags": ["gun"]},
	{"id": "coil_lance", "note": "Charges in your hand, then goes through everything.", "dmg": 20, "every": 1.0, "price": 28, "range": 900, "crit": 0.1, "pierce": 30, "share": 1.4, "kick": 26, "shot": {"shape": "SPINE", "size": 16, "length": 90, "speed": 2600, "charge": 0.5, "keep_pierce": 1.0, "tint": "8fd6ff"}, "tags": ["gun"]},
	{"id": "laser_sight", "note": "A thin red line that never misses.", "dmg": 4, "every": 0.62, "price": 18, "range": 640, "share": 0.8, "beam": {"width": 5, "tint": "ff5a4a"}, "tags": ["gun"]},
]

const RICOCHET: Array[Dictionary] = [
	{"id": "carom_pistol", "note": "Every round finds two more.", "dmg": 4, "every": 0.94, "price": 16, "range": 540, "crit": 0.08, "spread": 4, "bounce": 2, "kick": 12, "tags": ["bouncy"]},
	{"id": "pinball_launcher", "note": "Four balls, four bounces each.", "dmg": 2, "every": 1.13, "price": 44, "range": 520, "crit": 0.08, "cone": 4, "spread": 24, "bounce": 4, "kick": 16, "tags": ["bouncy"]},
	{"id": "bank_shot", "note": "Gains half its damage again with every ricochet.", "dmg": 3, "every": 1.33, "price": 20, "range": 560, "bounce": 3, "kick": 15, "shot": {"shape": "TRACER", "size": 6, "length": 40, "speed": 2400, "keep_bounce": 1.5, "tint": "ffd15c"}, "tags": ["bouncy"]},
	{"id": "trick_pistol", "note": "Weak on the first bug, three times as strong after a bounce.", "dmg": 3, "every": 0.83, "price": 16, "range": 520, "bounce": 1, "spread": 3, "kick": 10, "fx": [["if", "BOUNCED", 0, 2.0]], "tags": ["bouncy", "gun"]},
	{"id": "bearing_hose", "note": "A hose of ball bearings, one bounce apiece.", "dmg": 2, "every": 0.57, "price": 24, "range": 460, "bounce": 1, "spread": 9, "share": 0.35, "kick": 5, "shot": {"size": 5, "speed": 1700, "tint": "c7ccd4"}, "tags": ["bouncy", "rapid"]},
	{"id": "super_ball", "note": "Rebounds off the arena walls six times and goes through everyone.", "dmg": 7, "every": 2.07, "price": 20, "range": 700, "pierce": 60, "kick": 12, "shot": {"size": 14, "speed": 1100, "life": 7.0, "walls": 6, "keep_pierce": 1.0, "keep_bounce": 1.0, "tint": "ff6fae"}, "tags": ["bouncy"]},
	{"id": "hubcap_thrower", "note": "A spinning hubcap that skips across five bugs.", "dmg": 4, "every": 1.28, "price": 20, "range": 520, "bounce": 4, "kick": 14, "shot": {"shape": "SAW", "size": 13, "speed": 1300, "keep_bounce": 0.95, "tint": "b9c2cc"}, "tags": ["bouncy"]},
	{"id": "gumball_machine", "note": "Three gumballs in any old direction, three bounces each.", "dmg": 3, "every": 1.14, "price": 22, "range": 480, "ring": 3, "spread": 60, "bounce": 3, "kick": 9, "shot": {"size": 9, "speed": 1200, "tint": "7fd9a0"}, "tags": ["bouncy"]},
	{"id": "billiard_cannon", "note": "A cue ball: hits, shoves, and goes for the next.", "dmg": 9, "every": 1.54, "price": 22, "range": 560, "bounce": 3, "kick": 22, "shot": {"size": 15, "speed": 1500, "knock": 650, "keep_bounce": 0.9, "tint": "f2ede0"}, "tags": ["bouncy"]},
	{"id": "edge_grinder", "note": "A saw that rides the walls for eight seconds.", "dmg": 4, "every": 1.63, "price": 24, "range": 700, "pierce": 80, "kick": 12, "shot": {"shape": "SAW", "size": 20, "speed": 800, "life": 8.0, "walls": 10, "keep_pierce": 1.0, "keep_bounce": 1.0, "tint": "d8dde3"}, "tags": ["bouncy"]},
	{"id": "echo_rifle", "note": "Heavy round, one bounce, no strength lost.", "dmg": 11, "every": 1.03, "price": 20, "range": 640, "crit": 0.1, "bounce": 1, "kick": 20, "shot": {"shape": "TRACER", "size": 7, "length": 52, "speed": 2600, "keep_bounce": 1.0, "tint": "a9b8ff"}, "tags": ["bouncy", "gun"]},
]

const PIERCING: Array[Dictionary] = [
	{"id": "skewer_gun", "note": "A long spike through four.", "dmg": 10, "every": 0.69, "price": 18, "range": 560, "pierce": 3, "kick": 16, "shot": {"shape": "SPINE", "size": 6, "length": 62, "speed": 2000, "keep_pierce": 0.9, "tint": "c5a878"}, "tags": ["gun"]},
	{"id": "kebab_launcher", "note": "Each bug on the skewer makes the next hit harder.", "dmg": 5, "every": 0.65, "price": 22, "range": 600, "pierce": 6, "kick": 16, "shot": {"shape": "SPINE", "size": 7, "length": 70, "speed": 1700, "keep_pierce": 1.3, "tint": "d98c4a"}, "tags": ["gun"]},
	{"id": "ripper_disc", "note": "A slow saw that cuts everything on its way.", "dmg": 7, "every": 0.98, "price": 22, "range": 620, "pierce": 40, "kick": 14, "shot": {"shape": "SAW", "size": 20, "speed": 720, "keep_pierce": 1.0, "tint": "cfd6dd"}, "tags": ["blade"]},
	{"id": "rebar_launcher", "note": "Pins bugs together: pierces two, drags them along.", "dmg": 10, "every": 0.84, "price": 20, "range": 560, "pierce": 2, "kick": 22, "shot": {"shape": "SPINE", "size": 8, "length": 80, "speed": 1800, "knock": 800, "keep_pierce": 0.9, "tint": "9a7f6a"}, "tags": ["gun"]},
	{"id": "javelin_rack", "note": "Three javelins in a fan.", "dmg": 6, "every": 1.27, "price": 20, "range": 540, "fan": 3, "spread": 11, "pierce": 2, "kick": 16, "shot": {"shape": "SPINE", "size": 6, "length": 58, "speed": 1700, "keep_pierce": 0.85, "tint": "bfa27a"}},
	{"id": "bug_pin_blowgun", "note": "The entomologist's friend: pins one, slows it down.", "dmg": 6, "every": 0.64, "price": 16, "range": 560, "crit": 0.15, "pierce": 1, "kick": 6, "shot": {"shape": "SPINE", "size": 4, "length": 40, "speed": 2100, "tint": "e6e0cf"}, "fx": [["status", "slow", 0.6]], "tags": ["gun"]},
	{"id": "sonic_ruler", "note": "A narrow beam through the whole queue.", "dmg": 5, "every": 1.31, "price": 22, "range": 700, "pierce": 40, "beam": {"width": 12, "tint": "c9a5ff"}, "tags": ["gun"]},
]

const EXPLOSIVE: Array[Dictionary] = [
	{"id": "slag_mortar", "note": "A lobbed charge that bursts on the first thing it meets.", "dmg": 14, "every": 1.14, "price": 30, "range": 500, "spread": 4, "kick": 20, "shot_id": "slag_charge", "shot": {"size": 12, "speed": 1200, "blast": {"r": 160, "share": 0.6, "edge": 0.4, "tint": "ffa840"}}, "tags": ["gun"]},
	{"id": "bug_bazooka", "note": "The big one. Looks for the thickest crowd.", "dmg": 14, "every": 1.21, "price": 30, "range": 720, "target": "crowd", "kick": 30, "shot": {"shape": "ROCKET", "size": 9, "length": 38, "speed": 1050, "tint": "7f8f6a", "blast": {"r": 190, "share": 0.9, "edge": 0.5}}, "tags": ["gun"]},
	{"id": "rocket_pod", "note": "Four little rockets that steer themselves.", "dmg": 3, "every": 2.13, "price": 26, "range": 680, "burst": [4, 0.12], "spread": 28, "kick": 14, "shot": {"shape": "ROCKET", "size": 6, "length": 24, "speed": 800, "homing": 320, "life": 2.0, "tint": "b86b4a", "blast": {"r": 90, "share": 0.8}}, "tags": ["gun"]},
	{"id": "grenade_tosser", "note": "Goes off at the end of its throw, hit or no hit.", "dmg": 9, "every": 1.21, "price": 24, "range": 440, "target": "crowd", "spread": 4, "kick": 16, "shot": {"size": 11, "speed": 850, "end": true, "tint": "6f8a52", "blast": {"r": 170, "share": 1.0, "edge": 0.5}}, "tags": ["gun"]},
	{"id": "cluster_bomb", "note": "One bomb, then six small ones.", "dmg": 11, "every": 1.93, "price": 28, "range": 480, "target": "crowd", "kick": 18, "shot": {"size": 13, "speed": 900, "end": true, "tint": "8f6f4a", "blast": {"r": 120, "share": 0.8}, "split": [6, 0.6, {"size": 7, "speed": 700, "life": 0.22, "end": true, "tint": "d08a4a", "blast": {"r": 80, "share": 1.0}}]}, "tags": ["gun"]},
	{"id": "sticky_charge", "note": "Lands, blinks, and takes the crowd with it.", "dmg": 12, "every": 1.16, "price": 22, "range": 520, "kick": 12, "shot": {"size": 9, "speed": 1300, "tint": "c94f3d", "blast": {"r": 170, "share": 1.3, "edge": 0.6, "fuse": 0.8, "tint": "ff7043"}}, "tags": ["gun"]},
	{"id": "mine_layer", "note": "Rolls out mines that wait for a foot.", "dmg": 11, "every": 1.76, "price": 22, "range": 220, "spread": 50, "kick": 6, "shot": {"size": 16, "speed": 600, "life": 14.0, "rest": 12.0, "tint": "5c6b57", "blast": {"r": 150, "share": 1.0, "edge": 0.6}}},
	{"id": "firecracker_box", "note": "Pop, pop, pop, pop.", "dmg": 2, "every": 0.58, "price": 22, "range": 440, "spread": 12, "kick": 7, "shot": {"size": 6, "speed": 1100, "end": true, "tint": "ff5b5b", "blast": {"r": 75, "share": 1.0, "edge": 0.8, "tint": "ffd15c"}}, "tags": ["rapid"]},
	{"id": "shell_shocker", "note": "A shotgun whose every pellet is a grenade.", "dmg": 4, "every": 1.45, "price": 28, "range": 400, "cone": 5, "spread": 16, "kick": 22, "shot": {"size": 7, "speed": 1300, "end": true, "tint": "e0a040", "blast": {"r": 70, "share": 1.0}}, "tags": ["gun"]},
	{"id": "carpet_bomber", "note": "Four bombs walked across the thickest crowd.", "dmg": 8, "every": 1.53, "price": 28, "range": 620, "target": "crowd", "burst": [4, 0.16], "scatter": 110, "strike": {"r": 130, "share": 1.0, "fuse": 0.35, "tint": "ff9340"}},
	{"id": "seismic_probe", "note": "Taps the floor and everything round you jumps.", "dmg": 11, "every": 1.08, "price": 20, "at_self": true, "strike": {"r": 270, "share": 1.0, "edge": 0.6, "push": 600, "tint": "c2a06a"}},
	{"id": "pocket_nuke", "note": "The slowest thing in the shop. You will know when it goes.", "dmg": 45, "every": 2.1, "price": 34, "range": 700, "target": "crowd", "strike": {"r": 420, "share": 1.0, "edge": 0.35, "fuse": 0.6, "push": 500, "tint": "ffe07a"}},
	{"id": "chain_letter", "note": "What it kills blows up.", "dmg": 5, "every": 0.77, "price": 20, "range": 540, "spread": 3, "kick": 11, "fx": [["blast", "KILL", 1.0, {"r": 130, "share": 1.0, "edge": 0.6}]], "tags": ["gun"]},
	{"id": "flak_cannon", "note": "Bursts into eight splinters.", "dmg": 6, "every": 1.2, "price": 22, "range": 420, "kick": 20, "shot": {"size": 10, "speed": 1300, "tint": "9aa3ad", "split": [8, 0.6, {"shape": "TRACER", "size": 4, "length": 20, "speed": 1500, "life": 0.16, "tint": "ffd98a"}]}, "tags": ["gun"]},
	{"id": "party_popper", "note": "A quarter of its hits go off with a bang.", "dmg": 3, "every": 0.58, "price": 18, "range": 460, "spread": 7, "kick": 8, "fx": [["blast", "HIT", 0.25, {"r": 100, "share": 1.5, "tint": "ff8ad0"}]], "tags": ["gun", "rapid"]},
	{"id": "depth_charge", "note": "Dropped at your own feet. Walk away.", "dmg": 22, "every": 1.2, "price": 20, "range": 260, "at_self": true, "strike": {"r": 270, "share": 1.0, "edge": 0.7, "fuse": 0.6, "tint": "6fb0d8"}},
]

const ARC: Array[Dictionary] = [
	{"id": "bug_zapper", "note": "The porch classic: one bug, then the next three.", "dmg": 2, "every": 0.74, "price": 20, "range": 420, "el": true, "beam": {"width": 6, "tint": "8fd0ff", "jagged": true}, "fx": [["chain", 3, 190, 0.7]]},
	{"id": "storm_rod", "note": "Slow, and jumps to eight.", "dmg": 5, "every": 2.36, "price": 28, "range": 600, "el": true, "beam": {"width": 9, "tint": "b9a5ff", "jagged": true, "show": 0.2}, "fx": [["chain", 8, 240, 0.7]]},
	{"id": "capacitor_pistol", "note": "Every fifth shot lets the whole charge go.", "dmg": 4, "every": 0.72, "price": 18, "range": 520, "el": true, "spread": 3, "kick": 10, "shot": {"size": 6, "speed": 2000, "tint": "7fe0ff"}, "fx": [["nth", 5, 4.0], ["chain", 1, 200, 0.6]], "tags": ["gun"]},
	{"id": "spark_plug", "note": "Tiny arcs, very often, very near.", "dmg": 2, "every": 0.37, "price": 20, "range": 260, "el": true, "share": 0.4, "beam": {"width": 4, "tint": "ffe48a", "jagged": true, "show": 0.08}, "fx": [["chain", 1, 160, 1.0]], "tags": ["rapid"]},
	{"id": "arc_welder", "note": "A steady flame of light that sets things on fire.", "dmg": 5, "every": 0.141, "price": 26, "range": 240, "el": true, "share": 0.3, "beam": {"width": 9, "tint": "9fe8ff", "jagged": true, "show": 0.1}, "fx": [["status", "burn", 0.1]], "tags": ["rapid"]},
	{"id": "ball_lightning", "note": "A slow ball that shocks everything it drifts past.", "dmg": 4, "every": 1.37, "price": 26, "range": 640, "el": true, "pierce": 60, "shot": {"size": 18, "speed": 330, "life": 3.0, "keep_pierce": 1.0, "pulse": 0.35, "tint": "8fc8ff", "blast": {"r": 120, "share": 0.7, "edge": 1.0, "tint": "8fc8ff"}}},
	{"id": "static_brush", "note": "Shuffle about, then touch something: every sixth hit stuns.", "dmg": 3, "every": 0.44, "price": 16, "range": 340, "el": true, "share": 0.5, "beam": {"width": 5, "tint": "d6f0ff", "jagged": true}, "fx": [["status", "shock", 0.17]], "tags": ["rapid"]},
	{"id": "thunderhead", "note": "Lightning out of a clear sky, on the thickest crowd.", "dmg": 10, "every": 0.78, "price": 24, "range": 640, "el": true, "target": "crowd", "strike": {"r": 120, "share": 1.0, "edge": 0.8, "fuse": 0.25, "tint": "a9d4ff"}, "fx": [["status", "shock", 0.35]]},
	{"id": "tesla_ring", "note": "A ring of current round you that stuns as it pushes.", "dmg": 8, "every": 0.65, "price": 22, "el": true, "at_self": true, "strike": {"r": 240, "share": 1.0, "edge": 1.0, "tint": "8fd0ff"}, "fx": [["status", "shock", 0.3]]},
	{"id": "jumper_cables", "note": "Clamp one and the current finds four more.", "dmg": 4, "every": 0.51, "price": 18, "el": true, "swing": [{"m": "thrust", "reach": 160, "size": 28, "t": [0.08, 0.2, 0.2]}], "fx": [["chain", 4, 190, 0.7]]},
	{"id": "cattle_prod", "note": "One hard jolt. It will not be moving for a moment.", "dmg": 10, "every": 1.12, "price": 18, "el": true, "crit": 0.1, "swing": [{"m": "thrust", "reach": 190, "size": 26, "t": [0.1, 0.2, 0.25]}], "fx": [["status", "shock", 1.0]]},
	{"id": "power_line", "note": "A live wire through everything ahead.", "dmg": 5, "every": 1.19, "price": 22, "range": 520, "el": true, "pierce": 40, "beam": {"width": 14, "tint": "ffe07a", "jagged": true, "show": 0.18}},
]

const HEAT: Array[Dictionary] = [
	{"id": "nest_torch", "note": "The flamethrower. Bugs have never liked it.", "dmg": 3, "every": 0.217, "price": 24, "range": 300, "el": true, "share": 0.3, "spread": 10, "pierce": 4, "shot": {"shape": "PUFF", "size": 22, "speed": 620, "keep_pierce": 1.0, "tint": "ff8a30"}, "fx": [["status", "burn", 0.12]], "tags": ["rapid"]},
	{"id": "match_flicker", "note": "Always sets fire. That is all it does.", "dmg": 2, "every": 0.31, "price": 14, "range": 500, "el": true, "spread": 4, "shot": {"size": 5, "speed": 1300, "tint": "ffb347"}, "fx": [["status", "burn", 1.0]]},
	{"id": "coal_scatter", "note": "A shovelful of embers.", "dmg": 2, "every": 0.68, "price": 20, "range": 360, "el": true, "cone": 6, "spread": 20, "kick": 14, "shot": {"size": 7, "speed": 1100, "tint": "ff6a3a"}, "fx": [["status", "burn", 0.35]]},
	{"id": "plasma_cutter", "note": "Short, white-hot, and shells do not matter.", "dmg": 3, "every": 0.165, "price": 24, "range": 230, "el": true, "share": 0.4, "pierce": 1, "beam": {"width": 12, "tint": "ffb0f0", "show": 0.16}, "fx": [["armor", 0.6]], "tags": ["rapid"]},
	{"id": "solar_lens", "note": "Holds the sun on one spot, then moves on.", "dmg": 12, "every": 0.84, "price": 24, "range": 700, "el": true, "target": "tough", "beam": {"width": 18, "tint": "ffe27a", "show": 0.3}, "fx": [["status", "burn", 0.6]]},
	{"id": "lava_lamp", "note": "Breaks into a puddle nobody should stand in.", "dmg": 6, "every": 2.16, "price": 22, "range": 440, "el": true, "target": "crowd", "shot": {"size": 12, "speed": 800, "end": true, "tint": "ff5a3a", "blast": {"r": 120, "share": 0.6, "edge": 1.0, "linger": [3.0, 0.5], "tint": "ff6a30"}}},
	{"id": "boiler_vent", "note": "Lets off steam in every direction.", "dmg": 7, "every": 0.5, "price": 20, "el": true, "at_self": true, "strike": {"r": 220, "share": 1.0, "edge": 0.8, "push": 380, "tint": "ffd9c0"}, "fx": [["status", "burn", 0.25]]},
	{"id": "flare_gun", "note": "Sticks in a crowd and burns there.", "dmg": 6, "every": 0.76, "price": 18, "range": 600, "el": true, "kick": 14, "shot": {"size": 8, "speed": 1100, "tint": "ff4f6a", "blast": {"r": 90, "share": 0.5, "tint": "ff4f6a"}}, "fx": [["status", "burn", 0.7]]},
	{"id": "branding_iron", "note": "Burns, and hits what is burning much harder.", "dmg": 7, "every": 0.55, "price": 18, "el": true, "swing": [{"m": "thrust", "reach": 170, "size": 28, "t": [0.08, 0.2, 0.2]}], "fx": [["status", "burn", 0.5], ["vs", "burn", 0.6]]},
	{"id": "thermal_lance", "note": "A long hot poke through the front rank.", "dmg": 8, "every": 1.09, "price": 20, "el": true, "swing": [{"m": "thrust", "reach": 260, "size": 30, "t": [0.14, 0.26, 0.28]}], "fx": [["status", "burn", 0.3], ["armor", 0.4]]},
	{"id": "backdraft", "note": "What burns, bursts: kills blow up in flame.", "dmg": 3, "every": 0.4, "price": 20, "range": 460, "el": true, "spread": 5, "shot": {"size": 7, "speed": 1300, "tint": "ff9a50"}, "fx": [["status", "burn", 0.3], ["blast", "KILL", 1.0, {"r": 110, "share": 1.0, "tint": "ff7a30"}]]},
]

const COLD: Array[Dictionary] = [
	{"id": "frost_sprayer", "note": "A cold fog that slows whatever walks into it.", "dmg": 2, "every": 0.297, "price": 22, "range": 300, "el": true, "share": 0.35, "spread": 12, "pierce": 4, "shot": {"shape": "PUFF", "size": 22, "speed": 560, "keep_pierce": 1.0, "tint": "a8dcff"}, "fx": [["status", "slow", 0.35]], "tags": ["rapid"]},
	{"id": "icicle_rifle", "note": "Shatters on what is already slow: +70%.", "dmg": 13, "every": 0.71, "price": 18, "range": 620, "el": true, "crit": 0.1, "kick": 14, "shot": {"shape": "SPINE", "size": 6, "length": 46, "speed": 2100, "tint": "c4ecff"}, "fx": [["status", "slow", 0.5], ["vs", "slow", 0.7]], "tags": ["gun"]},
	{"id": "snow_globe", "note": "Leaves a patch of winter.", "dmg": 3, "every": 2.22, "price": 20, "range": 440, "el": true, "target": "crowd", "shot": {"size": 12, "speed": 850, "end": true, "tint": "e4f6ff", "blast": {"r": 150, "share": 0.7, "edge": 1.0, "linger": [3.0, 0.5], "tint": "bfe6ff"}}, "fx": [["status", "slow", 1.0]]},
	{"id": "cold_snap", "note": "Everything near you, slower, now.", "dmg": 9, "every": 1.2, "price": 20, "el": true, "at_self": true, "strike": {"r": 280, "share": 1.0, "edge": 0.8, "tint": "a8dcff"}, "fx": [["status", "slow", 1.0]]},
	{"id": "ice_pick", "note": "Quick stabs, double against the slowed.", "dmg": 5, "every": 0.226, "price": 16, "el": true, "crit": 0.15, "swing": [{"m": "thrust", "reach": 140, "size": 24, "t": [0.036, 0.089, 0.083]}], "fx": [["status", "slow", 0.4], ["vs", "slow", 1.0]]},
	{"id": "hail_maker", "note": "Eight hailstones on the same poor crowd.", "dmg": 4, "every": 1.18, "price": 24, "range": 600, "el": true, "target": "crowd", "burst": [8, 0.09], "scatter": 150, "strike": {"r": 75, "share": 1.0, "edge": 0.8, "fuse": 0.3, "tint": "cfefff"}, "fx": [["status", "slow", 0.3]]},
	{"id": "freezer_door", "note": "Swing it. It is heavy and it is cold.", "dmg": 9, "every": 0.45, "price": 18, "el": true, "swing": [{"m": "sweep", "reach": 200, "size": 44, "t": [0.086, 0.162, 0.162], "knock": 500}], "fx": [["status", "slow", 0.8]]},
	{"id": "coolant_beam", "note": "A cold line through the whole column.", "dmg": 3, "every": 0.93, "price": 20, "range": 520, "el": true, "pierce": 40, "beam": {"width": 10, "tint": "9fe4ff"}, "fx": [["status", "slow", 0.35]]},
]

const CHEMICAL: Array[Dictionary] = [
	{"id": "pest_sprayer", "note": "Read the label: harmful to insects.", "dmg": 1, "every": 0.133, "price": 24, "range": 300, "share": 0.25, "spread": 12, "pierce": 4, "shot": {"shape": "PUFF", "size": 22, "speed": 560, "keep_pierce": 1.0, "tint": "9fd64a"}, "fx": [["status", "poison", 0.12]], "tags": ["rapid"]},
	{"id": "toxic_dart", "note": "One dart, one dose, no cure.", "dmg": 3, "every": 0.35, "price": 18, "range": 600, "crit": 0.05, "kick": 6, "shot": {"shape": "SPINE", "size": 4, "length": 32, "speed": 2000, "tint": "a4e05a"}, "fx": [["status", "poison", 0.8]], "tags": ["gun"]},
	{"id": "insecticide_bomb", "note": "Everyone out for two hours.", "dmg": 2, "every": 1.48, "price": 24, "range": 480, "target": "crowd", "shot": {"size": 12, "speed": 850, "end": true, "tint": "c4e85a", "blast": {"r": 150, "share": 1.0, "edge": 1.0, "linger": [3.0, 0.75], "tint": "a8d850"}}, "fx": [["status", "poison", 0.35]]},
	{"id": "roach_motel", "note": "They check in. Traps that poison a whole patch.", "dmg": 6, "every": 1.3, "price": 20, "range": 200, "spread": 60, "shot": {"size": 17, "speed": 520, "life": 14.0, "rest": 12.0, "tint": "a8743a", "blast": {"r": 110, "share": 0.5, "edge": 1.0, "linger": [2.5, 0.5], "tint": "9fc84a"}}, "fx": [["status", "poison", 0.35]]},
	{"id": "acid_squirter", "note": "Eats armor: five less for every splash.", "dmg": 4, "every": 0.37, "price": 18, "range": 460, "spread": 5, "shot": {"size": 8, "speed": 1200, "tint": "d8f04a"}, "fx": [["status", "corrode", 0.6]], "tags": ["gun"]},
	{"id": "battery_leak", "note": "An acid puddle for the ones with shells.", "dmg": 4, "every": 1.91, "price": 22, "range": 440, "target": "tough", "shot": {"size": 11, "speed": 850, "end": true, "tint": "e6ff5a", "blast": {"r": 125, "share": 0.6, "edge": 1.0, "linger": [2.5, 0.5], "tint": "d4ee4a"}}, "fx": [["status", "corrode", 0.6]]},
	{"id": "venom_syringe", "note": "Two doses straight into the thorax.", "dmg": 9, "every": 0.58, "price": 18, "swing": [{"m": "thrust", "reach": 160, "size": 24, "t": [0.07, 0.17, 0.18]}], "fx": [["status", "poison", 0.7, 2]]},
	{"id": "weed_killer", "note": "Double damage to anything poisoned, and it does poison.", "dmg": 4, "every": 0.44, "price": 20, "range": 500, "spread": 4, "kick": 9, "shot": {"size": 7, "speed": 1500, "tint": "7fc04a"}, "fx": [["status", "poison", 0.2], ["vs", "poison", 1.0]], "tags": ["gun"]},
	{"id": "fly_paper", "note": "Sticky squares. Nobody gets far.", "dmg": 2, "every": 1.73, "price": 18, "range": 420, "shot": {"size": 13, "speed": 800, "end": true, "tint": "e8d48a", "blast": {"r": 130, "share": 1.0, "edge": 1.0, "linger": [4.0, 0.6], "tint": "e0c878"}}, "fx": [["status", "slow", 1.0]]},
	{"id": "crop_duster", "note": "Drops three clouds in a row.", "dmg": 3, "every": 2.04, "price": 26, "range": 520, "burst": [3, 0.25], "scatter": 120, "strike": {"r": 110, "share": 1.0, "edge": 1.0, "fuse": 0.2, "linger": [2.0, 0.5], "tint": "b8dc6a"}, "fx": [["status", "poison", 0.2]]},
	{"id": "stink_ring", "note": "Nothing near you enjoys it.", "dmg": 3, "every": 0.45, "price": 18, "at_self": true, "strike": {"r": 230, "share": 1.0, "edge": 1.0, "tint": "9fc84a"}, "fx": [["status", "poison", 0.3]]},
]

const BLOOD: Array[Dictionary] = [
	{"id": "serrated_drill", "note": "Half its hits leave a wound.", "dmg": 4, "every": 0.237, "price": 14, "crit": 0.1, "swing": [{"m": "thrust", "reach": 140, "size": 26, "t": [0.031, 0.079, 0.073]}], "fx": [["status", "bleed", 0.5]], "tags": ["blade", "bloody"]},
	{"id": "sanguine_sprayer", "note": "Opens them up and drinks what comes out.", "dmg": 2, "every": 0.71, "price": 46, "range": 420, "cone": 5, "spread": 14, "kick": 14, "fx": [["status", "bleed", 0.35], ["drink", "bleed", 0.05, 1.0]], "tags": ["bloody"]},
	{"id": "razor_wire", "note": "Three loops of it round you. Everything that comes close bleeds.", "dmg": 5, "every": 0.273, "price": 20, "orbit": {"count": 3, "radius": 82, "turns": 0.55, "size": 28, "knock": 120, "tint": "c47a7a"}, "fx": [["status", "bleed", 0.6]], "tags": ["blade", "bloody"]},
	{"id": "cheese_grater", "note": "Very fast, very close, very unpleasant.", "dmg": 4, "every": 0.148, "price": 18, "share": 0.4, "swing": [{"m": "thrust", "reach": 120, "size": 28, "t": [0.018, 0.054, 0.048]}], "fx": [["status", "bleed", 0.35]], "tags": ["blade", "bloody", "rapid"]},
	{"id": "bone_saw", "note": "+15% for the wounded, and it wounds.", "dmg": 13, "every": 0.67, "price": 18, "crit": 0.1, "swing": [{"m": "sweep", "reach": 180, "size": 34, "t": [0.1, 0.25, 0.2]}], "fx": [["status", "bleed", 0.5], ["vs", "bleed", 0.5]], "tags": ["blade", "bloody"]},
	{"id": "leech_gun", "note": "Heals a sliver on one hit in ten.", "dmg": 4, "every": 0.44, "price": 24, "range": 480, "spread": 4, "kick": 9, "stats": {"LIFESTEAL": 0.02}, "shot": {"size": 7, "speed": 1500, "tint": "b0304a"}, "fx": [["heal", "HIT", 0.06, 1.0]], "tags": ["gun", "bloody"]},
	{"id": "mosquito_pump", "note": "A full tank for every eight kills.", "dmg": 5, "every": 0.53, "price": 20, "range": 460, "spread": 3, "kick": 9, "shot": {"shape": "SPINE", "size": 4, "length": 36, "speed": 1900, "tint": "c4405a"}, "fx": [["heal", "KILL", 0.12, 1.0], ["status", "bleed", 0.25]], "tags": ["gun", "bloody"]},
	{"id": "barbed_flail", "note": "All the way round, and everybody bleeds.", "dmg": 5, "every": 0.277, "price": 20, "swing": [{"m": "spin", "reach": 95, "size": 48, "t": [0.042, 0.141, 0.071]}], "fx": [["status", "bleed", 0.6]], "tags": ["blade", "bloody"]},
	{"id": "red_rain", "note": "A handful of glass from above.", "dmg": 4, "every": 1.26, "price": 22, "range": 540, "target": "crowd", "burst": [4, 0.1], "scatter": 90, "strike": {"r": 90, "share": 1.0, "edge": 1.0, "fuse": 0.25, "tint": "d85060"}, "fx": [["status", "bleed", 0.35]], "tags": ["bloody"]},
]

const MELEE: Array[Dictionary] = [
	{"id": "servo_fists", "note": "Left, right, left, right.", "dmg": 4, "every": 0.136, "price": 10, "crit": 0.08, "share": 0.6, "swing": [{"m": "thrust", "reach": 120, "size": 26, "t": [0.022, 0.058, 0.045]}], "tags": ["rapid", "blade"]},
	{"id": "circular_saw", "note": "An honest sweep across the front.", "dmg": 12, "every": 0.59, "price": 12, "crit": 0.1, "swing": [{"m": "sweep", "reach": 180, "size": 34, "t": [0.1, 0.26, 0.18]}], "tags": ["blade"]},
	{"id": "hydraulic_shears", "note": "A slow snip. A quarter of them crit.", "dmg": 12, "every": 1.25, "price": 24, "crit": 0.25, "swing": [{"m": "thrust", "reach": 210, "size": 30, "t": [0.1, 0.3, 0.2]}], "tags": ["blade"]},
	{"id": "swatter_press", "note": "The biggest flyswatter ever built.", "dmg": 14, "every": 1.81, "price": 22, "swing": [{"m": "thrust", "reach": 200, "size": 40, "t": [0.3, 0.2, 0.35]}], "strike": {"r": 140, "share": 0.8, "edge": 0.7, "tint": "d8d0b0"}, "tags": ["blade"]},
	{"id": "rolled_newspaper", "note": "Yesterday's news, today's knockback.", "dmg": 4, "every": 0.252, "price": 10, "swing": [{"m": "sweep", "reach": 180, "size": 32, "t": [0.042, 0.105, 0.085], "knock": 650}], "tags": ["blade"]},
	{"id": "chitin_rattler", "note": "A jackhammer: every hit loosens the shell.", "dmg": 4, "every": 0.121, "price": 18, "share": 0.45, "swing": [{"m": "thrust", "reach": 130, "size": 26, "t": [0.015, 0.049, 0.039]}], "fx": [["status", "corrode", 0.35]], "tags": ["blade", "rapid"]},
	{"id": "sledgehammer", "note": "Comes down and the floor comes up.", "dmg": 20, "every": 1.1, "price": 20, "swing": [{"m": "sweep", "reach": 190, "size": 38, "t": [0.22, 0.2, 0.36], "knock": 500}], "strike": {"r": 180, "share": 0.8, "push": 450, "tint": "c2a06a"}, "tags": ["blade"]},
	{"id": "monkey_wrench", "note": "The right tool for everything.", "dmg": 7, "every": 0.36, "price": 14, "crit": 0.12, "swing": [{"m": "sweep", "reach": 175, "size": 32, "t": [0.062, 0.148, 0.123], "knock": 200}], "tags": ["blade"]},
	{"id": "rebar_spear", "note": "Reaches further than anything with a handle should.", "dmg": 4, "every": 1.14, "price": 18, "swing": [{"m": "thrust", "reach": 300, "size": 26, "t": [0.12, 0.26, 0.24]}], "tags": ["blade"]},
	{"id": "chain_flail", "note": "Once round, everything, hard.", "dmg": 7, "every": 0.275, "price": 18, "swing": [{"m": "spin", "reach": 100, "size": 50, "t": [0.044, 0.133, 0.076], "knock": 250}], "tags": ["blade"]},
	{"id": "lawnmower_blade", "note": "Spins without ever quite stopping.", "dmg": 3, "every": 0.132, "price": 20, "share": 0.6, "swing": [{"m": "spin", "reach": 85, "size": 44, "t": [0.011, 0.089, 0.022]}], "tags": ["blade", "rapid"]},
	{"id": "piston_ram", "note": "Sends one bug to the other side of the arena.", "dmg": 13, "every": 0.85, "price": 18, "swing": [{"m": "thrust", "reach": 180, "size": 32, "t": [0.16, 0.16, 0.35], "knock": 1500}], "tags": ["blade"]},
	{"id": "garden_fork", "note": "Wide enough for three.", "dmg": 5, "every": 0.97, "price": 16, "swing": [{"m": "thrust", "reach": 200, "size": 46, "t": [0.1, 0.22, 0.2]}], "tags": ["blade"]},
	{"id": "chainsaw", "note": "Loud. Overheats.", "dmg": 3, "every": 0.078, "price": 22, "share": 0.4, "heat": [3, 90, 30.46], "swing": [{"m": "thrust", "reach": 135, "size": 32, "t": [0.011, 0.036, 0.026]}], "tags": ["blade", "rapid"]},
	{"id": "box_cutter", "note": "Small, quick, and it finds the gap: 35% crits.", "dmg": 3, "every": 0.132, "price": 14, "crit": 0.35, "crit_x": 0.5, "swing": [{"m": "sweep", "reach": 150, "size": 28, "t": [0.018, 0.059, 0.045]}], "tags": ["blade"]},
	{"id": "crowbar", "note": "Opens crates and shells alike.", "dmg": 8, "every": 0.32, "price": 16, "swing": [{"m": "sweep", "reach": 180, "size": 32, "t": [0.054, 0.136, 0.109]}], "fx": [["armor", 0.7]], "tags": ["blade"]},
	{"id": "guillotine_arm", "note": "Below a third of their health it is over.", "dmg": 9, "every": 0.38, "price": 20, "swing": [{"m": "sweep", "reach": 190, "size": 36, "t": [0.083, 0.124, 0.145]}], "fx": [["if", "TARGET_BELOW", 0.35, 3.0]], "tags": ["blade"]},
	{"id": "combo_gloves", "note": "Jab, jab, and then the one that lands.", "dmg": 5, "every": 0.42, "price": 16, "share": 0.7, "swing": [{"m": "thrust", "reach": 125, "size": 26, "t": [0.05, 0.13, 0.1]}, {"m": "thrust", "reach": 125, "size": 26, "t": [0.05, 0.13, 0.1]}, {"m": "sweep", "reach": 190, "size": 42, "t": [0.068, 0.17, 0.102], "knock": 700}], "fx": [["nth", 3, 2.5]], "tags": ["blade", "rapid"]},
	{"id": "scythe_arm", "note": "Stolen from a Reaperclaw. The more it catches, the harder it cuts.", "dmg": 8, "every": 0.79, "price": 20, "swing": [{"m": "sweep", "reach": 230, "size": 44, "t": [0.14, 0.3, 0.26], "cleave": 1.2}], "tags": ["blade"]},
	{"id": "shield_bash", "note": "Your armor is the weapon.", "dmg": 8, "every": 0.92, "price": 16, "also": {"ARMOR": 1.0}, "swing": [{"m": "thrust", "reach": 140, "size": 44, "t": [0.1, 0.18, 0.2], "knock": 800}], "tags": ["blade"]},
	{"id": "fire_axe", "note": "In case of bugs, break glass.", "dmg": 23, "every": 0.85, "price": 18, "crit": 0.15, "swing": [{"m": "sweep", "reach": 200, "size": 36, "t": [0.16, 0.24, 0.28]}], "tags": ["blade"]},
	{"id": "hedge_trimmer", "note": "Snips on the way out and on the way back.", "dmg": 4, "every": 1.05, "price": 18, "swing": [{"m": "thrust", "reach": 210, "size": 28, "t": [0.06, 0.2, 0.2], "back": true, "cleave": 0.9}], "tags": ["blade"]},
	{"id": "bug_net", "note": "Scoops the front rank towards you. Bring friends.", "dmg": 12, "every": 0.84, "price": 14, "swing": [{"m": "sweep", "reach": 220, "size": 44, "t": [0.1, 0.24, 0.2], "knock": -350}], "tags": ["blade"]},
	{"id": "tire_iron", "note": "Cheap, and angrier the worse you are doing.", "dmg": 6, "every": 0.32, "price": 12, "swing": [{"m": "sweep", "reach": 175, "size": 32, "t": [0.058, 0.134, 0.105]}], "fx": [["if", "SELF_BELOW", 0.5, 0.8]], "tags": ["blade"]},
]

const THROWN: Array[Dictionary] = [
	{"id": "boomerang_wrench", "note": "Goes out, comes back, hits twice.", "dmg": 5, "every": 1.14, "price": 18, "range": 420, "pierce": 40, "shot": {"shape": "WRENCH", "size": 16, "length": 40, "speed": 1000, "life": 3.0, "back": true, "keep_pierce": 0.95, "tint": "aab6c4"}},
	{"id": "dinner_plates", "note": "Three plates that all come home.", "dmg": 3, "every": 1.48, "price": 22, "range": 380, "fan": 3, "spread": 24, "pierce": 40, "shot": {"shape": "SAW", "size": 13, "speed": 950, "life": 3.0, "back": true, "keep_pierce": 0.9, "tint": "f0ece0"}},
	{"id": "throwing_gears", "note": "Pocketfuls of them.", "dmg": 4, "every": 0.47, "price": 14, "range": 460, "spread": 6, "shot": {"shape": "SAW", "size": 9, "speed": 1300, "tint": "c9a55a"}, "tags": ["blade"]},
	{"id": "magnet_yoyo", "note": "Fast out, fast back, never far.", "dmg": 5, "every": 0.64, "price": 16, "range": 260, "pierce": 40, "shot": {"shape": "SAW", "size": 14, "speed": 1300, "life": 2.0, "back": true, "keep_pierce": 0.9, "tint": "e0585a"}},
	{"id": "saw_frisbee", "note": "A big one. Duck.", "dmg": 8, "every": 1.6, "price": 22, "range": 560, "pierce": 60, "shot": {"shape": "SAW", "size": 26, "speed": 800, "life": 4.0, "back": true, "keep_pierce": 1.0, "tint": "d4dae0"}, "tags": ["blade"]},
	{"id": "ice_skates", "note": "One from each foot, and both come back cold.", "dmg": 5, "every": 1.14, "price": 20, "range": 380, "ring": 2, "pierce": 40, "el": true, "shot": {"shape": "WRENCH", "size": 14, "length": 34, "speed": 1000, "life": 3.0, "back": true, "keep_pierce": 0.95, "tint": "bfe6ff"}, "fx": [["status", "slow", 0.5]]},
	{"id": "anvil_drop", "note": "Thrown up. Comes down on the thickest of them.", "dmg": 24, "every": 1.1, "price": 22, "range": 560, "target": "crowd", "strike": {"r": 170, "share": 1.0, "edge": 0.8, "fuse": 0.3, "tint": "8a929c"}},
]

const ORBITS: Array[Dictionary] = [
	{"id": "halo_saws", "note": "Two saws that never stop going round you.", "dmg": 7, "every": 0.263, "price": 18, "orbit": {"count": 3, "radius": 85, "turns": 0.6, "size": 30, "knock": 200}, "tags": ["blade"]},
	{"id": "ball_and_chain", "note": "One weight, slowly, and nothing stays in its way.", "dmg": 18, "every": 0.33, "price": 20, "orbit": {"count": 1, "radius": 95, "turns": 1.15, "size": 54, "knock": 700, "tint": "6a7078"}, "tags": ["blade"]},
	{"id": "porch_lights", "note": "Five warm lamps. Moths first, then the rest.", "dmg": 8, "every": 0.251, "price": 20, "el": true, "orbit": {"count": 5, "radius": 95, "turns": 0.8, "size": 32, "knock": 160, "tint": "ffb04a"}, "fx": [["status", "burn", 0.35]]},
	{"id": "electron_ring", "note": "Very fast, very small, and it stuns.", "dmg": 4, "every": 0.241, "price": 20, "el": true, "orbit": {"count": 3, "radius": 80, "turns": 1.3, "size": 24, "knock": 100, "tint": "8fd0ff"}, "fx": [["status", "shock", 0.15]]},
	{"id": "planetary_gears", "note": "Five gears on a wide ring.", "dmg": 5, "every": 0.32, "price": 24, "orbit": {"count": 5, "radius": 105, "turns": 0.55, "size": 30, "knock": 160, "tint": "c9a55a"}, "tags": ["blade"]},
	{"id": "frozen_moons", "note": "Two moons, and winter wherever they pass.", "dmg": 7, "every": 0.29, "price": 18, "el": true, "orbit": {"count": 3, "radius": 90, "turns": 0.5, "size": 34, "knock": 120, "tint": "c4ecff"}, "fx": [["status", "slow", 0.7]]},
]

const MACHINES: Array[Dictionary] = [
	{"id": "pocket_turret", "note": "Two rivet turrets that stand where you put them.", "dmg": 3, "every": 5.0, "price": 20, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 11, "tint": "a8b4c0", "weapon": {"every": 0.32, "range": 520, "spread": 4, "kick": 7}}},
	{"id": "flame_turret", "note": "Guards one spot very warmly.", "dmg": 6, "every": 6.0, "price": 22, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "d88a4a", "weapon": {"every": 0.12, "range": 270, "el": true, "spread": 12, "pierce": 3, "shot": {"shape": "PUFF", "size": 20, "speed": 560, "keep_pierce": 1.0, "tint": "ff8a30"}, "fx": [["status", "burn", 0.1]]}}},
	{"id": "tesla_post", "note": "A pole. Do not lean on it.", "dmg": 3, "every": 6.0, "price": 22, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "8fb8d8", "weapon": {"every": 0.62, "range": 360, "el": true, "beam": {"width": 6, "tint": "8fd0ff", "jagged": true}, "fx": [["chain", 3, 200, 0.7]]}}},
	{"id": "mortar_nest", "note": "Shells the crowd from wherever you left it.", "dmg": 8, "every": 6.0, "price": 24, "range": 700, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "8a8f6a", "weapon": {"every": 0.75, "range": 700, "target": "crowd", "strike": {"r": 130, "share": 1.0, "fuse": 0.4, "tint": "ffa840"}}}},
	{"id": "wasp_drone", "note": "Keeps you company and shoots what you missed.", "dmg": 3, "every": 8.0, "price": 20, "range": 700, "machine": {"moves": "FOLLOWS", "alive": 1, "lasts": 9, "speed": 620, "size": 18, "tint": "f0c83a", "weapon": {"every": 0.34, "range": 520, "spread": 4, "shot": {"shape": "SPINE", "size": 4, "length": 28, "speed": 2000, "tint": "ffe07a"}}}},
	{"id": "saw_rover", "note": "A saw on tracks. It goes to them.", "dmg": 10, "every": 6.0, "price": 20, "range": 800, "machine": {"moves": "HUNTS", "alive": 3, "lasts": 10, "speed": 380, "tint": "b0b8c0", "weapon": {"every": 0.231, "orbit": {"count": 2, "radius": 46, "turns": 1.5, "size": 24}}}},
	{"id": "zap_drone", "note": "Follows you about, crackling.", "dmg": 2, "every": 8.0, "price": 22, "range": 700, "machine": {"moves": "FOLLOWS", "alive": 1, "lasts": 9, "speed": 620, "size": 18, "tint": "8fd0ff", "weapon": {"every": 0.57, "range": 380, "el": true, "beam": {"width": 5, "tint": "8fd0ff", "jagged": true}, "fx": [["chain", 2, 180, 0.8]]}}},
	{"id": "frost_vane", "note": "A cold fan that slows a whole corner of the arena.", "dmg": 3, "every": 6.0, "price": 20, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "bfe0f0", "weapon": {"every": 0.194, "el": true, "strike": {"r": 170, "share": 1.0, "edge": 1.0, "tint": "a8dcff"}, "pulses": true, "range": 160, "fx": [["status", "slow", 1.0]]}}},
	{"id": "pest_control_van", "note": "Drives into the nest and gasses it.", "dmg": 2, "every": 7.0, "price": 24, "range": 800, "machine": {"moves": "HUNTS", "alive": 2, "lasts": 11, "speed": 320, "size": 26, "tint": "9fc84a", "weapon": {"every": 0.68, "range": 130, "strike": {"r": 130, "share": 1.0, "edge": 1.0, "tint": "a8d850"}, "pulses": true, "fx": [["status", "poison", 0.2]]}}},
]

const FORCE: Array[Dictionary] = [
	{"id": "leaf_blower", "note": "Nobody gets near you. Nobody.", "dmg": 1, "every": 0.25, "price": 16, "range": 320, "share": 0.25, "spread": 14, "pierce": 6, "shot": {"shape": "PUFF", "size": 24, "speed": 760, "knock": 170, "keep_pierce": 1.0, "tint": "d8e4d0"}, "tags": ["rapid"]},
	{"id": "air_horn", "note": "One blast of it and the whole ring steps back.", "dmg": 5, "every": 0.79, "price": 18, "at_self": true, "strike": {"r": 240, "share": 1.0, "edge": 0.8, "push": 1100, "tint": "f0f0d0"}},
	{"id": "gravity_well", "note": "Pulls a crowd into one heap and holds it there.", "dmg": 3, "every": 1.37, "price": 24, "range": 560, "target": "crowd", "strike": {"r": 200, "share": 1.0, "edge": 1.0, "fuse": 0.25, "push": -420, "linger": [1.6, 0.4], "tint": "9a7ad8"}},
	{"id": "magnet_gun", "note": "Drags its target into the shot and everyone else with it.", "dmg": 5, "every": 0.82, "price": 18, "range": 540, "kick": 14, "shot": {"size": 9, "speed": 1200, "tint": "d85a5a", "blast": {"r": 170, "share": 0.5, "edge": 1.0, "push": -380, "tint": "d85a5a"}}, "tags": ["gun"]},
	{"id": "vacuum_hose", "note": "Reels them in, one at a time, to be dealt with.", "dmg": 5, "every": 0.61, "price": 16, "range": 460, "pierce": 1, "shot": {"shape": "ORB", "size": 9, "speed": 1300, "knock": -450, "tint": "b0a0c8"}},
	{"id": "door_slammer", "note": "A flat wall of air, wide as a door.", "dmg": 4, "every": 1.22, "price": 18, "range": 360, "fan": 5, "spread": 16, "pierce": 3, "shot": {"shape": "PUFF", "size": 18, "speed": 900, "knock": 520, "keep_pierce": 0.9, "tint": "c8d4dc"}},
]

const ODDITIES: Array[Dictionary] = [
	{"id": "tip_jar_pistol", "note": "One kill in ten tips you a piece of scrap.", "dmg": 5, "every": 0.43, "price": 20, "range": 520, "spread": 3, "kick": 11, "fx": [["scrap", "KILL", 0.1, 1]], "tags": ["gun"]},
	{"id": "kinetic_rifle", "note": "The faster your legs, the harder it hits.", "dmg": 3, "every": 0.59, "price": 18, "range": 600, "also": {"MOVEMENT_SPEED": 0.014}, "crit": 0.1, "kick": 16, "tags": ["gun"]},
	{"id": "hull_breaker", "note": "Fires a piece of you: 6% of max health as damage.", "dmg": 3, "every": 0.53, "price": 18, "range": 560, "also": {"MAX_HP": 0.06}, "kick": 20, "shot": {"size": 10, "length": 0, "speed": 1700, "tint": "c0c8d0"}, "tags": ["gun"]},
	{"id": "show_off", "note": "+60% for as long as nothing has touched you.", "dmg": 6, "every": 0.58, "price": 16, "range": 560, "crit": 0.1, "kick": 13, "fx": [["if", "SELF_UNHURT", 0, 0.6]], "tags": ["gun"]},
	{"id": "cornered_rat", "note": "+100% below half health.", "dmg": 5, "every": 0.54, "price": 14, "range": 480, "spread": 4, "kick": 11, "fx": [["if", "SELF_BELOW", 0.5, 1.0]], "tags": ["gun"]},
	{"id": "personal_space", "note": "+80% to anything within 220.", "dmg": 5, "every": 0.58, "price": 14, "range": 420, "spread": 4, "kick": 12, "fx": [["if", "TARGET_NEAR", 220, 0.8]], "tags": ["gun"]},
	{"id": "elephant_gun", "note": "For ants. It will throw you.", "dmg": 40, "every": 1.05, "price": 26, "range": 700, "crit": 0.1, "pierce": 8, "share": 2.0, "recoil": 320, "kick": 34, "shot": {"shape": "TRACER", "size": 18, "length": 70, "speed": 3000, "knock": 900, "tint": "ffe0a0"}, "tags": ["gun"]},
	{"id": "honeycomb_launcher", "note": "Six seekers let loose at once.", "dmg": 2, "every": 2.72, "price": 24, "range": 640, "ring": 6, "shot": {"shape": "SPINE", "size": 5, "length": 26, "speed": 760, "homing": 420, "life": 1.8, "tint": "ffc83a"}},
	{"id": "homing_pigeon", "note": "It will get there.", "dmg": 10, "every": 0.99, "price": 18, "range": 800, "kick": 8, "shot": {"size": 9, "speed": 850, "homing": 360, "life": 2.4, "tint": "d0d4dc"}},
	{"id": "queen_caller", "note": "Pheromones: one shell, and ten bites wherever it lands.", "dmg": 1, "every": 1.59, "price": 24, "range": 520, "shot": {"size": 11, "speed": 900, "end": true, "tint": "d08ad8", "split": [10, 1.0, {"shape": "SPINE", "size": 5, "length": 22, "speed": 620, "homing": 420, "life": 0.9, "tint": "e0a0e8"}]}},
	{"id": "drum_machine", "note": "Every fourth beat drops.", "dmg": 5, "every": 0.66, "price": 20, "range": 480, "kick": 12, "fx": [["blast_nth", "HIT", 4, {"r": 130, "share": 1.2, "edge": 0.7, "tint": "c98aff"}]], "tags": ["gun"]},
	{"id": "overclocker", "note": "Each kill speeds it up by 12% for four seconds.", "dmg": 4, "every": 0.89, "price": 18, "range": 520, "spread": 3, "share": 0.7, "kick": 9, "fx": [["buff", "KILL", "ATTACK_SPEED", 0.12, 4.0, 10]], "tags": ["gun", "rapid"]},
]

## In the order the list and the shop show them.
const THEMES: Array[Array] = [
	["Plain guns", GUNS],
	["Precision", PRECISION],
	["Ricochet", RICOCHET],
	["Piercing", PIERCING],
	["Explosive", EXPLOSIVE],
	["Lightning", ARC],
	["Heat", HEAT],
	["Cold", COLD],
	["Chemical", CHEMICAL],
	["Blood", BLOOD],
	["Melee", MELEE],
	["Thrown and returning", THROWN],
	["Orbiting", ORBITS],
	["Machines", MACHINES],
	["Push and pull", FORCE],
	["Oddities", ODDITIES],
]

static func all() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for theme in THEMES:
		found.append_array(theme[1])
	return found
