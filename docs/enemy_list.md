# Enemy list

Sixteen species, one nest of bugs. The numbers are those in `content/enemies/`;
`tests/core_test.gd` holds the same ones, so change all three together.

## Rules

- **HP is fixed per species, never scaled by wave.** What grows over a run is the crowd
  and the kinds in it.
- **The crowd dies in a hit or two, the elites must not.** A Shieldbrow takes 10 to 20 shots
  of a build of its wave, a Stiltfang chases for seconds.
- **A hit takes 1, 2 or 3 of the 20 HP a player starts with**: 5, 10 or 15% of a bar. It does
  not grow with the wave; the kinds that come do that.
- **A player with no speed bonus outruns every chaser.** Players walk at 440. Only the
  Sicklewing, which ignores them, and the Shieldbrow's dash come close.
- **Nothing caps how many of a species live at once.** Ignored ones pile up until they kill
  the player.
- **Nothing hurts without a warning that can be answered**: a stop, a growing orb, a red
  mark, a fuse.

## The numbers

Armour takes `armor / (armor + 15)` off every hit, so 15 halves it. An enemy still loses at
least 1.

| species | HP | armour | walks at | contact | collider | waves |
|---|---|---|---|---|---|---|
| Scuttleback | 2 | - | 260 | 1 | 24 | 1-20 |
| Archback | 14 | - | 270 | 1 | 36 | 2-20 |
| Sicklewing | 5 | - | 420 | 1 | 24 | 3-20 |
| Lyrehorn | 24 | - | 270 | 1 | 28 | 3-8, 10-13, 15-18, 20 |
| Vaultshell | 32 | - | 230 | 2 | 32 | 4-20 |
| Burstback | 8 | - | 290 | 1 | 60 | 5-8, 10-13, 15-18, 20 |
| Grub | 50 | - | 40 | 1 | 28 | 6-8, 11-13, 15-18, 20 |
| Shinglehide | 90 | 15 | 240 | 2 | 42 | 6-8, 10-13, 15-18, 20 |
| Shieldbrow | 280 | - | 300, dash 900 | 3 | 63.2 | 7-8, 10-13, 15-18, 20 |
| Spinecaster | 90 | - | 260 | 1 | 40 | 10-13, 15-18, 20 |
| Broodweaver | 110 | - | 90 | 2 | 44 | 11-13, 15-18, 20 |
| Reaperclaw | 320 | - | 300 | 2 | 64 | 12-13, 15-18, 20 |
| Ironbloom | 160 | 20 | 200 | 2 | 52 | 13, 15-18, 20 |
| Stiltfang | 900 | - | 290 | 3 | 72 | 18, boss on 10 and 20, and from Grubs |
| Silkpod | 6 | 5 | 0 | 1 | 20 | thrown by a dying Broodweaver |
| Silkfang | 3 | - | 330 | 1 | 21 | only from Silkpods |

Scuttleback, Archback, Sicklewing and Silkfang share one 0.28 s contact cooldown on each
player, so crossing a pack does not take a whole health bar at once.

`output/enemies/lineup.png` shows every species beside the robot.

## What each one does

| species | role |
|---|---|
| Scuttleback, Archback, Vaultshell | plain chasers: one hit, two hits, four hits of a starting pistol |
| Shinglehide, Ironbloom | armoured chasers; the Ironbloom is slower and heavier |
| Sicklewing | ignores the player and crosses the arena in straight legs (`WanderBehavior`) |
| Lyrehorn | keeps 280 to 530 away, circles, and shoots an orb that grows between its horns for 1 s: 2 damage every 3 s (`KeepDistanceBehavior`) |
| Spinecaster | the same distance; picks a volley of three spines at once or a burst of three aimed ones, 1 damage each, every 3 s; stands still while it attacks |
| Shieldbrow | walks in, stops 350 away for 0.8 s, dashes 750 straight ahead, then walks for 3 s before it may stop again (`ChargeBehavior`) |
| Reaperclaw | heads the player off (`InterceptBehavior`) and lays a slash mark under them every 2.5 s: 0.7 s of warning, then 2 damage |
| Stiltfang | walks onto the player and lays the same mark four times, 2 damage each, 0.35 s apart, every 1.5 s |
| Burstback | chases; when it dies it bursts after a 0.6 s fuse, radius 240, players only: 3 damage at the very centre, 2 out to two thirds, 1 at the rim |
| Grub | strolls, flees within 260 and hatches into a Stiltfang after 14 s; a hatched one drops nothing (`SkittishBehavior`) |
| Broodweaver | edges closer in veering legs (`MeanderBehavior`); when it dies it throws ten Silkpods |
| Silkpod | an egg that hatches into a Silkfang after 2 to 4 s |
| Silkfang | comes at the player in short darts |

## What a new enemy costs

| an enemy that... | needs |
|---|---|
| is tougher | an `ARMOR` or `MAX_HP` line |
| explodes when it dies | an `EffectBlast` on death with a `BlastData`; give it a `fuse_time` |
| splits, or lets out more on a clock | an `EffectSpawn` on death or on a timer |
| hatches into another | `hatches_into`, `hatch_time` and a hatch clip |
| shoots | an `Armament` with an ordinary `WeaponData` |
| picks between attacks | two armaments and `armaments_take_turns` |
| grows its shot first | `ProjectileData.charge_time` |
| marks the floor before it hits | a `GROUND_STRIKE` weapon whose `BlastData` has strokes and a fuse |
| fires a stream, or a ring | `FiringBurst`, or `SpreadFan` with `SPREAD_ANGLE` at `180 - 180/N` |
| comes from elsewhere | another `SpawnPattern` on its wave entry |
| is a boss | `WaveTable.boss_entries` |

What a behaviour remembers goes in `MovementState`, one per enemy, never on the shared
`.tres`.

## How to arm a creature

1. Author the weapon in `content/weapons/` and its shot in `content/projectiles/`, with a
   `WEAPON_` and a `PROJ_` key in `content/locale/en.po`. `base_price` is 0 and it stays out
   of the shop pool.
2. Measure where the shot leaves on ONE frame of the drawing, facing the way the art does:

   ```
   position = (point_px - frame_centre_px) * height / frame_height_px + offset
   ```

   `height` and `offset` come from the creature's file in `content/appearances/`. A creature
   drawn in layers sets `follows_head` instead.
3. Add the `Armament` to the enemy's `.tres`. Weapons are matched to points by their order.
4. Add the species to the tables in this file and in `tests/core_test.gd`.
5. Run the validator. It warns about a point outside the picture.

`weapons_visible` stays false for a bug: only its shots are drawn.

## What it cannot do yet

- Orbit the player, or change its mind on a timer.
- Keep a burst in step with ATTACK_SPEED: `FiringBurst.shot_interval` is fixed. It matters
  only if enemies ever get attack speed.
