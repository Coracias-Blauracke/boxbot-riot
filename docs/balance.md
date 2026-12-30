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

| pool | wave | no weapon of its class | 1 | 3 | 6 | one weapon of each of six classes |
|---|---|---|---|---|---|---|
| all items of today, 154 | 8 | 15.2 | 10.1 | 6.4 | 4.4 | |
| all items of today, 154 | 15 | 13.5 | 10.7 | 6.8 | 4.6 | |
| planned, 130 with 17 builds of five | 3 | 19.4 | 16.3 | 9.8 | 6.5 | 16.7 |
| planned, 130 with 17 builds of five | 8 | 10.0 | 7.4 | 4.7 | 3.3 | 8.1 |
| planned, 130 with 17 builds of five | 15 | 11.5 | 7.8 | 4.9 | 3.4 | 8.2 |

- Two or more items of the build on one screen, with six weapons: 2 to 3% in the planned pool, so
  it does not flood.
- With a step of 0.1 and at most 0.5, six weapons made it 7.4 instead of 10.0 on wave 8.
- With the debug menu's "only new content" there are ten items in all, so nearly every screen
  shows one of the build whatever these numbers are.

## What was found

- **The build decides more than the wave.** On one version of wave 8 a person's rack lost 0.7
  of a bar and the bot's lost 38.
- **HP that grows with the wave changes nothing measurable.** It is not worth a mechanic.
- **Mixing all strong species or featuring two or three a wave plays equally hard.** It is a
  question of taste.
- **Whoever gets past wave 12 usually wins**: a build grows faster than the waves do.
- **A slow weapon needs to hit many, not to hit hard.** Slowing guns down hurt those that hit
  one bug at a time; a point or two of piercing brought them back.
- **In a horde nearly everything is unhurt.** A bonus against unhurt enemies is a plain damage
  bonus, so it has to be small.
- **Bouncing on every weapon is very strong.** Ricochet Kit is a legendary with -35% Ranged and
  Elemental Damage because of it.
- **Lifesteal has not been balanced** since it became a chance to heal 1 HP; items and
  characters kept their old numbers.
- **Standing still**, with Scuttlebacks hitting for 5, 7 of 61 characters survive waves 1 and 2.
- The two fire characters and Arsenal did worst of all characters, Filament and Bloodletter
  best. The bot does not play to a character's strengths, so this only says where to look.
