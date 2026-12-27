# Enemy list

Prose before `.tres`, as CLAUDE.md requires: the repeats in a written list are
the classes worth writing, and what CANNOT be written down is the engine's real
gap list.

**Setting**: the players are box robots, the enemies are bugs of one nest.
Bleed, poison and burn land on the bugs, which is why the statuses are what they
are.

---

## The numbers

A basic weapon is a Bolt Driver I: 5 damage, and a Rivet Repeater I does 3 four
times a second. The weakest species die to one hit of either; what grows over a
run is the CROWD and the kinds in it, never the HP of a species. Armour takes
`armor / (armor + 15)`, so 15 halves a blow - and because damage is floored to
at least 1, a fast weapon with small hits loses far more to it than a slow one.

| species | HP | armour | walks at | contact | in the waves |
|---|---|---|---|---|---|
| Scuttleback | 2 | - | 260 | 2 | 1-20 |
| Archback | 6 | - | 270 | 6 | 2-20 |
| Sicklewing | 5 | - | 420 | 6 | 3-20 |
| Vaultshell | 14 | - | 230 | 8 | 4-8, 10-13, 15-18, 20 |
| Burstback | 8 | - | 290 | 6 | 5-8, 10-13, 15-18, 20 |
| Lyrehorn | 9 | - | 270 | 5 | 5-8, 10-13, 15-18, 20 |
| Grub | 12 | - | 40 | 3 | 6-7, 18 |
| Shinglehide | 10 | 15 | 240 | 8 | 7-8, 10-13, 15-18, 20 |
| Shieldbrow | 32 | - | 300, dash 900 | 14 | 8, 10-13, 15-18, 20 |
| Spinecaster | 12 | - | 260 | 5 | 10-13, 15-18, 20 |
| Broodweaver | 36 | - | 90 | 8 | 11-13, 15-18, 20 |
| Reaperclaw | 55 | - | 300 | 10 | 12-13, 15-18 |
| Ironbloom | 26 | 20 | 200 | 10 | 13, 15-18, 20 |
| Silkfang | 3 | - | 330 | 4 | 14-20, also from Silkpods |
| Silkpod | 6 | 5 | 0 | 3 | laid by a Broodweaver |
| Stiltfang | 110 | - | 290 | 14 | 18, boss on 10 and 20, and from Grubs |

Scuttleback, Archback, Sicklewing and Silkfang share a 0.28 s contact cooldown per player. Other species bypass it.

Players walk at 440, so only the Sicklewing - which ignores them - and the
Shieldbrow's dash come close. Waves 9, 14 and 19 are HORDES: many weak bodies,
which is the money wave of each stretch.

## The species

| species | file | collider / visual | look |
|---|---|---|---|
| Scuttleback | `scuttleback.tres` | 24 / 32 | a six-legged roach with long antennae |
| Sicklewing | `sicklewing.tres` | 24 / 32 | round wings, flies low over its shadow |
| Shinglehide | `shinglehide.tres` | 42 / 57 | overlapping plates, legs in a travelling wave |
| Lyrehorn | `lyrehorn.tres` | 28 / 32 | lyre-shaped horns over a round-eyed head, a tufted abdomen |
| Vaultshell | `vaultshell.tres` | 32 / 38 | six legs, one domed shell, an upturned horn |
| Archback | `archback.tres` | 36 / 48 | arches as it crawls, 1.5x the Scuttleback |
| Shieldbrow | `shieldbrow.tres` | 63.2 / 74.8 | a low horned head under a mantle of spiked plates |
| Grub | `grub.tres` | 28 / 32 | a pale, soft, segmented larva |
| Broodweaver | `broodweaver.tres` | 44 / 52 | a spider mother crushed under six silk-wrapped egg cocoons |
| Silkpod | `silkpod.tres` | 20 / 22 | one silk-wrapped egg cocoon, the Broodweaver's |
| Silkfang | `silkfang.tres` | 21 / 24 | a small eight-legged spider wrapped in silk, amber eyes and fangs |
| Stiltfang | `stiltfang.tres` | 72 / 96 | a spider on long stilted, plated legs with one amber-eyed head hanging under them |
| Burstback | `burstback.tres` | 30 / 40 | one veined sac of bubbling liquid above eight short legs |
| Spinecaster | `spinecaster.tres` | 40 / 60 | a low, one-eyed body on four curved legs and a long neck ending in a bell with three spines |
| Ironbloom | `ironbloom.tres` | 52 / 72 | six hooked legs, overlapping pointed plates and a stone crown around two eyes |
| Reaperclaw | `reaperclaw.tres` | 64 / 80 | a mantis with paired serrated scythes and a legless abdomen that curls upward at the tip |

`output/enemies/lineup.png` shows every species beside the robot.

## The roster as decided

The user's decisions, species by species, so they outlive the session they
were made in. **Done** means the behaviour is in the game. Numbers
are in the table above; any HP or armour below is from before they were set.

| species | role | state |
|---|---|---|
| Scuttleback | ordinary - chases, no mechanic | done: dies to a basic weapon in **1** hit |
| Archback | ordinary - chases, no mechanic | done: dies to a basic weapon in **2** hits |
| Vaultshell | ordinary - chases, no mechanic | done: dies to a basic weapon in **3** hits |
| Shinglehide | the ARMOURED one | done: **50%** armour - ARMOR 15, since armour takes `armor / (armor + 15)` - and slightly more HP; drawn 1.5x larger (done) |
| Sicklewing | wanders - ignores the player | done: `WanderBehavior`, below |
| Lyrehorn | shoots and keeps its distance | done |
| Shieldbrow | charges | done |
| Spinecaster | the second SHOOTER: keeps its distance like the Lyrehorn and picks one of two attacks at random each time | done: a VOLLEY - three spines at once, each at a random angle in a +/-25 degree cone centred on the player - or a BURST - three spines one after another, each aimed at the player as they are then. It STANDS STILL while an attack clip plays, because the clips' legs do not walk. The warning is the clips' own red glow up the neck into the spines and nothing drawn on top - a gathering of streaks in front of the bell was previewed and dropped. The clips are `spinecaster_volley` and `spinecaster_burst`, played once and scaled with attack speed, releases on the frames `ENEMY_ART_GUIDE.md` lists. 8 ranged damage a spine, 3 s between attacks, spines at 600; it holds 280-530 off like the Lyrehorn |
| Ironbloom | chases and deals contact damage | done: the second ARMOURED one, slow and heavy |
| Reaperclaw | lays slash marks under the player and heads them off | done: makes for a spot 140 beside the player that runs 0.8 s ahead of them (`InterceptBehavior`) - stands beside a standing player, cuts across a running one; strikes from up to 550, every 2.5 s, up to 70 units off target, turned away from itself; crossed scythe crescents, then a long wave of over two crests, each wide at the heel and ending in a point, each a flat red mark whose fill grows from the centreline over 0.7 s, then 10 damage; the body crouches and stretches as it lays one; rarest in the waves |
| Grub | a larva that HATCHES into another enemy if it is not killed in time | done: never walks at the player - rests, strolls about at random and flees when a player comes within 260 (`SkittishBehavior`); crawls at 40 wearing one of three idles, picked at birth and kept for life, each played on a clock (20 fps) rather than by distance; at 14 s alive it stands, swells and tears open, and a Stiltfang is born on the release frame. Killed in time it drops its scrap; hatched it drops nothing. |
| Broodweaver | releases six young when it dies; slow and easy to kill | done: edges towards the player in straight legs that veer up to 1.1 rad off the line, pauses after half of them and strays on one in five (`MeanderBehavior`); walks at 90; on death it throws six Silkpods out of itself along arcs (`SpawnToss`: 0.55 s, 90 high, one 14-high hop), landing round where it died, beside its scrap |
| Silkpod | an EGG: hatches if it is not broken in time, never moves | done: thrown six at a time by a dying Broodweaver, and exists only once it has landed; stands where it lands, hurts on contact, drops scrap when broken; each hatches on its own moment between 2 and 4 s (`hatch_time_max`), playing its hatch clip, into a Silkfang |
| Silkfang | the Broodweaver's young: comes at the player in darts, never in a straight line | done: `MeanderBehavior` with legs of 90-160 at full speed, each up to 0.6 rad off the line to the player, a 0.1-0.3 s stop after every one and no strays; hatches from a Silkpod, and comes in packs from wave 14 |
| Stiltfang | what a Grub hatches into, the strongest ordinary enemy: gets in the player's way and walks onto them | done: `InterceptBehavior` with `side_distance` 0 - its spot is the player, 0.6 s of their movement ahead (at most 260), so it walks onto a standing player and cuts into a running one's path; lays the Reaperclaw's wave under the player four times 0.35 s apart, centred on them and each at a random turn, a series every 1.5 s (`stilt_marks.tres`), its body crouching and stretching with each strike as the Reaperclaw's does |
| Burstback | chases and bursts on death, after a 0.6 s fuse | done: its sac reddens and a flame climbs from its vent (the pressure clip, stretched over the fuse), then it detonates into falling sparks (the embers clip); 120 radius, 12 base elemental damage; hurts only players for now |

"Ordinary" is a choice, not a gap: three plain chasers whose only difference
is how many hits they take are what make the four with a mechanic read as
special. Their hit counts are against "a basic weapon", the Bolt Driver I.

- **Sicklewing wanders** (`WanderBehavior`), at 450 - faster than the rest.
  It does not follow the player at
  all: it flies in a straight line across the arena, and when it comes within
  a margin of the edge it is flying at - a fresh random depth for every leg,
  between 0 and 10% of the arena's size - it picks a new point somewhere in
  the arena and flies through it until the next edge. A horde that follows is
  something to walk away from; this is something to walk AROUND, crossing the
  path the player thought was clear.

Roles in detail:

- **Lyrehorn shoots** (`content/weapons/horn_orb.tres`). An orb grows between
  its horns for a second, then flies straight at where the player is when it
  lets go, and vanishes once it leaves the screen. 8 ranged damage every 3
  seconds, through the player's own damage system.
  It **keeps its distance** (`KeepDistanceBehavior`): walks in from afar, stops
  at 450 and stands or circles there - which way round is chosen as it
  arrives, and again every time it has to walk in anew - and flees straight
  away from the player when they come within 280. It shoots in all of these.

- **Shieldbrow charges** (`ChargeBehavior`). It walks in, and 350 units from
  the player stops dead for 0.8 s - the stop is the warning - then
  dashes 750 units straight at where the player was when the stop ended,
  without turning, then walks at the player for 3 s before it may stop
  again. Its speed stat is the
  dash, 900; it walks at a third of that, the 300 everybody walks at. It is the
  largest species, 133 units tall.

## Before this

The game had eleven designed enemies - spitter, brute, swarmling, lurker,
warden, charger, splitter, hive, popper and the Queen boss on top of the chaser
- authored as concept tests on placeholder circles. All of their content was
deleted together with the mechanics only they used: orbiting, the charge and
its wind-up, and the tint that showed the wind-up. Git history has every file.
The charge has since been written anew for the Shieldbrow, without a tint.

## What the engine can already say about a new enemy

The expensive mistake here is building machinery that already exists, so this
is what a new role costs:

| an enemy that... | costs |
|---|---|
| is tougher | an `ARMOR` or `MAX_HP` line in its `.tres` |
| explodes when it dies | an `EffectBlast` on death plus a `BlastData` |
| splits, or releases more on a clock | an `EffectSpawn` on death or on a timer |
| arrives beside you, or from the arena wall | `SpawnNearPlayer` / `SpawnEdge` on its wave entry |
| shoots | an `Armament` in `EnemyData.armaments`: the player's own `WeaponData` plus where it sits on the body |
| shoots from two places (mouth and tail) | two armaments, each with its own point |
| grows its shot before firing it | `ProjectileData.charge_time` |
| walks in, holds at range, circles, flees when you close in | `KeepDistanceBehavior` (`circle_speed_share = 0` stands instead of circling) |
| walks in, stops, then dashes straight | `ChargeBehavior` (`trigger_distance`, `windup_time`, `charge_length`, `approach_speed_share`) |
| is a boss | `WaveTable.boss_entries` and `boss_every` |
| fires ten shots in a stream | `FiringBurst(shots_per_burst = 10)` |
| fires an even ring of N | `SpreadFan(count = N)` with `SPREAD_ANGLE` at `180 - 180/N` |

Armor is a SHARE (`armor / (armor + 15)`): it takes the same part off every hit,
so eight small hits are worth one heavy one. It makes an enemy take longer to
kill, never makes one kind of weapon worse against it.

## How to arm a creature

A creature's weapons are listed in `EnemyData.armaments`. Each entry is an
`Armament`: a `weapon` (an ordinary `WeaponData`, exactly what a player
carries) and a `position` - the point on the body the weapon sits at and its
shots leave from. A creature drawn in layers (the Lyrehorn) sets
`follows_head` instead, and its weapon rides the point between the horns that
the head's `layers.json` gives for every frame - see step 2.

1. **Author the weapon** in `content/weapons/` with a projectile in
   `content/projectiles/`, plus a `WEAPON_` and a `PROJ_` key in
   `content/locale/en.po`. An enemy weapon has `base_price = 0` and is NOT added
   to the shop pool. Damage, range and rate are its `base_stats` and firing
   pattern, like any weapon; `charge_time` on the projectile makes the shot grow
   before it flies, and `expires_off_screen` keeps it flying until it leaves the
   screen.
2. **Measure the point** on the creature's full drawing
   (`output/enemies/<species>/<species>.png`), in the direction the art faces:

   ```
   position = (point_px - frame_centre_px) * height / frame_height_px + offset
   ```

   `height` and `offset` come from the creature's appearance
   (`content/appearances/<species>.tres`), and pixels are measured on ONE frame
   of the sheet at the same scale as the frame height. A 256 x 256 frame drawn
   104 units tall with offset (0, -15.68), measured at (61, 57), gives
   `(61 - 128, 57 - 128) * 104 / 256 + (0, -15.68)` = `(-27.22, -44.52)`.
   Draw a marker on the drawing at that point to check it before typing it in.
   A LAYERED creature measures nothing: its generator writes the point for
   every frame, and `follows_head = true` uses it.
3. **Add the armament** to the enemy's `.tres`. Two weapons in two places are
   two entries; the order does not matter to the player but must not be
   reshuffled without reason, because each weapon finds its point by position
   in the list.
4. **Record the role** in this file and in `ARMED` in
   `tests/core_test.gd`, which `_test_every_authored_enemy_is_the_same_base`
   reads - an armed species missing from it fails the suite on purpose.
5. **Run the validator.** It refuses an armament with no weapon and warns
   about a point outside the creature's picture.

`weapons_visible` stays false for a bug: the weapon node is hidden and only its
shots are drawn. A creature that visibly holds its weapon - a turret, a boss
with a cannon - sets it true, and the weapon is drawn standing on the same
point.

## What it cannot say yet

- **Drifting, orbiting, or a behaviour that changes its mind on a timer.**
  Chasing, keeping a distance and charging exist. Whatever a behaviour
  remembers goes in `MovementState`, per enemy, never on its shared `.tres`.
- **A drawn telegraph.** The charge's warning is the stop itself, and the
  Lyrehorn's is the growing orb; nothing else shows an attack coming. Whatever
  does must contrast with the creature's BODY, not the background: a red warning
  on a red placeholder once read as working in every number and showed nothing.
- **A lingering area**, such as a puddle that keeps hurting.
- **A burst that keeps pace with ATTACK_SPEED.** Left open on purpose, to be
  settled only if enemies are ever given attack speed. `FiringBurst` adds a
  fixed `shot_interval` between the shots of a burst, while the interval
  BETWEEN bursts divides by ATTACK_SPEED. An attack clip played faster with
  attack speed - the Spinecaster's burst releases on frames 16, 21 and 26 at
  20 fps - then lets go every 0.125 s at x2 while the weapon still fires every
  0.25 s, and the spines leave out of step with the picture. Two ways out, not
  chosen: take the shots from the clip's release frames, or scale
  `shot_interval` by ATTACK_SPEED too, which also changes every player burst
  weapon.

## Open questions

**How many enemy kinds should one wave mix?** `WaveTable` can express anything;
nobody has decided whether wave 10 is one kind or four. Only play answers it.
