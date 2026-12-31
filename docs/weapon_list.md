# Weapon list

131 families of four tiers. The tables are written by `tools/build_weapons.gd` from
`tools/weapon_families.gd`: edit that table, never this list and never the `.tres` files. A family with a `build` there is settled and lives in
`content/weapons/`, so far those of bouncing, piercing, precision, heavy blows, fists, fire, cold, poison, bleed, explosions, lightning, tank, runner, regeneration and machines, the bridges between them and what suits anybody ([builds.md](builds.md)); the rest wait in `content/old/weapons/`.

## Rules

- **An ordinary arsenal, no joke weapons.** A family looks like something that exists and
  plays unlike every other one.
- **A family is one weapon at four power levels.** A tier multiplies damage by 1.55 and the
  price by 2.2; guns that are not a stream also shoot 7% faster. Nothing else changes, but for what a row
  names in `stats_per_tier`: only Lucky Break, whose Free Bounce grows by 5% a tier.
- **Copies are carried side by side** until the player merges two of one tier into one of
  the next. Only a purchase onto a full rack merges by itself.
- **Pace is Brotato's**: a pistol every 1.15 s, a sniper every 2.2, a launcher every 1.7 to
  2.6, and only machine guns and sprayers under half a second. A gun that fires one round
  needs piercing to keep up with a crowd.
- **Melee hits a little harder than a gun and no more.** A whole attack deals about 8.5 for
  every second between attacks, 6 to 7.5 with a status or another extra, split over its blows;
  a gun has 7 to 8. A slow heavy blow only looks big. A swing also hits everybody it covers, so
  if a blade is too good, make its swing smaller and not weaker.
- **What waits in `old/` keeps the numbers it had**, bigger ones; waves 1 to 9 were tuned with
  such guns.
- **On the card of a weapon an explosion is a share of its damage**, whatever feeds that.
- **Tune the pace (`every`), not the damage.** Damage is whole points, so a step on a weapon
  of 3 is a third. For a slow weapon it matters how many it hits, not how hard.
- **What feeds the damage**: `share` is how much of the holder's own damage bonus counts, in
  the weapon's blast, puddle or strike as well,
  `also` adds other stats. Seven families use `also` today: Shield Bash and Port Gun (ARMOR), Kinetic
  Rifle and Claw Scythe (MOVEMENT_SPEED), Siege Gun (MAX_HP), and with nothing else Slug Gun
  (MELEE_DAMAGE) and Pulse Emitter (HP_REGEN). What a machine
  fires has `share` 0 and `also` ENGINEERING, so nothing else feeds it. The old Zap Drone is the
  exception: Elemental Damage feeds it.

## Classes

Holding several weapons of a class gives a bonus at one to six of them, each step added to
the ones before. Bonuses are authored in `content/weapons/classes/`.

| tag | bonus |
|---|---|
| `gun` | RANGED_DAMAGE, RANGE; on old weapons only |
| `rapid` | ATTACK_SPEED; on old weapons only |
| `blade` | MELEE_DAMAGE, CRIT_CHANCE; on old weapons only |
| `bouncy` | damage after a bounce, a very little LIFESTEAL |
| `piercing` | damage to enemies behind the first, RANGE |
| `precision` | CRIT_CHANCE, RANGE |
| `heavy` | MELEE_DAMAGE, armor ignored |
| `bloody` | BLEED_CHANCE, BLEED_RATE |
| `fist` | ARMOR, DODGE |
| `fire` | BURN_SPREAD_RADIUS, BURN_DAMAGE |
| `cold` | SLOW_CHANCE, SLOW_POWER |
| `chemical` | POISON_CHANCE, POISON_RATE |
| `explosive` | AREA_SIZE |
| `guard` | ARMOR, MAX_HP |
| `swift` | MOVEMENT_SPEED, DODGE |
| `medical` | HP_REGEN, MAX_HP |
| `machine` | ENGINEERING, MACHINE_SPEED |
| `elemental` | ELEMENTAL_DAMAGE, STATUS_CHANCE; on every weapon whose damage is elemental |

A class bonus lands on the holder and reaches every weapon they carry, so prefer stats that
only that class uses.

## Melee motions

One length for every weapon that attacks the same way (`MOTION_TIMES`). A weapon is quick
or slow through `delay`, the pause after the blow. Attack speed takes its whole bonus off
the pause and half of it off the motion.

| motion | windup, strike, return (s) | when it hits |
|---|---|---|
| `sweep` | 0.19, 0.46, 0.35 | throughout the cut |
| `thrust` | 0.16, 0.36, 0.38 | on the way out, in a straight line |
| `overhead` | 0.43, 0.35, 0.30 | once, when it lands |
| `uppercut` | 0.20, 0.46, 0.34 | on one rising arc |
| `cross_cut` | 0.25, 0.85, 0.40 | twice, once in each cut |
| `grind` | 0.14, 0.86, 0.20 | several pulses while it pushes in |

The written damage is that of ONE hit, and the card adds how many an attack deals: 8x2. A grind therefore takes
a small `share`. One activation rolls one crit.

## The families

<!-- families: written by tools/build_weapons.gd -->

### For anybody (9)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Bolt Driver | 9 / 14 / 22 / 34 | 1.15 s | 12 | The plain pistol. Straight through the first bug. |
| Patrol Carbine | 8 / 12 / 19 / 30 | 1 s | 14 | The middle road: one round a second, a long way. |
| Battle Rifle | 11 / 17 / 26 / 41 | 1.4 s | 18 | Slower, heavier, further, and through the first bug. |
| Blunderbuss | 4 / 6 / 10 / 15 | 1.5 s | 20 | Five pellets that fade with distance. |
| Sawn Pipe | 3 / 5 / 7 / 11 | 1.5 s | 16 | Seven pellets at arm's length. |
| Laser Sight | 7 / 11 / 17 / 26 | 1 s | 18 | A thin red line that never misses. |
| Claw Hammer | 8 / 12 / 19 / 30 | 1.18 s | 14 | Light and quick. Every fourth swing drives the nail home. |
| Machete | 7 / 11 / 17 / 26 | 1.85 s | 16 | Two crossed cuts and no tricks. |
| Garden Fork | 10 / 16 / 24 / 37 | 1.45 s | 16 | One thrust, wide enough for three. |

### Plain guns (13)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Rivet Repeater | 4 / 6 / 10 / 15 | 0.5 s | 14 | Fast and light: armor stops it. |
| Grenade Rifle | 6 / 9 / 14 / 22 | 0.9 s | 20 | Every fifth hit is a grenade from under the barrel. |
| Twin Pistols | 5 / 8 / 12 / 19 | 1.2 s | 14 | Two rounds side by side, always. |
| Burst Carbine | 6 / 9 / 14 / 22 | 1.6 s | 16 | Three quick ones, then a breath. |
| Lug Revolver | 7 / 11 / 17 / 26 | 2.6 s | 16 | Six shots, a long reload, and the sixth hits three times as hard. |
| Belt Feeder | 3 / 5 / 7 / 11 | 0.91 s | 24 | Spins up to three times its pace. |
| Heavy Stubber | 5 / 8 / 12 / 19 | 0.27 s | 24 | Hits hard and fast until it overheats. |
| Suppressed SMG | 2 / 3 / 5 / 7 | 0.24 s | 26 | A quiet stream at whatever is weakest. |
| Double Barrel | 5 / 8 / 12 / 19 | 2.7 s | 18 | Both barrels, one after the other, then a long reload. |
| Wide Load | 5 / 8 / 12 / 19 | 1.5 s | 18 | A wall of five, evenly spaced. |
| Tommy Gun | 4 / 6 / 10 / 15 | 0.85 s | 16 | Every hit speeds it up, until you pause. |
| Nail Gun | 4 / 6 / 10 / 15 | 0.6 s | 16 | Short range, straight through the first bug. |
| Last Word | 6 / 9 / 14 / 22 | 1.5 s | 18 | A kill lets it speak again at once. |

### Precision (11)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Long Rifle | 22 / 34 / 53 / 82 | 2.2 s | 24 | The sniper: one slow, heavy shot from across the arena. |
| Overwatch Rifle | 16 / 25 / 38 / 60 | 1.6 s | 20 | Shoots the farthest bug. |
| Marksman Rifle | 9 / 14 / 22 / 34 | 1.1 s | 20 | Every hit on the same bug lands harder than the last. |
| Hand Cannon | 12 / 19 / 29 / 45 | 1.4 s | 18 | One big round through two bugs. A quarter of them crit. |
| Bayonet | 11 / 17 / 26 / 41 | 1.4 s | 20 | One long, deliberate thrust. A quarter of them crit. |
| Rail Spike | 55 / 85 / 132 / 205 | 1.6 s | 40 | Aims at the toughest thing in sight and goes through six more. |
| First Impression | 16 / 25 / 38 / 60 | 1.2 s | 18 | Hits anything still unhurt a third harder. |
| Mercy Pistol | 8 / 12 / 19 / 30 | 1 s | 14 | Finishes what others started: +200% below 40% health. |
| Carapace Cracker | 20 / 31 / 48 / 74 | 1.1 s | 20 | Ignores two thirds of a shell. |
| Trophy Rifle | 25 / 39 / 60 / 93 | 1.4 s | 20 | Big game only: +80% against anything with 40 health or more. |
| Jackpot Revolver | 13 / 20 / 31 / 48 | 1.1 s | 16 | One shot in eight pays five times over. |

### Ricochet (6)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Carom Pistol | 5 / 8 / 12 / 19 | 1.25 s | 16 | Every round finds one more. |
| Lucky Break | 5 / 8 / 12 / 19 | 1.1 s | 18 | Two dice in its side: a bounce may not be used up. |
| Roulette Cannon | 8 / 12 / 19 / 30 | 1.5 s | 20 | Fire, ice or lightning, whichever comes up. |
| Spike Knuckles | 9 / 14 / 22 / 34 | 1.15 s | 18 | Every blow that lands sends a spike off to somebody else. |
| Trick Pistol | 5 / 8 / 12 / 19 | 1.1 s | 16 | Weak on the first bug, three times as strong after a bounce. |
| Echo Rifle | 13 / 20 / 31 / 48 | 1.5 s | 20 | Heavy round, one bounce, no strength lost. |

### Piercing (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Crossbow | 9 / 14 / 22 / 34 | 1.15 s | 16 | One bolt through three bugs. |
| Harpoon Gun | 14 / 22 / 34 / 52 | 1.6 s | 20 | Goes through three and shoves back whatever it hits. |
| Anti Tank Rifle | 9 / 14 / 22 / 34 | 1.7 s | 22 | Each bug it goes through makes the next hit harder, up to double. |
| Coil Lance | 20 / 31 / 48 / 74 | 2.2 s | 28 | Charges in your hand, then goes through everything. |
| Rebar Spear | 8 / 12 / 19 / 30 | 1.45 s | 18 | A blow that lands sends a bar straight on through the rest. |

### Heavy blows (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Fire Axe | 18 / 28 / 43 / 67 | 2.1 s | 18 | The biggest plain blow there is, and then a long pause. |
| Pickaxe | 15 / 23 / 36 / 56 | 1.98 s | 20 | Made for rock: goes through most of a shell. |
| Baseball Bat | 12 / 19 / 29 / 45 | 1.6 s | 18 | Sends whoever it hits far away. |
| Steel Pipe | 8 / 12 / 19 / 30 | 2.1 s | 18 | Down, and straight back up again. |
| Slug Gun | 14 / 22 / 34 / 52 | 1.5 s | 18 | A shotgun with one fat slug that knocks bugs back. Grows with Melee Damage. |

### Fists (3)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Work Gloves | 9 / 14 / 22 / 34 | 1.1 s | 10 | Left, right, left, right. |
| Brass Knuckles | 8 / 12 / 19 / 30 | 1.2 s | 14 | Uppercuts. A fifth of them crit. |
| Combo Gloves | 7 / 11 / 17 / 26 | 1.13 s | 16 | Jab, jab, and then one twice as hard that throws them back. |

### Fire (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Flare Gun | 8 / 12 / 19 / 30 | 1.3 s | 18 | Always picks a bug that is not burning yet. |
| Dragon Breath | 6 / 9 / 14 / 22 | 1.4 s | 20 | A wide shotgun that sets fire to what it hits. |
| Molotov | 5 / 8 / 12 / 19 | 2.4 s | 22 | Breaks into a puddle of fire. |
| Nest Torch | 3 / 5 / 7 / 11 | 1 s | 24 | The flamethrower: one wide breath of fire a second. |
| Thermal Lance | 9 / 14 / 22 / 34 | 1.5 s | 20 | A long hot poke through the front rank. |

### Cold (4)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Frost Sprayer | 2 / 3 / 5 / 7 | 1 s | 22 | One cold breath a second. More than half of what it touches slows down. |
| Cryo Grenade | 3 / 5 / 7 / 11 | 2.8 s | 20 | Leaves a patch of winter: whoever stands in it is slow. |
| Icicle Rifle | 9 / 14 / 22 / 34 | 1.15 s | 18 | Shatters on what is already slow: half as much again. |
| Ice Pick | 9 / 14 / 22 / 34 | 1.2 s | 16 | Stabs, and half as hard again at what is already slow. |

### Poison (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Toxic Dart | 6 / 9 / 14 / 22 | 1.1 s | 18 | One dart, and a third of them leave a dose for good. Goes through the first bug. |
| Pest Sprayer | 2 / 3 / 5 / 7 | 1 s | 24 | Read the label: harmful to insects. One puff a second. |
| Gas Grenade | 3 / 5 / 7 / 11 | 2.6 s | 24 | Leaves a cloud nobody should breathe. |
| Poison Dagger | 8 / 12 / 19 / 30 | 1.15 s | 18 | A stab that may leave two doses at once. |
| Catalyst Rifle | 10 / 16 / 24 / 37 | 1.5 s | 20 | Brings no poison and hits harder for every dose that is there. |

### Bleed (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Serrated Drill | 3 / 5 / 7 / 11 | 1.5 s | 14 | Bores in: four bites, and any of them may leave a wound. |
| Kukri | 6 / 9 / 14 / 22 | 1.8 s | 18 | Two crossed cuts, and two chances of a wound. |
| Glaive | 11 / 17 / 26 / 41 | 1.6 s | 20 | A long blade on a longer pole. Half of those it catches bleed. |
| Bone Saw | 10 / 16 / 24 / 37 | 1.4 s | 18 | Leaves no wound itself and cuts the wounded 40% deeper. |
| Throwing Knives | 6 / 9 / 14 / 22 | 1 s | 14 | Pocketfuls of them, through two bugs each. |

### Explosions (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Slag Mortar | 12 / 19 / 29 / 45 | 1.8 s | 22 | A lobbed charge that bursts on the first thing it meets. |
| Sticky Charge | 8 / 12 / 19 / 30 | 2 s | 22 | Sticks, blinks, and takes the crowd with it. |
| Cluster Bomb | 9 / 14 / 22 / 34 | 3 s | 24 | One bomb, then five small ones. |
| Rocket Pod | 4 / 6 / 10 / 15 | 2.6 s | 24 | Four little rockets that steer themselves. |
| Sledgehammer | 14 / 22 / 34 / 52 | 2.18 s | 20 | Comes down once, and the floor comes up all round it. |

### Lightning (4)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Tesla Rifle | 4 / 6 / 10 / 15 | 1.1 s | 20 | One bug, then the next three. |
| Capacitor Pistol | 7 / 11 / 17 / 26 | 1.1 s | 18 | Every fifth shot lets the whole charge go. |
| Stun Grenade | 7 / 11 / 17 / 26 | 2 s | 22 | Stuns four in ten of those it catches. |
| Cattle Prod | 10 / 16 / 24 / 37 | 1.5 s | 18 | One hard jolt. Four in ten do not move for a moment. |

### Tank (4)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Shield Bash | 9 / 14 / 22 / 34 | 1.4 s | 16 | Your armor is the weapon. |
| Siege Gun | 6 / 9 / 14 / 22 | 1.5 s | 18 | Fires a piece of you: 40% of max health on top of its damage. |
| Port Gun | 7 / 11 / 17 / 26 | 1.4 s | 16 | A gun behind a small shield. Armor makes it hit harder. |
| Grudge Hammer | 13 / 20 / 31 / 48 | 1.88 s | 18 | Every hit you take makes it hit harder for a while. |

### Runner (4)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Kinetic Rifle | 5 / 8 / 12 / 19 | 1.2 s | 18 | The faster your legs, the harder it hits. |
| Rear Guard | 8 / 12 / 19 / 30 | 1.1 s | 14 | One forwards, one backwards. |
| Mine Layer | 10 / 16 / 24 / 37 | 2.2 s | 20 | Rolls out mines that wait for a foot. |
| Claw Scythe | 9 / 14 / 22 / 34 | 1.8 s | 20 | Stolen from a Reaperclaw. One wide cut in passing, harder the faster you are. |

### Regeneration (4)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Suture Gun | 8 / 12 / 19 / 30 | 1.1 s | 16 | A needle through the first bug. One kill in fifty heals a point. |
| Feedback Rifle | 10 / 16 / 24 / 37 | 1.4 s | 18 | Every heal makes it hit harder for a while. |
| Pulse Emitter | 5 / 8 / 12 / 19 | 2 s | 20 | A wave of sound all round you, as strong as you mend. |
| Defibrillator | 11 / 17 / 26 / 41 | 1.5 s | 18 | Two paddles and one long push. One hit in a hundred heals a point. |

### Machines (4)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Pocket Turret | 5 / 8 / 12 / 19 | 1 s | 20 | Two rivet turrets that stand where you put them. |
| Mortar Nest | 10 / 16 / 24 / 37 | 1.8 s | 24 | Shells the crowd from wherever you left it. |
| Wasp Drone | 4 / 6 / 10 / 15 | 1.1 s | 20 | Two that keep you company and shoot what you missed. |
| Monkey Wrench | 11 / 17 / 26 / 41 | 1.5 s | 16 | A wide swing, and every machine you have works faster for a moment. |

### Bridges (5)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Needle Pistol | 4 / 6 / 10 / 15 | 1.25 s | 18 | A needle that finds one more. A quarter of them leave a dose. |
| Magnum | 10 / 16 / 24 / 37 | 1.4 s | 20 | What it kills blows up. A fifth of its shots crit. |
| Combat Shotgun | 3 / 5 / 7 / 11 | 1.4 s | 22 | Opens them up and heals you off the bleeding. |
| Flame Turret | 3 / 5 / 7 / 11 | 1.2 s | 22 | Two that guard one spot very warmly. |
| Tesla Post | 4 / 6 / 10 / 15 | 1.2 s | 22 | Two poles. Do not lean on them. |

### Explosive (7)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Bug Bazooka | 18 / 28 / 43 / 67 | 1.9 s | 30 | The big one. Looks for the thickest crowd. |
| Grenade Tosser | 10 / 16 / 24 / 37 | 2 s | 24 | Goes off at the end of its throw, hit or no hit. |
| Auto Grenadier | 3 / 5 / 7 / 11 | 0.7 s | 22 | Small grenades, one after another. |
| Frag Shotgun | 5 / 8 / 12 / 19 | 1.8 s | 28 | A shotgun whose every pellet is a grenade. |
| Flak Cannon | 7 / 11 / 17 / 26 | 1.6 s | 22 | Bursts into eight splinters. |
| Blast SMG | 3 / 5 / 7 / 11 | 0.58 s | 18 | A quarter of its rounds go off with a bang. |
| Dynamite Bundle | 25 / 39 / 60 / 93 | 1.8 s | 20 | Lit and dropped at your own feet. Walk away. |

### Arcs (1)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Arc Welder | 5 / 8 / 12 / 19 | 0.14 s | 26 | A steady flame of light that sets things on fire. |

### Heat (2)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Plasma Cutter | 3 / 5 / 7 / 11 | 0.17 s | 24 | Short, white-hot, and shells do not matter. |
| Angle Grinder | 2 / 3 / 5 / 7 | 1.45 s | 20 | Every shower of sparks may set the bug on fire. |

### Chemical (1)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Acid Squirter | 7 / 11 / 17 / 26 | 0.8 s | 18 | Eats armor: five less for every splash. |

### Blood (1)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Cargo Hook | 9 / 14 / 22 / 34 | 1.3 s | 18 | Goes in low and comes out high. It leaves a wound. |

### Melee (10)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Circular Saw | 3 / 5 / 7 / 11 | 1.5 s | 12 | Pushed into the front rank until it is through. |
| Chitin Rattler | 4 / 6 / 10 / 15 | 1.45 s | 18 | A jackhammer: every hit loosens the shell. |
| Meat Tenderizer | 9 / 14 / 22 / 34 | 1.28 s | 16 | Softens the shell with every blow. |
| Shovel | 11 / 17 / 26 / 41 | 1.5 s | 16 | Scoops up a whole shovelful and throws it back. |
| Katana | 8 / 12 / 19 / 30 | 2 s | 22 | Two long crossed cuts. A quarter of them crit. |
| Chainsaw | 3 / 5 / 7 / 11 | 1.4 s | 22 | Loud, and it does not let go. |
| Box Cutter | 6 / 9 / 14 / 22 | 1.6 s | 14 | Small, quick, and it finds the gap: two cuts, 35% crits. |
| Crowbar | 11 / 17 / 26 / 41 | 1.45 s | 16 | Opens crates and shells alike. |
| Hedge Trimmer | 4 / 6 / 10 / 15 | 1.2 s | 18 | Snips on the way out and on the way back. |
| Tire Iron | 10 / 16 / 24 / 37 | 1.35 s | 12 | Cheap, and angrier the worse you are doing. |

### Old machines (1)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Zap Drone | 3 / 5 / 7 / 11 | 0.8 s | 22 | Follows you about, crackling. |

### Oddities (7)

| family | damage, tiers I-IV | every | price I | what it is |
|---|---|---|---|---|
| Tip Jar Pistol | 11 / 17 / 26 / 41 | 1 s | 20 | One kill in ten tips you a piece of scrap. |
| Show Off | 11 / 17 / 26 / 41 | 1 s | 16 | +60% for as long as nothing has touched you. |
| Cornered Rat | 9 / 14 / 22 / 34 | 1.05 s | 14 | +100% below half health. |
| Personal Space | 8 / 12 / 19 / 30 | 1.1 s | 14 | +80% to anything within 220. |
| Elephant Gun | 76 / 118 / 183 / 283 | 2.6 s | 26 | For ants. It will throw you. |
| Seeker Missile | 14 / 22 / 34 / 52 | 1.4 s | 18 | It will get there. |
| Overclocker | 6 / 9 / 14 / 22 | 1.2 s | 18 | Each kill speeds it up by 12% for four seconds. |

<!-- end of families -->

## What a weapon cannot do yet

- Take more projectiles, or more knockback, from an item or a class: there is no such stat.
- Set down a machine and hit things itself. A turret or drone weapon only places machines.
