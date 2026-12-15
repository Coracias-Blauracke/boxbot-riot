# Enemy list

Prose before `.tres`, as CLAUDE.md requires: the repeats in a written list are
the classes worth writing, and what CANNOT be written down is the engine's real
gap list.

**Setting**: the players are box robots, the enemies are bugs of one nest.
Bleed, poison and burn land on the bugs, which is why the statuses are what they
are.

---

## Today: one base, nine species

Every enemy is the SAME enemy underneath - 30 HP, speed 300, 8 contact damage,
`ChaseBehavior`, one small scrap on death - and differs only in its art and its
size, apart from the roles listed below. That is deliberate and asserted (`_test_every_authored_enemy_is_the_same_base`):
the art comes first, and a ROLE (the armoured one, the one that shoots, the
one that charges) is decided per species afterwards, by changing that one file
on purpose. Until then no silhouette promises a mechanic.

All nine are in `default_waves.tres` from wave one, in groups of three.
Burstback has a lower weight than the established species to keep its death
blasts from dominating the earliest waves.

| species | file | collider / visual | look |
|---|---|---|---|
| Scuttleback | `scuttleback.tres` | 24 / 32 | a six-legged roach with long antennae |
| Sicklewing | `sicklewing.tres` | 24 / 32 | round wings, flies low over its shadow |
| Shinglehide | `shinglehide.tres` | 42 / 57 | overlapping plates, legs in a travelling wave |
| Lyrehorn | `lyrehorn.tres` | 28 / 32 | lyre-shaped horns over a round-eyed head, a tufted abdomen |
| Vaultshell | `vaultshell.tres` | 32 / 38 | six legs, one domed shell, an upturned horn |
| Archback | `archback.tres` | 36 / 48 | arches as it crawls, 1.5x the Scuttleback |
| Shieldbrow | `shieldbrow.tres` | 63.2 / 74.8 | a low horned head under a mantle of spiked plates |
| Burstback | `burstback.tres` | 30 / 40 | one veined sac of bubbling liquid above eight short legs |
| Reaperclaw | `reaperclaw.tres` | 64 / 80 | a mantis with paired serrated scythes and a legless abdomen that curls upward at the tip |

`output/enemies/lineup.png` shows all nine species beside the robot.

## The roster as decided

The user's decisions, species by species, so they outlive the session they
were made in. **Done** means the behaviour is in the game; **decided** means it
is settled and waiting on numbers, which the user sets once every behaviour
exists.

| species | role | state |
|---|---|---|
| Scuttleback | ordinary - chases, no mechanic | decided: dies to a basic weapon in **1** hit |
| Archback | ordinary - chases, no mechanic | decided: dies to a basic weapon in **2** hits |
| Vaultshell | ordinary - chases, no mechanic | decided: dies to a basic weapon in **3** hits |
| Shinglehide | the ARMOURED one | decided: **50%** armour - ARMOR 15, since armour takes `armor / (armor + 15)` - and slightly more HP; drawn 1.5x larger (done) |
| Sicklewing | wanders - ignores the player | done: `WanderBehavior`, below |
| Lyrehorn | shoots and keeps its distance | done |
| Shieldbrow | charges | done |
| Reaperclaw | lays slash marks under the player and heads them off | done: makes for a spot 140 beside the player that runs 0.8 s ahead of them (`InterceptBehavior`) - stands beside a standing player, cuts across a running one; strikes from up to 550, every 2.5 s, up to 70 units off target, turned away from itself; crossed scythe crescents, then a long wave of over two crests, each wide at the heel and ending in a point, each a flat red mark whose fill grows from the centreline over 0.7 s, then 10 damage; the body crouches and stretches as it lays one; rarest in the waves |
| Burstback | chases and bursts on death, after a 0.6 s fuse | done: swells and flashes white, then throws its ten body pieces; 120 radius, 12 base elemental damage; hurts only players for now |

"Ordinary" is a choice, not a gap: three plain chasers whose only difference
is how many hits they take are what make the four with a mechanic read as
special. Their hit counts are against "a basic weapon", so they are set with
the damage scale (see CLAUDE.md, DAMAGE LANDS IN WHOLE POINTS) rather than
before it.

- **Sicklewing wanders** (`WanderBehavior`). It does not follow the player at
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
  without turning, and goes straight back to the chase. Its speed stat is the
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
shots leave from. The Lyrehorn is the worked example
(`content/enemies/lyrehorn.tres`, one armament: the horn orb between its horns).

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
   of the sheet at the same scale as the frame height. For the Lyrehorn the gap
   between the horns is at (61, 57) on a 256 x 256 frame drawn 104 units tall
   with offset (0, -15.68): `(61 - 128, 57 - 128) * 104 / 256 + (0, -15.68)` =
   `(-27.22, -44.52)`. Draw a marker on the drawing at that point to check it
   before typing it in.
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
- **Choosing between weapons.** `EnemyData.weapons` fire together, each on its
  own clock. A boss taking its attacks in turn needs a resource that gates the
  rack.
- **A lingering area**, such as a puddle that keeps hurting.

## Open questions

**How many enemy kinds should one wave mix?** `WaveTable` can express anything;
nobody has decided whether wave 10 is one kind or four. Only play answers it.
