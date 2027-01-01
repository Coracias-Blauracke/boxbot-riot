# boxbot-riot

Local co-op horde survivor in the vein of Brotato. Godot 4.7.1, 2D, for Steam. One to four
players share one screen and one process: there is no networking.

| document | what is in it |
|---|---|
| [docs/roadmap.md](docs/roadmap.md) | what exists, what is being worked on, what comes later. Start here. |
| [docs/builds.md](docs/builds.md) | notes and ideas for each way of playing |
| [docs/weapon_list.md](docs/weapon_list.md) | weapons, classes, melee motions |
| [docs/item_list.md](docs/item_list.md) | items |
| [docs/character_list.md](docs/character_list.md) | characters |
| [docs/enemy_list.md](docs/enemy_list.md) | enemies, their roles, how to add one |
| [docs/boss_proposal.md](docs/boss_proposal.md) | four bosses and three elites: drawn and animated, their attacks proposed; not in the game |
| [docs/balance.md](docs/balance.md) | tuning rules, simulations, findings |
| [docs/art_guide.md](docs/art_guide.md) | style, generators, previews |
| [docs/sound_proposal.md](docs/sound_proposal.md) | how sounds could be made and played; an idea, not in the game |

## Working rules

- **The user speaks Polish, everything in the repository is English**: code, comments, UI,
  content, documents.
- **Every file and folder is snake_case**, with LF line ends. The validator checks both this
  and the language.
- **No mechanic without the user's word.** Propose it; do not add it on the side.
- **Show a look before it goes into the game.** Variants are made outside the repository and
  the user picks one.
- **Verify by running and measuring**, not by reading. Numbers and a screenshot together:
  a picture cannot say why, a number cannot show what is hidden behind what.
- **Tests ship with the change.** Whatever is in `core/` gets assertions. A bug fix gets a
  test that fails without it. `scenes/` gets a capture run.
- **Documents ship with the change too.** They say how things ARE. History belongs in commit
  messages, a guess belongs nowhere: if something is open, say who decides it.
- Commit messages explain why. Commit only when the user says so.

## Running it

A fresh clone needs Godot 4.7.1 and one `--import`. The art generators also need Node; see
the art guide.

```bash
GODOT="C:\Godot\Godot_v4.7.1-stable_win64_console.exe"

"$GODOT" --path .                                                        # play
"$GODOT" --headless --path . --import                                    # after new files

# before every commit: four suites and the validator
"$GODOT" --headless --path . --script res://tests/core_test.gd
"$GODOT" --headless --path . --script res://tests/run_test.gd
"$GODOT" --headless --path . --script res://tests/weapon_test.gd
"$GODOT" --headless --path . --script res://tests/effect_test.gd
"$GODOT" --headless --path . --script res://tools/validate_content.gd

# after editing tools/weapon_families.gd; -- --check only compares
"$GODOT" --headless --path . --script res://tools/build_weapons.gd
```

Read the import log and not only the test results: a script that fails to parse can skip
its assertions while the suite stays green. Warnings of the script analyzer show only in the
editor, so keep them at zero.

**Debug menu**: the key left of 1, or F1. Any weapon, wave, shop, floor, and scrap; a shop with new
content only. A rack it
remembers is in `user://debug_rack.cfg`. It is not in release builds, headless runs or
captures.

### Capture runs

The game plays itself, takes screenshots and prints a line of numbers from the same frame.

```bash
"$GODOT" --path . -- --capture --capture-dir=<existing absolute path> \
  --capture-shots=8 --capture-interval=0.2 --capture-delay=5
```

Add `res://scenes/main.tscn` before `--` to skip the lobby. Do not cut the output short with
`Select-Object -First`: it kills the game.

| flag | what it does |
|---|---|
| `--capture-players=N` | N players |
| `--capture-still`, `-circle`, `-scatter`, `-chase`, `-downed` | how they move: stand, kite, to opposite corners, at the nearest shooter, one stands and dies |
| `--capture-wave=N` | starts at wave N |
| `--capture-floor=name` | that floor instead of a random one |
| `--capture-item=res://...` | gives everybody an item |
| `--capture-select=a,b,c` | puts player N on catalogue entry N |
| `--capture-lobby`, `--capture-confirmed`, `--capture-roster=N`, `--capture-grid=CxR` | the lobby, its states and sizes |
| `--capture-intermission=N` | keeps the shop open N seconds |
| `--capture-shop-owned`, `--capture-shop-tile=N`, `--capture-shop-menu` | the shop cursor on an owned tile, its menu open |
| `--capture-pause=N`, `--capture-restart=N` | toggles pause, restarts, at second N |
| `--capture-zoom=N`, `--capture-margin=N` | camera framing |

What each number is: `_describe_state()` in `scenes/main.gd`, which names them in the same
order, with a comment on every counter.
Three have to be above zero before a build goes to anybody else: `spawns`, `scrap` and
`blasts`. See *A model the view never wires*.

## Layout

```
core/      pure logic: no Node, no SceneTree, no autoload
  data/       schemas of the .tres files
  effects/    effects and statuses; library/ holds the families
  enums/      append-only
  events/     what hooks carry
  managers/   stats, counters, effects, statuses, items, shop, waves, random
  models/     entity, weapon, run, world, crowd, blasts
  weapons/    firing, spread, targeting, swings
  waves/      wave table, spawn patterns, arrivals
  behaviors/  how enemies move
scenes/    the view: nodes, physics, drawing, input, UI
content/   authored .tres files and locale/en.po; old/ holds the weapons, items and
           characters not gone through yet (docs/builds.md)
art/       pictures the game loads, written by generators
output/    the generators and previews; Godot does not import it
tests/     four headless suites
tools/     validator, weapon builder, simulations, capture
docs/      see the table above
```

`core/` never imports a Node or an autoload; there are no autoloads. That is what lets it be
tested headless. `scenes/` depends on `core/`, never the reverse.

## Rules that break things when ignored

**Enums are append-only.** They are stored in `.tres` files as numbers.

**Managers hold no reference to their owner.** `host` is an argument. `RefCounted` has no
cycle collector.

**No effect keeps an `EventPayload`.** It closes a reference cycle. Copy what you need or use
a `WeakRef`.

**Runtime state never sits on a resource.** Godot shares every `.tres`. An effect's state is
in `EffectInstance.state`, an enemy's in `MovementState`.

**A model the view never wires fails silently.** `core/` asks for things through signals of
`EntityModel`, and `main.gd._watch(model)` is the one place that connects them:

| signal | lost when nobody listens |
|---|---|
| `spawn_requested` | every drop and every hatched enemy, so all income |
| `fuse_lit` | every blast with a fuse, damage included |
| `zone_laid` | every puddle after its first hit |
| `blast_resolved`, `arc_struck`, `damage_landed` | the picture only |

Whoever builds models in a new place (another scene, a loaded save) must call `_watch`. No
test can catch that. A new signal goes into this table.

**`world_position` is written by the view**, in `Actor._publish_position()` only, and read by
`core/`.

**Readiness goes through `RunModel.set_player_ready()`**, never through `ShopManager`.

**No comments in `project.godot`.** The editor deletes them.

**GDScript**: `_get` is reserved. `:=` cannot infer from a `Dictionary`, `get_script()` or
`weakref()`. Lambdas capture by value; use a one-element array to write out of one. Godot's
own properties (`scale`, `visible`, `name`) must not be shadowed.

**Writing files from PowerShell**: `Set-Content -Encoding utf8` adds a BOM, which breaks
`.tres` files. Use `[System.IO.File]::WriteAllText` with `UTF8Encoding($false)`.

## How it works

### Models, effects, statuses

- **One `EntityModel` for everything**: players, enemies, the arena, the run. Only weapons
  have a model of their own.
- **Hooks are notifications or pipelines.** A notification says something happened. A
  pipeline lets effects change what is about to happen, in order of priority. All are in
  `core/enums/hooks.gd`.
- **`StatsManager` records the source of every modifier**, so that exactly what one thing
  added can be taken away. A live value is replaced in one step
  (`replace_from_source`), never adjusted.
- **Counters are not stats.** Money is a counter; nothing multiplies it.
- **Effects are families.** `EffectOnEvent` holds every occasion and its subclasses what
  happens. "On X, do Y" is a `.tres`; a new X is one line in the base.
- **A weapon's own effects** go through `EntityModel.notify_through(weapon, hook, event)`. They
  hear of a hit on whoever holds the weapon and of a heal too, and `EffectInstance.weapon` says which it is.
  What they gave the holder ends with the weapon (`EntityModel.let_go`, called as its node leaves).
- `ON_TICK` fires every frame, so an effect on it must give the same result when run twice.
- An effect that reads a stat needs `max_steps`, or two of them feed each other for ever.
- **Text shown to the player is derived** from the numbers by `EntryLines` and `describe()`.
  Only names, stat descriptions and character descriptions are written by hand, in `en.po`.
  A character description speaks to the player as "you", never of the character as "it".

| status | how it lands | how it grows | how it ends |
|---|---|---|---|
| bleed | easily, 25-50% from a weapon, 10% from an item | 10 stacks | 5 ticks, refreshed |
| burn | always from a fire weapon | one stack, stronger with Elemental and Burn Damage | 5 ticks; jumps from a corpse to another |
| poison | rarely, 3-30% | 99 doses | never |
| slow | by item | - | on a timer |
| shock | by weapon | - | 0.6 s of almost no movement, then 2 s without another (`rest_time`) |
| corrode | by weapon | 5 stacks of -5 armour | on a timer |

A status takes its numbers from whoever applied it, at that moment. When two players put the same
one on an enemy, the stronger owns it (`StatusEffect.strength_from`): their damage, pace and
credit stay, and the weaker one still adds stacks and refreshes it. A cap stops a pile from
growing and never cuts down what a partner built up. The chance to apply one
belongs to the hit: an item without a base chance grants none.

### Damage

- Dodge first, at most 60%. Then armour takes `armor / (armor + 15)` of what is left.
- Damage lands in whole points, rounded down once at the end, at least 1. Numbers in this
  game are small on purpose, so that one more point can save a hit.
- **A player has about 20 HP and is hit for 1 to 3**, so on a player what armour leaves over a
  whole point is the chance of one more, rolled on its own stream (`RunRandom.Stream.ARMOR`).
  2 damage at 5 armour is 1, and half the time 2. A hit may be brought to 0: it is then
  `blocked`, and still counts as a hit taken for whatever answers one.
- Max HP is whole (`StatTypes.WHOLE`), rounded down. A share of it, for standing up again, is
  rounded up.
- One crit roll per shot, shared by all its pellets and everything it goes through.
- Dodge, lifesteal and on-hit effects answer hits, not status ticks. Lifesteal is the chance
  that a hit heals 1 HP. A rack lands about ten hits a second, so 1% is a lot.
- One point of HP_REGEN heals 1 HP every 20 seconds, one whole HP at a time.
- An explosion is a shot: it crits, meets armour and earns kills like any other. One set off
  by a bullet takes over the bullet's crit, and one of a weapon takes the `share` of a stat that
  the weapon takes.
- **A holder's stats reach their weapons only through `WeaponModel.combined_stat()`.**
  `StatTypes.NEUTRALS` says whether they add or multiply. `damage_scaling` and
  `stat_inheritance` on the weapon say how much counts, from any stat.
- LUCK and HARVESTING are read by nothing yet.

### Weapons

A weapon is a firing pattern (when), a delivery (what), a spread (how many) and a target
selector (at whom). A new one is usually a new combination and one line in
`tools/weapon_families.gd`.

| delivery | what it is |
|---|---|
| PROJECTILE | something that flies; homing, bouncing, splitting and bursting are fields of the shot |
| MELEE_SWEEP | a blow in one of the motions of `SwingPattern` |
| BEAM | hits along a line at once |
| SUMMON | sets down a machine that stands, follows or hunts |
| GROUND_STRIKE | a blast at the target or round the wielder |
| ORBIT | blades that circle the wielder; nothing for sale uses it |

- **Whom a weapon hits follows from its wielder** (`Actor._join_faction`), so enemies use the
  same weapons.
- A shot leaves the end of the drawn barrel and ends at the weapon's range.
- **A bounce** goes to a random enemy anywhere in the arena (`Ricochet`), at full damage and
  without a range. BOUNCE_SEEK and BOUNCE_KEEP are the chances of the nearest one and of not
  using it up.
- **A shot uses up its piercing first**, then its bounces. `DamageEvent.pierced` and
  `pierces_left` say where in the line a hit was; `pierces_left` is -1 for a blow, a blast and
  a jump of lightning. A bounce may add piercing for what comes after it
  (`ImpactEvent.pierce_after_bounce`). A crit may add piercing to its own shot (`ShotSnapshot.extra_pierce`). No
  shot grows past double (`ProjectileData.MOST_RETAINED`).
- A hit that kills leaves `DamageEvent.excess`, what the kill did not need. Passed on, it is
  `echoed` and `settled`: the attacker's effects have changed that number already.
- An effect may turn a shot back once at the end of its range (`ON_RANGE_END`), if
  `ProjectileData.can_turn_back()`: never one that homes, bursts or lies down where it ends.
- `DamageEvent.is_blow()` is what is struck by hand, and never a shot that a blow lets go nor
  the blast it brings up from the floor.
- An arc of lightning is `DamageEvent.is_arc`: a jump of `EffectChain`, or an elemental
  `EffectDamageOnEvent` that picks its own `targets`. ARC_TARGETS adds to both.
- `DamageEvent.from_blast` marks what goes off with a radius. `ON_BLAST` tells whoever set it off,
  once and not for every pulse of a puddle; an effect that repeats a blast marks it `echoed`.
- A blow belongs to one target and never jumps to another. Melee motions stay small. It can
  throw one shot as it lands (`WeaponData.thrown`), at somebody else or straight ahead
  (`thrown_ahead`).
- A creature's weapon sits at the point its `Armament` gives.
- A machine's weapon is wielded by the player: kills, crits and items are theirs. Its damage grows
  with ENGINEERING alone (the old Zap Drone still takes ELEMENTAL_DAMAGE), its pace with MACHINE_SPEED on top of ATTACK_SPEED. MACHINE_COUNT is one
  more from every weapon that sets them down (`SummonData.most_alive`), so it multiplies with six.
- `FiringChannel` ignores ATTACK_SPEED, so nothing for sale uses it.
- All gun rounds, flashes and sparks are drawn by `BrassArt`.

### The run

- **A wave starts on full health.** Nothing heals in the shop.
- **What death means is a setting**, `RunModel.death_rule`. By default a downed player stands
  up when the shop opens, and keeps their money and items either way.
- **Enemies dig out of the ground** (`SpawnBurrow`): a mound warns for 1.5 s, 350 to 800
  from a player. Standing on it pushes it back down. Every pattern keeps a distance from
  every player, for every member of a group.
- **Enemies drop scrap**, and what is not collected before the wave ends is lost. Each piece
  pays the next living player in turn, whoever picked it up.
- **`core/` asks, the view builds.** `EntityModel.request_spawn` sends data, `main.gd` turns
  it into nodes.
- **All randomness comes from `RunRandom`**, one stream per concern. Cosmetic rolls use
  VISUALS. `run_seed` 0 draws a new seed; a fixed one repeats the run.
- **Restart rebuilds the run, not the tree.** The lobby keeps who plays and as whom.

### Shop

- One shop per player, each on its own random stream.
- Weapons and items are the same transaction (`ShopEntryData`). Every price goes through
  `CALCULATE_PRICE`, rerolls too, which is how a character can pay with a stat.
- The share of weapons among offers is authored, and so are tier weights. A weight of zero
  or less means "not yet".
- Four weapon offers in ten come from a family already carried.
- An item names the classes of its build in `tags`, as a weapon does. Inside its tier it is
  likelier with every weapon held of its best class (`ShopData.class_item_step`, `_most`). It
  does not count towards the class.
- Merging is the player's decision; only a purchase onto a full rack merges by itself.
- Class bonuses are recomputed from the current count, never adjusted.
- Number of offers and of weapon slots are stats.
- An item with `max_copies` leaves a player's shop once they hold that many.
- A refund is not earnings: `CURRENCY_EARNED` does not move.

### Players and screens

- A player owns a device (`PlayerInput`), for walking and for menus. One device, one player.
- A device is polled once a frame, inside `PlayerInput`.
- Join order is player order: the corner, the colour and the shop panel follow from it.
- Godot's focus system is not used: it has one focus, and four people need four.
- Character select is one rack with a cursor each. Confirming freezes a cursor; START waits
  for everybody.
- Pause is one menu for all, on any device, and is also the run-over screen.
- The shop and the lobby shrink text to fit; nothing on a card scrolls.

### Movement and crowds

- A behaviour returns a direction whose length is a share of the speed. Zero means stand.
- Players collide with nothing. Enemies push each other apart (`CrowdSolver`); physics is not
  used, because it makes them slide under each other.
- **A whole body stays on the floor** (`WorldModel.clamp_body`, `EntityData.footprint`), its
  feet and sides off the walls. At the top it stands in front of the wall. A body counts at
  most 16 wider than its collider, or nothing could touch a player in a corner.
- An enemy faces where it means to go, and turns only once the new direction holds.

### Drawing

- Base resolution 1920 x 1080, fullscreen, 16:9 kept. One world unit is one pixel at zoom 1.
  The arena is 2048 x 1536. How big things look is the camera's zoom, never a rescaling of
  content.
- Layers by `z_index`: pickups 0, enemies 1, flashes 2, shots 5, players 10, front wall props
  15, damage numbers 20. Enemies are sorted by depth.
- **Bought items show on the robot** (`AppearanceData.wearing`), one to a slot, the last bought.
  The look is put together again from what is held, never changed in place.
- A robot is separate parts (`AppearanceData`), a creature is a flipbook that advances with
  distance (`FlipbookData`), or a body with a separate head (`LayeredFlipbookData`).
- Only the floor in use is loaded: `WorldData.floor_paths` holds paths. A floor brings its
  own mounds and wall.
- `ArenaWallsData.arrange()` lays the wall from the run's seed. Bottom and side props may
  hide a player, the user's wish. The camera shows 64 units of it.
- Damage numbers: colour says what dealt it, size says crit.
- **Statuses show on the enemy** (`StatusMarks`): blue all over is slow, flames on the back burn,
  bubbles poison, lightning round the body shock. Bleeding is on the floor (`BloodMarks`): a smear
  behind who walks, a puddle under who stands, one draw for the whole arena. Corrode shows nowhere;
  the user decides about a mark.
- No health bars over enemies.

## Temporary things

- `content/characters/unarmed.tres`, a character that cannot die, for looking at crowds. The
  validator warns that nothing uses it; that warning is expected.
- `test_character` with its bleed items is what `main.tscn` uses when started without the
  lobby.
