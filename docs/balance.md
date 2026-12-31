# Balance

How the game is tuned, how it is measured, and what the measurements showed.

## Rules

- **Difficulty comes from the wave counts**, not from scaling enemies in code.
- **Strong enemies are a standing threat**: several alive at once from wave 8. Weak bodies
  are cut to make room for them, never the other way.
- **The crowd comes in packs of ten of one species.** Counts of Scuttlebacks and Archbacks
  are multiples of ten. Two packs may land side by side.
- **Waves 9, 14 and 19 are hordes**: many weak bodies, and the money waves.
- **A wave starts on full health**, so each one is judged alone.
- **Small numbers.** A player has 20 HP and is hit for 1, 2 or 3; a gun of tier I hits for 5 to
  10, a blade a point or three more. A hit does not grow with the wave, only the kinds that come
  do.
- **A lucky run may break the game.** Rare, absurd combinations are welcome; common ones are
  not.
- **A person decides.** A passing simulation is not an accepted balance. Play first.

## Where the numbers are

- `content/waves/default_waves.tres`: how many of each species arrive in each wave, for one
  player. Strong species wait 5 s, Grubs stop 18 s before the end, bosses of wave 20 arrive
  at 0, 8 and 16 s. More players scale the counts linearly.
- Planned bodies per wave, without bosses and offspring: 50, 110, 149, 216, 247, 243, 237,
  249, 510, 391, 378, 443, 437, 815, 442, 501, 533, 550, 1406, 694.
- Each wave has its own scrap chance. Above 1 it is one piece for certain and a chance of a
  second.
- `content/shop/default_shop.tres`: prices, tier weights, how often a carried family returns, how
  far it leans towards the items of a build.
- `tools/weapon_families.gd`: every weapon.

## Playing a chosen situation

The key left of 1, or F1, opens the debug menu: any weapons, any wave, any floor, scrap.
"Start every run with these" keeps the weapons between launches.

After a defeat or a victory, R or X on a pad copies the whole build, its stats and what was
sold. Send it along with feedback.

## Simulations

A bot moves, collects and shops. It shops worse than a person, so read the results as
comparisons and never as a forecast.

```powershell
$godot = 'C:\Godot\Godot_v4.7.1-stable_win64_console.exe'
$sim = @('--headless','--path','.','--fixed-fps','30','--script','res://tools/simulated_run.gd','--')

# one run
& $godot @sim --style=play --seed=1 --result=.godot/run.json
# a given rack on a given wave, by a bot that cannot die
& $godot @sim --capture-wave=8 --unkillable=8 --seed=1 --balance-rack=bolt_driver_1,nail_gun_3 --result=.godot/rack.json
# groups of runs: characters, weapons, idle; --list only counts them
& $godot --headless --path . --script res://tools/simulate.gd -- --group=weapons --bonuses=off --seeds=10
# a readable report
node tools/balance_report.cjs .godot/run.json .godot/rack.json
```

| option | what it does |
|---|---|
| `--style=` | `play`, `hunt`, `orbit`, `collector`, `still`, `no_shop`, `no_weapon`, `three_weapons` |
| `--shopping=` | `first` buys left to right, `spend` also rerolls; the default ranks offers |
| `--stop-after=N` | ends after wave N |
| `--bench=` | `swarm`, `mixed`, `armor`, `boss`, `surround`, `flow`: 30 s against fixed enemies |
| `--capture-item=res://...` | gives the bot an item; repeat it for more |

- **Bars lost** is the damage taken in a wave divided by maximum health, by a bot that
  cannot die. A person survives a wave while bars times the share of hits they fail to
  avoid stays below 1.
- **Compare variants on the same seeds.** 16 or more: the same wave moves by a factor of two
  or three between seed sets.
- **Judge a campaign against two racks**, the bot's and a strong one of a person. Fitted to
  the bot alone it is too easy for a person.
- Running the game with `-- --balance-trace` writes what a person does to user data;
  `--replay=` plays it back.

## What the shop offers

An item of a build is likelier with every weapon held of its class: `class_item_step` 0.5 for
each and `class_item_most` 3.0 at most. It works inside the tier already rolled. On average one
shop screen in so many shows an item of ONE build, before any reroll:

| pool | the build | wave | no weapon of its class | 1 | 3 | 6 |
|---|---|---|---|---|---|---|
| everything, 198 items | bouncing, 6 items | 3 | 32.5 | 23.3 | 14.6 | 9.6 |
| | | 8 | 17.0 | 10.5 | 6.7 | 4.5 |
| | | 15 | 15.8 | 11.0 | 6.6 | 4.4 |
| | tank, 10 items | 3 | 22.6 | 14.0 | 9.5 | 6.2 |
| | | 8 | 10.7 | 7.0 | 4.6 | 3.3 |
| | | 15 | 9.2 | 6.5 | 4.4 | 3.0 |
| new content only, 122 items | bouncing | 8 | 9.8 | 6.5 | 4.2 | 3.0 |
| | tank | 8 | 5.9 | 4.6 | 3.1 | 2.2 |

- Two or more items of the build on one screen, with six weapons: 1 to 4% with everything on sale,
  3 to 10% with new content only, so it does not flood.
- An ordinary game sells everything. Beside the settled content stand, not gone through:

| in the default pools | settled | in `old/` |
|---|---|---|
| weapon families | 80 | 51 |
| items | 122 | 76: 17, 26, 21, 8 and 4 of tiers 1 to 5 |
| characters | 28 | 41 |

- A bot that wants one build holds 1.5 weapons of its class on wave 5, 2.0 on wave 8 and 2.8 on wave
  12, and 2.5, 2.3 and 1.4 weapons out of `old/`.

## Waves with what a run pays for

One run through 15 waves by a bot that cannot die, starting with nothing but the character's weapon
and buying in the real shop with the scrap it earns, 4 seeds. Standard Unit buys the best tier on
offer. The others want their build: weapons and items of its class, then what suits anybody, any
other weapon only into an empty slot, and they sell one of those for one of the class. Brawler
walks into the bugs, the rest keep away. Each cell: **bars lost, kills, scrap**.

| wave | Standard Unit, whatever is best | Tesla, lightning | Skewer, piercing | Foreman, machines | Brawler, fists | Pyromaniac, fire | Demolitionist, explosions | scrap paid, average |
|---|---|---|---|---|---|---|---|---|
| 1 | 0.6, 46, 30 | 0.0, 50, 54 | 0.3, 50, 43 | 0.2, 50, 52 | 0.7, 50, 55 | 0.3, 47, 35 | 0.1, 50, 54 | 46 |
| 3 | 0.2, 122, 79 | 0.1, 149, 124 | 0.6, 142, 114 | 0.2, 145, 103 | 0.7, 147, 150 | 0.3, 139, 113 | 0.2, 145, 113 | 114 |
| 5 | 1.2, 224, 163 | 0.6, 244, 203 | 0.6, 238, 176 | 1.3, 234, 174 | 2.8, 242, 262 | 0.5, 240, 180 | 0.7, 231, 159 | 188 |
| 6 | 4.0, 220, 190 | 1.4, 236, 211 | 3.3, 227, 207 | 1.4, 230, 195 | 7.9, 229, 292 | 2.2, 232, 193 | 3.2, 220, 196 | 212 |
| 7 | 5.9, 209, 190 | 6.0, 205, 204 | 6.8, 220, 224 | 6.4, 217, 176 | 12, 215, 309 | 5.2, 223, 204 | 12, 206, 224 | 219 |
| 8 | 11, 205, 234 | 5.9, 213, 232 | 9.6, 219, 245 | 17, 228, 226 | 18, 225, 348 | 18, 214, 227 | 24, 212, 277 | 255 |
| 9 | 8.2, 470, 568 | 4.5, 485, 617 | 3.6, 483, 568 | 8.9, 477, 488 | 4.4, 501, 750 | 13, 475, 547 | 5.5, 454, 590 | 590 |
| 10 | 15, 334, 295 | 8.5, 346, 320 | 15, 337, 315 | 21, 353, 288 | 17, 350, 420 | 21, 336, 297 | 20, 336, 345 | 326 |
| 12 | 21, 396, 406 | 15, 421, 427 | 15, 403, 385 | 24, 433, 341 | 17, 421, 522 | 22, 370, 332 | 24, 400, 424 | 405 |
| 15 | 30, 406, 648 | 18, 411, 538 | 29, 444, 629 | 30, 441, 463 | 17, 466, 843 | 43, 359, 447 | 28, 430, 689 | 608 |

- On average 1.1 bars on wave 5, 3.4 on 6, 7.8 on 7 and 14.7 on 8. Wave 9, the horde, is easier than 8
  and pays more than twice as much. From wave 10 on it is 9 to 44.
- What happens between 6 and 8: Shinglehides, 90 health and armored, go from 4 to 19 and 28, and
  Shieldbrows, 280 health, come in with 2 and 7. All bodies together have about 2500 health on wave
  6, 4700 on 7 and 7000 on 8. A bot earns 780 scrap by the end of wave 6 and 1250 by the end of 8.
- With only new content on sale four of these builds lose on wave 7 and 8: Brawler 11 and 16,
  Foreman 8 and 11, Pyromaniac 14 and 16, Skewer 12 and 18. So Skewer is worse off on both,
  Pyromaniac on 7, and the other two are not.

**Whole runs by a bot that dies**, every settled character with its own weapon, buying the best tier
on offer, 4 seeds. Those who start with a blade walk into the bugs. The number is the wave they die
on.

| character | dies on wave | character | dies on wave |
|---|---|---|---|
| Tesla | 7.0: 6, 7, 7, 8 | Lightning Rod | 3.5: 2, 4, 4, 4 |
| Pyromaniac | 6.0: 5, 6, 6, 7 | Brawler | 3.5: 2, 4, 4, 4 |
| Foreman | 6.0: 5, 6, 6, 7 | Hoarder | 3.0: 1, 2, 4, 5 |
| Trapper | 5.8: 4, 5, 7, 7 | Collector | 2.8: 1, 2, 2, 6 |
| Demolitionist | 5.8: 4, 6, 6, 7 | Prototype | 2.8: 1, 1, 4, 5 |
| Marathoner | 5.0: 2, 5, 6, 7 | Standard Unit | 2.5: 1, 2, 2, 5 |
| Sapper | 4.5: 2, 5, 5, 6 | Alchemist | 2.5: 1, 2, 2, 5 |
| Skewer | 4.5: 2, 4, 6, 6 | Toxicologist | 2.5: 1, 2, 2, 5 |
| Pinball | 4.3: 2, 4, 5, 6 | Phoenix | 2.3: 2, 2, 2, 3 |
| Frostbite | 4.3: 4, 4, 4, 5 | Tycoon | 2.3: 1, 2, 3, 3 |
| Lone Gun | 4.0: 4, 4, 4, 4 | Bank Shot | 2.3: 2, 2, 2, 3 |
| Wrecker | 4.0: 3, 4, 4, 5 | Bullseye | 2.3: 1, 1, 2, 5 |
| Porcupine | 4.0: 4, 4, 4, 4 | Bloodletter | 2.3: 2, 2, 2, 3 |
| Bargain Bin | 3.5: 2, 4, 4, 4 | Field Surgeon | 1.8: 1, 2, 2, 2 |

- The average is wave 3.7, and one run of 112 saw wave 8. It dies most often on waves 2 and 4, where
  the first and then fifty Archbacks come: 30 and 28 times. It dodges far worse than a person.
- Up stand those who hit many at once from the start: Tesla, Foreman, Pyromaniac, Trapper and
  Demolitionist. Down stand those with 10 or 15 health, Field Surgeon, Phoenix, Tycoon and
  Bloodletter, and those with one bullet for one bug, Bank Shot and Bullseye.

## What the waves cost

Bars lost by the bot that cannot die, 8 seeds, on these racks and with nothing else bought. It
walks into things, so the numbers only compare one version with another.

| wave | rack | bars |
|---|---|---|
| 1 | Bolt Driver I | 0.51 |
| 3 | + Blunderbuss I, Patrol Carbine I | 1.10 |
| 5 | + Battle Rifle I and a second Bolt Driver, one of them II | 5.33 |
| 8 | Bolt Driver II and I, Blunderbuss II and I, Patrol Carbine II, Battle Rifle I | 35.62 |
| 12 | Bolt Driver III, Blunderbuss III, Patrol Carbine II, Battle Rifle III and II, Hand Cannon II | 53.86 |
| 3 | Brass Knuckles I, Glaive I, Baseball Bat I, by the `hunt` bot, 6 seeds | 1.24 |
| 8 | Brass Knuckles II and I, Glaive II, Baseball Bat II, Bone Saw I, Fire Axe I, the same | 11.90 |

Share of planned bodies that hit for 2 or more: none on waves 1 and 2, 3% on 3, 12% on 4, 18% on
5, 33% on 8, 24% on 12, 32% on 20.

What one point of Armor is worth to a player: 5% fewer bars on wave 8, and five are 24% on
wave 3. Without the chance of one more point it would be 42% and 6%.

Six weapons of tier I in the hands of the `hunt` bot, 6 to 8 seeds:

| rack | wave 3 | wave 5 |
|---|---|---|
| Standard Unit, two each of Claw Hammer, Machete and Garden Fork | 0.89 | 4.87 |
| Brawler, Brass Knuckles | 0.68 | 3.46 |
| the same with Second Skin | 0.60 | 3.06 |
| Wrecker, Baseball Bats | 1.20 | 5.03 |

Six of one weapon of tier I on wave 8, Standard Unit with nothing bought, 4 to 6 seeds. Of 249
bodies; blades by the `hunt` bot:

| rack | bars | kills |
|---|---|---|
| Hand Cannon | 45 | 166 |
| Carom Pistol | 40 | 146 |
| Crossbow | 37 | 177 |
| Anti Tank Rifle | 26 | 202 |
| Brass Knuckles | 24 | 221 |
| Fire Axe | 23 | 223 |
| Thermal Lance | 33 | 233 |
| Flare Gun | 30 | 176 |
| the same with Firestorm | 15 | 230 |
| Nest Torch | 19 | 218 |
| Dragon Breath | 17 | 198 |
| Molotov | 14 | 232 |
| Icicle Rifle | 46 | 130 |
| Frost Sprayer | 39 | 172 |
| Ice Pick | 38 | 220 |
| the same with Absolute Zero | 27 | 223 |
| Cryo Grenade | 30 | 197 |
| Toxic Dart | 49 | 149 |
| Catalyst Rifle | 46 | 102 |
| Poison Dagger | 34 | 221 |
| Pest Sprayer | 26 | 192 |
| Gas Grenade | 23 | 205 |
| Serrated Drill | 44 | 210 |
| Throwing Knives | 36 | 144 |
| Kukri | 33 | 219 |
| Bone Saw | 30 | 221 |
| Glaive | 29 | 228 |
| Slag Mortar, 8 seeds | 27 | 180 |
| the same with Aftershock | 31 | 191 |
| the same with Singularity | 25 | 196 |
| Sticky Charge | 20 | 208 |
| the same with Aftershock | 10 | 220 |
| Cluster Bomb | 32 | 187 |
| Sledgehammer | 34 | 212 |
| Rocket Pod | 40 | 176 |
| Tesla Rifle, 8 seeds | 38 | 161 |
| the same with Conductor | 30 | 171 |
| the same with Storm Crown | 23 | 187 |
| Capacitor Pistol | 43 | 142 |
| Stun Grenade | 28 | 191 |
| Cattle Prod | 45 | 215 |
| Shield Bash | 21 | 213 |
| Grudge Hammer | 27 | 203 |
| Siege Gun | 28 | 132 |
| Port Gun | 33 | 110 |
| Mine Layer | 21 | 179 |
| Claw Scythe | 30 | 219 |
| Rear Guard | 40 | 155 |
| Kinetic Rifle | 46 | 126 |
| Suture Gun | 39 | 151 |
| Feedback Rifle | 44 | 117 |
| Pulse Emitter | 42 | 214 |
| Defibrillator | 37 | 215 |
| Pocket Turret | 41 | 163 |
| Mortar Nest, 8 seeds | 20 | 219 |
| Wasp Drone | 36 | 128 |
| Monkey Wrench | 29 | 219 |
| Needle Pistol | 38 | 140 |
| Magnum | 41 | 162 |
| Combat Shotgun | 36 | 141 |
| Flame Turret | 16 | 222 |
| Tesla Post | 37 | 175 |
| Bolt Driver | 46 | 155 |
| Patrol Carbine | 39 | 135 |
| Battle Rifle | 34 | 146 |
| Blunderbuss | 44 | 152 |
| Sawn Pipe | 45 | 158 |
| Laser Sight | 38 | 166 |
| Claw Hammer | 37 | 210 |
| Machete | 37 | 218 |
| Garden Fork | 38 | 221 |
| three Frost Sprayers and three Icicle Rifles | 25 | 158 |

Slowing alone saves little health, because a player outruns everybody anyway. Six Carom Pistols on
wave 5, 10 seeds: 11.1 bars, with Frost Vent 9.1, with Absolute Zero 9.8. It pays through the
weapons that hit the slowed harder.

Characters of the settled builds on wave 1 with the weapon they start with, 8 seeds:

| character | weapon | bars | killed of 50 |
|---|---|---|---|
| Frostbite | Frost Sprayer | 0.02 | 49 |
| Toxicologist | Toxic Dart | 0.20 | 47 |
| Tesla | Tesla Rifle | 0.02 | 50 |
| Demolitionist | Slag Mortar | 0.07 | 50 |
| Lone Gun | Battle Rifle | 0.01 | 50 |
| Foreman | Mortar Nest | 0.16 | 50 |
| Trapper | Mortar Nest | 0.14 | 50 |
| Sapper | Mine Layer | 0.21 | 46 |
| Lightning Rod | Cattle Prod | 0.36 | 50 |
| Alchemist | Roulette Cannon | 0.66 | 38 |
| Tycoon | Shield Bash, with 15 health | 0.78 | 50 |
| Tycoon | Port Gun, one bug at a time | 2.96 | 20 |
| Skewer | Crossbow | 0.24 | 50 |
| Hoarder | Crossbow | 0.28 | 47 |
| Bank Shot | Carom Pistol | 0.31 | 45 |
| Pyromaniac | Dragon Breath | 0.32 | 47 |
| Porcupine | Shield Bash | 0.38 | 50 |
| Pyromaniac | Flare Gun, too slow for a crowd alone | 1.81 | 22 |
| Marathoner | Mine Layer | 0.39 | 38 |
| Marathoner | Kinetic Rifle, one bug at a time | 2.58 | 25 |
| Wrecker | Baseball Bat | 0.47 | 50 |
| Standard Unit | Bolt Driver | 0.51 | 45 |
| Collector | Bolt Driver | 0.51 | 45 |
| Prototype | Bolt Driver | 0.57 | 45 |
| Brawler | Brass Knuckles | 0.64 | 50 |
| Bargain Bin | Garden Fork | 0.74 | 50 |
| Phoenix | Machete, with 10 health and a second life | 1.41 | 50 |
| Field Surgeon | Suture Gun, with 15 health | 0.68 | 47 |
| Bloodletter | Glaive | 0.72 | 50 |
| Bloodletter | Serrated Drill | 1.05 | 50 |
| Bullseye | Hand Cannon | 1.16 | 39 |

The four builds of statuses on the benches, six weapons of tier I, no class bonus, 3 seeds.
Seconds to 80% of 45 bugs and to the end of a boss of 900 HP:

| build | weapon | 45 bugs | boss | what the status did to the boss |
|---|---|---|---|---|
| fire | Flare Gun | 11.8 | 18.9 | |
| fire | Nest Torch | 6.2 | 14.7 | |
| cold | Icicle Rifle, nobody slowed | 18.7 | 17.5 | |
| cold | the same with three Damp Rags | 18.3 | 12.0 | |
| poison | Toxic Dart | 15.2 | 17.1 | about a third |
| bleed | Throwing Knives | 13.2 | 15.6 | 30%; as Bloodletter with every item of the build 45% without Open Veins and 61% with it |
| bleed | Serrated Drill | 3.3 | 12.6 | 26% |

Ten wounds deal their 20 a second from the start. Poison of six Toxic Darts needs about twelve
seconds to get there and goes on growing. So on what lives shorter the two play alike, and the
difference shows on a boss.

The other builds on the same benches, 3 seeds. "Full set" is their character with every item of
the build at its limit and the class, without the legendary:

| build | weapon | 45 bugs | boss | full set: 45 bugs | boss |
|---|---|---|---|---|---|
| explosions | Slag Mortar | 10.3 | 15.5 | 5.6 | 14.3 |
| explosions | Sticky Charge | 8.0 | 17.8 | 4.9 | 13.0 |
| explosions | Cluster Bomb | 7.3 | not in 30 s | 4.8 | 21.1 |
| explosions | Rocket Pod | 11.2 | 19.6 | 6.0 | 20.6 |
| explosions | Sledgehammer | 4.4 | 14.8 | 2.3 | 16.9 |
| lightning | Tesla Rifle | 13.6 | not in 30 s | 5.1 | 19.4 |
| lightning | Capacitor Pistol | 15.9 | 15.8 | 9.9 | 10.1 |
| lightning | Stun Grenade | 6.8 | 19.3 | 5.5 | 12.2 |
| lightning | Cattle Prod | 4.1 | 20.5 | 3.0 | 12.7 |
| tank | Shield Bash | 3.0 | not in 30 s | 2.4 | 12.5 |
| tank | Grudge Hammer | 2.7 | 13.5 | 2.4 | 11.5 |
| tank | Siege Gun | 14.6 | 14.4 | 8.7 | 8.9 |
| tank | Port Gun | 25.2 | not in 30 s | 11.0 | 9.3 |
| runner | Claw Scythe | 2.0 | 19.2 | 2.2 | 14.8 |
| runner | Mine Layer | 11.5 | 19.1 | 10.7 | 17.1 |
| runner | Rear Guard | 14.4 | 12.8 | 10.1 | 12.5 |
| runner | Kinetic Rifle | 16.9 | 13.9 | 9.1 | 10.4 |
| regeneration | Suture Gun | 12.1 | 19.2 | 11.4 | 17.5 |
| regeneration | Feedback Rifle | 22.0 | 19.0 | 11.3 | 9.9 |
| regeneration | Pulse Emitter | 4.0 | not in 30 s | 3.1 | 11.7 |
| regeneration | Defibrillator | 3.1 | 18.6 | 2.9 | 17.0 |
| machines | Pocket Turret | 22, once not in 30 s | 17.4 | 13.4 | 10.0 |
| machines | Mortar Nest | 8.0 | 22.9, once not in 30 s | 7.6 | 15.5, once not in 30 s |
| machines | Wasp Drone | 20.9 | 22.2 | 13.4 | 12.9 |
| machines | Monkey Wrench | 2.7 | 19.0 | | |
| for anybody | Bolt Driver | 11.7 | 16.7 | | |
| for anybody | Patrol Carbine | 16.9 | 17.6 | | |
| for anybody | Battle Rifle | 11.7 | 15.8 | | |
| for anybody | Blunderbuss | 13.0 | 11.5 | | |
| for anybody | Sawn Pipe | 13.6 | 10.0 | | |
| for anybody | Laser Sight | 8.6 | 20.4 | | |
| for anybody | Claw Hammer | 2.6 | 15.0 | | |
| for anybody | Machete | 2.4 | 18.6 | | |
| for anybody | Garden Fork | 3.0 | 19.7 | | |

**One gun against six.** Lone Gun with a Battle Rifle of tier III, which costs about what five guns
do, loses 4.5 bars on wave 5, the five guns 4.8 (6 seeds). With tier IV he loses 19 on wave 8. At
+60% Attack Speed it was 13 and 27. The other end of him: with a Long Rifle of tier IV and nine
general and precision items a boss is dead in 2.2 s, and 45 bugs take 10.3.

The bridges, 3 seeds. "Both builds" is the character named, every item of the two builds at its limit
with the bridges between them and without a legendary, and the class:

| weapon | 45 bugs | boss | both builds | 45 bugs | boss |
|---|---|---|---|---|---|
| Needle Pistol | 18.6 | 23.6 | Bank Shot, bouncing alone | 12.0 | 24.0 |
| Magnum | 9.4 | 16.3 | Bullseye, precision and explosions | 4.3 | 7.4 |
| Combat Shotgun | 14.6 | 12.0 | Bloodletter, bleed alone | 9.1 | 11.2 |
| Flame Turret | 8.2 | 17.2 | Foreman, machines and fire | 5.0 | 7.9 |
| Tesla Post | 20.1 | 25.3 | Foreman, machines and lightning | 7.5 | 14.1 |
| Roulette Cannon | | | Alchemist, bouncing | 6.9 | 13.4 |
| Dragon Breath | | | Alchemist, fire and bleed | 4.6 | 5.8 |
| Mortar Nest | | | Trapper, machines and cold | 7.4 | 12.1 |
| Mine Layer | | | Sapper, explosions and runner | 4.8 | 14.1 |
| Cattle Prod | | | Lightning Rod, lightning and tank | 2.0 | 9.1 |
| Shield Bash | | | Tycoon, tank and scrap, 200 scrap held | 2.5 | 8.8 |

- Dragon Breath with the sets of fire and bleed is the fastest rack of the game on a boss, in
  anybody's hands: Standard Unit takes 5.6 s. Diverse Effect is limited to one copy because of it.
- On wave 8 Foreman with Flame Turrets and both sets loses 3.8 bars, Trapper with Mortar Nests 5.8
  and Sapper 7.8.
- Six Combat Shotguns heal about 12 HP in the whole of wave 8 and Bloodletter with them and Feeding
  Frenzy 23, three points of Regeneration from the class `medical` included.
- One copy on wave 8, 4 seeds: Butcher's Apron takes six Glaives from 29 to 24 bars, Fresh Point six
  Carom Pistols from 146 to 159 kills, Pressure Cooker a Field Surgeon with Suture Guns from 156 to 175.
- A tank that stands still gains nothing from Ice Pack, Iron Gauntlet and Butcher's Apron together:
  2.7 bars on wave 8 instead of 2.9. As Lightning Rod or as Tycoon with 200 scrap it is 2.8 and 3.0.

A Demolitionist with the full set and Sticky Charges loses 4.4 bars on wave 8 and kills 235 of 249,
a Tesla with Tesla Rifles 5.9 and 234. Against 30 armored bugs Grounding Rod gives six Tesla Rifles
67% more damage, and Tesla, whose own arcs count too, 2.2 times as much.

**What suits everybody**, one or two copies on six Carom Pistols of tier I, which need 16.1 s for 45
bugs and do not kill the boss in 30 s. 3 seeds:

| items | 45 bugs | boss |
|---|---|---|
| two Computer Fans | 14.4 | not in 30 s |
| two Belt Feeds | 13.3 | not in 30 s |
| Magnum Load | 12.1 | 25.7 |
| Glass Cannon | 14.8 | 27.9, once not in 30 s |
| Big Game License | 14.8 | 27.9, once not in 30 s |
| Extra Arm, Arsenal Harness and nine Carom Pistols | 11.0 | 22.8 |

- They add up with a build. Bullseye with the set of precision kills the boss in 7.0 s, with Glass
  Cannon in 6.0, with License, Magnum Load and two Belt Feeds as well in 4.2; Brawler with Glass
  Cannon, License and two Belt Feeds in 4.7. That is 340 scrap on top of a whole build, so it comes
  late, and none of it is a legendary. The limit of two for pace and Magnum Load is there for it.
- A bot that can die, with a mixed rack of guns, lives 27 s of wave 8 over 6 seeds. With one of
  the items that keep it alive, or two where two are allowed, 29 to 32 s. Two Leech Wires do not
  show: on slow guns they heal 2 or 3 HP.

**A tank that stands still.** Porcupine with six Shield Bashes of tier I, three Tin Buckets and one
of every other item, by the bot that never moves: 7.4 bars on wave 8 and 9.8 on wave 12, with
Immovable 2.9 and 4.4. Moving into the bugs costs 5.8 on wave 8. In those runs what the items deal
back kills more than the weapons: the same set with one Bolt Driver clears 45 bugs in 3 s. With two
copies of every item and thorns of the whole Armor it was 1.3 bars, and a boss died in 5 s.

**What regeneration heals.** Wave 8 lasts 65 s. The plain items, three Drip Feeds and two Healing
Ointments, heal 22 HP in it, a bar of 20. Field Surgeon with everything and six Suture Guns has 59
heals in it. A bot that can die lives for 44 s of wave 8 with those guns at tier II instead of 28
without the items, and 13 to 36 of the points found something to mend. On the tank that stands still
the same items without the class heal 29, and one that can die lives for 49 s of wave 8 instead of
35 and for 33 s of wave 12 instead of 27. Living Battery takes Field Surgeon with six Suture Guns
from 11.4 to 7.7 s on 45 bugs.

**Machines and everybody else's items.** Foreman, six weapons of tier I and the whole set without
the legendary, bars and kills on wave 8 over 4 seeds. 24 machines stand at once.

| rack | bars | kills |
|---|---|---|
| Pocket Turret | 19 | 222 |
| the same with Assembly Line | 7.9 | 238 |
| Mortar Nest | 11 | 232 |
| the same with Assembly Line | 7.2 | 236 |
| the same with three Short Fuses, Direct Hit and Aftershock | 5.4 | 242 |
| Pocket Turret with three Sharp Blades, Pacemaker, Arterial Spray and Feeding Frenzy | 9.8 | 235 |
| with three Glass Eyes, Hollow Points and Exit Wound | 11 | 237 |
| with One-Two, Overkill and Chain Detonator | 6.0 | 237 |
| with Flywheel, Sprint Spikes, Investor's Ledger, Stim Pump, Drip Feeds and Overflow Valve | 4.2 | 245 |
| with three Spare Springs, Radar Dish and Ricochet Kit | 3.2 | 244 |

- With five machines a weapon instead of four, and more pace and Engineering to buy, Foreman lost
  0.5 to 1.7 bars, so another source of Machine Count is what to be careful with.
- A bot that stands still among them and can die lives 13 s on wave 8 and 11 on wave 12, two
  Shield Bashes and the whole tank set 38 and 25.

**Speed is no shield.** Six Kinetic Rifles on wave 8 lose 46 bars, with three pairs of Roller Skates
43. A Marathoner with the whole set and Slipstream loses 28 of his smaller bars.

**What the scrap items earn.** Six Carom Pistols of tier II on waves 3 to 8, nothing ever bought, 4
seeds; "all" is three Coin Slots and one of each other item:

| items | scrap earned | |
|---|---|---|
| none | 871 | |
| Bounty Board | 944 | +8% |
| Golden Heart | 955 | +10% |
| Compound Interest | 980 | +12% |
| three Coin Slots | 1002 | +15% |
| all | 1381 | +59% |

- On waves 11 to 14 with tier III "all" is +57%, so the share does not grow with the run.
- A bot that shops keeps little: from wave 1 to 7 it earns 902, with three Coin Slots 967 and with
  Bounty Board and Compound Interest 1031.
- Hoarder with six Carom Pistols clears 45 bugs in 20.1 s with an empty purse, 16.3 with 120 scrap
  and 13.9 with 240. Standard Unit takes 16.0.

**Everything that gives pace at once.** Flywheel, Sprint Spikes, Slipstream, Investor's Ledger with
240 scrap, Pyrojoy, Stim Pump with its regeneration, Belt Feeds and Computer Fans, 17 items, six
weapons of tier I. Attack Speed averages 160 to 200%, 236% at most. 2 seeds on the benches, 4 on
wave 8:

| who | weapon | 45 bugs | boss | wave 8: bars, kills |
|---|---|---|---|---|
| Marathoner | Sawn Pipe | 11.3 | 5.6 | 49, 180 |
| Hoarder | Sawn Pipe | 15.3 | 5.2 | 40, 180 |
| Hoarder with the items of fire | Dragon Breath | 4.2 | 4.5 | 1.9, 245 |
| Foreman with every item of machines | Pocket Turret | 6.5 | 5.5 | 0.5, 249 |
| Standard Unit | Hand Cannon | 6.8 | 6.4 | |

Pace alone is no danger, as a rack of Sawn Pipes shows. It is one on top of a full build that hits
many: Foreman with 26 items loses half a bar on wave 8, the best of anything measured.

**Other mixes**, six weapons of tier I:

| mix | 45 bugs | boss | wave 8: bars, kills |
|---|---|---|---|
| Pinball, Ricochet Kit, Fresh Point, Clean Exit and the set of bouncing, Carom Pistol | 21.6 | not in 30 s | 37, 139 |
| the same with the set of poison, Needle Pistol | 11.4 | 18.4 | 30, 179 |
| Alchemist, the same three items and the set of bouncing, Roulette Cannon | 6.6 | 19.6 | 28, 191 |
| Demolitionist, the set of explosions, Singularity and Magnum Load, Magnum | 6.1 | 21.0 | 31, 218 |
| the same, Rocket Pod | 3.7 | 13.0 | |

None of these runs away. Bounces cost Pinball so much damage that a shot through 4.5 bugs kills no
more. Bloodletter with six Combat Shotguns, Feeding Frenzy, two Leech Wires and the set of bleed
lives 29 s of wave 8 instead of 19, and 18 s of wave 12 instead of 17.

**Standing still can be made safe, with 23 items.** Porcupine with six Shield Bashes of tier I, the
whole tank set, two Knight's Visors, Ice Pack, Iron Gauntlet, the whole regeneration set, Living
Battery, two Leech Wires, First Aid Kit and Pressure Cooker stands still and survives waves 8 and
12, every seed. So do Defibrillators, once dead after 56 s, and Lightning Rod with Cattle Prods. It
costs 1210 scrap at the prices of wave 1 and 3300 at those of wave 6, and a run has earned 2500 by
the end of wave 11, so nobody has it by wave 12.

| Porcupine stands still on wave 12 | lives of 65 s |
|---|---|
| tank and regeneration with Immovable | 33 |
| the same with one Knight's Visor, with two | 41, 47 |
| everything but the two legendaries, Immovable and Living Battery | 46 |
| everything but the Knight's Visors | 53 |
| everything but Immovable | 54 |
| everything but Living Battery, but the Leech Wires, or but Pressure Cooker | 65 |

So Armor on top of healing does it, and no single piece. Ten Tin Buckets, also 10 Armor, do exactly
what the two Knight's Visors do, so cutting Knight's Visor would change nothing:

| Porcupine stands still, 4 seeds, a wave of 65 s | with the plates | ten Tin Buckets instead | neither |
|---|---|---|---|
| wave 12, the whole set with Immovable and three Tin Buckets | 1.8 bars, lives | 1.8 bars, lives | 2.9 bars, dies once |
| wave 8, the tank set and three Tin Buckets, no healing | 3.3 bars | 3.4 bars, without the three | 5.7 bars |

## Open: waves 6 to 9

The user decides after playing. Bars lost and scrap, seven builds as above, 4 seeds each:

| | Shinglehides on 7 and 8, Shieldbrows on 8 | wave 6 | wave 7 | wave 8 |
|---|---|---|---|---|
| now | 19 and 28, 7 | 3.4, 212 | 7.8, 219 | 14.7, 255 |
| B | 14 and 22, 5 | 3.4, 212 | 5.1, 213 | 10.8, 245 |
| A | 10 and 18, 4 | 3.3, 212 | 4.4, 211 | 9.0, 235 |

Waves 6 and 9 are no problem of their own: 6 is where 5 left off, and 9 is easier than 8. Wave 7
costs twice what 6 does, and 8 twice that. **Recommended: play first; if wave 7 or 8 feels like a
wall, take B**: five Shinglehides fewer on 7, and six fewer with two Shieldbrows fewer on 8. It
costs 6 and 10 scrap. Make neither guns nor items stronger for it.

## Open: a little more health for the crowd

The user decides after playing. Everything else about enemies stays.

| species | now | A | B |
|---|---|---|---|
| Scuttleback | 2 | 4 | 6 |
| Archback | 14 | 18 | 20 |
| Sicklewing | 5 | 7 | 8 |

| wave | | now | A | B |
|---|---|---|---|---|
| 3 | bars, scrap, killed in one hit | 0.78, 92, 112 of 132 | 0.69, 84, 97 of 127 | 1.36, 78, 78 of 122 |
| 5 | | 2.16, 166, 167 of 228 | 2.24, 151, 152 of 227 | 2.23, 149, 132 of 221 |
| 12 | | 23.9, 318, 312 of 373 | 30.8, 325, 285 of 377 | not run |

Measured with the heavier guns that wait in `old/`, so only the differences count. Bars move both
ways and are noise. A costs 9% of the scrap of waves 3 and 5 and changes little,
because the weakest guns hit for 5 and a Scuttleback has to pass that to survive anything. That
is B, at up to 15% of the early scrap. Recommended: play first, then A if the crowd still melts.

## What may run away, and what holds it

| what meets | why it runs away | what holds it |
|---|---|---|
| any chance on hit with pellets, breaths, piercing, bounces, arcs or machines | it is rolled for every hit, so a Sawn Pipe rolls seven times a shot | 3 to 10% on an item, 20 to 40% on a character, no streams |
| Piercing and Bouncing | a shot pierces first and then bounces with a clean list; with Fresh Point it pierces after every bounce too | one shot hits an enemy once; a kept bounce stops at 80%; a bounce ends Return Stroke |
| Piercing, Overkill and crits | each enemy passed may start a chain | Overkill's hits are `echoed`, three at most |
| Shock from three builds | six weapons would hold a boss for ever | 2 s without shock after each |
| Living Battery, Pressure Cooker, Lifesteal, Stim Pump | damage heals and healing deals damage | nothing answers itself (`busy`) |
| Golden Heart, Siege Gun, Roll Cage | one stat pays three times | 10 HP at most, 40%, one copy |
| Attack Speed from Pyrojoy, Flywheel, Stim Pump, Sprint Spikes, Slipstream, Investor's Ledger, Marathoner, Hoarder, Belt Feed | all of it adds up, and pace multiplies every chance on hit | 10 to 24% from one item with its copies, one or two copies; what all of it does together is measured above |
| Slots from Extra Arm and Arsenal Harness | nine weapons are half as many again | one copy each; Lone Gun gets nothing of them |

## What was found

- **Whole points swallow small percentages.** A gun that hits for 5 and gets +10% still hits for 5,
  and with -5% for 4. So small bonuses are flat points, a chance, or no damage at all.
- **A status reads the whole stat** and not the weapon's share of it: +1 Elemental Damage is +1 on
  every tick of a fire.
- **`EffectBlast` on a kill answers its own kills** and runs through a pack without end. An item
  that explodes on a kill uses `EffectBlastOnEvent`, which does not.
- **Ticks of bleed and poison count twice in the damage dealt** that a simulation reports, which is
  only a counter and hurts nobody twice.
- **Status Chance is read by bleed, shock and corrode only**, so the steps of `elemental` at 3 and 5
  do nothing for fire and cold.

- **The build decides more than the wave.** On one version of wave 8 a person's rack lost 0.7
  of a bar and the bot's lost 38.
- **Enemies do not need to grow with the wave.** +5% HP a wave took wave 8 from 16 to 30 bars and
  wave 12 from 24 to 48, +1 damage for every ten waves took wave 16 from 47 to 58: it only makes
  the game harder.
- **Mixing all strong species or featuring two or three a wave plays equally hard.** It is a
  question of taste.
- **A slow weapon needs to hit many, not to hit hard.** Slowing guns down hurt those that hit
  one bug at a time; a point or two of piercing brought them back.
- **In a horde nearly everything is unhurt.** A bonus against unhurt enemies is a plain damage
  bonus, so it has to be small.
- **Bouncing on every weapon is very strong.** Ricochet Kit is a legendary with -35% to all
  damage because of it.
- **Lifesteal is the easiest way to break the small numbers.** A rack of six lands 9 to 11 hits a
  second whatever it is made of, 600 to 700 on wave 8, so 1% is about 6 of 20 HP a wave. Keep any
  one source at 1% or below. A weapon of many bites lands far more: six Serrated Drills about 50 hits
  a second in the crowd of wave 8, so Bloodletter with Feeding Frenzy, 1.5% together, heals 37 HP a
  wave with them, 17 with a mixed rack of bleed and 11 with Throwing Knives.
- **Melee is held back by its swing and not by its damage.** A swing reaches 4 to 8 bugs, so no
  damage number changes how fast a crowd dies on a bench; a lone boss takes blades as long as
  guns.
- **Standing still**, with a Scuttleback taking a twentieth of a bar, 7 of 61 characters survive waves 1 and 2.
