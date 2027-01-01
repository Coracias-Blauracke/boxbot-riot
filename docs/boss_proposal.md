# Boss proposal

Four bosses for wave 20 and three elites for waves 10, 15 and 18. **Their looks and motion are finished
and approved by the user, nothing of them is in the game yet.** The attacks are a proposal: the user finds
them not lively enough and judges them once they can be fought.

**(measured)** is from simulations of wave 20 with a target that has no attacks, **(repo)** is a number in
the repository, everything else is a first proposal. Distances are world units between centres.

## Pictures

Each has its generators and GIFs in `output/enemies/<name>/`. Run them from the project root.

| creature | what went wrong in it | command |
|---|---|---|
| Rifthead | its head split when a second one grew inside; both halves became jaws | `rifthead_walk.cjs`, `rifthead_charge.cjs`, `rifthead_snap.cjs` |
| Hollowmaul | hollow inside; one thick maul and one arm out of its back took everything | `hollowmaul_walk.cjs`, `hollowmaul_attack.cjs near\|far\|far_close\|ring` |
| Hangbrood | what grew on her back learned to walk, and she hangs from the front of it | `hangbrood_clips.cjs walk\|clutch\|spit` |
| Brimshell | it fell on its back, the back grew legs, the belly is a basin of hot tar | `brimshell_clips.cjs walk\|glob` |
| Rampback | its back is a chute, in its tail it rolls old skin into a ball | `rampback_walk.cjs`, `rampback_ball.cjs` |
| Gazewing | a blind moth whose wing spots became real eyes | `gazewing_walk.cjs`, `gazewing_eyes.cjs` |
| Siltmaw | the mouth grew until no head was left: eight hooks with an eye at each root | `siltmaw_walk.cjs`, `siltmaw_dig.cjs` |

- They write GIFs only. The sheets for `art/enemies/` and a clip for dying are still to be made.
- Every folder carries its own copy of the drawing kit, as approved. They become one when the sheets are made.
- The charge is warned of by red fangs on the floor (`rifthead/lanes.cjs`), a filled lane looked like a carpet.
- To mend on the way into the game: the spit of Hangbrood looks like a spoon in the air.

## 1. All seven

| name | one line | the question it asks | HP | speed | collider | wave |
|---|---|---|---|---|---|---|
| **Rifthead** | split-headed beetle that charges along a lane | Which way do you leave the lane? | 3800 | 210, dash 1000 | 84 | 20 |
| **Hollowmaul** | beats the floor with one arm near, with the other far | In or out? | 4200 | 160 | 90 | 20 |
| **Hangbrood** | brood mother that throws pods away from herself | What do you kill first? | 3200 | 60 | 105 | 20 |
| **Brimshell** | leaves burning tar wherever it follows you | Where do you lead it? | 4400 | 240 | 92 | 20 |
| Rampback | rolls a ball that rebounds off the walls | Where will it be in two seconds? | 700 | 240 | 52 | 10, 15 or 18 |
| Gazewing | its eyes leave the wings and follow you | Can you still run in circles? | 900 | 120 | 58 | 10, 15 or 18 |
| Siltmaw | digger that pulls the floor towards its hooks | Which way are you running when it bites? | 1000 | 230 | 60 | 10, 15 or 18 |

### Rules for all

- One attack takes 1 to 3 HP. Marks catch the **centre** of a player, so the edge of a mark is the edge of the danger.
- Players walk through bugs, so a horde never blocks an escape. It costs a contact hit or two.
- Bosses and elites neither shove nor are shoved, take a tenth of any push, and cannot be stood back into their mound.
- Downed players are never a target; the engine does that already.
- Only bosses get a health bar. No creature has a phase at half HP.

### Can everybody get out?

Seconds from the first sign of an attack to safety, **0.25 s to react included**, from the worst spot found near walls
and in corners. Computed with straight escapes, not played. 440 is a plain player, 304 has Immovable,
Roll Cage and two Knight's Visors, 260 has Absolute Zero as well.

| attack | warning | 440 | 304 | 260 |
|---|---|---|---|---|
| Rifthead, charge | 1.1 | 0.61 | 0.77 | 0.85 |
| Rifthead, jaw snap | 1.0 | 0.63 | 0.79 | 0.87 |
| Hollowmaul, near beat | 1.8 | 1.15 | 1.55 | 1.77 |
| Hollowmaul, far beat | 1.8 | 1.01 | 1.35 | 1.57 |
| Hangbrood, spit | 0.9 | 0.51 | 0.63 | 0.69 |
| Brimshell, glob | 0.9 | 0.47 | 0.55 | 0.61 |
| Siltmaw, bite, against the pull | 2.0 | 0.85 | 1.21 | 1.47 |

The ball, the eyes and the orbs fix their aim 0.5 s before they fly. In the open a sidestep then beats
all of them at all three speeds, even from right beside the creature.

### HP

Damage does not split evenly between boss and horde. What reached a boss-sized target on wave 20 **(measured,
one player, a target without attacks)**:

| rack | share of its damage, kiting | walking at the boss |
|---|---|---|
| guns II to IV | 2 to 15% | 27 to 36% |
| explosions, machines | 17 to 38% | 38 to 82% |
| blades, fists, fire | 52 to 86% | 59 to 88% |
| median of all | 22% | 46% |

- **With ending B (section 6): 3200 to 4400, as in the table above.** At 4000 the fastest rack measured needs 12 s, most finish
  between 35 s after it appears and 22 s after 0:00, and the weakest needs 83 s after 0:00.
- **With ending A: Rifthead 2200, Hollowmaul 2400, Hangbrood 2000, Brimshell 2500.** At 4000, six of the 14 racks
  measured would never kill one.
- **More players:** a boss has 75% more HP for each extra player. Today `_draw_boss` ignores their number. Not measured,
  because the simulation plays one.
- **Elites** come one for each player, 8 s apart, with fixed HP.

## 2. Bosses

### Rifthead

**Movement.** Walks at the nearest player at 210.

| attack | warning | shape | damage | every |
|---|---|---|---|---|
| **Charge** | stops within 450 of a player, jaws open; fangs along the lane lie on the floor for 1.1 s and does not turn | 216 wide, as wide as it hits; it travels 600, or to the wall if that is nearer | 3, by touch | 5 s after the last |
| **Jaw snap** | red arc in front, 1.0 s | 110 to 230 away, 100 degrees wide | 2 | 2.5 s |

- At the end of the lane, or at the wall if that is nearer, it brakes and walks on. It never sticks: the user took that out on
  2027-01-01, because 3 s of free blows made it too easy.

**Melee:** its flanks are always safe. **Machines:** bait the charge past the fort. **Four players:** one baits, the others follow its flank.

### Hollowmaul

**Movement.** Walks at the nearest player at 160 and stands still for every beat.

It has three attacks and takes them in turns, picked at random, 4.5 s from one to the next, so none overlaps another.

| attack | warning | shape | damage |
|---|---|---|---|
| **Beat** | full mark, 1.8 s | near: disc 0 to 280 round it; far: ring 280 to 640 | 2 |
| **Two beats** | two full marks of 1.8 s, the second 0.75 s after the first | near then far, or far then near | 2 each |
| **Orb ring** | one orb swells on its back for 1.2 s | 10 orbs outwards at 260 | 1 |

- Near and far come in a fixed, irregular order. Good players live on the line at 280 and take one step.
- Two beats lie on the floor together, so you plan two steps instead of answering one.
- The orb ring reaches whoever stays beyond 640. Beside it the gaps between orbs are tight: use the 1.2 s to step out.
- That is about 14 beats in a wave.

**Melee:** a far beat makes the place beside it the safe one. **Machines:** it walks to you, so a fort works, though
you leave it for near beats. **Four players:** one beat asks all of them at once.

### Hangbrood

**Movement.** Drags itself at 60 in veering legs (`MeanderBehavior`).

| attack | warning | shape | damage | every |
|---|---|---|---|---|
| **Clutch** | the growth swells 0.8 s, pods fly in an arc | 2 pods, 300 to 480 from her, on different sides | - | 12 s, the first at 3 s, **five at most** |
| **Pod** | shakes for its last 2 s | 60 HP; 7 s after landing it hatches into a **Reaperclaw** | - | - |
| **Spit** | red disc under **every** player, 0.9 s | radius 110 | 2 | 3.5 s |

- Pods land away from her, so **where you stand is what you choose to kill**. Killing none means 10 Reaperclaws; wave 20 has 7 today.
- Five clutches end before 0:00, so with ending B she is never alone and still laying.
- With more players a clutch is 1 + living players.
- A bot that ran at the pods killed 3 or 4 of 21 with precision guns, 9 with machines, 15 to 20 with blades, fists and explosions
  **(measured at 60 HP)**. Guns mostly face Reaperclaws, blades mostly the queen.
- The horde hides the pods, so they have to be large and pale.

**Melee** can stand beside her; the spit moves them round her. **Machines** like a slow target, but pods land outside
the fort. **Four players** split up by themselves.

### Brimshell

**Movement.** Walks straight at the nearest player at 240.

| attack | warning | shape | damage | every |
|---|---|---|---|---|
| **Trail** | red outline at its own feet, 0.6 s | puddle of radius 72 every 144 walked, lies 16 s | 1 each half second inside | always |
| **Glob** | a scoop dips and lifts; red disc, 0.9 s | three, 0.4 s apart, radius 90, at the **farthest** player within 900; each leaves a puddle for 8 s | 1, then as the trail | 6 s |
| touch | it is there | collider | 2 | 0.6 s |

- 16 s of trail is about 27 puddles, **14% of the floor**. Lead it along the edge and the middle stays clean; run in panic and
  you have cut up your own arena.
- Tar is a toll and never a wall: crossing one puddle costs 0 or 1 HP, 2 at most for the slowest. Standing costs 2 a second.

**Melee:** a puddle under it reaches 72 and touch 116, so the ground beside it is clean; walk it backwards.
**Machines:** lead it round the fort. **Four players:** one leads, the globs go to whoever is farthest.

## 3. Elites

All about the size of a Reaperclaw, 160 to 220 wide. Each drops what a Stiltfang drops.

### Rampback

**Movement.** Keeps 400 away.

- **Ball.** Grows in its tail for 1.2 s; for the last 0.5 s it has its full size and its aim no longer changes. Then it rolls at 360,
  rebounds off four walls and goes on after a hit, 8 s at most. Radius 34, 2 damage, one ball each.
- The first pass is easy. The third comes from behind while the horde has your eyes.

**Melee:** harmless up close once the ball is gone. **Machines:** nothing special. **Four players:** four balls at
worst, and the 8 s between two of them spread them.

### Gazewing

**Movement.** Wanders closer at 120.

- **Eyes.** The two eyes in its wings swell for 1 s, the aim fixed for the last 0.5 s. Then they drift after you at 300, turning 75 degrees a
  second, for 7 s. 2 damage, every 4.5 s.
- Kiting in a circle is how everybody survives, and an eye cuts that corner. Outrun it in a straight line, or
  **walk past its side**: it needs a circle of radius 230 to turn. The slowest builds have to do the second.

**Melee:** point-blank it cannot turn in time. **Machines:** whoever camps has to step out. **Four players:** an eye
takes the nearest, so one player can pull it off a friend.

### Siltmaw

**Movement.** Walks at 230 and digs in within 380 of a player.

- **Funnel.** It stands for 2 s in a sand funnel of radius 380. A red disc of radius 170 lies in it **from the start**. After 0.4 s
  the funnel **pulls** everybody inside at 120, and at 2.0 s it **bites for 3**. It needs 3 s before it can dig in again.
- Walking away always works. Standing still does not, unless you were at the very rim.

**Melee:** step out for the bite and let the pull bring you back. **Machines:** turrets are not pulled.
**Four players:** two funnels never add up; the stronger pull counts.

### Which waves

**10, 15 and 18, one kind on each.** The three are a shuffled deck, so every run meets all of them in its own order.

| wave | why | replaces |
|---|---|---|
| 10 | right after the horde of wave 9, which pays best | the boss Stiltfang, 900 HP for 700 to 1000 |
| 15 | right after the horde of 14, the same rhythm, so a boss on 20 after 19 is expected | nothing |
| 18 | the last test before the boss | the two scheduled Stiltfangs |

**One kind on 18 is enough.** The wave gets 800 to 1100 HP lighter out of 21,300 for each player, and its six
Grubs still hatch Stiltfangs. If it plays too light, bringing the kind from wave 10 back is one more entry.
Stiltfangs then come only from Grubs.

**Wave 20, with any boss:** no Reaperclaws (7) and no Grubs (3), so the red marks on the floor are nearly all the boss's. Everything
else stays, and all four bosses fight beside the same horde.

## 4. New code, in order

S is up to about 30 lines, M about 100, estimates. Tests go with every item into `tests/core_test.gd` or `tests/run_test.gd`.

| # | what | files | for | size |
|---|---|---|---|---|
| 1 | **Special waves**: elite waves 10, 15, 18 and boss wave 20, a deck shuffled once a run on its own random sub-stream, elites times players. Replaces `boss_every` | `core/waves/wave_table.gd`, `core/managers/wave_director.gd`, `core/models/run_model.gd`, `content/waves/default_waves.tres` | all | M |
| 2 | **Two boss fields**: `is_boss`, and more HP for each extra player | `core/data/enemy_data.gd`, `scenes/main.gd` (`_spawn_enemy`) | bosses | S |
| 3 | **Ending B**: at 0:00 the enemies, mounds, tosses and shots go as at a wave's end, the boss, turrets and scrap stay, and the wave ends when no boss lives | `core/models/run_model.gd`, `core/managers/wave_director.gd`, `scenes/main.gd` (`_clear_field`) | bosses | M |
| 4 | **Enemy shots cleared when a wave ends**; today they fly on | `scenes/main.gd` | Rampback, Gazewing | S |
| 5 | **Boss bar**, room for two, and no clock after 0:00 | `scenes/ui/hud.gd`, new `scenes/ui/boss_bar.gd` | bosses | S |
| 6 | **Choosing and testing**: any boss or elite from the debug menu and a capture flag, `--bench=boss` with a name, a time limit so that a bot which never kills the boss still stops | `scenes/ui/debug_menu.gd`, `scenes/main.gd`, `tools/simulated_run.gd` | testing | S |
| 7 | **Share of a push it takes**, at both doors: `EntityModel.shove` and `impulse +=` in weapons | `core/data/enemy_data.gd`, `core/models/entity_model.gd`, `scenes/actors/weapon.gd` | all | S |
| 8 | **Filled round mark**: a disc or a ring (an inner radius that is also spared), asked for by a field on the blast. A round fuse is a faint thin circle today. Enemy puddles get the red rim | `core/data/blast_data.gd`, `scenes/effects/fuse_warning.gd`, `scenes/effects/blast_flash.gd`, `scenes/effects/zone_mark.gd` | Hollowmaul, Hangbrood, Brimshell, Siltmaw | M |
| 9 | **From how far a strike round itself starts**; today 90% of its first strike | `core/data/weapon_data.gd`, `scenes/actors/weapon.gd` (`targeting_range`) | Hollowmaul, Siltmaw | S |
| 10 | **Aim fixed before the launch** | `core/data/projectile_data.gd`, `scenes/projectiles/projectile.gd` (`_charge`) | Rampback, Gazewing, Hollowmaul | S |
| 11 | **A drawn picture for a shot**; `EntityData.sprite` exists and is not read | `scenes/projectiles/projectile.gd` | Rampback | S |
| 12 | **Enemies report steps**; `EffectBlastOnEvent` then lays the trail as data, a step being 144 (repo) | `scenes/actors/enemy.gd` | Brimshell | S |
| 13 | **A strike under every living player** | `core/data/weapon_data.gd`, `scenes/actors/weapon.gd` (`_strike`) | Hangbrood | S |
| 14 | **Clutch**: a first delay, a limit of goes and a count by living players; a toss spread evenly in a band | `core/effects/library/effect_spawn.gd`, `core/waves/spawn_toss.gd` | Hangbrood | S |
| 15 | **A blast that only pushes**, is no hit, and whose pulls do not add up | `core/data/blast_data.gd`, `core/models/entity_model.gd`, `scenes/actors/actor.gd` | Siltmaw | S |
| 16 | **Lane charge**, measured in distance so that a slow or a shock cannot end it short; its lane is drawn, and its weapons wait meanwhile | new `core/behaviors/lane_charge_behavior.gd`, `core/behaviors/movement_state.gd`, `scenes/actors/enemy.gd`, new `scenes/effects/lane_mark.gd` | Rifthead | M |

- After 1 to 7 a boss wave works with a Stiltfang as a dummy. Then, by cost: **Hollowmaul** (8 to 10), Gazewing (10), Rampback (10, 11), Brimshell
  (8, 12), Hangbrood (8, 13, 14), Siltmaw (8, 9, 15), Rifthead (16).
- Data only: turns (`armaments_take_turns`), two beats (`FiringBurst`), the ball (`wall_bounces`, piercing), eyes (`homing_turn`), globs
  at the farthest (`TargetByPlace`), hatching.
- With 9 the order of Hollowmaul's strikes does not matter. Without it, a player beyond 576 would hold up its turn and never see a orb ring.
- `run_test.gd` checks three Stiltfangs at 0, 8 and 16 s, and `core_test.gd` holds the table of species; both change.

## 5. Two bosses at once, for later

Nothing for it now but the bar with room for two. It would need less HP each, a later second arrival, and
marks that do not start together.

| pair | fair? |
|---|---|
| Rifthead + Hangbrood, Hollowmaul + Hangbrood | yes |
| Rifthead + Hollowmaul | yes, if their marks never start together |
| Hangbrood + Brimshell | yes, hard for blades |
| Rifthead + Brimshell | yes |
| Hollowmaul + Brimshell | no: a beat orders you into one place and the tar is there |

## 6. How wave 20 ends

| option | weak builds | strong builds | co-op |
|---|---|---|---|
| **A. The timer wins** (today), with the lower HP | can run for 65 s and ignore the boss | killing it earns nothing | one survivor running is enough |
| **B. The timer runs out and the boss is dead.** At 0:00 the horde goes and the boss stays, alone | a calm end; the weakest rack measured needs 83 s | kill it early and still have to live to 0:00 | the last one standing can finish it |
| **C. Killing it wins at once** | as B | a fast rack skips the hardest horde in 12 s | one player ends it for all |

**Proposed: B**, told to the user, who has not objected. Nobody loses to the clock and nobody skips the wave. If the end drags, the boss can leave after 60 s more; that covers
every rack measured but bouncing.

## 7. Still open

1. **All HP but one player's is unmeasured**, and the measured target had no attacks. A real boss lowers every share.
2. **1.8 s for a beat** is long for a plain player. It is what the slowest build needs in a corner. If the fight feels slow, a smaller disc is the way, not less warning.
3. **Red on red:** no screenshot yet of these marks among Lyrehorn orbs.
4. **A collider is one circle**, so Hangbrood's belly is hit only near its middle.
5. **Elites have the same HP on 10 and on 18**, so the third will feel lighter than the first.
6. **Livelier attacks.** From the user: Rampback grows a second ball right after the throw. Offered: Hollowmaul leaps, Siltmaw dives under
   the sand, Gazewing flies, Rifthead snaps right after a charge.
7. **The filled red discs** may look like carpets too; the fangs of the charge could become the style of every warning.
