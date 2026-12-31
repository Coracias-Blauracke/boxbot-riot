class_name WeaponFamilies

## EVERY WEAPON THE PLAYER CAN BUY, one line each. tools/build_weapons.gd turns
## a line into its four tiers in content/weapons/, its shot in
## content/projectiles/, its names in content/locale/en.po, its place in the
## shop and its row in docs/weapon_list.md:
##
##   Godot --headless --path . --script res://tools/build_weapons.gd
##
## EDIT THIS TABLE, NEVER THOSE FILES: they are overwritten. A tier multiplies
## damage by 1.55 and the price by 2.2, and what shoots at a pistol's pace or
## slower also shoots a little faster (PACE_STEP).
##
## PACE IS BROTATO'S, the user's call: a pistol about once a second, a sniper every
## two, and only what is a machine gun or a sprayer by nature under half a second.
## Everything used to fire about as fast as its fastest guns, and nothing lived
## long enough to be seen.
##
## MELEE: a whole attack deals about 8.5 for every second between attacks, 6 to 7.5
## with a status or another extra, split over its blows. A gun has 7 to 8, so a
## blade hits a little harder and everybody it covers. Seconds are `delay` and the
## motion. Slow only looks big.
##
## The guns were set by playing each one alone (tools/simulate.gd
## --group=weapons), so that a rack of any of them lasts about as many waves.
##
##   id, note            file name and name; what it is, for the list
##   dmg, every, price   tier I; seconds between attacks
##   delay               instead of every, for a swing: the pause after each blow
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
##   target              near (default), weak, tough, far, crowd, or no_<status>: the
##                       nearest without that status
##   shot {}             a projectile of its own instead of the plain bullet
##   look [size, tail]   how its round is drawn; left out, it follows the kick
##   swing []           a blow each: m, reach, size; a cross_cut lands
##                       dmg TWICE, a grind once a pulse (docs/weapon_list.md)
##   throw               the share of a blow's damage that its `shot` carries on to another
##   throw_ahead         that shot flies this far straight on instead
##   stats, stats_per_tier   {STAT: value} of its own, and what each tier adds
##   beam {} orbit {} machine {} strike {}   what it is instead of a gun
##   fx []               effects, by the names build_weapons.gd knows
##   build              the build it was settled for (docs/builds.md); without one
##                       it is old content, in content/old/

## Seconds of windup, strike and return, ONE set for everything that attacks that
## way: a weapon is quick or slow through its delay, never through a motion
## played too fast to read. A cross cut is two blows, so it takes longest.
const MOTION_TIMES: Dictionary = {
	"sweep": [0.19, 0.46, 0.35],
	"thrust": [0.16, 0.36, 0.38],
	"overhead": [0.43, 0.35, 0.3],
	"uppercut": [0.2, 0.46, 0.34],
	"cross_cut": [0.25, 0.85, 0.4],
	"grind": [0.14, 0.86, 0.2],
}

const GENERAL: Array[Dictionary] = [
	{"id": "bolt_driver", "build": "general", "note": "The plain pistol. Straight through the first bug.", "dmg": 9, "every": 1.15, "price": 12, "share": 0.7, "range": 560, "pierce": 1, "crit": 0.1, "spread": 3, "kick": 12},
	{"id": "patrol_carbine", "build": "general", "note": "The middle road: one round a second, a long way.", "dmg": 8, "every": 1.0, "price": 14, "share": 0.7, "range": 620, "spread": 3, "kick": 9},
	{"id": "battle_rifle", "build": "general", "note": "Slower, heavier, further, and through the first bug.", "dmg": 11, "every": 1.4, "price": 18, "share": 0.8, "range": 700, "pierce": 1, "crit": 0.1, "spread": 1, "kick": 17},
	{"id": "blunderbuss", "build": "general", "note": "Five pellets that fade with distance.", "dmg": 4, "every": 1.5, "price": 20, "share": 0.25, "range": 500, "cone": 5, "spread": 10, "falloff": [240, 480, 0.5], "kick": 20},
	{"id": "sawn_pipe", "build": "general", "note": "Seven pellets at arm's length.", "dmg": 3, "every": 1.5, "price": 16, "share": 0.2, "range": 300, "cone": 7, "spread": 22, "kick": 28, "look": [0.8, 64]},
	{"id": "laser_sight", "build": "general", "note": "A thin red line that never misses.", "dmg": 7, "every": 1.0, "price": 18, "share": 0.6, "range": 640, "pierce": 1, "beam": {"width": 5, "tint": "ff5a4a"}},
	{"id": "claw_hammer", "build": "general", "note": "Light and quick. Every fourth swing drives the nail home.", "dmg": 8, "delay": 0.1, "price": 14, "share": 0.6, "crit": 0.12, "swing": [{"m": "overhead", "reach": 175, "size": 60, "knock": 250}], "fx": [["nth", 4, 2.0]]},
	{"id": "machete", "build": "general", "note": "Two crossed cuts and no tricks.", "dmg": 7, "delay": 0.35, "price": 16, "share": 0.5, "swing": [{"m": "cross_cut", "reach": 205, "size": 35}]},
	{"id": "garden_fork", "build": "general", "note": "One thrust, wide enough for three.", "dmg": 10, "delay": 0.55, "price": 16, "share": 0.6, "swing": [{"m": "thrust", "reach": 200, "size": 54}]},
]

const GUNS: Array[Dictionary] = [
	{"id": "rivet_repeater", "note": "Fast and light: armor stops it.", "dmg": 4, "every": 0.5, "price": 14, "range": 500, "spread": 6, "share": 0.55, "kick": 7, "tags": ["gun", "rapid"]},
	{"id": "grenade_rifle", "note": "Every fifth hit is a grenade from under the barrel.", "dmg": 6, "every": 0.9, "price": 20, "share": 1.15, "range": 580, "spread": 3, "kick": 10, "fx": [["blast_nth", "HIT", 5, {"r": 125, "share": 2.0, "edge": 0.6}]], "tags": ["gun"]},
	{"id": "twin_pistols", "note": "Two rounds side by side, always.", "dmg": 5, "every": 1.2, "price": 14, "share": 1.15, "range": 500, "fan": 2, "spread": 5, "kick": 10, "tags": ["gun"]},
	{"id": "burst_carbine", "note": "Three quick ones, then a breath.", "dmg": 6, "every": 1.6, "price": 16, "share": 1.2, "range": 600, "spread": 3, "burst": [3, 0.07], "kick": 10, "tags": ["gun", "rapid"]},
	{"id": "lug_revolver", "note": "Six shots, a long reload, and the sixth hits three times as hard.", "dmg": 7, "every": 2.6, "price": 16, "share": 1.15, "range": 540, "crit": 0.1, "burst": [6, 0.3], "spread": 3, "kick": 14, "fx": [["nth", 6, 3.0]], "tags": ["gun"]},
	{"id": "belt_feeder", "note": "Spins up to three times its pace.", "dmg": 3, "every": 0.91, "price": 24, "range": 540, "spread": 9, "share": 0.4, "windup": [1.4, 1.0, 0.2, 3.0], "kick": 7, "tags": ["gun", "rapid"]},
	{"id": "heavy_stubber", "note": "Hits hard and fast until it overheats.", "dmg": 5, "every": 0.27, "price": 24, "range": 580, "spread": 7, "share": 0.5, "heat": [4, 80, 9.32], "kick": 11, "tags": ["gun", "rapid"]},
	{"id": "suppressed_smg", "note": "A quiet stream at whatever is weakest.", "dmg": 2, "every": 0.236, "price": 26, "range": 460, "crit": 0.08, "spread": 5, "share": 0.35, "target": "weak", "kick": 5, "tags": ["gun", "rapid"]},
	{"id": "double_barrel", "note": "Both barrels, one after the other, then a long reload.", "dmg": 5, "every": 2.7, "price": 18, "share": 1.05, "range": 380, "cone": 7, "spread": 14, "burst": [2, 0.16], "falloff": [200, 380, 0.5], "kick": 26, "look": [0.8, 64], "tags": ["gun"]},
	{"id": "wide_load", "note": "A wall of five, evenly spaced.", "dmg": 5, "every": 1.5, "price": 18, "share": 1.05, "range": 520, "fan": 5, "spread": 20, "kick": 16, "tags": ["gun"]},
	{"id": "tommy_gun", "note": "Every hit speeds it up, until you pause.", "dmg": 4, "every": 0.85, "price": 16, "range": 520, "spread": 5, "share": 0.65, "kick": 7, "fx": [["buff", "HIT", "ATTACK_SPEED", 0.06, 1.5, 25]], "tags": ["gun", "rapid"]},
	{"id": "nail_gun", "note": "Short range, straight through the first bug.", "dmg": 4, "every": 0.6, "price": 16, "range": 380, "spread": 4, "share": 0.55, "pierce": 1, "kick": 8, "shot": {"shape": "SPINE", "size": 4, "length": 34, "speed": 2300, "tint": "c9ced6"}, "tags": ["gun", "rapid"]},
	{"id": "last_word", "note": "A kill lets it speak again at once.", "dmg": 6, "every": 1.5, "price": 18, "share": 1.1, "range": 540, "crit": 0.1, "spread": 2, "kick": 18, "fx": [["reload", "KILL", 1.0]], "tags": ["gun"]},
]

const PRECISION: Array[Dictionary] = [
	{"id": "long_rifle", "build": "precision", "note": "The sniper: one slow, heavy shot from across the arena.", "dmg": 22, "every": 2.2, "price": 24, "share": 1.0, "range": 1000, "crit": 0.25, "kick": 28, "look": [1.3, 620], "tags": ["precision"]},
	{"id": "overwatch_rifle", "build": "precision", "note": "Shoots the farthest bug.", "dmg": 16, "every": 1.6, "price": 20, "share": 0.9, "range": 950, "crit": 0.15, "target": "far", "kick": 20, "tags": ["precision"]},
	{"id": "marksman_rifle", "build": "precision", "note": "Every hit on the same bug lands harder than the last.", "dmg": 9, "every": 1.1, "price": 20, "share": 0.6, "range": 820, "crit": 0.1, "target": "tough", "kick": 18, "fx": [["focus", 0.15, 5]], "tags": ["precision"]},
	{"id": "hand_cannon", "build": "precision", "note": "One big round through two bugs. A quarter of them crit.", "dmg": 12, "every": 1.4, "price": 18, "share": 0.7, "range": 520, "crit": 0.25, "spread": 2, "pierce": 1, "kick": 24, "tags": ["precision"]},
	{"id": "bayonet", "build": "precision", "note": "One long, deliberate thrust. A quarter of them crit.", "dmg": 11, "delay": 0.5, "price": 20, "share": 0.8, "crit": 0.25, "swing": [{"m": "thrust", "reach": 210, "size": 35}], "tags": ["precision"]},
	{"id": "rail_spike", "note": "Aims at the toughest thing in sight and goes through six more.", "dmg": 55, "every": 1.6, "price": 40, "range": 880, "crit": 0.15, "spread": 0.5, "pierce": 6, "share": 1.95, "target": "tough", "kick": 26, "tags": ["gun"]},
	{"id": "first_impression", "note": "Hits anything still unhurt a third harder.", "dmg": 16, "every": 1.2, "price": 18, "share": 1.25, "range": 640, "pierce": 1, "crit": 0.1, "kick": 18, "fx": [["if", "TARGET_UNHURT", 0, 0.35]], "tags": ["gun"]},
	{"id": "mercy_pistol", "note": "Finishes what others started: +200% below 40% health.", "dmg": 8, "every": 1, "price": 14, "share": 1.25, "range": 540, "pierce": 1, "target": "weak", "spread": 2, "kick": 12, "fx": [["if", "TARGET_BELOW", 0.4, 2.0]], "tags": ["gun"]},
	{"id": "carapace_cracker", "note": "Ignores two thirds of a shell.", "dmg": 20, "every": 1.1, "price": 20, "share": 1.3, "range": 600, "pierce": 1, "crit": 0.05, "target": "tough", "kick": 20, "fx": [["armor", 0.65]], "tags": ["gun"]},
	{"id": "trophy_rifle", "note": "Big game only: +80% against anything with 40 health or more.", "dmg": 25, "every": 1.4, "price": 20, "share": 1.3, "range": 760, "pierce": 1, "crit": 0.15, "target": "tough", "kick": 22, "fx": [["if", "TARGET_TOUGH", 40, 0.8]], "tags": ["gun"]},
	{"id": "jackpot_revolver", "note": "One shot in eight pays five times over.", "dmg": 13, "every": 1.1, "price": 16, "share": 1.25, "range": 540, "pierce": 1, "crit": 0.12, "crit_x": 3.0, "spread": 3, "kick": 14, "tags": ["gun"]},
]

const RICOCHET: Array[Dictionary] = [
	{"id": "carom_pistol", "build": "bouncing", "note": "Every round finds one more.", "dmg": 5, "every": 1.25, "price": 16, "share": 0.7, "range": 540, "crit": 0.08, "spread": 4, "bounce": 1, "kick": 12, "tags": ["bouncy"]},
	{"id": "lucky_break", "build": "bouncing", "note": "Two dice in its side: a bounce may not be used up.", "dmg": 5, "every": 1.1, "price": 18, "share": 0.3, "range": 540, "crit": 0.08, "spread": 4, "bounce": 1, "stats": {"BOUNCE_KEEP": 0.2}, "stats_per_tier": {"BOUNCE_KEEP": 0.05}, "kick": 11, "tags": ["bouncy"]},
	{"id": "roulette_cannon", "build": "bouncing", "note": "Fire, ice or lightning, whichever comes up.", "dmg": 8, "every": 1.5, "price": 20, "el": true, "share": 0.6, "range": 540, "spread": 3, "bounce": 1, "kick": 16, "shot": {"size": 11, "speed": 1100, "tint": "c9a6ff"}, "fx": [["any_status", ["burn", "slow", "shock"], 0.33]], "tags": ["bouncy", "elemental"]},
	{"id": "spike_knuckles", "build": "bouncing", "note": "Every blow that lands sends a spike off to somebody else.", "dmg": 9, "delay": 0.25, "price": 18, "share": 0.7, "swing": [{"m": "thrust", "reach": 125, "size": 38}], "bounce": 1, "throw": 0.5, "shot": {"shape": "SPINE", "size": 6, "length": 32, "speed": 1500, "life": 3.0, "tint": "e3e9f2"}, "tags": ["bouncy", "fist"]},
	{"id": "trick_pistol", "note": "Weak on the first bug, three times as strong after a bounce.", "dmg": 5, "every": 1.1, "price": 16, "share": 1.15, "range": 520, "bounce": 1, "spread": 3, "kick": 10, "fx": [["if", "BOUNCED", 0, 2.0]], "tags": ["bouncy", "gun"]},
	{"id": "echo_rifle", "note": "Heavy round, one bounce, no strength lost.", "dmg": 13, "every": 1.5, "price": 20, "share": 1.1, "range": 640, "crit": 0.1, "bounce": 1, "kick": 20, "shot": {"shape": "TRACER", "size": 7, "speed": 2600, "keep_bounce": 1.0}, "tags": ["bouncy", "gun"]},
]

const PIERCING: Array[Dictionary] = [
	{"id": "crossbow", "build": "piercing", "note": "One bolt through three bugs.", "dmg": 9, "every": 1.15, "price": 16, "share": 0.6, "range": 560, "pierce": 2, "kick": 6, "shot": {"shape": "SPINE", "size": 4, "length": 40, "speed": 2100, "tint": "d9c08a"}, "tags": ["piercing"]},
	{"id": "harpoon_gun", "build": "piercing", "note": "Goes through three and shoves back whatever it hits.", "dmg": 14, "every": 1.6, "price": 20, "share": 0.5, "range": 560, "pierce": 3, "kick": 22, "shot": {"shape": "SPINE", "size": 8, "length": 80, "speed": 1800, "knock": 800, "keep_pierce": 1.0, "tint": "ccd4de"}, "tags": ["piercing"]},
	{"id": "anti_tank_rifle", "build": "piercing", "note": "Each bug it goes through makes the next hit harder, up to double.", "dmg": 9, "every": 1.7, "price": 22, "share": 0.4, "range": 600, "pierce": 6, "kick": 16, "shot": {"shape": "TRACER", "size": 8, "speed": 2800, "keep_pierce": 1.2}, "look": [1.3, 64], "tags": ["piercing"]},
	{"id": "coil_lance", "build": "piercing", "note": "Charges in your hand, then goes through everything.", "dmg": 20, "every": 2.2, "price": 28, "share": 0.5, "range": 900, "crit": 0.1, "pierce": 30, "kick": 26, "shot": {"shape": "SPINE", "size": 16, "length": 90, "speed": 2600, "charge": 0.5, "keep_pierce": 1.0, "tint": "8fd6ff"}, "tags": ["piercing"]},
	{"id": "rebar_spear", "build": "piercing", "note": "A blow that lands sends a bar straight on through the rest.", "dmg": 8, "delay": 0.55, "price": 18, "share": 0.6, "swing": [{"m": "thrust", "reach": 260, "size": 28}], "pierce": 2, "throw": 0.5, "throw_ahead": 400, "shot": {"shape": "SPINE", "size": 7, "length": 60, "speed": 1900, "tint": "b98a6a"}, "tags": ["piercing"]},
]

const HEAVY: Array[Dictionary] = [
	{"id": "fire_axe", "build": "heavy", "note": "The biggest plain blow there is, and then a long pause.", "dmg": 18, "delay": 1.1, "price": 18, "share": 0.8, "swing": [{"m": "sweep", "reach": 210, "size": 60, "knock": 300}], "tags": ["heavy"]},
	{"id": "pickaxe", "build": "heavy", "note": "Made for rock: goes through most of a shell.", "dmg": 15, "delay": 0.9, "price": 20, "share": 0.8, "swing": [{"m": "overhead", "reach": 205, "size": 90, "knock": 300}], "fx": [["armor", 0.8]], "tags": ["heavy"]},
	{"id": "baseball_bat", "build": "heavy", "note": "Sends whoever it hits far away.", "dmg": 12, "delay": 0.6, "price": 18, "share": 0.6, "swing": [{"m": "sweep", "reach": 210, "size": 60, "knock": 1200}], "tags": ["heavy"]},
	{"id": "steel_pipe", "build": "heavy", "note": "Down, and straight back up again.", "dmg": 8, "delay": 0.6, "price": 18, "share": 0.5, "swing": [{"m": "cross_cut", "reach": 190, "size": 44, "knock": 300}], "tags": ["heavy"]},
	{"id": "slug_gun", "build": "heavy", "note": "A shotgun with one fat slug that knocks bugs back. Grows with Melee Damage.", "dmg": 14, "every": 1.5, "price": 18, "share": 0.0, "also": {"MELEE_DAMAGE": 0.6}, "range": 480, "spread": 2, "kick": 24, "shot": {"shape": "TRACER", "size": 10, "speed": 2200, "knock": 700}, "tags": ["heavy"]},
]

const FISTS: Array[Dictionary] = [
	{"id": "work_gloves", "build": "fists", "note": "Left, right, left, right.", "dmg": 9, "delay": 0.2, "price": 10, "share": 0.7, "swing": [{"m": "thrust", "reach": 120, "size": 36}], "tags": ["fist"]},
	{"id": "brass_knuckles", "build": "fists", "note": "Uppercuts. A fifth of them crit.", "dmg": 8, "delay": 0.2, "price": 14, "crit": 0.2, "share": 0.7, "swing": [{"m": "uppercut", "reach": 130, "size": 43}], "tags": ["fist"]},
	{"id": "combo_gloves", "build": "fists", "note": "Jab, jab, and then one twice as hard that throws them back.", "dmg": 7, "delay": 0.2, "price": 16, "share": 0.5, "swing": [{"m": "thrust", "reach": 125, "size": 46}, {"m": "thrust", "reach": 125, "size": 46}, {"m": "uppercut", "reach": 160, "size": 66, "knock": 600}], "fx": [["nth", 3, 2.0]], "tags": ["fist"]},
]

const FIRE: Array[Dictionary] = [
	{"id": "flare_gun", "build": "fire", "note": "Always picks a bug that is not burning yet.", "dmg": 8, "every": 1.3, "price": 18, "share": 0.3, "range": 600, "el": true, "target": "no_burn", "kick": 14, "shot": {"size": 8, "speed": 1100, "tint": "ff4f6a"}, "fx": [["status", "burn", 1.0]], "tags": ["fire", "elemental"]},
	{"id": "dragon_breath", "build": "fire", "note": "A wide shotgun that sets fire to what it hits.", "dmg": 6, "every": 1.4, "price": 20, "share": 0.2, "range": 360, "el": true, "cone": 3, "spread": 20, "kick": 14, "shot": {"size": 7, "speed": 1100, "tint": "ff6a3a"}, "fx": [["status", "burn", 1.0]], "tags": ["fire", "elemental"]},
	{"id": "molotov", "build": "fire", "note": "Breaks into a puddle of fire.", "dmg": 5, "every": 2.4, "price": 22, "share": 0.2, "range": 440, "el": true, "target": "crowd", "shot": {"size": 12, "speed": 800, "end": true, "tint": "ffa03a", "blast": {"r": 100, "share": 0.6, "edge": 1.0, "linger": [3.0, 0.5], "tint": "ff6a30"}}, "fx": [["status", "burn", 1.0]], "tags": ["fire", "elemental"]},
	{"id": "nest_torch", "build": "fire", "note": "The flamethrower: one wide breath of fire a second.", "dmg": 3, "every": 1.0, "price": 24, "range": 260, "el": true, "share": 0.25, "cone": 3, "spread": 12, "pierce": 2, "shot": {"shape": "PUFF", "size": 22, "speed": 620, "keep_pierce": 1.0, "tint": "ff8a30"}, "fx": [["status", "burn", 1.0]], "tags": ["fire", "elemental"]},
	{"id": "thermal_lance", "build": "fire", "note": "A long hot poke through the front rank.", "dmg": 9, "delay": 0.6, "price": 20, "el": true, "share": 0.5, "swing": [{"m": "thrust", "reach": 240, "size": 34}], "fx": [["status", "burn", 1.0]], "tags": ["fire", "elemental"]},
]

const COLD: Array[Dictionary] = [
	{"id": "frost_sprayer", "build": "cold", "note": "One cold breath a second. More than half of what it touches slows down.", "dmg": 2, "every": 1.0, "price": 22, "range": 280, "el": true, "share": 0.2, "cone": 3, "spread": 12, "pierce": 3, "shot": {"shape": "PUFF", "size": 22, "speed": 560, "keep_pierce": 1.0, "tint": "a8dcff"}, "fx": [["status", "slow", 0.6]], "tags": ["cold", "elemental"]},
	{"id": "cryo_grenade", "build": "cold", "note": "Leaves a patch of winter: whoever stands in it is slow.", "dmg": 3, "every": 2.8, "price": 20, "share": 0.2, "range": 440, "el": true, "target": "crowd", "shot": {"size": 12, "speed": 850, "end": true, "tint": "e4f6ff", "blast": {"r": 120, "share": 0.7, "edge": 1.0, "linger": [3.0, 0.5], "tint": "bfe6ff"}}, "fx": [["status", "slow", 1.0]], "tags": ["cold", "elemental"]},
	{"id": "icicle_rifle", "build": "cold", "note": "Shatters on what is already slow: half as much again.", "dmg": 9, "every": 1.15, "price": 18, "share": 0.5, "range": 620, "el": true, "kick": 14, "shot": {"shape": "SPINE", "size": 6, "length": 46, "speed": 2100, "tint": "c4ecff"}, "fx": [["vs", "slow", 0.5]], "tags": ["cold", "elemental"]},
	{"id": "ice_pick", "build": "cold", "note": "Stabs, and half as hard again at what is already slow.", "dmg": 9, "delay": 0.3, "price": 16, "el": true, "share": 0.5, "swing": [{"m": "thrust", "reach": 140, "size": 33}], "fx": [["vs", "slow", 0.5]], "tags": ["cold", "elemental"]},
]

const POISON: Array[Dictionary] = [
	{"id": "toxic_dart", "build": "poison", "note": "One dart, and a third of them leave a dose for good. Goes through the first bug.", "dmg": 6, "every": 1.1, "price": 18, "share": 0.3, "range": 600, "pierce": 1, "kick": 6, "shot": {"shape": "SPINE", "size": 4, "length": 32, "speed": 2000, "tint": "a4e05a"}, "fx": [["status", "poison", 0.3]], "tags": ["chemical"]},
	{"id": "pest_sprayer", "build": "poison", "note": "Read the label: harmful to insects. One puff a second.", "dmg": 2, "every": 1.0, "price": 24, "range": 280, "share": 0.1, "cone": 3, "spread": 12, "pierce": 3, "shot": {"shape": "PUFF", "size": 22, "speed": 560, "keep_pierce": 1.0, "tint": "9fd64a"}, "fx": [["status", "poison", 0.1]], "tags": ["chemical"]},
	{"id": "gas_grenade", "build": "poison", "note": "Leaves a cloud nobody should breathe.", "dmg": 3, "every": 2.6, "price": 24, "share": 0.2, "range": 480, "target": "crowd", "shot": {"size": 12, "speed": 850, "end": true, "tint": "c4e85a", "blast": {"r": 120, "share": 1.0, "edge": 1.0, "linger": [3.0, 0.75], "tint": "a8d850"}}, "fx": [["status", "poison", 0.15]], "tags": ["chemical"]},
	{"id": "poison_dagger", "build": "poison", "note": "A stab that may leave two doses at once.", "dmg": 8, "delay": 0.25, "price": 18, "share": 0.4, "swing": [{"m": "thrust", "reach": 150, "size": 34}], "fx": [["status", "poison", 0.25, 2]], "tags": ["chemical"]},
	{"id": "catalyst_rifle", "build": "poison", "note": "Brings no poison and hits harder for every dose that is there.", "dmg": 10, "every": 1.5, "price": 20, "share": 0.5, "range": 640, "kick": 16, "fx": [["per_stack", "poison", 1.0, 10.0]], "tags": ["chemical"]},
]

const BLEED: Array[Dictionary] = [
	{"id": "serrated_drill", "build": "bleed", "note": "Bores in: four bites, and any of them may leave a wound.", "dmg": 3, "delay": 0.3, "price": 14, "share": 0.25, "swing": [{"m": "grind", "reach": 165, "size": 38, "pulses": 4}], "fx": [["status", "bleed", 0.25]], "tags": ["bloody"]},
	{"id": "kukri", "build": "bleed", "note": "Two crossed cuts, and two chances of a wound.", "dmg": 6, "delay": 0.3, "price": 18, "share": 0.5, "swing": [{"m": "cross_cut", "reach": 200, "size": 38}], "fx": [["status", "bleed", 0.35]], "tags": ["bloody"]},
	{"id": "glaive", "build": "bleed", "note": "A long blade on a longer pole. Half of those it catches bleed.", "dmg": 11, "delay": 0.6, "price": 20, "share": 0.5, "swing": [{"m": "sweep", "reach": 235, "size": 62}], "fx": [["status", "bleed", 0.5]], "tags": ["bloody"]},
	{"id": "bone_saw", "build": "bleed", "note": "Leaves no wound itself and cuts the wounded 40% deeper.", "dmg": 10, "delay": 0.4, "price": 18, "share": 0.5, "swing": [{"m": "sweep", "reach": 195, "size": 70}], "fx": [["vs", "bleed", 0.4]], "tags": ["bloody"]},
	{"id": "throwing_knives", "build": "bleed", "note": "Pocketfuls of them, through two bugs each.", "dmg": 6, "every": 1.0, "price": 14, "share": 0.4, "range": 460, "pierce": 1, "spread": 6, "shot": {"shape": "SPINE", "length": 34, "size": 8, "speed": 1300, "tint": "d5dde6"}, "fx": [["status", "bleed", 0.3]], "tags": ["bloody", "piercing"]},
]

const EXPLOSIONS: Array[Dictionary] = [
	{"id": "slag_mortar", "build": "explosions", "note": "A lobbed charge that bursts on the first thing it meets.", "dmg": 12, "every": 1.8, "price": 22, "share": 0.5, "range": 500, "spread": 4, "kick": 20, "shot_id": "slag_charge", "shot": {"size": 12, "speed": 1200, "blast": {"r": 130, "share": 0.6, "edge": 0.4, "tint": "ffa840"}}, "tags": ["explosive"]},
	{"id": "sticky_charge", "build": "explosions", "note": "Sticks, blinks, and takes the crowd with it.", "dmg": 8, "every": 2.0, "price": 22, "share": 0.5, "range": 520, "kick": 12, "shot": {"size": 9, "speed": 1300, "tint": "c94f3d", "blast": {"r": 150, "share": 1.5, "edge": 0.6, "fuse": 0.8, "tint": "ff7043"}}, "tags": ["explosive"]},
	{"id": "cluster_bomb", "build": "explosions", "note": "One bomb, then five small ones.", "dmg": 9, "every": 3.0, "price": 24, "share": 0.4, "range": 480, "target": "crowd", "kick": 18, "shot": {"size": 13, "speed": 900, "end": true, "tint": "8f6f4a", "blast": {"r": 110, "share": 0.8}, "split": [5, 0.5, {"size": 7, "speed": 700, "life": 0.22, "end": true, "tint": "d08a4a", "blast": {"r": 70, "share": 0.5}}]}, "tags": ["explosive"]},
	{"id": "rocket_pod", "build": "explosions", "note": "Four little rockets that steer themselves.", "dmg": 4, "every": 2.6, "price": 24, "share": 0.4, "range": 680, "burst": [4, 0.12], "spread": 28, "kick": 14, "shot": {"shape": "TRACER", "size": 6, "speed": 800, "homing": 320, "life": 2.0, "blast": {"r": 80, "share": 0.8}}, "tags": ["explosive"]},
	{"id": "sledgehammer", "build": "explosions", "note": "Comes down once, and the floor comes up all round it.", "dmg": 14, "delay": 1.1, "price": 20, "share": 0.6, "swing": [{"m": "overhead", "reach": 190, "size": 56, "knock": 500}], "strike": {"r": 180, "share": 0.5, "push": 450, "tint": "c2a06a"}, "tags": ["explosive", "heavy"]},
]

const TANK: Array[Dictionary] = [
	{"id": "shield_bash", "build": "tank", "note": "Your armor is the weapon.", "dmg": 9, "delay": 0.5, "price": 16, "share": 0.3, "also": {"ARMOR": 0.8}, "swing": [{"m": "thrust", "reach": 140, "size": 52, "knock": 800}], "tags": ["guard"]},
	{"id": "siege_gun", "build": "tank", "note": "Fires a piece of you: 40% of max health on top of its damage.", "dmg": 6, "every": 1.5, "price": 18, "share": 0.3, "also": {"MAX_HP": 0.4}, "range": 560, "kick": 20, "shot": {"size": 10, "speed": 1700, "tint": "c0c8d0"}, "tags": ["guard"]},
	{"id": "port_gun", "build": "tank", "note": "A gun behind a small shield. Armor makes it hit harder.", "dmg": 7, "every": 1.4, "price": 16, "share": 0.3, "also": {"ARMOR": 0.6}, "range": 420, "spread": 3, "kick": 14, "tags": ["guard"]},
	{"id": "grudge_hammer", "build": "tank", "note": "Every hit you take makes it hit harder for a while.", "dmg": 13, "delay": 0.8, "price": 18, "share": 0.5, "swing": [{"m": "overhead", "reach": 175, "size": 60, "knock": 300}], "fx": [["buff", "HURT", "MELEE_DAMAGE", 2.0, 4.0, 4, "FLAT"]], "tags": ["guard", "heavy"]},
]

const RUNNER: Array[Dictionary] = [
	{"id": "kinetic_rifle", "build": "runner", "note": "The faster your legs, the harder it hits.", "dmg": 5, "every": 1.2, "price": 18, "share": 0.4, "also": {"MOVEMENT_SPEED": 0.018}, "range": 600, "kick": 16, "tags": ["swift"]},
	{"id": "rear_guard", "build": "runner", "note": "One forwards, one backwards.", "dmg": 8, "every": 1.1, "price": 14, "share": 0.6, "range": 520, "ring": 2, "spread": 3, "kick": 11, "tags": ["swift"]},
	{"id": "mine_layer", "build": "runner", "note": "Rolls out mines that wait for a foot.", "dmg": 10, "every": 2.2, "price": 20, "share": 0.4, "range": 220, "spread": 50, "kick": 6, "shot": {"size": 16, "speed": 600, "life": 14.0, "rest": 12.0, "tint": "5c6b57", "blast": {"r": 120, "share": 1.0, "edge": 0.6}}, "tags": ["swift", "explosive"]},
	{"id": "claw_scythe", "build": "runner", "note": "Stolen from a Reaperclaw. One wide cut in passing, harder the faster you are.", "dmg": 9, "delay": 0.8, "price": 20, "share": 0.4, "also": {"MOVEMENT_SPEED": 0.01}, "swing": [{"m": "sweep", "reach": 230, "size": 55}], "tags": ["swift"]},
]

const REGENERATION: Array[Dictionary] = [
	{"id": "suture_gun", "build": "regeneration", "note": "A needle through the first bug. One kill in fifty heals a point.", "dmg": 8, "every": 1.1, "price": 16, "share": 0.6, "range": 540, "spread": 2, "pierce": 1, "kick": 9, "shot": {"shape": "SPINE", "size": 4, "length": 34, "speed": 2000, "tint": "dfe8ee"}, "fx": [["heal", "KILL", 0.02, 1.0]], "tags": ["medical"]},
	{"id": "feedback_rifle", "build": "regeneration", "note": "Every heal makes it hit harder for a while.", "dmg": 10, "every": 1.4, "price": 18, "share": 0.6, "range": 620, "kick": 16, "fx": [["buff", "HEAL", "RANGED_DAMAGE", 3.0, 6.0, 3, "FLAT"]], "tags": ["medical"]},
	{"id": "pulse_emitter", "build": "regeneration", "note": "A wave of sound all round you, as strong as you mend.", "dmg": 5, "every": 2.0, "price": 20, "share": 0.0, "also": {"HP_REGEN": 1.0}, "range": 170, "at_self": true, "strike": {"r": 170, "share": 1.0, "edge": 1.0, "tint": "8fe0c8"}, "tags": ["medical"]},
	{"id": "defibrillator", "build": "regeneration", "note": "Two paddles and one long push. One hit in a hundred heals a point.", "dmg": 11, "delay": 0.6, "price": 18, "share": 0.6, "swing": [{"m": "thrust", "reach": 150, "size": 36}], "fx": [["heal", "HIT", 0.01, 1.0]], "tags": ["medical"]},
]

const MACHINES: Array[Dictionary] = [
	{"id": "pocket_turret", "build": "machines", "note": "Two rivet turrets that stand where you put them.", "dmg": 5, "every": 5.0, "price": 20, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 11, "tint": "a8b4c0", "weapon": {"every": 1.0, "share": 0.0, "also": {"ENGINEERING": 0.5}, "range": 520, "spread": 4, "kick": 7}}, "tags": ["machine"]},
	{"id": "mortar_nest", "build": "machines", "note": "Shells the crowd from wherever you left it.", "dmg": 10, "every": 6.0, "price": 24, "range": 700, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "8a8f6a", "weapon": {"every": 1.8, "share": 0.0, "also": {"ENGINEERING": 0.5}, "range": 700, "target": "crowd", "strike": {"r": 115, "share": 1.0, "fuse": 0.4, "tint": "ffa840"}}}, "tags": ["machine"]},
	{"id": "wasp_drone", "build": "machines", "note": "Two that keep you company and shoot what you missed.", "dmg": 4, "every": 5.0, "price": 20, "range": 700, "machine": {"moves": "FOLLOWS", "alive": 2, "lasts": 11, "speed": 620, "size": 18, "tint": "f0c83a", "weapon": {"every": 1.1, "share": 0.0, "also": {"ENGINEERING": 0.4}, "range": 520, "spread": 4, "shot": {"shape": "SPINE", "size": 4, "length": 28, "speed": 2000, "tint": "ffe07a"}}}, "tags": ["machine"]},
	{"id": "monkey_wrench", "build": "machines", "note": "A wide swing, and every machine you have works faster for a moment.", "dmg": 11, "delay": 0.5, "price": 16, "share": 0.5, "swing": [{"m": "sweep", "reach": 175, "size": 54, "knock": 200}], "fx": [["cheer", "HIT", "MACHINE_SPEED", 0.15, 2.0]], "tags": ["machine"]},
]

const BRIDGES: Array[Dictionary] = [
	{"id": "needle_pistol", "build": "bridges", "note": "A needle that finds one more. A quarter of them leave a dose.", "dmg": 4, "every": 1.25, "price": 18, "share": 0.3, "range": 540, "spread": 4, "bounce": 1, "kick": 8, "shot": {"shape": "SPINE", "size": 4, "length": 30, "speed": 1800, "tint": "8fd65a"}, "fx": [["status", "poison", 0.25]], "tags": ["bouncy", "chemical"]},
	{"id": "magnum", "build": "bridges", "note": "What it kills blows up. A fifth of its shots crit.", "dmg": 10, "every": 1.4, "price": 20, "share": 0.6, "range": 540, "crit": 0.2, "spread": 3, "kick": 18, "fx": [["blast", "KILL", 1.0, {"r": 110, "share": 0.6, "edge": 0.6}]], "tags": ["precision", "explosive"]},
	{"id": "combat_shotgun", "build": "bridges", "note": "Opens them up and heals you off the bleeding.", "dmg": 3, "every": 1.4, "price": 22, "share": 0.2, "range": 380, "cone": 4, "spread": 14, "kick": 18, "fx": [["status", "bleed", 0.2], ["drink", "bleed", 0.005, 1.0]], "tags": ["bloody", "medical"]},
	{"id": "flame_turret", "build": "bridges", "note": "Two that guard one spot very warmly.", "dmg": 3, "every": 6.0, "price": 22, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "d88a4a", "weapon": {"every": 1.2, "share": 0.0, "also": {"ENGINEERING": 0.25}, "range": 270, "el": true, "cone": 3, "spread": 12, "pierce": 2, "shot": {"shape": "PUFF", "size": 20, "speed": 560, "keep_pierce": 1.0, "tint": "ff8a30"}, "fx": [["status", "burn", 1.0]]}}, "tags": ["machine", "fire", "elemental"]},
	{"id": "tesla_post", "build": "bridges", "note": "Two poles. Do not lean on them.", "dmg": 4, "every": 6.0, "price": 22, "range": 600, "machine": {"moves": "STANDS", "alive": 2, "lasts": 12, "tint": "8fb8d8", "weapon": {"every": 1.2, "share": 0.0, "also": {"ENGINEERING": 0.35}, "range": 380, "el": true, "beam": {"width": 6, "tint": "8fd0ff", "jagged": true}, "fx": [["chain", 2, 190, 0.7]]}}, "tags": ["machine", "elemental"]},
]

const EXPLOSIVE: Array[Dictionary] = [
	{"id": "bug_bazooka", "note": "The big one. Looks for the thickest crowd.", "dmg": 18, "every": 1.9, "price": 30, "share": 1.1, "range": 720, "target": "crowd", "kick": 30, "look": [1.3, 260], "shot": {"shape": "TRACER", "size": 9, "speed": 1050, "blast": {"r": 190, "share": 0.65, "edge": 0.5}}, "tags": ["gun"]},
	{"id": "grenade_tosser", "note": "Goes off at the end of its throw, hit or no hit.", "dmg": 10, "every": 2, "price": 24, "share": 1.1, "range": 440, "target": "crowd", "spread": 4, "kick": 16, "shot": {"size": 11, "speed": 850, "end": true, "tint": "6f8a52", "blast": {"r": 170, "share": 1.0, "edge": 0.5}}, "tags": ["gun"]},
	{"id": "auto_grenadier", "note": "Small grenades, one after another.", "dmg": 3, "every": 0.7, "price": 22, "share": 1.1, "range": 440, "spread": 12, "kick": 7, "shot": {"size": 6, "speed": 1100, "end": true, "tint": "8fa35a", "blast": {"r": 75, "share": 1.0, "edge": 0.8, "tint": "ffd15c"}}, "tags": ["rapid"]},
	{"id": "frag_shotgun", "note": "A shotgun whose every pellet is a grenade.", "dmg": 5, "every": 1.8, "price": 28, "share": 1.05, "range": 400, "cone": 5, "spread": 16, "kick": 22, "shot": {"size": 7, "speed": 1300, "end": true, "tint": "e0a040", "blast": {"r": 70, "share": 1.0}}, "tags": ["gun"]},
	{"id": "flak_cannon", "note": "Bursts into eight splinters.", "dmg": 7, "every": 1.6, "price": 22, "share": 1.05, "range": 420, "kick": 20, "shot": {"size": 10, "speed": 1300, "tint": "9aa3ad", "split": [8, 0.6, {"shape": "TRACER", "size": 4, "speed": 1500, "life": 0.16}]}, "tags": ["gun"]},
	{"id": "blast_smg", "note": "A quarter of its rounds go off with a bang.", "dmg": 3, "every": 0.58, "price": 18, "range": 460, "spread": 7, "kick": 8, "fx": [["blast", "HIT", 0.25, {"r": 100, "share": 1.5, "tint": "ffb04a"}]], "tags": ["gun", "rapid"]},
	{"id": "dynamite_bundle", "note": "Lit and dropped at your own feet. Walk away.", "dmg": 25, "every": 1.8, "price": 20, "share": 1.05, "range": 260, "at_self": true, "strike": {"r": 270, "share": 1.0, "edge": 0.7, "fuse": 0.6, "tint": "ff9a3c"}},
]

const LIGHTNING: Array[Dictionary] = [
	{"id": "tesla_rifle", "build": "lightning", "note": "One bug, then the next three.", "dmg": 4, "every": 1.1, "price": 20, "share": 0.4, "range": 420, "el": true, "beam": {"width": 6, "tint": "8fd0ff", "jagged": true}, "fx": [["chain", 3, 190, 0.7]], "tags": ["elemental"]},
	{"id": "capacitor_pistol", "build": "lightning", "note": "Every fifth shot lets the whole charge go.", "dmg": 7, "every": 1.1, "price": 18, "share": 0.5, "range": 520, "el": true, "spread": 3, "kick": 10, "shot": {"size": 6, "speed": 2000, "tint": "7fe0ff"}, "fx": [["nth", 5, 3.0]], "tags": ["elemental"]},
	{"id": "stun_grenade", "build": "lightning", "note": "Stuns four in ten of those it catches.", "dmg": 7, "every": 2.0, "price": 22, "share": 0.3, "range": 440, "el": true, "target": "crowd", "shot": {"size": 11, "speed": 950, "end": true, "tint": "8fd0ff", "blast": {"r": 140, "share": 1.0, "edge": 1.0, "tint": "8fd0ff"}}, "fx": [["status", "shock", 0.4]], "tags": ["elemental", "explosive"]},
	{"id": "cattle_prod", "build": "lightning", "note": "One hard jolt. Four in ten do not move for a moment.", "dmg": 10, "delay": 0.6, "price": 18, "share": 0.6, "el": true, "swing": [{"m": "thrust", "reach": 190, "size": 28}], "fx": [["status", "shock", 0.4]], "tags": ["elemental"]},
]

const ARC: Array[Dictionary] = [
	{"id": "arc_welder", "note": "A steady flame of light that sets things on fire.", "dmg": 5, "every": 0.141, "price": 26, "range": 240, "el": true, "share": 0.3, "beam": {"width": 9, "tint": "9fe8ff", "jagged": true, "show": 0.1}, "fx": [["status", "burn", 0.1]], "tags": ["rapid", "elemental"]},
]

const HEAT: Array[Dictionary] = [
	{"id": "plasma_cutter", "note": "Short, white-hot, and shells do not matter.", "dmg": 3, "every": 0.165, "price": 24, "range": 230, "el": true, "share": 0.4, "pierce": 1, "beam": {"width": 12, "tint": "ffb0f0", "show": 0.16}, "fx": [["armor", 0.6]], "tags": ["rapid", "elemental"]},
	{"id": "angle_grinder", "note": "Every shower of sparks may set the bug on fire.", "dmg": 2, "delay": 0.25, "price": 20, "el": true, "share": 0.35, "swing": [{"m": "grind", "reach": 158, "size": 49, "pulses": 6}], "fx": [["status", "burn", 0.15]], "tags": ["rapid", "elemental"]},
]

const CHEMICAL: Array[Dictionary] = [
	{"id": "acid_squirter", "note": "Eats armor: five less for every splash.", "dmg": 7, "every": 0.8, "price": 18, "share": 1.2, "range": 460, "pierce": 1, "spread": 5, "shot": {"size": 8, "speed": 1200, "tint": "d8f04a"}, "fx": [["status", "corrode", 0.88]], "tags": ["gun"]},
]

const BLOOD: Array[Dictionary] = [
	{"id": "cargo_hook", "note": "Goes in low and comes out high. It leaves a wound.", "dmg": 9, "delay": 0.3, "price": 18, "swing": [{"m": "uppercut", "reach": 175, "size": 50}], "fx": [["status", "bleed", 0.7]], "tags": ["blade", "bloody"]},
]

const MELEE: Array[Dictionary] = [
	{"id": "circular_saw", "note": "Pushed into the front rank until it is through.", "dmg": 3, "delay": 0.3, "price": 12, "crit": 0.1, "swing": [{"m": "grind", "reach": 165, "size": 43, "pulses": 5}], "tags": ["blade"]},
	{"id": "chitin_rattler", "note": "A jackhammer: every hit loosens the shell.", "dmg": 4, "delay": 0.25, "price": 18, "share": 0.45, "swing": [{"m": "grind", "reach": 145, "size": 30, "pulses": 9}], "fx": [["status", "corrode", 0.2]], "tags": ["blade", "rapid"]},
	{"id": "meat_tenderizer", "note": "Softens the shell with every blow.", "dmg": 9, "delay": 0.2, "price": 16, "swing": [{"m": "overhead", "reach": 175, "size": 100, "knock": 300}], "fx": [["status", "corrode", 1.0]], "tags": ["blade"]},
	{"id": "shovel", "note": "Scoops up a whole shovelful and throws it back.", "dmg": 11, "delay": 0.5, "price": 16, "swing": [{"m": "uppercut", "reach": 195, "size": 53, "knock": 1000}], "tags": ["blade"]},
	{"id": "katana", "note": "Two long crossed cuts. A quarter of them crit.", "dmg": 8, "delay": 0.5, "price": 22, "crit": 0.25, "swing": [{"m": "cross_cut", "reach": 240, "size": 38}], "tags": ["blade"]},
	{"id": "chainsaw", "note": "Loud, and it does not let go.", "dmg": 3, "delay": 0.2, "price": 22, "share": 0.4, "swing": [{"m": "grind", "reach": 170, "size": 40, "pulses": 12}], "tags": ["blade", "rapid"]},
	{"id": "box_cutter", "note": "Small, quick, and it finds the gap: two cuts, 35% crits.", "dmg": 6, "delay": 0.1, "price": 14, "crit": 0.35, "crit_x": 0.5, "swing": [{"m": "cross_cut", "reach": 170, "size": 37}], "tags": ["blade"]},
	{"id": "crowbar", "note": "Opens crates and shells alike.", "dmg": 11, "delay": 0.45, "price": 16, "swing": [{"m": "sweep", "reach": 190, "size": 68}], "fx": [["armor", 0.7]], "tags": ["blade"]},
	{"id": "hedge_trimmer", "note": "Snips on the way out and on the way back.", "dmg": 4, "delay": 0.3, "price": 18, "swing": [{"m": "thrust", "reach": 210, "size": 36, "back": true, "cleave": 0.9}], "tags": ["blade"]},
	{"id": "tire_iron", "note": "Cheap, and angrier the worse you are doing.", "dmg": 10, "delay": 0.35, "price": 12, "swing": [{"m": "sweep", "reach": 175, "size": 60}], "fx": [["if", "SELF_BELOW", 0.5, 0.8]], "tags": ["blade"]},
]

const OLD_MACHINES: Array[Dictionary] = [
	{"id": "zap_drone", "note": "Follows you about, crackling.", "dmg": 3, "every": 8.0, "price": 22, "range": 700, "machine": {"moves": "FOLLOWS", "alive": 1, "lasts": 9, "speed": 620, "size": 18, "tint": "8fd0ff", "weapon": {"every": 0.8, "range": 380, "el": true, "beam": {"width": 5, "tint": "8fd0ff", "jagged": true}, "fx": [["chain", 2, 180, 0.8]]}}, "tags": ["elemental"]},
]

const ODDITIES: Array[Dictionary] = [
	{"id": "tip_jar_pistol", "note": "One kill in ten tips you a piece of scrap.", "dmg": 11, "every": 1, "price": 20, "share": 1.3, "range": 520, "pierce": 1, "spread": 3, "kick": 11, "fx": [["scrap", "KILL", 0.1, 1]], "tags": ["gun"]},
	{"id": "show_off", "note": "+60% for as long as nothing has touched you.", "dmg": 11, "every": 1, "price": 16, "share": 1.25, "range": 560, "crit": 0.1, "kick": 13, "fx": [["if", "SELF_UNHURT", 0, 0.6]], "tags": ["gun"]},
	{"id": "cornered_rat", "note": "+100% below half health.", "dmg": 9, "every": 1.05, "price": 14, "share": 1.25, "range": 480, "pierce": 1, "spread": 4, "kick": 11, "fx": [["if", "SELF_BELOW", 0.5, 1.0]], "tags": ["gun"]},
	{"id": "personal_space", "note": "+80% to anything within 220.", "dmg": 8, "every": 1.1, "price": 14, "share": 1.15, "range": 420, "pierce": 1, "spread": 4, "kick": 12, "fx": [["if", "TARGET_NEAR", 220, 0.8]], "tags": ["gun"]},
	{"id": "elephant_gun", "note": "For ants. It will throw you.", "dmg": 76, "every": 2.6, "price": 26, "range": 700, "crit": 0.1, "pierce": 8, "share": 2.5, "recoil": 320, "kick": 34, "shot": {"shape": "TRACER", "size": 18, "speed": 3000, "knock": 900}, "tags": ["gun"]},
	{"id": "seeker_missile", "note": "It will get there.", "dmg": 14, "every": 1.4, "price": 18, "share": 1.15, "range": 800, "kick": 8, "shot": {"size": 9, "speed": 850, "homing": 360, "life": 2.4, "tint": "d0d4dc", "blast": {"r": 75, "share": 0.6, "edge": 0.6}}},
	{"id": "overclocker", "note": "Each kill speeds it up by 12% for four seconds.", "dmg": 6, "every": 1.2, "price": 18, "range": 520, "pierce": 1, "spread": 3, "share": 0.8, "kick": 9, "fx": [["buff", "KILL", "ATTACK_SPEED", 0.12, 4.0, 10]], "tags": ["gun", "rapid"]},
]

## In the order the list and the shop show them.
const THEMES: Array[Array] = [
	["For anybody", GENERAL],
	["Plain guns", GUNS],
	["Precision", PRECISION],
	["Ricochet", RICOCHET],
	["Piercing", PIERCING],
	["Heavy blows", HEAVY],
	["Fists", FISTS],
	["Fire", FIRE],
	["Cold", COLD],
	["Poison", POISON],
	["Bleed", BLEED],
	["Explosions", EXPLOSIONS],
	["Lightning", LIGHTNING],
	["Tank", TANK],
	["Runner", RUNNER],
	["Regeneration", REGENERATION],
	["Machines", MACHINES],
	["Bridges", BRIDGES],
	["Explosive", EXPLOSIVE],
	["Arcs", ARC],
	["Heat", HEAT],
	["Chemical", CHEMICAL],
	["Blood", BLOOD],
	["Melee", MELEE],
	["Old machines", OLD_MACHINES],
	["Oddities", ODDITIES],
]

static func all() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for theme in THEMES:
		found.append_array(theme[1])
	return found
