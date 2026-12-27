# boxbot-riot

Local co-op horde survivor in the vein of Brotato. Godot 4.7.1, 2D, targeting
Steam. Up to 4 players share one screen (Steam Remote Play Together handles
"online"), so there is **no networking** — one process, one game state.

**Language: all code, comments, identifiers, UI strings and content keys in
ENGLISH.** The user converses in Polish; the codebase does not. This was broken
once by eight shop UI strings, so `validate_content.gd` now fails on any
non-ASCII character in `core/`, `scenes/`, `tools/` or `tests/`. That guard is
half of the rule - it catches accented words and misses unaccented ones - but it
is the half that also breaks fonts and encodings.

**Documents, content and art sources are English too** - `CLAUDE.md`,
`AGENTS.md`, `docs/`, `content/` and `output/`. These may use typographic
characters (an em dash, a multiplication sign), so the validator does not demand
ASCII there; it fails on the letters only Polish has. `AGENTS.md` and
`docs/ENEMY_ART_GUIDE.md` were written in Polish, and so was the robot slot map
in `output/robot_base/`, before this existed.

**Every file and folder name under `art/`, `content/` and `output/` is
snake_case**, and the validator fails anything else. Generators had started
writing `walk-side-wave.png` beside `hand_back.png`, and a name is the one part
of an asset every reference repeats.

---

## How to run things

Godot lives at `C:\Godot\Godot_v4.7.1-stable_win64_console.exe`.

**A fresh clone needs two installs and nothing else.** Godot 4.7.1 for the game,
tests and validator - the first `--import` below rebuilds `.godot/`, which is
gitignored. And, only to re-run the art generators, Node.js 24.19.0 and FFmpeg
on `PATH`, then `npm ci` inside `output/` - the pinned packages live in
`output/package.json` and `output/package-lock.json`. Why there and not at the
root, and the exact versions, are under *The toolchain* in
`docs/ENEMY_ART_GUIDE.md`.

**Untracked is not ignored.** Everything a generator needs - its own script,
`output/enemies/gif_filter.cjs`, `output/enemies/palettes/loess.cjs` - is an
ordinary repo file, and a generator committed without them does not run on a
clone. Commit them together.

```bash
# tests — 3198 assertions across four suites, no editor, no game window
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tests/core_test.gd
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tests/run_test.gd
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tests/weapon_test.gd
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tests/effect_test.gd

# content validator — catches broken .tres references, exits non-zero
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tools/validate_content.gd

# import after adding scripts (builds the global class cache; .godot/ is gitignored)
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --import

# balance simulations - whole runs played by a bot, ranked; --list only counts them
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tools/simulate.gd -- --group=weapons --seeds=10

# play it
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --path .
```

### Verifying visual behaviour without eyes

The scene layer cannot be unit tested, so it is verified by **instrumented
capture runs**: the game screenshots itself and prints the model state from the
same frame. Read the PNGs directly — a picture alone cannot say whether a wrong
position came from logic or drawing, and numbers alone cannot show a sprite
behind the floor.

```bash
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --path . -- --capture --capture-dir=<abs path> \
  --capture-shots=8 --capture-interval=0.2 --capture-delay=5.0 [--capture-players=N] \
  [--capture-still | --capture-circle | --capture-scatter | --capture-downed]
```

Create the output directory first or `save_png` fails with error 7.

**Never pipe a capture into `Select-Object -First N` in PowerShell.** Once it has
its N lines it stops the pipeline, which KILLS the game mid-run: the process exits
with 255 and every shot after that line is simply missing, with no error saying
why. Collect the output whole (`| Out-String`) and filter afterwards.

**The game starts FULLSCREEN; a capture run does not.** `window/size/mode=3` in
`project.godot`, and `DebugCapture.keep_windowed_when_capturing()` - called from
the `_ready` of both `lobby.gd` and `main.gd`, since either can be launched -
puts any `--capture` run back in a 1280x720 window, so a measurement does not
take over the screen and every PNG stays the same size. Leaving fullscreen does
NOT restore the window override on its own (the shots came out 1210x681), which
is why the size is set explicitly.

**The game starts on `lobby.tscn` now, and `--capture` starts the run from
there.** A scripted run has nobody to press SPACE, so without that every capture
command in this file would sit in the lobby for ever. `--capture-players=N`
fills the roster (keyboard first, then pads in order) and the run begins at
once. `--capture-lobby` fills it and STAYS, which is the only way the join
screen gets photographed.

`main.tscn` is still directly launchable and nothing here requires a lobby:

```bash
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --path . res://scenes/main.tscn -- --capture ...
```

Launched that way it falls back to its own `player_count` export and restarts
with `reload_current_scene()`. Both paths are verified; if one of them breaks,
the difference is whether anything is connected to `main.gd`'s
`restart_requested`.

The scripted modes exist because the interesting states are hard to reach by
accident:

| mode | what it is for |
|---|---|
| `--capture-still` | the only way to observe contact damage — enemies never catch a running player |
| `--capture-circle` | a tight circle keeps the player inside the swarm, which is what exposes missing separation |
| `--capture-scatter` | drives players to opposite corners to check the camera holds all of them |
| `--capture-downed` | player 0 stands and dies while the rest kite in a WIDE circle and live — the only way to photograph one player down while the run continues |
| `--capture-pause=N` | toggles the pause menu, which no scripted player can press START for; repeat it to resume |
| `--capture-restart=N` | restarts the run, and photographs the result into `after_restart/` |
| `--capture-lobby` | holds the lobby open with the roster filled, instead of starting the run |
| `--capture-select=a,b,c` | puts player N on catalogue entry N, in the lobby and therefore in the run |
| `--capture-confirmed` | locks every lobby player in, which is the only way the confirmed cursors and the START line are photographed |
| `--capture-grid=CxR` | overrides the rack's columns and visible rows, so M x N is A/B-able one variable at a time |
| `--capture-roster=N` | builds N throwaway characters, so the rack can be photographed at fifty before fifty are authored |
| `--capture-shop-menu` | parks the cursor on the owned strip AND opens the tile menu on it |
| `--capture-shop-tile=N` | parks it on the Nth owned tile, so an ITEM can be read and not only the first weapon |
| `--capture-chase` | walks every player straight at the nearest ARMED enemy - the one thing a melee player does, and the only way to ask whether a skirmisher can be caught |
| `--capture-item=res://...` | hands every player that item before the first wave, so an item's BEHAVIOUR can be observed at all |
| `--capture-wave=N` | starts the run at wave N, with wave N's budget, curve and roster |

`--capture-select` STEPS the selection one nudge at a time rather than assigning
it, for the same reason `--capture-pause` calls `request_toggle()`: a capture
that reaches a state by a route no player has verifies nothing about the route
players take. Without it a capture can only ever photograph the DEFAULT picks,
and "everybody is on something different" would be indistinguishable from
"nobody can change chassis at all".

Both capture state lines name the chassis rather than its index — the lobby's as
`characters=["CHAR_RIVETER", ...]` and the run's as `p0=CHAR_BULWARK(...)`.
Four players on four characters and four players on the same character are the
same picture (four boxes), so only the numbers can tell them apart.

`--capture-intermission=N` holds the shop phase open (four seconds is not long
enough to photograph) and `--capture-shop-owned` parks every shop cursor on the
owned strip. The second one exists because **a UI state that needs input cannot
otherwise be photographed at all**, which is a real hole in how this repo
verifies the scene layer — every selected, hovered or focused state is invisible
to a capture run until something can put the cursor there.

`--capture-item` and `--capture-wave` close the same hole one layer down, and
both were added because area damage could not otherwise be photographed at all:

- When twenty-six items were authored, NOT ONE of their behaviours was observable
  in a run, because the only way to hold an item is to buy it and a scripted
  player never presses anything. `--capture-item` grants it through
  `model.add_item`, the same door the shop uses, so what is photographed is an
  item being held rather than a special case pretending to be one.
- Everything authored past wave 3 was equally unreachable: a capture would have
  to play for minutes, with nobody at the controls. `--capture-wave=N` sets
  `run.wave_number` before the first `start_wave()`, so the run BEGINS at N.

`--capture-chase` prefers whatever is SHOOTING over whatever is closest, which
is what a player harassed by a skirmisher actually does; walking at the nearest
swarmling would measure the swarmling. Note what it CANNOT measure: it re-aims
every frame and ignores incoming fire, so it sticks to its prey whatever the
prey's retreat speed is. It answers "is this catchable at all", not "does the
chase feel fair".

The state line carries several measurements that exist because a screenshot
cannot show any of them. `enemies=T/A` splits the total from the ARMED, and
`shots=T/I/C` splits every projectile from the INCOMING ones, and those from the
ones still CHARGING at a muzzle - one number for both was useless the first time
somebody said the screen was full of acid, because a player circling a horde
puts up dozens of its own, and a charge lasts a second, so a frame between two
of them shows the same empty horn gap as a build where nothing charges. `scrap=N/M` is how many pickups are lying about against how many have been walked
over - the number that says whether the loop works, because scrap nobody collects
is currency the run silently never paid out. `spawns=N/M` is how many spawn
requests were drained and how many entities they
put down - a hive is otherwise indistinguishable from an ordinary wave arrival,
because both simply make the enemy count climb. `gap=` is the smallest distance
between any two enemies, which is the one number
that says whether a crowd is a crowd or a blob. `gun=` is the distance to the
nearest thing that shoots, which is a different question from the nearest thing
at all: a melee player standing in a crowd reads 0 while the skirmisher actually
killing them sits 200 units away. `drift` is the largest gap between where an actor is and where its
model says it is — see `world_position`, which nothing wrote for five branches.
`blasts=N/M` is how many explosions have gone off and how many things they
caught between them: an explosion lasts a third of a second, so a frame taken
between two of them is indistinguishable from a build where nothing explodes.
`fuses=L/B` is how many blast fuses have been lit and how many are burning in
that frame - a warning that lasts 0.6 s is as easy to miss as the blast.
`turns=R/F` is how often enemy pictures mirror - R turns per enemy per second
since the last line, F the running count of FLICKERS, a turn straight back
within 0.3 s - and `misdrawn=` is how many overlapping enemy pairs are drawn in
the wrong depth order. A single PNG can show neither: a flicker happens between
two shots, and a wrong order looks like a perfectly ordinary overlap.
`defl=` is the running count of frames in which an enemy was turned more than
~20 degrees aside by another body - the slide of one bug round another, which
likewise never lands in a screenshot. It reads 0 since enemies stopped
colliding physically, and anything raising it again is a body that has started
to. `deep=` is how many enemy pairs sit more than halfway inside each other,
which says how MANY pairs are as bad as the one `gap=` reports. `charge=N/W/D`
is how many chargers are on the field, how many are standing in their wind-up
and how many are mid-dash - both phases last under a second, so only a number
from the same frame can say which a screenshot caught. `clips=N[sheet counts]movedM` is how many enemies are in an attack clip now,
how many of each clip the living ones have started, and the furthest one moved
inside one - a clip lasts a second and a picture cannot say which played or
whether the body stood. `hatched=N/L` is how many larvae have HATCHED and how
many are still alive and waiting to - a hatch otherwise looks like any other
arrival in the enemy count. `idles=[name:N,...]` is how many living enemies
wear each look their kind may be born with - three larvae on three idles and
three on one are the same picture. `shy=N/F/D` is how many skittish creatures
are on the field, how many are fleeing and their average distance to their
player - one that keeps away and one that has not arrived yet look alike.
`drift=N/P/D` is how many meanderers are on the field, how many stand in a
pause and their average distance to their player - it should fall, slowly.
`wander=N/D` is how many
wanderers are on the field and their average distance to their player - a
chaser's closes to nothing, a wanderer's should not. `burrows=N/D/R/S` is how
many mounds are digging now, how many have been dug, how many let a
creature out and how many were SMOTHERED by a player standing on them - a
mound lasts a second, and one nobody listens to lets nothing out, which only
R falling behind D shows. `tossed=F/T/L` is the same question for a throw
(SpawnToss): how many creatures are in the air now, how many were thrown and
how many landed - one in the air is only a picture, and L falling behind T is
the only sign that nothing ever comes down.

`--capture-pause=N` asks for the pause menu N seconds in, and `--capture-restart=N`
restarts the run at N seconds. Both close that same hole for the pause screen.
Two things about them are load-bearing rather than incidental:

- `--capture-pause` calls `PauseScreen.request_toggle()`, **not `open()`**, so it
  goes through the same gate the button does. Pointed at the shop phase it
  photographs a shop, because that is what the button would do there. A
  verification path that skips the gate verifies nothing.
- It TOGGLES and may be repeated: `--capture-pause=5 --capture-pause=8.2` pauses
  and then resumes. One entry alone freezes the run and every later shot reads
  the same numbers, which proves nothing about getting going again.
- The restarted pass writes into `<capture-dir>/after_restart/` rather than over
  the first pass. The two sets of PNGs ARE the evidence, so one overwriting the
  other destroys the measurement it was taken for. The restart also fires once
  per process — the reloaded scene reads the same command line, and without a
  static guard it reloads for ever.

Reaching the shop at all needs players who survive wave one, so a shop capture
is `--capture-players=2 --capture-downed --capture-intermission=N`. The default
scripted walk pins the player in a corner and dies at about wave second 16.

`--capture-zoom=N` and `--capture-margin=N` override `ArenaCamera` so framing
can be A/B'd with one variable changed. Note `group_margin` caps how far
`default_zoom` can actually go: a solo player cannot exceed
`viewport_height / (group_margin * 2)`, which is ~1.04 at the authored 520.

`--capture-downed` turns at 0.55 rad/s rather than 1.6 on purpose: speed divided
by turn rate is the radius, and at 1.6 the survivors trace a ~137-unit circle,
stay inside the horde and die before the wave can end. Nothing is then observed.

---

### Previewing a look BEFORE it goes into the game

When the user wants to judge how something LOOKS - an attack's warning, a
colour, a thickness, two shapes side by side - it is shown to them first and
put into the game only after they pick. The cycle:

1. The user says what they want to see.
2. The variants are written into a PREVIEW SCRIPT, not into `content/` or
   `scenes/`. The script lives OUTSIDE the project, in the session scratchpad,
   so the repo is untouched and `git status` stays clean.
3. It runs with the project as its data source and the game's own drawing
   code: `Godot --path . --script <abs path to script>`, a `SceneTree` script
   that loads the real `.tres` files and calls the same view helpers the game
   does (e.g. `FuseWarning.draw_flat_mark()` for a stroked mark). A
   preview that redraws things its own way previews nothing.
4. Either a still - save `root.get_texture().get_image()` after
   `RenderingServer.frame_post_draw`, cropped to what was drawn, because the
   window comes up at 1920x1080 whatever `root.size` says - or a WINDOW
   looping the animation (fuse filling, then the cut) with the variants side
   by side and labelled, for the user to watch. There is no GIF tool on this
   machine's shell and Godot does not write GIFs, so motion is shown live.
5. Only the variant the user picks is moved into the game, then tests,
   validator and a real capture run, as for any change.

If they like none of it, nothing in the game has changed; the script stays in
the scratchpad or is deleted. A variant needing something the game cannot draw
yet (a texture instead of strokes, a glow, particles) may be shown in the
preview at once, but putting it into the game is real work and is asked about
first. A preview script moves into `tools/` only if the user wants to keep it.

The first one drew the Reaperclaw beside both of its marks, half-filled and
full, at true scale - `reaperclaw_marks.png`, made for the user to redesign the
marks from.

## Architecture

```
core/        pure logic — RefCounted, ZERO Node/SceneTree/autoload dependencies
  enums/     StatTypes, CounterTypes, Hooks, WorldTypes (shape, phase, FACTION),
             RunTypes (APPEND-ONLY)
  data/      .tres schemas: AppearanceData (a body drawn as floating parts -
             torso, two walking feet, a hand at each weapon - and the gait
             math), FlipbookData (a body drawn as ONE picture cycling through
             frames by distance - a creature with painted legs),
             FloorData (an arena floor and the mounds dug out of it),
             LayeredFlipbookData (a BODY and a HEAD on one walk clock, the
             head swapping to an attack sheet while it fires), Armament (one
             weapon a creature carries and the point on its body it sits
             at), BlastData (one area attack: how far, how hard,
             whose side), BeamData, OrbitData, SummonData (what a weapon is
             when it is not a gun), PickupData (what a corpse leaves on the floor),
             ShopEntryData (the base every purchasable shares),
             EntityData, CharacterData, CharacterSet (the roster a lobby offers),
             EnemyData, WeaponData, WeaponLook (a held weapon's
             picture, where the fist closes on it and where a shot leaves), ItemData,
             StatScaling (which stat feeds a weapon, and how much),
             WeaponClassData/Tier/Set (tags and what holding several is worth)
  effects/   DynamicEffect base, EffectInstance, StatusEffect, library/
             (statuses carry StatusScaling: which stat feeds which axis)
  events/    EventPayload and its subclasses
  managers/  StatsManager, CounterManager, EffectDispatcher, StatusManager,
             ItemsManager, WaveDirector, RunRandom, WorldOverrides,
             ShopManager (+ ShopOffer), WorldCensus
  models/    EntityModel, WorldModel, WeaponModel, RunModel, PlayerRoster,
             GridCursor (where a nudge lands in an M x N rack),
             BlastFuse (a blast lit and not yet gone off), BlastZone (one
             that stays: a puddle, a cloud)
  weapons/   FiringPattern*, SpreadPattern*, TargetSelector*, SwingPattern,
             WeaponFormation (where a player's weapons float)
  waves/     WaveTable, WaveEntry, WaveModifier, SpawnPattern* + SpawnGroup,
             SpawnRequest (core/ asking the world for entities it cannot build),
             BurrowArrival (a creature digging out, and when it is out),
             TossArrival (a creature thrown on an arc, and when it is down)
  behaviors/ MovementBehavior, ChaseBehavior, KeepDistanceBehavior (walk in,
             hold or circle, flee), ChargeBehavior (stop, then dash),
             WanderBehavior (ignore the player, cross the arena),
             InterceptBehavior (a spot beside the player, run ahead),
             SkittishBehavior (stroll, rest, run from the player),
             MeanderBehavior (veering straight legs towards the player),
             MovementState (what ONE enemy's movement remembers)
scenes/      the view — nodes, physics, rendering
  lobby.gd   the scene the game STARTS on; owns the roster and builds the run
  ui/        Hud, PlayerPanel, PlayerPalette, ShopScreen, ShopPanel, ShopLayout
             (where a panel puts things, and what a nudge lands on),
             EntryLines (what a card says), StatIcons (what a stat looks
             like), CardCanvas (the palette, font and card drawing the shop
             and the lobby share), PauseScreen, JoinView
  actors/    Actor, Character, Enemy, Weapon, WeaponMount, Summon (a turret, a
             drone or a rover), RobotFigure (how a
             chassis is drawn, in the arena and on a screen alike)
  input/     PlayerInput (device binding, movement + menus),
             DeviceJoiner (watches devices that have NOT joined)
  effects/   BrassArt - the shapes of a gun's round, flash and hit;
             ImpactSpark - where a gun's shot landed; ShotTrail - the
             tail it leaves in the air; BlastFlash - what an explosion is DRAWN as, and the only view-side
             thing that knows a blast happened; FuseWarning - a lit fuse's
             warning (a corpse's death clips, a strike's mark) and the clock
             that burns it down; BurrowMark - the mound a creature digs
             out of, which lets it out on the release frame; TossMark -
             a creature in the air, which lands it where its shadow is;
             BeamFlash - a beam or an arc that has already hit; ZoneMark - a
             puddle on the floor and the clock that dries it up
  pickups/   Pickup - scrap lying on the floor, magnetised by PICKUP_RANGE
art/         game-ready textures, made from generated sources by
             tools/prepare_art.gd (robots/base: body, foot, hand_back; hand_trigger and
             hand_support are drawn by output/robot_base/hands/draw.cjs;
             enemies/scuttleback: one sixteen-frame walk sheet,
             enemies/archback: one 24-frame crawl,
             enemies/shinglehide: one 14-frame walk,
             enemies/vaultshell: one 16-frame walk,
             enemies/sicklewing: one 16-frame flight loop,
             enemies/shieldbrow: one 16-frame walk,
             enemies/lyrehorn: a 16-frame body walk, a 16-frame idle head and
             a 35-frame attacking head, placed by layers.json (rendered by
             output/enemies/lyrehorn/layers.cjs),
             enemies/grub: three idles (80, 80 and 120 frames, one picked
             at birth), a 24-frame walk kept for going back to, and a
             40-frame hatch clip,
             enemies/burstback: a 16-frame walk and two death clips
             (12-frame fuse, 14-frame embers),
             enemies/spinecaster: a 16-frame walk plus two timed attack sheets (26-frame volley and 36-frame burst, played as attack clips),
             enemies/ironbloom: one 16-frame walk,
             enemies/reaperclaw: one 16-frame glide,
             enemies/broodweaver: one 32-frame walk,
             enemies/silkpod: a 64-frame idle and a 24-frame hatch clip,
             enemies/silkfang: one 16-frame walk,
             enemies/stiltfang: one 24-frame walk,
             all fifteen rendered there directly by output/enemies/<species>/draw.cjs;
             floors: eight arena floors, one image each, by
             output/floors/desert/draw.cjs [palette], and beside each
             its five 30-frame mound clips, by
             output/enemies/spawn_mounds/draw.cjs [floor];
             weapons: a folder a family, by output/weapons/<family>/draw.cjs)
output/      art SOURCES and previews: generators, full drawings, GIFs,
             palettes. Holds a .gdignore, so Godot never imports it and it
             never ships. package.json pins the generators' Node packages;
             `npm ci` there installs them into node_modules/ (gitignored). docs/ENEMY_ART_GUIDE.md says how a species is made.
             enemies/lineup.cjs draws every species beside the robot into
             enemies/lineup.png, and all of them walking, three to a row,
             into enemies/lineup.gif (the one to send to people), reading
             every number from content/. A sheet that cannot grow in the game
             may leave a denser copy for the lineup alone,
             <sheet>_lineup.png beside its drawing - the Silkpod's idle,
             64 frames already 15,360 px wide. weapons/lineup.cjs does the same for the
             weapons, in the robot's hand.
content/     authored .tres: appearances/ (robot_base, worn by every
             character), characters/ (61 + the set that lists them,
             plus test_character, which is main.tscn's own fallback),
             enemies/ (sixteen species), weapons/ (120 families x 4
             tiers, generated, + classes/), weapon_looks/ (generated), items, projectiles, pickups/ (three tiers of
             scrap), waves, worlds, spawn/ (patterns), shop/ (pool and rules),
             locale/en.po (every authored key, loaded by project.godot),
             stats/ (StatMetadata + the StatSheet reading order),
             statuses/ (bleed, poison, burn, slow)
tests/       headless suites
tools/       simulate.gd (balance simulations) and simulated_run.gd (one run of
             them), weapon_families.gd (every weapon for sale, one line each)
             and build_weapons.gd (which writes them), validate_content.gd, debug_capture.gd, prepare_art.gd (trim,
             de-haze and downscale a generated image into art/)
docs/        weapon_list.md, item_list.md, character_list.md, enemy_list.md - the lists
             the .tres files were built from, and what each exposed as missing
```

**`core/` must never import a Node or touch an autoload.** That constraint is
the entire reason the logic can be tested headless, and every hour of test
coverage depends on it. `Vector2` and other built-in types are fine.

---

## Load-bearing decisions (do not casually undo these)

**One `EntityModel` for everything** — player, enemy, boss, weapon, projectile
owner, arena, run. There is deliberately no `PlayerModel`/`EnemyModel`: once
currency moved into counters, nothing distinguished them except input vs AI,
which is a scene concern. `WeaponModel` exists because it has real state (heat,
spin, burst progress).

**Hooks split into NOTIFICATION and PIPELINE.** Notifications say "this
happened" (read-only payload, order irrelevant). Pipelines say "this is about to
happen, change it" (mutable payload, ordered by `priority`). Armor, resistances
and stat-based shop pricing are *not expressible* without pipelines. **All 32
hooks fire**; `ON_STEP` was the last to, and `ON_PICKUP` the last to be added.

(An earlier version of this line was wrong in both numbers. Count
the entries in `Hooks.KINDS` — it has to cover every hook — rather than trusting
the figure written here.)

**Events are objects, not signal argument lists.** Adding a field must not break
two hundred existing effects.

**`StatsManager` records the SOURCE of every modifier.** Without it there is no
way to remove exactly what an expiring status contributed when several overlap
on one stat. Not optional — the status system depends on it.

**Effect runtime state lives in `EffectInstance.state`, never on the resource.**
Godot caches `.tres` globally, so state on the resource leaks between every
holder of the same item.

**Counters are separate from stats.** They must be persisted (stats are
rebuildable from items) and must never be multiplied by a percent modifier.
Currency is a counter: `CURRENCY` is the balance, `CURRENCY_EARNED` the lifetime
tally that "every 500 earned" effects hang on.

**Weapons decompose into four independent axes**, not a class hierarchy:
`FiringPattern` (when) × delivery kind (what) × `SpreadPattern` (how many) ×
`TargetSelector` (at whom). A pistol and a shotgun differ only by swapping
`SpreadSingle` for `SpreadCone(8)`. Heat is an orthogonal layer on
`WeaponModel`, available to every weapon; `heat_per_shot = 0` disables it.

**A WEAPON'S OWN EFFECTS RUN WITH ITS HOLDER AS THE HOST**, through
`EntityModel.notify_through(weapon, hook, event)`, before the holder's own. For
a long time only the holder was told what a hit had caused, so an on-hit effect
authored ON a weapon never fired: the Serrated Drill never made anything bleed
and the Combat Shotgun never healed anybody, with every suite green. A new
notification a weapon could care about goes through that door, and
`_test_a_weapons_own_effects_fire` asserts it on the authored drill.

**SIX DELIVERY KINDS, and everything else is a field.**

| kind | what it is | its data |
|---|---|---|
| PROJECTILE | something that flies | `ProjectileData` |
| MELEE_SWEEP | a blow in one of the motions of `SwingPattern`; with `strikes` it SLAMS where the blow lands | `SwingPattern` |
| BEAM | hits along a line the instant it fires, as many as PIERCING allows | `BeamData` |
| SUMMON | sets down a machine that stands, follows or hunts | `SummonData` |
| GROUND_STRIKE | a blast at the target, or round the wielder (`strikes_at_self`) | `BlastData` |
| ORBIT | blades circling the wielder; the interval is how soon ONE creature may be cut again | `OrbitData` |

- **How a shot flies is on the shot**: homing, coming back, rebounding off the
  arena walls, lying in wait, bursting at the end of its range, pulsing in
  flight, breaking into fragments. They combine; none is a kind of weapon.
- **Damage is kept or lost per creature pierced and per ricochet separately**
  (`damage_retained_on_pierce`, `damage_retained_on_bounce`, above 1 it grows).
  The second was a dead field: a ricochet lost what a pierce loses.
- **Lightning is `EffectChain`**, on any weapon. What it jumps to is an ECHO
  (`DamageEvent.echoed`): it carries statuses and never starts a chain.
- **A blast can LINGER** (`BlastData.linger_time`): a `BlastZone` in core/ hurts
  whoever stands in it on a clock, `ZoneMark` draws it and burns the clock.
- **A push goes through `EntityModel.shove()`**, which the actor takes once a
  frame - `world_position` in reverse. Negative pulls.
- **A summoned machine holds an ordinary weapon whose wielder is the PLAYER**, so
  its kills, crits and items are theirs. It goes when its owner falls, sells the
  weapon or the wave ends.
- **ELEMENTAL is a flag on the weapon** (`WeaponData.elemental`): its own damage
  is ELEMENTAL_DAMAGE, whatever delivers it.
- **`FiringChannel` ignores ATTACK_SPEED**, so nothing for sale uses it; a steady
  jet is a very fast instant weapon.
- Two statuses came with them: SHOCK (a 0.6 s near-stop, a multiplier so a
  speed never reaches 0) and CORRODE (-5 armor a stack, five at most).

**A player OWNS a device; it is not derived from their index.** The old rule
gave player 0 the keyboard plus pad 0 and player N pad N, which cannot express
three pads and one keyboard — the keyboard player and the first pad player
collide on the same slot and move together. `PlayerInput` carries the binding
and answers for BOTH walking and menus, because splitting those produces a
player who can walk but cannot buy. `main.tscn`'s `player_devices` array is now
what the LOBBY injects, and only an authored fallback when the scene is launched
on its own.

**A DEVICE JOINS ONCE, and "only one player on the keyboard" falls out of it.**
`PlayerRoster` has no rule about keyboards, because the keyboard is one device;
the old arrangement needed a special case only because it let player 0 hold the
keyboard AND pad 0 at the same time. Join ORDER is player order, so whoever
presses first is P1 in the lobby, in the corner map, in the shop and in the
palette. Leaving CLOSES THE GAP rather than leaving a hole — every layout
downstream is driven by the player count, and a hole would mean an empty corner
and a shop panel nobody drives.

The rules live in `core/` with no Input and no nodes, which is what lets them be
tested headless; `DeviceJoiner` only watches buttons, and `JoinView` only draws.
`PlayerInput.KEYBOARD` is taken from `PlayerRoster.KEYBOARD_DEVICE` rather than
declared twice, because `scenes/` may depend on `core/` and never the reverse.

**The LOBBY owns the run, not the other way round.** `main.tscn` is instantiated
as a child with `player_count` and `player_devices` injected before
`add_child()` — the same shape `main.gd` already uses to hand a `Character` its
model. A run is never instantiated half-described, which is what makes the
lobby the right home for everything that is decided BEFORE a run and re-decided
between runs: a solo/co-op toggle, character select, run rules.

Solo is deliberately NOT a second code path. It is one entry in the roster, and
the run cannot tell the difference — which is why the toggle, when it arrives,
is a branch in the lobby and nowhere else.

**CHARACTER SELECT CAME BEFORE AUTHORING CHARACTERS**, for exactly the reason
the shop came before weapon content. `main.tscn` held a single `character_data`
export, so a second authored character was reachable only by editing the scene -
the same trap weapons were in when `WeaponMount` owned the list and only
`main.gd` could add one. It is done, and these are the decisions it settled.

**A character is chosen in the LOBBY and injected, exactly as a device is.**
`player_characters` sits beside `player_devices` on `main.tscn`, index-aligned,
and a run the lobby did not compose keeps its authored `character_data` for
every player the array does not name. Same fallback shape, same reason: the run
is never half-described, and `main.tscn` stays independently launchable, which
every capture command here depends on.

**The rules of choosing live in `PlayerRoster`, next to the rules of joining.**
Both are decided before a run and re-decided between runs, and both are
testable headless only while nothing in that file touches Input or a Node. It
is also what makes a restart keep the people AND their chassis - the lobby holds
the roster, and the roster now holds both halves of the answer.

**`selection_changed` is a SEPARATE signal from `changed`, and that is
load-bearing rather than tidy.** The lobby rebuilds its `PlayerInput` list on
`changed`, and it steps selections from inside a loop over that very list. One
signal for both would mutate the array being iterated, sixty times a second, on
the frame somebody nudges a stick.

**Duplicate picks are allowed; the DEFAULT avoids them.** A new player starts at
their seat number and walks forward to the first chassis nobody is on, so four
players and six characters means four different ones with nobody pressing
anything - and two players who both want the tank may still have it. Forbidding
duplicates means inventing answers for a catalogue smaller than the player
count, and "we both want the tank" is not a problem worth code on a shared
couch.

**A seat panel lists what a chassis TRADES, not what it has.** Only stats that
differ from `CharacterSet.baseline` appear, signed and coloured; an unchanged
stat is not drawn at all. Characters are meant to converge on one shared frame -
the same health, the same speed - so "tougher, slower, one weapon fewer" is the
sentence, and six numbers of which four are identical on every chassis is noise
the player reads past every time. Standard Unit therefore says *no trades*.

The comparison is between the authored POOLS, deliberately not between effective
stat values. A holder's PERCENT is applied to their WEAPONS, so Riveter's -15%
RANGED_DAMAGE sits on a base of zero and would compare exactly equal to the
baseline - the sign the player cares about would vanish. BASE and FLAT are
summed (both add, both in the stat's unit) and PERCENT is kept apart (it
scales), which is the same split `WeaponModel` makes.

The baseline is a READING aid and nothing else: every character still carries a
complete stat line and a run is built from that alone, so it can never change
what anybody plays - only what the screen bothers to mention.

*(This replaces an earlier rule that a BASE modifier draws as a bare value and
the slot counts are shown "always, never only when unusual". That was right
while there was no reference point, when hiding an ordinary value would have
left the player unable to tell "no opinion" from "agrees with the default".
A baseline IS that reference point, so the absence of a line now means
something.)*

**The rack is ONE shared grid with four cursors, not four private lists.** The
interesting thing on a couch is seeing what everybody else is hovering, and
duplicate picks are allowed - so cursors NEST, drawn one inside the other, with
their player tabs walking sideways. Stacking them on one corner means the last
one drawn hides the rest, which is exactly the case the tab exists for.

**The rack is M x N, authored, and the tiles are DERIVED from it.** `grid_columns`
and `grid_rows` are exports on the lobby; tile size falls out of them and the
space available, so raising the column count shrinks the tiles instead of
running the row off the screen. The two numbers are different questions - how
many characters exist is content, how many should be readable at a glance is a
layout decision that wants a person's eye - which is why neither is derived from
the roster size.

**A cursor wraps inside its ROW and inside its COLUMN, never across the whole
list.** Right from the end of a row returns to the start of that same row. A
flat wrap reads as the cursor teleporting - press right expecting the row you
are reading and land one row down - which is how somebody loses their place in a
rack of eighty. `GridCursor` holds that arithmetic in `core/`, because the edge
cases are real: a ragged last row wraps among what is actually there, and a
column the last row does not reach wraps one row earlier, or the cursor lands on
an index that is not drawn.

`PlayerRoster` still knows nothing about rows. It takes `select_index()`, the
view supplies the width, and `GridCursor` turns one into the other - so the rack
can be relaid out without a line of core/ changing, and the rule stays testable
without a screen.

**The rack scrolls as ONE viewport, following whoever moved LAST, and only when
that cursor would otherwise be off screen.** Four private viewports would be
four grids, which throws away the only reason the rack is shared. The cost is
real and accepted: a player at the far end can pull the view away from somebody
standing still. A shared screen has to move for somebody, and moving for
whoever just acted is the only rule a player can predict. Every path that moves
a cursor goes through the same follow, capture runs included, or a capture
photographs a cursor on a row the rack is not showing.

**Confirming FREEZES a cursor, and that is why it is worth a flag.** Without it
somebody locks one chassis, carries on browsing, and their seat panel shows a
character they will not be playing. `START` then waits for everybody, which
REVERSES the earlier "any joined player may start it" - that was right while
joining was the only decision, and stopped being right the moment there was
something to be halfway through. Who presses it is still a couch problem.

**B means two things and the state says which**: back out of a lock to browsing,
back out of browsing to leave. The layering lives in `PlayerRoster.back_out()`
rather than in `DeviceJoiner`, so it can be tested without a device - the joiner
watches buttons and knows nothing about what a press means.

**`DeviceJoiner` owns ACCEPT for joined players too**, not just for joining. It
is the only thing that can guarantee the press which joins somebody does not
also confirm their default chassis on the same frame: it consumes the edge, and
the next one needs a release first. The lobby's `PlayerInput` loop reads the
same physical button and would see it go down on the join frame.

**A seat never scrolls: its text SHRINKS to fit**, by the shop's own rule and
code (`CardCanvas`). It used to scroll on the right stick, which hid the last
lines of the busiest chassis from everybody who did not know. The suite measures
every authored character against its seat (`_test_every_chassis_fits_its_seat`),
because one that is too long is cut off with no error.

**A chassis is shown STANDING, by the arena's own drawing.** `RobotFigure` draws
the robot for `Actor`, for a seat, for a rack tile and for the shop's character
tile, so a new `AppearanceData` appears in all of them with no screen touched.
On a screen it carries nothing and its fists hang beside it; a
`CharacterData.icon` replaces the figure if one is ever authored.

**`CharacterData.description_key` is the ONE piece of authored player-facing
prose in the game**, and it is deliberately not on `ShopEntryData` - that would
give every item and weapon one, and "item text is DERIVED, never authored" is a
rule with a reason. A chassis is an identity rather than a bundle: "pays for
everything in blood" is a sentence no stat line can produce, and there are eight
of these rather than hundreds. The numbers under it are still derived.

It is the only prose in `content/locale/en.po` that could not have been
generated from a key.

**`CharacterData.slot_modifiers()` is where "a slot count IS a BASE modifier on
its stat" lives.** That rule used to sit inside `EntityModel`, which meant any
screen wanting to describe a chassis honestly had to know it a second time — and
a chassis with five weapon slots would otherwise say nothing about the one trade
that cannot be bought back cheaply. The model now applies exactly the list the
data hands it, and the select screen compares the same list against the
baseline, so Bulwark's fifth slot reads `-1` beside its armour.

**The validator warns about a character nothing can reach** - no `CharacterSet`
lists it and no scene names it. That is content which loads, validates and can
never be played, which is the exact trap this screen exists to close. Scenes are
read as TEXT rather than instantiated: the question is only "does anything
mention this path", and instantiating a scene from a headless tool would drag in
the whole node layer.

`CharacterData.innate_effects` - the ability list, the same type as item
effects - was **declared and used by no authored character**. `furnace` uses it
now (+20% damage to burning targets, through the existing
`EffectDamageVersusStatus`), so that path is finally walked end to end.

**A device is polled ONCE per frame, guarded inside `PlayerInput`.** Two screens
hold the same binding now — the pause menu reads every device in every phase, a
shop panel reads its own — and a second `poll()` in one frame DESTROYS the edges
the first produced: `triggered()` is true only on the frame a button goes down,
so the second caller sees "already held" and reports nothing. The guard makes
the first poller of the frame win and everybody read the same answer. The
alternative was a rule saying exactly one screen may poll at a time, which is
the kind of invariant that holds right up until a third screen exists.

**The pause menu is ONE menu for the whole couch, driven by every device.**
Deliberately the opposite of the shop, and for the same reason the shop is the
way it is: a shop panel gets its own cursor because each player is deciding
something different, whereas here there is a single decision that applies to
everybody. Binding it to whichever device opened it would mean a pad going flat
can strand the run. Who reaches for the stick is a couch problem.

**Pause shares READY's physical button, and the PHASE says which it is.** START
on a pad, ESC on the keyboard. The shop has no clock and closes only when every
player declares ready, so it is already a stopped state with nothing to pause,
and `PauseScreen` refuses to open during it. Giving pause a button of its own
would have spent the one button every player already knows. Polling continuously
in every phase is what keeps this honest: a menu that only started polling once
the shop closed would see START still held and open itself the instant somebody
readied up.

**The pause menu is also the run-over screen.** When the run ends it opens
itself with RESUME dropped, because "the run is over and there is no way to
start another" was the same dead end as having no pause at all. A second screen
saying the same three things would be two things to keep in step. The HUD's
outcome banner still owns the middle of the screen, so the menu moves below it
and draws no shade of its own — two stacked shades read as 0.92 alpha and
blacked out the arena entirely.

**Restarting rebuilds the RUN, not the tree.** `PauseScreen` emits
`restart_requested`, `main.gd` passes it up, and the lobby throws the run node
away and instantiates a fresh one with the roster it still holds — so the people
who were playing stay who they were and nobody re-joins after every death.

`main.gd` falls back to `reload_current_scene()` when nothing is connected,
which is what keeps `main.tscn` independently launchable. That fallback is only
honest because nothing stateful outlives the scene: every model hangs off the
`RunModel` built in `_ready`, and THERE ARE NO AUTOLOADS.

(This has now been true, then false, then true again, so it is worth saying how.
An `EventBus` autoload was declared before the run model existed, and nothing
ever emitted or connected to a single one of its ten signals - three files
mentioned it only to say they deliberately did not use it. It was deleted rather
than kept warm on the chance: `RunModel` emits its own signals for what genuinely
belongs to the whole run, the scene layer listens to those directly, and a bus
gets built the day something needs one.)

`get_tree().paused` is the one flag that survives either path, because it lives
on the TREE rather than the scene, so a restart clears it first or the fresh run
comes up frozen with nothing on screen to say why.

**Restart obeys `run_seed` and does not work around it.** A fixed seed replays
the same run, which is what a fixed seed is FOR: dying on wave 4 and immediately
trying that exact wave 4 again. A restart that quietly reseeded would take away
the only tool for retrying one situation, and the way to get a different run is
already the authored 0.

**A weapon and an item are the SAME transaction.** Both roll by tier, price
through `CALCULATE_PRICE` per buyer, pay in currency or in a stat, appear in the
owned strip and sell back. `ShopEntryData` is the base that says so, and the
only thing subclasses override is what happens at the instant of acquisition -
an item pushes modifiers into `StatsManager`, a weapon takes a slot. The
alternative was a `kind` enum and a branch at every one of those sites, which
costs a branch per KIND per SITE for ever; at a hundred weapons it is the sites
that get expensive, never the content.

`modifiers()` and `effects()` live there because the two shapes were ALREADY
identical under different names, and `ShopPanel` was already flattening them by
hand to put the character in the owned strip. Naming it means one card describes
all three kinds.

`EntityData extends ShopEntryData`, so an enemy carries a `tier` and a
`base_price` it never uses. That is the same trade as an arena carrying
MELEE_DAMAGE and is made for the same reason: one shape every consumer can read
beats a narrower one half of them special-case.

**Weapons are FAMILIES; duplicates are carried, not folded together.**
`WeaponData.upgrades_into` is a CHAIN rather than a family id plus a tier
number, because a chain cannot disagree with itself - an id scheme has to answer
what happens when two weapons claim the same family at one tier, or when a tier
is missing from the middle, and both are states a validator would need invented
rules for.

Two carried copies merge into one of the next tier, and that is a PLAYER ACTION
in the shop, not something the model does on sight. The whole decision depends
on it: four copies of one weapon complete a class set, one merged copy is
stronger, and six slots mean you cannot have both. A model that merged
automatically would take the decision away AND make the class thresholds
unreachable, because a count of four could never exist.

**Auto-merge fires in exactly one case**: the rack is full and the weapon bought
duplicates one already carried that has a next tier. Without that,
`can_take_weapon` would refuse and merging would become impossible exactly when
it is most wanted - late, with six weak weapons and nowhere to put a seventh. A
top-tier weapon has nothing to merge into, so a full rack still refuses it.

**The owned strip opens a MENU, and that is a fix as much as a feature.**
ACCEPT used to sell whatever the cursor was on, which the cursor-reset comment
in `ShopPanel` already called a hazard. Now it opens MERGE / SELL / CLOSE and
the destructive option has to be chosen. Merging never asks which copy to
combine with: every duplicate is identical, so a picker would be a question with
one answer.

The validator walks the chain for loops, for a tier or price that goes the wrong
way, and for a tag QUIETLY DROPPED by an upgrade - that last one breaks
set-building invisibly, because merging two blades would take the blade count
down by two.

**Weapon CLASSES are tags plus authored thresholds.** A weapon carries
`tags`, PLURAL, and counts toward every class it names - a bayonet is a blade
and a gun, and both counts rise, because forcing a choice the fiction does not
have is how a tag system starts fighting its own content. `WeaponClassData`
holds the tiers; `WeaponClassSet` says which classes a run knows about, for the
same reason `ShopData` holds its pools rather than the shop scanning a folder.

Set bonuses are the main build engine in this genre: they are why a player keeps
a matching weapon over a stronger one, which is the most interesting decision
the shop offers.

**A threshold may grant a BEHAVIOUR, not only stats.** `WeaponClassTier` carries
`effects` beside `modifiers`, because the design asked for a class that gives
nothing from one to five and something powerful at six - which a stat line
cannot say. The recompute registers and unregisters them with the same
strip-and-reapply that handles the numbers, and strips what those effects
themselves added first, through the INSTANCE rather than the class, exactly as
`ItemsManager` does when an item leaves.

Thresholds are authored individually and NEED NOT BE CONTIGUOUS. Every count
from one to six, or nothing until six - both are just which tiers exist in the
array, and neither costs anything the other does not.

**Tiers are CUMULATIVE, not highest-only.** Holding four of a class whose tiers
are 2 and 4 grants both. Cumulative is strictly the more expressible rule - one
big bonus at four is a single tier, while a class where each weapon feels like
progress needs several, and "highest only" can only express the second by
repeating the earlier numbers in every later tier, which drifts the moment
somebody retunes one.

**The bonus is RECOMPUTED, never adjusted.** `EntityModel._refresh_class_bonuses`
strips every class's contribution by SOURCE and reapplies from the current
count, because the count goes DOWN as well as up: selling the third blade has to
take the third blade's bonus with it. An incremental version breaks permanently
and silently the first time an event is missed - the same argument `WorldCensus`
is built on. The source is the class RESOURCE, so one class's contribution can
be stripped without touching another's.

A tag naming no authored class is INERT rather than an error, so a weapon can be
tagged before its class exists. The validator collects tags across the whole
tree and warns about the ones nothing declares, because `&"blades"` for
`&"blade"` loads fine, validates fine per file, and counts toward nothing.

**The shop's KIND MIX is authored, never emergent.** `ShopData` holds two pools
and a `weapon_offer_chance` rolled per slot, rather than one merged pool. A
merged pool would let the mix be decided by how much content happens to exist -
authoring thirty weapons would silently make items rarer and invalidate every
balance judgement made before it. That is the same argument already written into
`ShopManager._draw` for weighting TIERS rather than items, and the suite asserts
it directly: with five weapons against one item, chance 0 offers no weapons and
chance 1 offers no items.

A slot whose rolled kind has nothing left falls back to the other kind rather
than coming back empty, so an empty weapon pool or an effect that filtered them
all out still fills the shop.

**Weapons live on `EntityModel`; `WeaponMount` is a VIEW of that list.** It used
to own the list, which is exactly why a weapon could not be bought, sold, saved
or authored on a character: the only caller that could add one was `main.gd`,
and nothing outside the scene layer could see what was carried. `WeaponMount.sync()`
diffs rather than rebuilding, because a `Weapon` node holds live state - heat,
burst progress, a swing halfway through its arc - and dropping it because a
different weapon was sold is a bug that can only surface mid-combat.

Capacity is answered by the MODEL alone. The shop has to ask "is there room"
before it takes any money, so both must ask the same place; `add_weapon` refuses
rather than overflowing, and a refusal there means a caller went around
`can_be_acquired_by`.

**Hooks are shared between purchase kinds; COUNTERS are not.** `ON_ITEM_BOUGHT`
fires for a weapon too, because a hook hands the entry over and an effect can
look at what it was. `WEAPONS_BOUGHT` is a separate counter because a counter is
a NUMBER effects do arithmetic on, and "for every 5 items bought" cannot un-mix
a weapon folded into the same tally.

**Shop slot count is a STAT, not a shop setting.** `SHOP_SLOTS` works exactly as
`WEAPON_SLOTS` does, so "this character sees 8 items", "this item grants a slot"
and "this curse takes one away" are ordinary modifiers and `ShopManager` never
learns any of them exist. 0 means the buyer has no opinion and
`ShopData.offer_count` stands.

**Item text is DERIVED, never authored per item.** A shop offer describes itself
from its own `static_stats` and `dynamic_effects`: `StatMetadata` supplies the
name and the format, `DynamicEffect.describe()` supplies the prose. A
hand-written description drifts from the numbers it describes the moment
somebody retunes one, and at a few hundred items it drifts SILENTLY — the text
still reads fine, it is simply no longer true.

Good and bad come from `StatMetadata.higher_is_better`, NOT from the sign. Less
spread and less recoil are improvements, so `-20%` on `SPREAD_ANGLE` draws
green. Colouring by sign tells the player a good item is a bad one.

Rendering a MODIFIER is not rendering a value: a `PERCENT` modifier of 0.5 is
"+50%" whatever the stat's own format says, because it is a proportion rather
than a quantity of the stat, while a `FLAT` one is in the stat's unit so +0.08
to `CRIT_CHANCE` reads "+8%".

**The character is a TILE, not a panel.** It sits last among the items and
describes itself through the same card as any of them, because from the player's
side "what am I carrying" and "what did I start with" are one question. That you
cannot sell yourself is the entry's own answer (`can_be_sold`), not a branch in
the renderer.

**The stat sheet enumerates `StatSheet`, never the enum.** A stat authored later
appears without any screen being touched, and the validator asserts every value
in `StatTypes.Stat` is in the sheet exactly once — so forgetting metadata fails
validation instead of the stat silently never appearing. Values come from
`get_stat()`, which already includes every modifier-based effect; pipeline
effects deliberately get no row, because their value depends on the event and a
number would be fiction.

**The shop UI cannot use Godot's focus system.** Focus is ONE per viewport, so
four panels cannot each hold their own. Every ShopPanel drives its own cursor
from its own PlayerInput instead, and nothing about the shop is global state.
That is also why device assignment had to stop being derived from the player
index first: a panel needs to know which pad is its own.

**Shop panels use the HUD's corner map.** 1 player takes the screen, 2 split it
left and right, 3 and 4 take quadrants — P1 top-left, P2 top-right, P3
bottom-left, P4 bottom-right, exactly as in combat, so a player learns where
they are once. Three deliberately does not give somebody a full-width strip:
that makes one panel a different SHAPE from the others, so it would have to work
at three aspect ratios instead of two, and a visibly bigger panel for one person
on a shared couch reads as unfair. The free quadrant is where the shared wave
line goes.

**Zero tier weight means "not yet", not "last resort".** Avoiding duplicate
offers must never fall through to a tier the wave curve has switched off — it
put a tier 4 item on wave 1 as soon as every other item had been drawn. Repeats
are the correct fallback for a pool smaller than the shop; breaking the curve is
not.

**One shop per PLAYER, never one shop shared.** `RunModel.shops` is
index-aligned with `players`, and each `ShopManager` draws from its own
`RunRandom` sub-stream so the order in which four people hit reroll cannot shift
what the others are offered. Nothing about that was added for the shop: currency
was already a per-entity counter, `CALCULATE_PRICE` was already evaluated per
buyer, and `ItemsManager` already took `host` as an argument precisely so two
player models could not trigger each other's effects. A single shared shop would
have been the odd one out.

**The shop never decides what a stat is worth.** `PriceEvent` carries
`uses_stat_payment` and `pay_with_stat` out of `CALCULATE_PRICE`, and
`ShopManager` simply spends whichever was named. The EXCHANGE RATE lives in the
effect that switches the buyer onto stat payment, because a character paying in
blood and one paying in max HP want completely different numbers. A stat can
never be paid down to its `StatTypes.FLOORS` value — that would let a purchase
kill the buyer, or divide by zero further along.

`EffectPriceModifier` is what finally drives it from content: a price share, a
kind filter (any / items / weapons) and an optional payment stat with its own
rate. It knows nothing about characters — the same file works in an item, on a
weapon or on a class threshold — and `blood_bank` is one `.tres` using it.

**A REROLL is priced by the same pipeline as a purchase.** It used to be the one
price on the screen decided by arithmetic alone, so a buyer who paid for
everything in blood still paid MONEY to reroll. `quote_reroll()` sets
`PriceEvent.is_reroll`, and a KIND filter deliberately does not match it: a
reroll is not one of the kinds, so only "everything" covers it. The quote is
cached on the manager in three plain fields, exactly as `ShopOffer` keeps them,
because the screen reads it every frame and re-running a pipeline to draw one
number would make every price effect a hot path.

**Every price on the shop screen is an ICON plus a number**, the icon to the
left, as the genre does it. Currency takes its texture from `ShopData`, a stat
from its `StatMetadata` — both authored, so changing what money looks like never
edits a scene. Until there is art `StatIcons` draws both from plain shapes, one
SHAPE per stat rather than one colour, because the difference has to survive a
player who cannot tell the colours apart.

**A refund is not earnings.** `ShopManager.sell` adds to `CURRENCY` directly
rather than calling `add_currency()`, which also credits `CURRENCY_EARNED`.
Otherwise a buy-then-sell loop farms every "for each 500 earned" effect for the
price of the spread. Sell value is a fraction of the item's AUTHORED price, not
of what it would cost today, or buying early and selling late would print money.

**Waves decompose the same way weapons do.** `WaveTable` says what MAY appear,
the budget says how much, `WaveDirector` says when, and `SpawnPattern` says
WHERE. Placement was the missing fourth axis — a single hardcoded policy in the
scene layer — so an ambush or an arrival from the arena rim was not expressible.
`SpawnPattern` is deliberately the same shape as `SpreadPattern`: plain data in,
plain data out, no nodes, testable headless. `SpawnContext` is what makes that
possible — it hands the camera rectangle and the player positions over as bare
`Vector2`, at which point they stop being scene facts and become numbers.

The pattern lives on `WaveEntry`, not on the wave, because it is a property of
the ENEMY: an ambusher should ambush and a walker should walk in from off screen,
whichever wave they turn up in. SEVEN exist: `SpawnBurrow` (dug out of the ground
after a mound warns, the default - see below), `SpawnRing` (walked in from off
screen), `SpawnInView` (already here), `SpawnNearPlayer` (ambush), `SpawnEdge`
(from the arena wall, a long slow approach) and `SpawnScatter` (around whoever
ASKED - the one a spawn request wants, and the only one that reads
`SpawnContext.anchor`) and `SpawnToss` (a SpawnScatter thrown along an arc
out of whoever asked - the Broodweaver's eggs, under the Silkpod below).

**Every pattern that can place near a player enforces a clearance, on every
member, against every player.** Both halves of that were got wrong here first. A
distance enforced on the group's ANCHOR says nothing about its members — a
cluster of radius 40 around an anchor 190 away leaves its nearest member at 150.
And a floor measured only against the TARGETED player still drops a group in a
second player's lap, which in co-op is the same unfairness with an extra step.
Hence `SpawnPattern._push_clear_of_players`, shared rather than reimplemented.
A group appearing on top of somebody is not difficulty; the player had no
information and no move that would have helped.

**A spawn decision is a GROUP, not an enemy.** `WaveDirector` emits
`Array[SpawnGroup]`. It used to return a flat `Array[EnemyData]` with the same
enemy appended `group_size` times, and the spawner rolled an independent
position for each — so `WaveEntry.group_size`, which documents itself as a
cluster, arrived as that many unrelated points on the ring. `default_waves.tres`
had been authoring `group_size = 3` the whole time. One group, one anchor.

**Co-op scales the RHYTHM, not the batch size.** `budget_per_extra_player` and
`events_per_extra_player` are both 1.0, so two players get twice the budget AND
twice the arrivals. Scaling the budget alone would keep twelve arrivals and make
each one twice the size, which reads as long quiet stretches punctuated by a
wall. Scaling is linear, not compounding: four players face four times the wave,
not eight — the budget curve already compounds across waves on its own.

**The chance to apply a status belongs to the HIT, not to the status.**
`StatusEvent.chance` starts at 1.0, so an application site that does not set its
own base makes the status certain and turns "+10% chance to cause bleeding" into
"always, minus ten". `EffectApplyStatusOnHit.base_chance` therefore defaults to
0.0: an item grants nothing on its own and every point comes from stats. Fire
spreading off a corpse passes nothing and stays deliberate.

Note the corollary: a chance stat only reaches a status the status LISTS on its
CHANCE axis. `BLEED_CHANCE` does nothing for a bleed that never names it.

**A status snapshots its parameters from the APPLIER when it lands.** Damage,
tick rate, max stacks and duration are resolved onto the `ActiveStatus` and
never read live off the `.tres`, which is globally cached and therefore cannot
hold a per-player value. `StatusScaling` names which stat feeds which axis, and
generic composes with specific - bleed can read both `STATUS_CHANCE` and
`BLEED_CHANCE`, and an item raising either works with no branch anywhere. Same
reasoning as rolling crit once per shot: the applier may die long before the
poison wears off, and a buff expiring mid-duration must not retroactively weaken
something already ticking.

**A ticking status lives for a COUNT of ticks, not a span of seconds.**
`tick_count` defaults to 5 and a fresh application refreshes it; 0 is endless. Seconds would
have been the same arithmetic right up until somebody modified the rate - at
+10% faster a 2.5-second bleed delivers five and a half ticks, which quietly
turns `BLEED_RATE` into a damage stat wearing a pacing stat's name. A faster
status delivers its five ticks SOONER and no more of them, and the suite asserts
the total is unchanged.

`base_duration` governs only statuses that never tick, such as slow.

**THE THREE DAMAGE STATUSES ARE THREE DIFFERENT DEALS**, the user's design, and
they had drifted into one status with three stack caps:

| | how often it lands | how it grows | how it ends |
|---|---|---|---|
| bleed | easily: 25-50% per item or weapon | up to 10 stacks of 1 | 5 ticks, refreshed |
| burn | 20-35% | ONE, at 3 a tick; ELEMENTAL_DAMAGE and BURN_DAMAGE add to it | 5 ticks; jumps off a corpse to ONE other; BURN_SPREAD_TARGETS adds more (Cold Fire +1, Pyromaniac +2) |
| poison | 2-5% per item, unless the character is built on it (Toxicologist, 40%) | no cap, 1 a stack | NEVER (`tick_count` 0), once a second |

Poison's RATE is therefore a damage stat, the one exception to the rule above.
A percentage off a small weapon is not what it says: damage floors, so -10% on
a 3 is 2, a third. Status characters carry small penalties or none for it.

A tick is 1 at least, so poison is weak through its pace and its rarity rather
than through a fraction nobody would see.

**`WorldCensus` is DERIVED, never maintained by signals.** "For each burning
enemy" needs a live count, and an incremental counter that goes up on apply and
down on expiry breaks permanently and silently the first time an event is missed
- a target cleared by `clear_all()`, an enemy freed mid-burn - and afterwards
reports three burning enemies to an empty screen. Nothing detects that.
Recomputing cannot drift. The cost is one walk, cached per generation, so twenty
items asking the same question in a frame pay once.

It holds `WeakRef`s, so a freed enemy prunes itself and there is no
`unregister()` to forget. And it deliberately does NOT answer what `RunModel`
already answers - duplicating `living_player_count()` would create two counts
that eventually disagree, which is the same silent-drift bug through another
door.

**`ON_OUTGOING_DAMAGE` is the attacker's say WITH the target known.**
`CALCULATE_DAMAGE` cannot serve: it fires once per SHOT, before any target
exists, which is exactly what lets one `ShotSnapshot` feed eight pellets.
"+10% damage to burning enemies" has to see who is being hit. Offence runs
first, then `TAKE_DAMAGE` for defence - the same two-phase shape statuses use.

**`ON_TICK` is the only hook that fires on a SCHEDULE.** Everything else hangs
on an event. "+1% attack speed for each burning enemy" and health regeneration
both have answers that change with nothing to hang on, so they need a heartbeat;
`RunModel.advance_wave` fires it on every player once per frame with the census
in the payload.

An effect driven by it must be IDEMPOTENT - strip its whole contribution and
reapply - because a live count goes DOWN as well as up. `EffectStatPerCounter`
can be additive since a tally only grows; `EffectStatPerWorldCount` cannot.

**WHO A WEAPON IS HOSTILE TO IS A PROPERTY OF THE WIELDER.** `&"enemies"` used
to be hardcoded in three places — `weapon.gd`'s targeting, its melee sweep and
`projectile.gd`'s ricochet — and that single constant was the only thing
stopping an enemy from ever holding a weapon, since it would have shot the other
bugs. `Actor.hostile_group` answers it now: a `Character` shoots `enemies`, an
`Enemy` shoots `players`, and everything below the actor stayed as it was.
`EntityModel` and `WeaponModel` were already side-agnostic.

ENEMY WEAPONS OUTLIVED EVERY ENEMY THAT USED THEM. When the old roster was
deleted (see *Current state*), so were orbiting, the charge and its tint, but
this stayed: it is the player's own weapon system with one hook into
`EnemyData`, and the Lyrehorn the user designed is meant to shoot.

The question has to be answered TWICE, in two vocabularies, and both answers
live on `Actor` so they cannot drift: a projectile is an `Area2D` and finds what
it hits through physics LAYERS, not groups, so `attack_layer` and `attack_mask`
sit beside `hostile_group`. The layer numbers named in `project.godot` are
spelled once, as consts there, rather than as a bare `32` in a scene file.

**An enemy's weapons come from `EnemyData.weapons`, through the model, exactly
as a character's do.** The rack in the mandibles is a `WeaponMount` syncing off
`EntityModel.weapons`, which is the same view the hands use. One trap was real
enough to earn a test: `add_weapon` asks `WEAPON_SLOTS` for a bug as much as for
a player, so an enemy is seeded with a capacity equal to what it was authored
with — without it a shooting bug would be refused its own gun, silently, because
`add_weapon` returns false and nothing looks. Exactly what it carries and no
more: a bug never buys, sells or merges, so a spare slot is capacity nobody can
ever use.

**Whether an armament SHOWS is a property of the creature.**
`EnemyData.weapons_visible` is FALSE by default, because the default enemy is a
bug: a biter spits a glob out of itself, and a beetle holding a pistol is a
different game. Off, the mount is invisible and collapsed onto the body, so the
shot leaves the creature rather than a rifle floating beside it — hiding a node
does not stop it processing, which is the same thing `character.gd` relies on
for a downed player. A flag rather than two kinds of enemy, because a turret, a
mech and a boss with a visible cannon all differ from a spitting bug in exactly this
one respect.

**A CREATURE'S WEAPON SITS ON A POINT OF ITS BODY, and the point is the
CREATURE'S.** `EnemyData.armaments` is a list of `Armament` - a weapon plus a
position - and `WeaponMount.pin()` stands each weapon node exactly there,
mirrored with the creature's facing as the picture is. The weapon then fires
from its own position like every other weapon in the game, so there is no
"muzzle" to look up anywhere: a shot leaves the weapon, whoever holds it.

- **The point is not on `WeaponData`.** One horn orb carried by two species
  with their heads in different places, or bought by a player and held in a
  hand, has no single right position. The body's art knows where the horns
  are; the weapon does not.
- **One point PER WEAPON, not per creature.** A creature with a mouth and a
  tail lists two armaments and each fires from its own place. This replaced a
  single `FlipbookData.muzzle` the day after it was written, while one file used
  it, because every shooting species authored the old way would have been a
  migration later.
- **Matched to weapon nodes by INDEX**, in authored order, which is the order
  the spawner adds them to the model. That is sound only because a creature's
  rack never changes - it never buys, sells or merges - and it is what lets two
  copies of one weapon sit in two places. A player's rack changes every wave,
  which is why players keep the formation (below).
- **Authored in the direction the ART faces**, so a point is read straight off
  the drawing; `docs/enemy_list.md` says how to measure one. The validator warns
  about a point outside the creature's picture, because a hand-measured
  coordinate that is off by a sign fires from thin air beside the bug and loads
  without complaint. Verified by moving the Lyrehorn's orb to x = -200.

**A PLAYER'S SHOT LEAVES THE END OF THE BARREL**, `WeaponLook.muzzle`, a point on
the weapon's own drawing. A creature's hidden weapon has no look, draws nothing
and fires from its armament point.

- **The barrel is aimed, not the fist.** It runs above the grip, so a gun turned
  straight at its target would send every shot past it (`WeaponLook.aim`).
- **Nothing is safe beside a long barrel**: a shot's first step, and a beam,
  reach back to the fist, or a bug pressed against the robot would stand nearer
  than the muzzle of a rifle. Range and falloff are still counted from the fist.
- Measured on one still bug at 48, 80, 130 and 260 units in eight directions:
  every gun tried landed at least its written damage a shot at 48, and only
  shotguns lose pellets further out, as a cone does.

**A PLAYER'S WEAPONS STAND IN TWO COLUMNS**, one either side of the body
(`WeaponFormation`), filled right, left, right, left. They were on a ring, which
laid a gun across the head and another across the feet. A gun with a long stock
stands further out. A weapon is ALWAYS drawn over its holder and over the disc
under them, aimed across them or not (the user's call: hidden behind the body it
looked like a bug). An orbit weapon takes its phase from its index
(`Weapon.orbit_phase`), not from where it stands.

**A SHOT CAN CHARGE, and the charge is a property of the PROJECTILE.**
`ProjectileData.charge_time` holds the shot on the weapon, growing from
`charge_start_scale` to full, before it flies. It is not a `FiringPattern`:
the firing axis says WHEN a weapon attacks, and a pistol and a horn orb both
attack once per interval - what differs is what the shot does before it leaves,
which belongs with everything else the shot does. So a charged spread, a
charged burst or a player's charge cannon are authored, not coded.

- It is AIMED WHEN IT LETS GO, at where the target is then. The growing orb is
  the warning; aiming at the start would make it a shot at where the player
  used to be, and moving during the warning would be pointless.
- It hits NOTHING while it grows - an orb touching a player who stands at the
  creature's head would be contact damage wearing a projectile's face.
- A wielder that dies mid-charge takes the shot with it, which is the
  counterplay and costs nothing.
- The weapon starts no second charge on top of a running one, as a swing does,
  and attack speed shortens the charge exactly as it shortens the interval. The
  validator warns when a charge is not shorter than the interval, because then
  attacks are silently skipped.

`expires_off_screen` removes a shot once it has been ON screen and leaves it,
rather than on a timer that would make it vanish mid-dodge. "Has been on
screen" is the load-bearing half: enemies stand just beyond the view, so a shot
fired from there starts off screen and would be removed on launch.

**`EntityModel.world_position` is written by the view, read by core.** A bare
`Vector2` handed down once per frame from `Actor`, which is what lets `core/`
answer "what is within 90 units of this corpse" without ever seeing a Node -
the same trick `SpawnContext` uses. `core/` never writes it.

`Actor._publish_position()` is that write and the ONLY one. It ran nowhere at
all until the area-damage work needed it: the field was declared, documented,
read by `WorldCensus` and written exclusively by a unit test, so in the running
game every entity sat at the origin. "Within 90 units" was therefore true of the
whole arena, and burn spread off a corpse to three arbitrary enemies at any
distance. Measured as `drift` in the capture state line - 1146-1241 units before,
0 after, same seed, same run.

That the suite was green throughout is the lesson, not the bug: `core_test`
assigns `world_position` itself, which is exactly the shape CLAUDE.md already
warns about under readiness - **a test that follows the correct path cannot
catch a caller that never walks it at all.** The guard is the capture line, so
the number is in front of a person on every run.

**A MELEE ATTACK IS THREE PHASES ON THREE CLOCKS: windup, strike, return.**
Only the strike is live. `SwingPattern` used to be one smooth curve over a
normalised 0..1 - a thrust was `reach * sin(PI * t)` - so the blade crept out as
slowly as it came back and did damage all the way home, and it read as a weapon
being waved.

- A THRUST snaps out to full reach with an exponential ease-out and recovers slowly.
- A SWEEP lifts 130 degrees past the aim, briefly holds above the wielder,
  then cuts through 0.75 of reach and finishes low beside the wielder.
  Two cubic curves share a tangent at full extension. Facing determines
  the mirrored side at attack start, independently of combo parity.
  It replaced a cut from side to side copied from Brotato, which looked it.
- OVERHEAD, UPPERCUT, CROSS_CUT and GRIND place their contact point at the
  target's depth within reach. See [melee motions](docs/melee_motions.md)
  for timings and authoring keys. Hammers fall once
  from far overhead (overhead), hooks and shovels
  scoop (uppercut), knives cross (cross_cut), power tools bore in (grind).
- **The written damage is ONE hit's.** A cross cut of 3 deals 3 and 3; it was
  split between the hits at first, and whole-point damage made a saw of 3 and a
  saw of 19 the same weapon. So a grind weapon takes a small `share`.
- **Nothing is drawn that would have to bend or turn to look right**: flails on
  a stiff chain, shears that never closed and a net that never swung were cut.
  A grinding tool kicks between pulses and throws sparks for the same reason.
- A SLAM (a swing with `strikes`) goes off once at `contact_clock()`.
  This is the first contact for a multi-hit motion, halfway through a sweep
  or uppercut, and the end of the strike for a thrust.
- **ONE LENGTH PER KIND OF ATTACK** (`WeaponFamilies.MOTION_TIMES`), the user's
  call: every sweep takes as long as every other, and a weapon is quick or slow
  only through its own `delay`, the pause after the blow. At a third of these
  lengths a pipe went round in 17 frames and read as a broken animation. About a
  second each; a cross cut is two blows and takes 1.5.
  There was a full circle round the wielder; the user had it removed, because so
  big a movement stutters at any speed. Motions here stay SMALL.
- **ATTACK_SPEED takes its whole bonus off the pause and HALF of it off the
  motion** (`MOTION_SPEED_SHARE`). The pause starts when the blow ends
  (`WeaponModel.cooldown_held`), so a blow is never cut short or skipped. A melee
  weapon's `base_interval` is therefore only the pause;
  `WeaponData.attack_interval()` is what a player is told. Phases have their own
  lengths, which is why time is a clock `s` in [0, 3] rather than a 0..1.
- **A BLOW BELONGS TO ONE TARGET** (`Weapon._swing_target`): chosen up to the end
  of the windup, followed at 900 deg/s while it lives, and never replaced - when it
  dies the blow finishes where it was. Turning to the next bug instead let one stab
  kill eleven of twelve standing all round the player. A THRUST does not turn at all
  once live: a straight line out and the same line back.

**A BODY IS DRAWN AS FLOATING PARTS, and the HAND BELONGS TO THE WEAPON.**
`EntityData.appearance` points at an `AppearanceData`: a torso texture, a foot
drawn twice underneath it and never joined to it, and a hand. Null keeps the
placeholder circle, which every enemy still uses. One resource per LOOK, not per
character - all eight chassis wear `robot_base.tres` - so a new robot is a copy
of that file with another body texture or a `tint`, and the base art is light
grey precisely so a tint recolours it cleanly.

- Sizes are WORLD units and the width follows the texture's aspect, so art can
  be re-exported at any resolution without a number changing. That is why
  `tools/prepare_art.gd` trims every part to what is drawn: a margin in the PNG
  would shrink the part inside its own rectangle and make every authored size
  lie. The generated sources had an alpha haze that made the whole canvas
  "used"; the tool clears it first.
- The walk is MATH in `core/` (`foot_offset`, `body_bob`, `advance_phase`), for
  SwingPattern's reasons: it scales with speed, needs no per-character
  animation, and is testable headless. Steps follow DISTANCE travelled, so a
  fast chassis steps quicker rather than gliding, and the view measures distance
  from where the body actually went - walking into a wall stops the feet. A foot
  moves forward in the air and back on the ground, never sinks below the floor,
  and both are planted whatever the phase once the figure stands still.
- The BODY ANSWERS THE FEET, and that is deliberately not Brotato. Brotato
  loops a fixed squash/stretch animation at a speed-scaled rate, unrelated to
  any leg. Here every footfall squashes the torso (`squash`, part of it into
  width), it rebounds into a smaller stretch (`rebound`), pivoted at the BOTTOM
  of the body, so it settles onto its base like a sprung chassis instead of
  shrinking about its middle. It is 0 at a footfall and 0 standing still, so
  neither a step boundary nor stopping can make the body jump. A sideways rock
  onto the planted foot was built with it and removed: the user did not like it.
- Facing follows horizontal MOVEMENT and is kept when standing; feet and body
  mirror with it. The weapons do not - they aim on their own, as in Brotato.
- THE GRIP IS WHERE THE HAND IS. A gun's grip is the weapon node's origin, the
  point `WeaponFormation` gives it; a blade's grip travels with the swing,
  so the fist carries the blade through the cut. A hand on a weapon aimed left
  is mirrored across the weapon's own axis, or it hangs upside down. A drawn
  weapon is placed so ITS grip (`WeaponLook.grip`) lands on that point.
- HOW IT IS HELD IS THE WEAPON'S (`WeaponLook.hold`), WHAT HAND IS THE CHASSIS'S
  (`AppearanceData.hand_for`), so a new character brings its own three hands and
  one with only a fist holds everything in it. TRIGGER is a finger along the
  barrel, HANDLE a fist turned along the shaft, SUPPORT an open palm under a load,
  SIDE a fist round something upright, NONE no hand - a glove is one, a drone
  flies, a blade circles. Written as `hand` in the weapon's own `draw.cjs`, with
  `hand_at` when the hand is not on the grip; the grip itself never moves for it.
- A DRONE HOVERS BESIDE ITS OWNER ONLY WHILE IT IS NOT OUT (`_is_out_flying`), or
  there would be two and no telling which one shoots.
- A BLADE'S TIP ENDS WHERE ITS BLOW DOES (`WeaponLook.blade_grip`): the drawing
  is laid so its tip is on the edge of the first blow's `hitbox_radius`, and the
  fist ends up wherever the handle does. Its edge is drawn on the UNDERSIDE and
  the drawing turns over when it cuts to the left, so the edge always leads. A
  hammer
  lands ON its bug however wide it hurts (`SwingPattern.tip_distance`).
- Blades that CIRCLE have their middle for a grip and their rim for a muzzle, are
  drawn as wide as they cut, and turn at `OrbitData.spin` - 0 for a lantern.
- A MACHINE stands as `SummonData.look`, whose grip is the point its weapon turns
  on, and the gun on top is that weapon's own look. A machine's own orbit goes round
  the MACHINE; for a long time it went round the player who had set it down.
- Who is who in co-op is a disc on the floor in the `PlayerPalette` colour, not
  a tinted body: the body's colour belongs to the chassis, and two players on
  the same chassis must still be told apart.

The validator refuses an appearance with no body, a zero step length or a zero
size, and WARNS when the feet overlap the torso - detached feet are the design,
and a `foot_y` too small loads and draws perfectly well as something else.
Verified by setting `foot_y` to 10 and watching it fire.

**A flipbook is checked on its WEARER, for pace.** It advances by distance, so
it plays at `speed x frames / cycle_length` frames a second, and above 60 the
game skips frames and the loop strobes. The validator warns about any entity
over that.

**A flipbook can be a TIMED LOOP instead** (`FlipbookData.timed_loop`): it plays
at `frames_per_second` whether the creature moves or not, and distance is
ignored. For a creature whose painted motion is not a gait - the Grub wears an
80-frame idle, a soft body kicking at two points over four seconds, and at 40
units a second a distance-driven loop would have crawled or frozen. The
validator checks a timed loop against its own rate rather than its wearer's
speed.

**A CREATURE MAY BE BORN WEARING ONE OF SEVERAL LOOKS**
(`EnemyData.flipbook_variants`): it picks the base flipbook or one of the
variants, all equally likely, on the VISUALS stream when it spawns, and wears it
for life - the user's fix for a group of Grubs arriving together and moving in
lock-step. The pick is `Actor.look`, which is ALL the creature's own stepping and
drawing reads; `data.flipbook` is only the default it starts from. A first
version drove a picked look off the hatch clock through a second frame function
while the base kept its own phase - two clocks for one picture - and was
replaced by this. A variant must stand where the base does (height, floor,
facing, frame shape), and the validator warns when it does not and refuses
variants on a layered base, whose head and weapon points are read off the base.
Two creatures that pick the SAME look still move in step, since every loop
starts at birth - the user's call to keep it so.

**A flipbook says how wide its shadow is** (`FlipbookData.shadow_scale`, the
radius as a share of the frame's width, 0.42 by default so every other
species is unchanged). The Grub's body fills only 54% of its frame, so the
default spread its shadow half again past the body; 0.26 was picked by the
user from a preview of 0.42, 0.30, 0.26 and 0.22 drawn by the game's own
Enemy node. The shadow is sized by the look the creature WEARS rather than by
a clip playing over it, so it does not jump when a hatch or an attack starts,
and the validator warns when a variant's shadow differs from its base's.

**A SPEED AND ITS cycle_length MOVE TOGETHER.** While the art was being judged
every enemy moved at 300 (each species has its own speed now, and its
cycle_length was scaled with it again). A creature's
TEMPO - loops a second - is what the user judged by eye, so it was kept rather
than the planted foot: scuttleback 144, archback 247.5 (was 66),
shinglehide 80 (was 22.4, which planted its feet exactly). At 300 they play 33,
29 and 52.5 frames a second, all under the limit, and the feet slide in exchange.
A planted foot at 300 would need archback 49.5 and shinglehide 22.4 - 145 and
187 frames a second, which the game cannot show.

A species ENLARGED later takes its stride with it, because a bigger body takes
longer steps: the Shinglehide grew by half (collider 28 -> 42, height 57.6 ->
86.4) and its `cycle_length` went 80 -> 120, so it now plays 35 frames a second;
the Shieldbrow's story is under its charge.

**A CREATURE IS ONE PICTURE THAT CYCLES; A ROBOT IS PARTS.** `FlipbookData`
is the second way to draw a body: one sheet of equal frames side by side, as an
image generator hands them over, the frame picked by DISTANCE travelled for the
same reason the robot's steps are. A bug's painted legs cannot be
assembled from floating pieces, and that difference in construction is also a
silhouette difference: you can tell bug from robot before you can tell colour.
`tools/prepare_art.gd` cuts a sheet with an edge written `256/4`, trimming every
frame by ONE shared rectangle - per-frame trims would make the creature jitter
inside its own picture as frames swap. `EntityData.appearance` wins over
`flipbook` when both are set; with neither, the placeholder circle.

The smallest species is the SCUTTLEBACK, a six-legged roach with a rocking
shell and flexible antennae, in sixteen frames: `scuttleback.tres` over
`art/enemies/scuttleback/walk.png`. Three generated crawlers came before it - a
legged chitin crawler, a slithering chitin worm and a centipede - and none
survived; their art and content are deleted.

Like every species here, the scuttleback's sheet is not cut by
`prepare_art.gd`: `output/enemies/scuttleback/draw.cjs` draws the frames as
vector paths and renders them straight into `art/`, already packed, so
re-running it is the way to change the art. `prepare_art.gd` still cuts grids (`256/5x2`)
for sheets that arrive that way. The picture is 96 x 45 around a round 24
collider, so in a crowd the long bodies overlap each other where the colliders
do not - a known cost of a long creature on a round hitbox. Judged by eye, it
was not the overlap that bothered but bugs SLIDING over each other inside it,
which is why enemies now shove apart rather than collide (see below).

**ENEMIES ARE DEPTH-SORTED, and the layers above them are z_index.** `Actors`
has `y_sort_enabled`, so a bug further down the screen - nearer the viewer -
draws over one further up. Before it the order was SPAWN order, and in a crowd
a bug walking below another was drawn under it: it looked as if it slid over
the top of its neighbour. Measured with --capture-circle at wave 4: 4-13 such
pairs on screen at any moment, 0 after. The kinds keep their layers through
`z_index` rather than through child order, which y-sort would now scramble:
pickups 0, enemies 1, blast flashes 2, projectiles 5, players 10. Mounds lie
under all of it, in a node of their own (`Mounds`) between the arena and
`Actors` - the user's call: over the bodies they hid the bugs.

**A FIGURE TURNS ONLY WHEN THE NEW DIRECTION HOLDS** (`Actor.FACING_HOLD`,
0.15 s). In a crowd separation and the crowd push shove a bug left and right a
frame or two at a time, and turning on every shove mirrored the whole picture
back and forth - 19 flickers in eight seconds of the same run, 0 after, with
the ordinary turns unchanged. A real change of course lasts longer than that.

**AN ENEMY FACES WHERE IT MEANS TO GO, not where it was pushed**
(`Enemy._facing_motion`, the behaviour's own direction before separation and
the crowd push). Turning with the actual movement made a bug shoved sideways in
a pile turn its back on the player while sliding past its neighbour, which read
as bugs slipping over each other. Measured on the default waves at wave 4, an
unarmed player kept alive, two seeds: chasers facing away from the player went
from 35-44% of frames to 1.0-1.6% standing, and from ~9% to 3.4-3.7% kiting.
Players still face where they went.

**A flipbook does NOT bounce.** It once had a Brotato-style stretch and squash
on top of the frames (`FlipbookData.stretch`); the user removed it once the
creature sheets animated their own carapaces rocking, because a painted motion
already says "this is walking" and a scale pulse on top only blurs it. Any
movement a creature needs belongs in its frames, so the field is gone rather
than left at 0 - do not bring it back as a per-creature option.

**Crit is rolled ONCE per shot** into a shared `ShotSnapshot`, so all shotgun
pellets crit together and a piercing shot keeps critting through every enemy.

The roll itself lives on `ShotSnapshot.roll_crit`, not in `WeaponModel`, because
a blast has to make exactly the same one - and two copies of five lines is how a
fix lands in one of them. The x2 default moved with it, to
`StatTypes.DEFAULT_CRIT_MULTIPLIER`: it was a bare `+1.0` inside `WeaponModel`,
so the moment anything other than a gun rolled a crit it read the entity's own
CRIT_MULTIPLIER, found the neutral 1.0, and crit for nothing. The neutral cannot
simply BE 2.0 - `combined_stat` shares only a holder's deviation from neutral,
so that would compound to x4 on every weapon.

**A PLAYER'S BODY COLLIDES WITH NOTHING; ENEMIES SHOVE EACH OTHER APART.**
Touching an enemy hurts, and that is an Area2D question - `ContactHitbox`
against `Hurtbox` - rather than a physics one. Solid bodies on both sides would
let a horde pin a player against the arena wall with no move that helps, which
is the same unfairness `SpawnPattern`'s clearance rule exists to prevent,
arriving through a different door.

Between enemies it is the opposite: crowd separation is STEERING and keeps them
spread out at a distance, and a SOFT PUSH is the floor underneath it for when
steering is not enough - two enemies that overlap are moved straight apart at
`overlap x EnemyData.crowd_stiffness` units a second (10 by default), added to
their velocity by `Enemy._crowd_push`. Without any floor a swarm converges until
it draws as one dark blob - measured at 45-66 enemies, the closest pair sat 5
units apart with a radius of 6 each, which is two bodies overlapping by more
than half.

The floor USED TO BE PHYSICS - enemy bodies on a shared layer, resolved by
`move_and_slide` - and it was replaced because of how physics resolves a block:
it turns the blocked body ALONG the other's edge. Every species' picture is
about twice the width of its collider, so that slide happened entirely under the
drawn bodies and read as one bug slipping over the top of another, smoothly or
in jerks as steering and collision fought. A polygon does not help - it slides
along a flat edge instead and snaps at the corners. A push straight apart has no
edge to slide on. Measured over two runs each, --capture-circle at wave 4:
`defl=` 920 and 1049 with physics, 912/734 with an octagon, 530/632 with a
hexagon, 0 and 0 with the push; the closest pair 49 with physics, 26-39 with
nothing at all, 40-48 with the push, and `deep=` 0 throughout.

`EnemyData.collides_with_enemies` takes one out of the shoving for the big
ones, in BOTH directions - it neither pushes nor is pushed. A boss that its own small bugs
can stop spends the fight shouldering through them; and the asymmetric version,
where it passes through them while they pile against it, is what produces
"why is this thing stuck" bugs nobody can reproduce.

NONE OF THIS WAS A DECISION until somebody watched a play-test and saw a player
standing inside the boss. Both bodies masked `Environment` and nothing else, and
Environment has no geometry in it at all: `Arena` is a `Node2D` that only draws,
and the walls are `world.clamp_to_bounds()` in code. No body in the game
collided with any other, and the only reason it showed on the boss of the time
is that its collider was 26 against an ordinary bug's 9.

**AN ENEMY DOES NOT PAY YOU; IT DROPS.** `EnemyData.currency_reward` is gone and
`Enemy` no longer overrides death at all. A corpse leaves scrap through an
ordinary `EffectSpawn` pointing at a `PickupData`, so what it is worth, how many
pieces it comes in and how far they scatter are authored on the axis everything
else uses - and "enemies drop more" becomes an item rather than a special case in
the payout. It is also the first proof the spawn channel is general: one death
now sends TWO requests of different KINDS, and nothing in `core/` knows which.

**UNCOLLECTED SCRAP IS LOST at the end of a wave.** That is the decision the drop
exists to pose - walking out for it under fire has to cost something, and a wave
end that swept the floor for free would make PICKUP_RANGE and the whole detour
meaningless. Measured with two players kiting: 26 of 48 pieces collected, 22 gone.

**A PICKUP CARRIES ITS OWN MAGNET, and the stat is the upgrade on top.** At
PICKUP_RANGE 0 a player has to pass within their own collider of every piece,
which left 8 of 48 on the floor and quietly cut wave-one income by two thirds.
`PickupData.base_magnet` is the reach that makes the loop work at all; the stat
adds to it. It sits on the PICKUP rather than on eight character files because it
also says something per tier - a salvage core is worth noticing from further off
than a chip of scrap.

**WHOSE SCRAP IT IS is a RUN rule, and it is a ROUND ROBIN.**
`RunModel.credit_pickup` pays the next living player in rotation rather than
whoever walked over it. Currency is a per-player counter with a per-player shop,
so paying the collector is the obvious reading - and on a couch it turns every
drop into a scramble, with the fastest chassis funding itself while a slower one
falls behind every wave. Rotating pays everybody the same without anybody having
to be fair about it, and somebody still has to go and get it. The dead are
skipped, and payment goes through `add_currency`, so CURRENCY_GAIN belongs to
whoever's TURN it is rather than to whoever bent down.

**CORE ASKS FOR ENTITIES; THE VIEW BUILDS THEM.** `EntityModel.request_spawn`
fills a `SpawnRequest` and emits it, `main.gd` drains it into nodes. That is the
exact mirror of `world_position` - the view writes where things are so `core/`
can do geometry, and `core/` writes what should exist so the view can build it -
and neither side gains a reference to the other.

The request carries `EntityData` and no scene path at all, so the channel never
learns what it is making: a splitter's children, a hive's brood and later a
summoned turret or a pickup dropped by a corpse all arrive at one function whose
only branch is on the data TYPE.

**A request is placed by the same axis a wave is.** `SpawnContext.anchor` is the
one field a wave never fills and a request always does, and `SpawnScatter` is
the pattern that reads it. So "these children walk in from off screen instead"
is one authored resource rather than a branch in the view - and the clearance
rule is deliberately NOT applied, because a splitter bursting where it stood is
a consequence the player earned rather than an ambush they had no answer to.

**It is a SIGNAL, not a queue on the run, and the difference from
`blast_resolved` is worth stating.** A blast has already happened and the signal
only lets the view draw it; a spawn has NOT happened and cannot without a
listener. Both keep `core/` runnable headless, but a scene that forgets to
connect this loses the effect rather than its picture. An effect firing on a
dying enemy cannot reach `RunModel` - it has no reference and must not be given
one, RefCounted having no cycle collector - and it does not need one: the entity
it fires on is already what the view listens to.

**`SpawnRequest.requester` is WEAK.** The usual requester is a corpse, and a
strong reference would keep a dead enemy's whole model - stats, effects,
statuses - alive for as long as the request lives.

**ON_TICK NOW FIRES ON ENEMIES TOO, and only where something listens.**
`RunModel.advance_wave` raises it on every player once a frame; nothing did the
same for the horde, so an enemy effect on a schedule - a nest releasing young
every few seconds - had no heartbeat at all. It lives on `Enemy` rather than `Actor` because players
already get theirs from the run, and doing it twice would double every player's
regeneration. The `has_listeners` guard is not about the dispatch but about the
PAYLOAD: seventy enemies would otherwise allocate a TickEvent every frame to
hand it to nothing.

**A MOVEMENT BEHAVIOUR STEERS *AND* THROTTLES.** The length of what
`get_direction` returns is a speed share, capped at 1. It used to be documented
as normalised and the view enforced that by normalising whatever came back, so a
behaviour could only ever point - a skirmisher retreated exactly as fast as it
advanced, and no amount of authoring could say otherwise. A behaviour returning
ZERO STANDS: separation does not steer it, and only the soft crowd push moves
it out of what it overlaps. It used to be moved by separation at full speed,
and a Silkfang pausing between darts in a crowd was flung about - with 69
enemies piled round a standing player, its paused frames averaged 393 u/s
(faster than it walks) and 99% of them moved over 100; after, 139 and 74%,
the rest being the push.

**`KeepDistanceBehavior` is a shooter's footwork**, and the Lyrehorn's. Three
zones by distance to the target: further than `hold_distance + hold_slack` it
walks in, inside that it stands or circles (`circle_speed_share`, 0 stands),
and closer than `retreat_distance` it flees straight away along the line from
the target. It never decides whether to shoot - the weapon fires on its own
clock in every zone.

- **The slack is a hysteresis.** It enters the hold at `hold_distance` but
  leaves it only past the slack, or an enemy on the boundary flips zone every
  frame and re-chooses its direction with it.
- **Which way it circles is chosen on ENTERING the hold, and again on every new
  entry** - the user's spec: a player stepping back far enough to make it walk
  in again resets it. It continues the way it was already drifting round the
  target (`MovementState.heading`, written by the view, separation included),
  so a bug nudged sideways by the crowd keeps going rather than turning back
  through it; a bug walking straight in flips a coin on the COMBAT stream.
- **It circles BENT towards `hold_distance`**: a pure tangent spirals outwards
  and would walk itself out of the hold.
- **Two circling into each other is not its business.** Separation steering and
  the crowd push move them past one another.
- **The validator warns when it holds beyond its weapon's RANGE** - it would
  stand in the open never firing - and refuses a flee radius not below the hold
  radius, which flees and never holds. Verified by setting the hold to 800.

`MovementState` is back for it: the zone and the circling direction live PER
ENEMY, handed into every call, because the behaviour is a `.tres` the whole
wave shares. Every Lyrehorn turning the same way on the same frame is what
keeping them on the resource would look like.

**`ChargeBehavior` is the Shieldbrow's**: it chases at `approach_speed_share`
of its speed, and once within `trigger_distance` it STOPS for `windup_time`,
then dashes straight for `charge_length` units at full speed, then CHASES for
`recovery_time` (3 s, the user raised it from 1.5) before it may wind up again, however near the player
is. It first went straight into the next wind-up, the user's first spec; play-
testing found a player still in range met stop after stop on the spot, so it now
walks at them in between. Measured, --capture-still: `charge=` reads 3/0/0 for
about a second after each dash before the next 3/1/0. Its phase, clock and
committed aim live in `MovementState`.

- **A committed behaviour is not steered by the crowd.** `MovementState.committed`
  makes `Enemy` take the behaviour's direction as given: separation steering
  would drift the stop and bend the dash, and both are the telegraph. The soft
  crowd push still applies - it keeps bodies out of each other, it does not
  steer.
- **The dash length is a DISTANCE, turned into a clock when the dash starts**
  from the speed at that moment, so a slow landing mid-dash shortens it rather
  than stretching it.
- **The Shieldbrow's MOVEMENT_SPEED is 900** - the dash - and it walks at a
  third of it, 300, like everybody else. A faster or slower dash is that stat
  and the share moved together. `_test_every_authored_enemy_has_its_written_numbers`
  compares the WALK for a charger, so it still asserts one shared pace.
- **Its picture grew by a third and then a quarter** (height 80 -> 133,
  collider 38 -> 63.2, visual 45 -> 74.8) and `cycle_length` grew with it to
  256, because a longer body takes longer strides and a faster dash needs them:
  its legs play 19 frames a second walking and 56 dashing, under the 60 the
  validator allows. At the original stride a 900 dash would have played 100. Its sheet is 256 px a frame and
  the picture is now 213 units wide, so on a 4K screen it is drawn upscaled -
  re-render it larger if that shows.

Measured at --capture-circle, wave 4, at the first numbers (0.5 s, 500 units):
`charge=` reads 3/0/0 as three Shieldbrows walk in, 3/3/0 for the stop, 3/0/3
for the dash - during which the kiting player went 60 -> 20 - and 3/1/2 as one
goes straight into its next wind-up after the dash. At the current 0.8 s and
750 units the stop reads for 0.7-0.8 s of shots and the dash for 1.2 s.

**`InterceptBehavior` is the Reaperclaw's**: it walks to a SPOT beside the
player - `side_distance` (140) off them, on the side it arrived from turned by
up to `side_spread` (1 rad) so a crowd fans out - and the spot runs AHEAD of a
moving player by `lead_time` (0.8 s) of their measured velocity, capped at
`max_lead` (360). Standing, the player has a mantis parked beside them;
running, it cuts across their path instead of trailing it, which reads as
following and heading off at once. Two attempts came first and the user turned
both down: a plain stop at 320 (lifeless) and circling clockwise at a fixed
radius (it paced round a player who stood still).

- **The player's velocity is MEASURED in core/**, from the target positions
  handed in frame to frame and smoothed, so nothing in the view had to learn
  about it. A jump faster than 2000 a second is a teleport, not speed.
- **It slows over the last `slow_radius`** so it arrives rather than
  overshooting and jittering about the spot.
- **The validator warns when the spot is within touching distance**, the two
  colliders - parked ON a standing player it would deal contact damage at rest.
  Verified by setting `side_distance` to 50.

Measured with a standing player (--capture-still): the nearest Reaperclaw
settles 130-144 from them and stays; kiting (--capture-circle), it keeps
170-320 off and turns up ahead of the player rather than behind.

**`WanderBehavior` is the Sicklewing's**: it ignores the player and crosses the
arena in straight legs - at a random point and on THROUGH it, until it comes
within a margin of the edge it is flying at. The margin is rolled per leg
between 0 and `max_edge_margin` (10%) of the arena's size on that axis, so a
crowd of them does not turn on one line. A horde that follows is something to
walk away from; this is something to walk AROUND.

- **The next point is drawn from the arena shrunk by the LARGEST margin**, so a
  new leg always heads away from the edge that ended the last one. Otherwise it
  could turn back into that edge and end its leg again every frame.
- **Only edges it is flying TOWARDS end a leg.** One behind it never does.
- **The arena reaches it as numbers**: `Enemy` writes `MovementState.arena`
  from `WorldModel` once, the `world_position` trick again. An empty arena
  means no edge ever ends a leg, and the wanderer flies into the wall and slides
  along it - so a new scene hosting a run must bind the world before an enemy is
  added, exactly as `main.gd` does. A rectangle only: a round arena would need
  its own edge test.

Measured at --capture-circle, wave 4: `wander=` - Sicklewings on the field and
their average distance to the player - reads 600-1000 throughout, while the
chasers close to nothing; zoomed out, they are scattered across the arena on
legs of their own.

Orbiting at a fixed radius was built, measured and deleted with the old roster
(see *Current state*), and so was a first charge; what they taught is why the
charge above is shaped the way it is:

- **A charge is dodged, not out-walked, and THE STOP IS THE TELEGRAPH.** A thing
  that was moving and suddenly is not is the loudest signal a top-down game
  has, and it needs no art. The dash was NOT re-aimed - one that tracks is a
  fast chase, and stepping aside would do nothing - and the aim was committed
  at the END of the wind-up, so it was what the player had the whole telegraph
  to read. A recovery after it was the punish window.
- **MOVEMENT_SPEED was the DASH speed** and the approach a share of it, because
  a share is capped at 1. The other way round needs a behaviour allowed to
  exceed its own stat, and a slow status stops meaning what it says.
- **A behaviour's phase and clock live PER ENEMY**, never on its `.tres`, which
  Godot caches globally: on the resource, every charger in the wave wound up on
  one clock. The same split `EffectInstance` exists for.
- **A TELEGRAPH MUST CONTRAST WITH THE BODY, NOT WITH THE BACKGROUND.** The
  first accent was red, on an enemy placeholder that was already red: the state
  line read `windup=2` and the screenshot showed nothing. That is the whole
  argument for reading the PNGs as well as the numbers, in one bug.
- **Lowering MOVEMENT_SPEED is not the same as a slower retreat.** The stat is
  read for closing, circling and retreating alike, so a skirmisher slow enough
  to catch was also too slow to skirmish. A knob belongs on the one phase it is
  about.

**AREA DAMAGE IS A SHAPE PLUS AN OCCASION, and neither knows about the other.**
`BlastData` says how far, how hard and whose side; `EffectBlast` says when. They
multiply rather than add: one blast resource covers every occasion and one effect
covers every shape, so a bug that bursts on death, an item that detonates
whatever you kill and a projectile that goes off where it lands are three
authored files and ONE class. The rule for where it goes off is stated once -
WHERE THE EVENT HAPPENED - and `EffectBlast` branches on its authored trigger
rather than on the payload's type, because reading the type would couple it to
whatever some other system happens to pass.

**A BLAST IS A SHOT.** It fills a `ShotSnapshot`, runs `CALCULATE_DAMAGE` on the
weapon and then the source, and rolls one crit for the whole explosion - so
everything caught crits together, exactly as eight shotgun pellets do. Damage
lands through `apply_damage`, which is what gives a blast armor, dodge,
lifesteal, status-on-hit items and kill credit with nothing written for any of
them. The distance taper cost nothing either: it is the `retained` argument
`to_damage_event` already took.

An explosion set off by a bullet INHERITS that bullet's crit rather than rolling
again (`ShotSnapshot.inherit_crit`), because it is part of the same attack. An
explosion triggered by a KILL rolls its own, because that is a second attack.
The difference is one authored trigger apart and worth being deliberate about:
rolling twice would quietly make CRIT_CHANCE worth more on explosive weapons.

**WHOSE SIDE is one fact now.** `WorldTypes.Faction` is the only word `core/` has
for it, `EntityModel.faction` carries it, and the view writes it exactly as it
writes `world_position`. `Actor._join_faction` is the ONE declaration from which
the group an actor joins, the group its weapons hunt, its attack layers and its
model's faction all derive - four facts that used to be set one at a time in two
subclasses, which is four chances to say "players" and mean "enemies".

NEUTRAL is deliberately not the negation of hostile: two neutrals are not
comrades, they are simply not in the fight. Without that, every future explosion
levels the scenery by default.

**Friendly fire is a FIELD, not a decision.** `BlastData.reach` is HOSTILE,
ALLIED or EVERYTHING, so "does a bursting bug hurt other bugs" is one line in a `.tres`
rather than an argument. It ships on HOSTILE - a horde that partly kills itself
is a real design lever and an unmeasurable one, and turning it on later costs
nothing.

**The view learns about explosions from ONE signal.** `EntityModel.detonate` is
the only door in, and it emits `blast_resolved`; `main.gd` connects it where it
already pairs models with nodes, so `Actor` knows nothing about explosions and
`BlastFlash` knows about a `BlastEvent` and nothing else. `core/` behaves
identically when nothing is listening, which is what keeps the headless suite and
the running game the same code.

**A chain of explosions happens inside ONE frame, and the census is cached for
the frame.** `BlastData._targets` therefore re-checks `is_alive` rather than
trusting the census answer. The damage was never wrong - `apply_damage` refuses a
corpse - but a capped blast spent its three targets on things already gone.
Measured: nine explosions reporting fifty victims, twenty-nine after the fix,
with the explosion count unchanged.

**One scene per ROLE, not per variant.** `character.tscn` serves every playable
character; `enemy.tscn` every enemy and boss. Identity comes from `.tres`. Scene
inheritance per variant was rejected as fragile and combinatorially useless;
script inheritance by responsibility (`Actor` → `Character`/`Enemy`) is fine.

**A downed player is not freed; an enemy is.** `Actor._on_model_died()` calls
`queue_free()`, and `Character` overrides it to go down instead. The model stays
in `RunModel.players` holding its currency, its items and its HUD panel, because
`RunTypes.DeathRule` may yet stand it back up — freeing the node would make that
impossible. Two bugs became reachable the moment corpses started persisting, and
both are now guarded in `EntityModel`: damage on a corpse awarded a second kill
(the credit only checked `not is_alive`), and `heal()` raised `current_hp` above
zero while `is_alive` stayed false.

**Death is a run rule, not a constant.** `RunModel.death_rule` switches between
revive-next-wave, permadeath and shared-fate, and the wave loop is identical for
all three. A challenge mode is meant to be that dropdown and nothing else; if a
future mode needs a second copy of the loop, the rule was modelled wrong.
Revived players stand up when the SHOP OPENS, not when the next wave starts —
a player who cannot spend the currency they died holding falls further behind
every wave, which is the spiral the forgiving rule exists to prevent.

**No health bar over an enemy**, as in Brotato - `Actor.shows_health_bar`, which
`Enemy` turns off. A swarm of bars is noise drawn over exactly the bodies the
player is trying to read. Players keep theirs.

**HUD layout is driven by player count.** One panel per player, one corner each
(P1 top-left, P2 top-right, P3 bottom-left, P4 bottom-right), right-hand panels
mirrored so their contents hug the edge they are anchored to. Deliberately not a
bar along one screen edge: this is a top-down game where the edges are where
enemies arrive from, and chrome there costs reaction time. Only what players
genuinely share — wave number and clock — sits in the middle. `PlayerPalette` is
ONE table used by both the blob on the floor and the corner describing it; a
panel whose colour does not match its character is worse than no colour at all.

**The arena is larger than the screen.** `ArenaCamera` follows the players and
widens to hold all of them; scattering to opposite corners pulls the whole map
into frame, which is intended. Enemies dig out of the ground inside the arena,
a band away from a player (see SpawnBurrow under *Current state*), not at the
arena rim.

**THE GAME IS IN BROTATO'S UNITS: one world unit is one pixel at zoom 1.**
The arena is Brotato's exactly - `test_arena` is `base_extents = (1024, 768)`,
2048 x 1536, 4:3 - the camera's `default_zoom` is 1.0 as Brotato's is, and the
player's body is Brotato's player: `collider_radius` 24, drawn at
`visual_radius` 32 (its potato is about 64 px of picture round a 48 px collider).

It got there in one deliberate step, asked for by the user: every SPATIAL number
in `content/` and every spatial default in `core/` was doubled - speeds, RANGE,
PICKUP_RANGE, reach, recoil, hitbox and cluster radii, spawn distances, blast
radii, orbit and charge distances, projectile and magnet speeds - and the zoom
halved, so the game plays and frames exactly as it did, in units that can be
compared with Brotato number for number. Only BASE and FLAT modifiers moved;
PERCENT and MULT are ratios. Draw widths in `scenes/` were doubled with them so
lines keep their thickness on screen.

**EVERY character is player-sized**: all eight are 24 / 32, the player's body
in Brotato. Enemies are NOT - each species has its own collider and drawn size
(24 to 64), and kinds are not meant to share one.

`Weapon.MELEE_RANGE_NEUTRAL` is 200 because of the doubling: for melee, RANGE
is a multiplier on the swing's own reach, and it doubled with every other
distance (a gun's RANGE is a distance, and so is every flat bonus), so the
neutral doubled too or every blade would have reached four times as far.

Before this the arena was 515 x 385 extents at zoom 2.0, and before THAT
1150 x 650 at 1.35 - 96 player-diameters across, room to run away from
everything, not this genre. Numbers elsewhere in this file that predate the
change (measurements, historical bugs) are in the old half-size units.

---

## Rules that break things when violated

**Enums are APPEND-ONLY.** `StatTypes.Stat`, `Modifier`, `CounterTypes.Counter`,
`Hooks.Hook`, `WorldTypes.*` are serialized into `.tres` as bare integers.
Inserting a value in the middle silently reinterprets every content file.

**No manager holds a reference back to its owner.** `host` is passed as a call
argument. `RefCounted` has no cycle collector — a mutual reference never frees.
This was a measured leak, not a theory.

**No effect may store an `EventPayload` in a field.** Payloads reference
entities, entities own the dispatcher, the dispatcher owns the effect. Caching
one closes a cycle. Measured at 33 leaked objects. Copy out what you need, or
hold a `WeakRef`.

**Writing project files from PowerShell:** use
`[System.IO.File]::WriteAllText(path, text, (New-Object System.Text.UTF8Encoding($false)))`.
`Set-Content -Encoding utf8` adds a BOM in PS 5.1, which the `.tres` parser
rejects — and the tests still pass because Godot falls back to cached imports,
so the failure only shows in the import log.

**GDScript gotchas hit in this repo:** `_get` is a reserved `Object` virtual and
shadowing it breaks the whole script; `:=` cannot infer a type from `Dictionary`
access, `get_script()` or **`weakref()`** — all return `Variant`, and the
resulting warning is treated as an error, which skips the entire suite rather
than failing one assertion; lambdas capture by **value**, so assigning to an
outer local inside one is silently lost (capture a one-element `Array` instead —
the array is a reference, so mutating its contents survives).

**Readiness goes through `RunModel.set_player_ready()`, never through
`ShopManager.set_ready()`.** The manager's flag is not what the run watches, so
calling it directly flips a boolean nobody reads and the shop never closes. The
UI did exactly that and the bug survived a full test suite.

**A test that follows the correct path cannot catch a caller taking a different
one.** That is the general lesson from the above, and it is worth more than the
bug: every readiness test called the run's function — precisely the step the UI
was skipping. When a bug is "the caller went around the API", the test has to
assert the difference between the two paths, not the behaviour of the right one.

**A MODEL THE VIEW NEVER WIRES FAILS SILENTLY - AND WOULD FAIL IN A SHIPPED
BUILD.** The one thing on this list that no test can catch and no crash will
announce.

`core/` asks the world for things through SIGNALS on `EntityModel`, because it
must not hold a reference to a scene. Five ride that channel today:

| signal | what is lost if nothing listens |
|---|---|
| `spawn_requested` | every drop and every hatched enemy - **the run's whole income** |
| `blast_resolved` | the explosion's picture, though its damage still lands |
| `fuse_lit` | **every explosion with a fuse, damage included** - the view's `FuseWarning` is what burns it down |
| `zone_laid` | **every puddle and cloud after its first hit** - the view's `ZoneMark` burns its clock down |
| `arc_struck` | the lightning's picture, though its damage still lands |

`main.gd._watch(model)` is the ONE door that connects them, called from the
player spawner and the enemy spawner. The realistic failure is not somebody
unplugging it - that would be visible in a diff. It is a NEW way of putting
something into the world that never calls it:

- a second scene hosting a run — **a demo build, a tutorial, a single-wave
  "try it" entry point, a boss rush**;
- a save being restored into a fresh run;
- an enemy placed by hand in a level instead of by the spawner.

In every one of those the game still runs, nothing errors, and enemies simply
stop dropping. A player would experience it as an economy that feels wrong,
which is exactly the report nobody can act on. **`main.tscn` is not the only
scene that will ever host a run, and the day there is a second one is the day
this bites.**

THE GUARD IS A NUMBER IN FRONT OF A PERSON, not a test: `scrap=N/M`,
`spawns=N/M` and `blasts=N/M` in the capture state line. `core/` behaves
identically whether anything is listening, so the headless suite asserts that
the REQUEST was made and can never tell you that nobody built it. That is the
same shape as `world_position`, which nothing wrote for five branches while
every suite stayed green.

Before cutting any build somebody else will play, run a capture and check those
three read non-zero. It costs thirty seconds and it is the only thing standing
between a wiring mistake and a demo where money never appears.

**Watch the import log, not just test results.** Parse errors can leave tests
passing while silently skipping assertions.

**THE CONSOLE BUILD DOES NOT PRINT ANALYZER WARNINGS - only the editor does.**
Shadowed base-class properties, integer division, unused parameters and unused
signals never appear in `--headless --import`, in a test run or in a capture, so
none of the verification this file leans on can see them. They accumulate
invisibly and are only noticed by whoever opens the project.

That makes them worth clearing to ZERO rather than triaging, because a warning
list nobody can see from the command line is one that only works while it is
empty. Where the code is deliberately integral, say so at the site with
`@warning_ignore("integer_division")` and a reason; where it shadows
`scale`, `visible` or `name` on a Node, rename it - those are one typo away from
moving, hiding or renaming the node instead of touching a local.

**Never put comments in `project.godot`.** The editor rewrites the whole file
on save and drops them, along with any setting that happens to equal its
default. Explanations for project settings belong here instead.

---

## Current state

Playable vertical slice with a closed loop, win and lose included. Arena with
bounds from the model, character and enemies from `.tres`, chasing AI with
separation, contact damage, projectile and melee weapons, waves with
budget-driven escalation, currency from kills, following camera, 1–4 local
players, per-player HUD, downed players with a configurable death rule, a run
that ends in victory or defeat, a spawn system with swappable placement
patterns, group arrivals, co-op scaling and authored per-wave modifiers, and a
per-player shop — rolling by tier weight, pipeline pricing, buying, selling,
rerolling, stat payment and ready-up — and a status system whose four statuses
differ only by authored numbers. 146 items and 61
characters authored.

A RUN IS TWENTY WAVES, about twenty minutes of fighting: 35 s for the first,
5 s more each, 65 s at most. **It gets harder through the CROWD and the KINDS in
it, never through code scaling HP** - the user's rule. `default_waves.tres` says
which species comes in on which wave and which drops out (`docs/enemy_list.md`
has the table): weak ones only until the Grub on 6, armour from 7, chargers
from 8, the Broodweaver's eggs from 11, waves 9, 14 and 19 a horde of weak
bodies for the money, a Stiltfang as the boss of 10 and three on 20.
`WaveTable.events_per_wave` adds arrivals as the waves go, or a growing budget
would come as ever bigger lumps at the same twelve moments.

EVERY SPECIES HAS ITS OWN NUMBERS, and they are SMALL. The weakest have 2 HP, so
anything kills them in one hit; Shinglehide (ARMOR 15) and Ironbloom (20) are
the wall a fast weapon with small hits runs into. Players walk at 440 and
nearly everything is slower than 300, so nobody NEEDS movement speed.
`_test_every_authored_enemy_has_its_written_numbers` holds the table; retuning
a species is an edit there as well.

THE NUMBERS WERE SET WITH A BOT, not by feel: a headless script that kites with
a human's reaction delay, collects, shops and plays a full run in half a
minute. It is `tools/simulated_run.gd` now, and `tools/simulate.gd` plays groups
of them, one thing changed per row: every weapon family as a whole rack, every
class, every character, and a player who does not play - the last FAILS the
command when such a player lives too long. The shop is really stocked with only
the weapons under test, so prices and tiers count. It says whether a curve is sane and whether
a character is broken; it does not say whether the game is fun.

HOW FAR A BOT GETS IS NOT HOW STRONG A WEAPON IS. The careful bot keeps away from
what a blade has to touch, so it made every melee weapon look weak, and they were
made stronger for it until a player wiped out groups in a few frames.
`--style=hunt --unkillable=N` answers the other half: a bot that walks into the
bugs, cannot die and stops after wave N, ranked by how many enemies are ALIVE on
average, beside what it was hurt for. Twelve waves, one seed: melee 14 alive and
twice the damage taken, guns 12. On waves 1 to 5 everything clears everything, so
nothing is told apart there.

THE BOT MUST ALSO STAND STILL. It only ever kited and shopped, so it answered
"can this be won" and never "can this be lost", and the first play-test found a
player with three starter weapons standing on one spot to the end of wave 7.
Two more modes ask it: stand still with a pistol, a shotgun and a saw and buy
nothing, and kite with the same three. Before: standing died on waves 7, 8 and
10. After, three seeds: untouched to wave 4, down to 5-32 HP on wave 5, dead by
6.

THE EARLY WAVES ARE CROWDED (34 + 62 a wave, growth 1.065), after a play-test
called the game winnable without a keyboard: what wave 7 used to hold was wanted
in wave 2. Kills per wave with the bot, before and after: 24 -> 36 on wave 1,
44 -> 90 on wave 2, 66 -> 150 on wave 3, 180 -> 390 on wave 7. For scale,
Brotato's first seven waves hold 32, 42, 69, 90, 140, 175 and 220.

- **A slow weapon sets the ceiling of waves 1 and 2.** At 50 + 85 wave 2 did
  match the old wave 7, but a rack started on ONE battle rifle or slug gun died on
  wave 1: 52 bugs in 35 s is more than it can shoot. Raise the start only
  together with what a character starts with.
- Eight runs of the bot: 4 won, one lost on wave 2, the rest on 5 to 8. Standing
  still, or buying nothing, ends on wave 5. Those who win still coast from about
  wave 12.
- More bodies also pay more, so the prices went up with them
  (`ShopData.price_per_wave` 0.25, compounding by `price_growth` 1.04): a winner
  ends on 90-130 items.

A PLAYER'S SHOT IS A FAST CAPSULE THAT ENDS AT ITS RANGE (the user's call: it was
a slow ball that crossed the arena and killed something nobody aimed at).
`ProjectileData.expires_at_range` ends it, a BOUNCE lets it off, and gun ranges
came down by a third with it. At 2800 a second it steps 47 units a frame, so its
collider stretches back over the step (`sweep_length`) and what it hits is
reported at the contact point, not at its nose.

EVERY GUN SHOOTS ONE ROUND (`ProjectileData.Shape.TRACER`), the user's wish: a
brass bullet with a dark outline, designed by the user with another AI and picked
over a glowing ray because it is drawn the way the creatures and floors are. The
WEAPON says how big (`shot_size`) and how long a tail (`shot_trail`), because
forty families share `bullet.tres`.

- **`BrassArt` holds every shape of it**: the round, the flash at the barrel and
  the star where it lands. All three are drawn from code; there is no texture and
  no generator for a shot.
- **Tails are SHORT** (64), the user's call, on everything but the Long Rifle and
  the Bug Bazooka. The size follows the kick and how many shots go at once;
  `"look": [size, tail]` in `weapon_families.gd` sets both by hand.
- **Never a thick tail**: previewed and turned down. A tail is no wider than a
  pistol's, whatever the size.
- **`ShotTrail` is a node of its own because it outlives the shot**: at 2800 a
  second a round is drawn four or five times, and the tail running up to where it
  ended is what the eye catches. It follows the way flown, ricochets included.
- Looks only. Enemy shots, grenades, spines, saws and flames keep their own shapes.

A GUN KICKS (`WeaponData.kick`): it jumps back in the fist and settles over
0.14 s, flashes at the barrel for 0.05 s, and leaves an `ImpactSpark` where it
lands, all sized by that one number. It is looks only - it moves and hurts
nobody. There is no SOUND in the game yet, which is the missing half.

EVERY WAVE STARTS ON FULL HEALTH, as in Brotato (the user's call): `start_wave`
sets every living player to MAX_HP before ON_WAVE_STARTED, so an effect that
costs health at the start still costs it. It is written, not healed - no
CALCULATE_HEAL, no ON_HEAL for everybody at once. Nothing heals in the shop, a
revived player stands up on half and starts the wave full, and HP_REGEN and
healing now matter only DURING a wave. Measured with the bot, 20 runs of 20
characters: 13 won, against 6 of 10 on a different mix without the refill; the
early losses are one-weapon and melee starts.

THE GRUB HATCHES: a larva that crawls at 40 and cannot get away. Killed
in time it dies like anything else and drops its scrap; left alive for
`hatch_time` (14 s) it hatches into `hatches_into` - a
Stiltfang (below).

IT KEEPS TO ITSELF (`SkittishBehavior`): it never walks at the player. It
rests 1-3 s, strolls to a random point up to 160 away inside the arena, rests
again - and when a player comes within 260 it walks straight away from them,
calming down only past 360 (a hysteresis, or a larva on the line turns round
every frame). At 40 it is still easily caught: fleeing buys it time, not
safety. A stroll the crowd keeps it from finishing is given up after 6 s. The
validator refuses a negative distance or a rest_max below rest_min, and warns
when calm_distance is not beyond flee_distance - both verified by breaking
grub.tres. Measured: with the player standing (--capture-still) and kiting
(--capture-circle) `shy=` reads 0 fleeing and the larvae stay ~1000 off where
they spawned; walking at them (--capture-chase) it reads 2/2 as both flee,
and the player still catches and kills them.

- **The hatch is the CREATURE'S, on `EnemyData`** - what it becomes, when, the
  clip and its release frame - for the reason death clips are: the clip is its
  art. The clock math (`hatch_frame`, `is_hatched`, `hatch_finished`) is in
  core/ and asserted; the age is counted by `Enemy` on the physics clock, so
  pausing pauses it.
- **The new creature is born ON the release frame, at exactly `hatch_time`.**
  The clip starts its lead earlier and the larva stands for it - and it can
  still be killed through that second, which stops the hatch.
- **Only a hatch plays the tearing.** A larva that is killed dies the ordinary
  way, with no clip.
- **It LEAVES rather than dies** (`EntityModel.leave()`): no ON_DEATH, so no
  scrap, no death effect and no kill credit - letting it hatch is a cost, not a
  payday. The newborn comes through the spawn channel like a drop, so
  `spawns=` counts it. What is left is a picture: out of the enemies group,
  its areas off, no shadow, freed when the clip has played out.
- **`CRAWLS`, `HATCHES` and `SKITTISH` in core_test** are where a slower species and a
  larva are written down, beside ARMED. The validator warns about half a hatch,
  a release outside the clip, a hatch_time shorter than the clip's lead, and a
  hatch with no clip - each verified by breaking grub.tres. A larva hatching
  into itself does not even load.

Measured, --capture-still against Grubs only: `hatched=` reads 0/15 for ten
seconds and then rises by three a group as each one tears; the screenshots show
the swelling, the Scuttlebacks standing where the larvae were and the skin
falling away with no shadow under it, and `scrap=` does not move on a hatch.
The Grub comes from wave 6.

ENEMIES DIG OUT OF THE GROUND (`SpawnBurrow`, `content/spawn/burrow.tres`),
the default for every entry of both wave tables. "Just off screen" stopped
being a place: the arena is 2048 x 1536 and the view at zoom 1 is 1920 x 1080,
so the ring's point usually fell outside the arena and was clamped back to the
wall - often on screen - or fell back to a random point on the rim, and two
players at opposite ends of the map leave no off screen at all. A burrow picks
a point 350-800 from a player, inside the arena, the players taking TURNS
(`SpawnContext.turn`, counted by the spawner because the pattern is a shared
.tres), and keeps the clearance against every player on every member.

- **A mound warns, and the mounds are the user's art**: five 30-frame clips at
  20 fps, one picked per creature on the VISUALS stream, each growing, flashing red and bursting. The creature
  is born on `release_frame` (20) and the mound plays on under it,
  collapsing - `output/enemies/spawn_mounds/playback.md`.
- **Every floor has its OWN five mounds, made of it** (`FloorData.mounds`,
  `content/floors/<floor>.tres`): the same five shapes in the floor's colours,
  with stone fragments of its own kind, the user's art. The clips belong to
  the FLOOR and the timing (`release_frame`, the warning, stamping) to
  `SpawnBurrow`, so the validator checks every floor's clips against every
  burrow's release frame once everything is read - verified by setting it to
  30. A floor with no mounds makes enemies simply appear, and is warned about.
  The one shared set the floors' sets were drawn from is deleted. A first
  version found a floor's sheet by its file name and the variant by the old
  clip's file name; it was replaced by this before it was committed.
- **The warning lasts `warning_time` (1.5 s), not the drawn 1.0 s** - the user
  found the drawn one too short. Frames 0-19 are STRETCHED over it, the way
  the Lyrehorn's attack frames are stretched over its charge, and the ten
  collapse frames keep their drawn 0.5 s, so a mound is gone 2.0 s after it
  appeared. Lengthening it again is that one number, not a redraw.
- **The clock is `BurrowArrival` in core/, the picture `BurrowMark`**, the
  BlastFuse split again. It releases on the call that CROSSES the release
  time, so a long frame cannot skip it, and exactly once. The mark advances
  on the physics clock, so pausing pauses the dig, and the creature is added
  from `_physics_process`, never inside a physics callback.
- **The creature does not exist until it is out**: it cannot be shot through
  the mound and cannot hurt anybody. A wave end frees every mound still
  digging, so nothing climbs out into the shop.
- **Only waves dig.** A spawn REQUEST - a mother's young, a hatch, scrap -
  keeps its own pattern: a hatch and scrap arrive at once, and the
  Broodweaver's eggs are THROWN (SpawnToss, under the Silkpod).
- **STANDING ON A MOUND RUNS IT BACKWARDS** (the user's call). In Brotato
  standing on the X cancels the spawn and the X vanishes, but a mound that has
  grown cannot just vanish, and one bursting with nothing in it would be a
  lie. So while a living player's centre is within `stamp_radius` (50) of the
  spot, the clock runs back at `rewind_speed` (1, as fast as it grew) from the
  moment they step on; stepping off lets it grow on from where it was; rewound
  to the start it is SMOTHERED - gone, nothing let out. Once the creature is
  out, standing there changes nothing. Any player counts, a downed one does
  not. A delay before the rewind starts may come later.
- **A smothered arrival is NOT moved elsewhere** - the user ruled relocation
  out.
- The validator refuses a band with no floor or upside down, and a
  `release_frame` outside any mound's frames (nothing would ever come out),
  a negative stamp radius and a rewind that never sinks - verified by breaking
  burrow.tres.

Measured, --capture-still against Broodweavers only: `burrows=` reads 1/1/0
while the first mound digs and 0/1/1 the frame the creature is out; the
screenshot shows a red-flashing mound up and to the right of the player and
the Broodweaver standing on it next. Enemies now arrive 350-800 from a player
instead of walking in from ~1100, so a run feels harder - a standing player
was killed by the first brood 3.5 s in. Smothering, with the band temporarily
at 150-300 and the stamp radius at 160 so a circling player crosses mounds:
`burrows=` read 0/1/0/1 - the first mound smothered, nothing let out, the
enemy count staying 0 - and the later ones released as usual. A rewind
halfway was not photographed; its arithmetic is asserted headless.

THE BROODWEAVER LAYS SIX EGGS WHEN IT DIES, the thirteenth species: a
spider mother crushed under six egg cocoons, slow (90) and meant to be easy
to kill - the young are the threat. Its death is two ordinary `EffectSpawn`s
on ON_DEATH, its scrap and six SILKPODS; nothing in code knows it is a mother.
`BROODS` in core_test is where that is written down.

THE SILKPOD IS AN EGG, the fourteenth species: a Grub that never moves. It is
laid where the mother died, hurts on contact like anything else, takes a
little more to break (40 HP, ARMOR 5 - placeholders) and drops scrap when it
does; left alone it hatches through the Grub's machinery into a SILKFANG
(below). It is drawn 75 tall (collider
20) - twice its first size, the user's pick from a preview of x1, x1.5, x2 and
x2.5 beside the mother, the size of the cocoons on her back. A mound would have been wrong
here - in Brotato a death spawn gets an X, but a mound says "something is
coming up out of the ground", and these come out of the mother.

THE EGGS ARE THROWN (`SpawnToss`, `content/spawn/toss.tres`): each flies out
of the dying mother along an arc 90 high for 0.55 s, its shadow sliding
along the floor under it, touches down flattened, hops 14 high for 0.22 s
and only then exists - the user's pick of three previewed arcs (low and
quick, high, high with a hop), because eggs simply appearing on the frame
she died read as wrong.

- **A creature in the air does not exist** (`TossArrival`, the BurrowArrival
  split again; `TossMark` draws it): it cannot be shot, cannot hurt anybody,
  and its hatch clock starts on the ground. It lands exactly once, on the
  frame that crosses flight + hop, from `_physics_process`. A wave end frees
  whatever is still in the air.
- **It is drawn on its first frame**, the one the creature is born on, so the
  hand from the picture in the air to the creature does not jump.
- **Only enemies fly.** Scrap asked for with a toss lands at once.
- **It lands where SpawnScatter would have put it**, 130 round the mother
  here rather than the default 68, so the throw has somewhere to go.
- The validator refuses no flight time, a negative height, a squash of 1 or
  more and a negative radius, and warns about a hop with no time - the first
  verified by setting flight_time to 0.
- Measured, --capture-still against Broodweavers only, shots 0.05 s apart:
  `tossed=6/6/0` and `enemies=0` the frame she dies, `tossed=0/6/6` and
  `enemies=6` 0.75 s later; the screenshots show the eggs high in the air
  and then on the floor round where she stood, in the same spots.

- **A clutch does not hatch together** (`EnemyData.hatch_time_max`): above
  `hatch_time`, every creature rolls its own moment between the two when it
  is born (`roll_hatch_time`, COMBAT stream), so six eggs hatch over 2-4 s
  and the last can still be caught. The clock functions take that moment;
  left out it is `hatch_time`, which is all the Grub uses. The validator warns
  about a max below the time - verified by setting it to 1.
- **It has no `movement`**, which `Enemy` already treated as standing; `STILL`
  and `TOUGHER` in core_test are where an egg and its numbers are written down.
- Measured, --capture-still against Broodweavers only: `hatched=` reads 0/6
  as the eggs land, one is shot (0/5, and the player's money rises with its
  scrap), and the other five hatch 2.6-3.6 s after being laid, one or two at a
  time - 1/4, 2/3, 5/0. The screenshots show the eggs scattered where the
  mother died and Scuttlebacks (the stand-in then) among the ones not yet open.

THE SILKFANG IS WHAT HATCHES, the fifteenth species: a small spider, drawn 45
tall and 67 wide (collider 21) - half again its first size, the user's call -
on the shared base numbers. It comes at the
player in DARTS - the user's spec, "in bursts, never in a straight line" - and
needed no code: it is the Broodweaver's `MeanderBehavior` with other numbers,
legs of 90-160 units at full speed, each turned up to 0.6 rad off the line
to the player, a 0.1-0.3 s stop after EVERY leg and no strays. The first
numbers (legs 60-120, up to 0.7 rad) spread it too far sideways for the user,
and 0.45 then pressed it too straight at the player.
`MEANDERS` in core_test lists it.

Measured, a standing unarmed player against Silkfangs only (wave entries
swapped in a scratch script, headless, 60 fps): from 400-700 units out it
reaches the player in 1.7-3.6 s, stopping 2-6 times, over a path 3-17%
longer than the straight line (the first numbers: 2.0-4.1 s, 4-9 stops,
12-21%; at 0.45 rad: 1.6-3.3 s, 2-5 stops, 4-10%); a Scuttleback from the same spots takes 1.1-2.1 s on a path 0-1%
longer and never stops. Its stride grew with its body (`cycle_length` 120 ->
180), so its legs play 27 frames a second at 300.

THE STILTFANG IS WHAT A GRUB HATCHES INTO, the sixteenth species: a spider
on long stilted legs, drawn 192 tall (collider 72) - twice its first size,
the user's call: it is meant to be the STRONGEST ordinary enemy - in 24
frames. Its `cycle_length` is 240 (30 frames a second at 300): doubled
with the body to 480 it swung its legs too little, the user's call. Still on the shared base numbers.

IT LAYS THE WAVE FOUR TIMES OVER YOU (`content/weapons/stilt_marks.tres`): the
Reaperclaw's long wave, moved so its middle is the strike point, laid on the
player four times 0.35 s apart - each where they are at that moment and each
at a RANDOM turn - then 1.5 s before the next series. Same fuse (0.7 s),
damage (10) and look as the Reaperclaw's. The user's pick from a preview drawn
by the game's FuseWarning and BlastFlash, after a plus and a cross of four
blades were built, measured and turned down.

- **A series is `FiringBurst`**, which already lays one strike per shot with
  GROUND_STRIKE; nothing new was needed for it.
- **A strike can be laid at a random turn** (`BlastData.random_turn`, through
  `laid_aim()`, rolled on the COMBAT stream) instead of along the
  wielder-to-target line. In core/ so it is asserted headless.
- Measured, debug waves, the player at a temporary 100,000 HP, 15 s: standing
  (--capture-still) `blasts=157/157`, every wave catches a player who does
  not move; kiting (--capture-circle) 146/0. Shots 0.12 s apart show
  `fuses=` rising by three per lay across a series, and the screenshots the
  waves crossing under the player at different turns.

IT GETS IN THE WAY AND WALKS ONTO YOU - the user's spec, "like the
Reaperclaw, but it also wants to step on the player". It is the Reaperclaw's
`InterceptBehavior` with `side_distance` 0: its spot is the player
themselves, 0.6 s of their movement ahead (at most 260). Standing, it walks
straight onto them, into contact; running, it cuts in front of them, into
their path. The validator's "parks ON the player" warning skips exactly 0,
which states that intent outright; anything between 0 and touching still
warns. `INTERCEPTS` in core_test lists it, and
`_test_the_stiltfang_walks_into_the_player` asserts both halves.

Measured, debug waves of Grubs and Stiltfangs, the unarmed player at a
temporary 100,000 HP (at 1,000,000 a hit of 8 is lost: `set_hp` compares with
`is_equal_approx`, whose tolerance there is 10): standing (--capture-still)
it took 752 damage in 24 s with the Stiltfangs piled on it; kiting
(--capture-circle) 544, because they keep stepping into its path. At the
first, half size the same runs read 1744 and 392: bigger bodies keep each
other further apart, so fewer touch a standing player at once. Three Grubs
hatched at 18 s (`hatched=3/0`) and the enemy count did not drop.

IT EDGES CLOSER (`MeanderBehavior`): straight legs of 120-260 units, each
aimed at the player and turned aside by up to 1.1 rad either way, sometimes
followed by a 0.4-1.2 s pause (half the legs) and sometimes (one in five)
heading anywhere at all. On average it closes in; no single leg is a line to
the player, and a curve was ruled out by the user because it reads as
circling. The validator refuses a leg_max below leg_min or a pause_max below
pause_min and warns past a right angle of veer, where legs lead away - each
verified by breaking broodweaver.tres.

**A death spawn of ENEMIES is added DEFERRED** (`main.gd._on_spawn_requested`).
It arrives from inside a physics callback - a bullet's area_entered kills the
mother - and a body whose shape is set then is refused by the physics server:
42 "flushing queries" errors in the first Broodweaver capture, 0 after. A
hatch arrives from `_physics_process` and was safe; both take the one path.

Measured, --capture-still against Broodweavers only: `drift=` falls 1075 ->
918 in 2 s, then reads 1/1 on three shots 0.25 s apart while it stands; one kill reads
`spawns=` +7 - six young and the scrap - and the screenshot shows the six
Scuttlebacks in a clump where it died.

THE REAPERCLAW CUTS THE FLOOR UNDER YOU, the first AREA ATTACK an enemy makes:
a mantis with scythe arms - drawn 204 tall, collider 64, the user's call after
seeing it at half that - that HEADS THE PLAYER OFF (`InterceptBehavior`,
below). Its strikes reach 550, so it starts cutting while still walking in,
and every
2.5 s lays a slash mark under the player - 70 units off them at most, so
side-stepping in small steps can walk INTO it - turned to run away from
itself. The mark is red and FLAT - variant B of `docs/reaperclaw_marks.md`,
picked by the user from a side-by-side preview: its whole boundary is on the
floor at once and the fill grows from the centreline out to it over 0.7 s,
then it cuts for 10. It alternates two shapes from the user's
sketch: two crossed crescents, and one long wave, each tapering from a wide heel to a
point. Rarer in the waves than
anything else (weight 1, alone rather than in threes).

- **A blast can be STROKES rather than a disc.** `BlastData.strokes` is a list
  of polylines, `stroke_width` thick, authored with +x along the blast's AIM;
  whatever has its centre on a stroke is hit at full damage. The aim rides from
  `detonate()` through `BlastFuse` to `resolve()` and onto `BlastEvent`, so the
  warning and the cut draw the exact shape that hurts. Generic on purpose: a
  claw rake or a crack in the floor is the same field with other points.
- **A stroke can TAPER to a point** (`BlastData.stroke_taper`, 0 to 1): it is
  authored from the HEEL to the TIP and narrows by distance along it, so a
  scythe's cut is wide where the blade bites and runs out to a point - the
  user's call. The hurt follows the drawn width exactly (`widths_along()`,
  read by `covers()` and by both views). A stroke bending tighter than half
  its width folds over itself, so the validator warns about it - verified by
  widening the wave to 120.
- **A mark is drawn FLAT, by one recipe for warning and cut alike**
  (`FuseWarning.draw_flat_mark()`): a dark closed outline, a darkened
  background, the charge growing from the centreline, a light rim, and at
  impact only a bone-coloured core - every alpha times a fade. The pigment is
  the strike's own `flash_color` pulled a quarter of the way to grey
  (`pigment_of()`), and each strike of a weapon is its own sub-resource, so its
  colour and its `fuse_time` change alone. The cut (`BlastFlash._draw_cut`)
  fades as `(1 - t)^3` over the FLASH's own 0.4 s, independent of the fuse. No
  glow, glints or particles - variant A had them and the user chose against.
- **The fills are TRIANGLE STRIPS** (`FuseWarning.ribbon()`, through
  `RenderingServer.canvas_item_add_triangle_array`), not triangulated polygons:
  a long, narrow, concave blade is exactly what the triangulator fails on. Both
  sides are kept to the tip, because dropping the sub-pixel ones put a stray
  triangle across the WAVE while it charged. The geometry is placed once per
  mark and the strip indices are cached by vertex count.
- Verified with captures at 0.05 s steps, the authored 0.7 s and temporarily
  0.2 s, and with the wave temporarily blue: the core appears on the frame the
  hit lands, the wave's tip stays whole, and the cross stayed red.
- **The body CROUCHES AND STRETCHES as it attacks** (`EnemyData.cast_squash`,
  0.1 on the Reaperclaw and the Stiltfang - whose body reacts to each
  strike of its burst - 0 on everything else): 0.18 s lower and wider before
  the attack, then tall and thin as it leaves, settling with a damped wobble
  over 0.9 s, pivoted at the feet. The user picked 0.1 from a GIF preview of
  0, 0.1 and 0.18. It ties a mark laid under the player back to the creature
  that laid it. It is a ONE-OFF reaction to an attack and is not the gait
  bounce removed from flipbooks - that rule stands. The curve is
  `EnemyData.cast_scale()` in core/; the clock is `Weapon.attack_clock()`,
  which reads the cooldown and never changes it, so timing is untouched. A
  weapon's first attack comes the moment it finds a target, so the first cast
  has no crouch, only the stretch. Measured with a temporary log: y 0.97 ->
  1.13 at the attack -> 0.95 -> 1.02 -> 1.0. The validator warns about a
  squash on a creature with no weapon, which would never move.
- **`GROUND_STRIKE` is a fifth delivery kind** (appended to the enum). The
  weapon lays `WeaponData.strikes` in turn - the cycle index lives on
  `WeaponModel.strike_index` - at its target plus up to `strike_scatter`, and
  the fuse on each strike IS the telegraph. The validator refuses a strike
  weapon with no strikes and warns about an ENEMY's strike with no fuse.
- **A mark is turned along the WIELDER-TO-TARGET line, taken before the
  scatter**, and its shape is authored CENTRED on the strike point - the
  crossed blades cross there, and the wave's weight sits there rather than at
  its wide heel. Both were wrong first: turned towards the scattered spot it
  came out up to ~25 degrees off the line the player sees between mantis and
  robot, and with the heels left where they were drawn the whole mark sat
  behind the player, towards the mantis.
- **The cross is SYMMETRIC about the aim**: two mirrored blades, each from a
  heel behind the strike on one side to a tip ahead on the other, crossing at
  their middles on the mantis-to-player line. The first cross was one blade
  across the aim and one along it, which turned with the aim but never looked
  as if it came FROM anywhere.
- **Only a CORPSE plays death clips.** `main.gd` hands the source's clips to
  the fuse warning only when the source is dead; a living Reaperclaw's fuse draws the
  mark alone. A strike already laid still cuts if its Reaperclaw dies - it was
  on the floor for the player to read.
- Measured, --capture-circle against Reaperclaws only: `fuses=` jumps by one per
  Reaperclaw every 2.5 s, `blasts=` follows 0.7 s later, and the screenshots
  show the crossed crescents and the waves around the kiting player. Every
  Reaperclaw strikes on its own clock from the moment it is in range; the
  debug waves put three down together, so their first marks land in step,
  which real waves (one at a time) do not.

THE BURSTBACK BURSTS ON DEATH. A single swollen sac of moving liquid marks the danger.
Its innate EffectBlast deals 12 elemental damage at the centre, tapering to
6 at a radius of 120. It chases and drops scrap like the other chasers.

IT BURSTS ON A FUSE, not at the instant it dies (`BlastData.fuse_time`, 0.6 s).
The player's weapons aim themselves, so they do not choose when it dies, and an
instant burst beside them in a horde was damage with no move that helps - the
user's objection, and the same unfairness the spawn clearance rule exists for.
While the fuse burns, the corpse plays its PRESSURE clip - the sac reddens and
a flame climbs out of the vent - and when it goes off, its EMBERS clip: a flash
and sparks falling away. Both are drawn art, `EnemyData.fuse_clip` and
`burst_clip`; the pressure clip is STRETCHED over the fuse whatever its length
(`FlipbookData.frame_at_share`), the embers play once at 20 fps (0.7 s). The
clips are the creature's, not the blast's, because an ON_KILL item's blast has
the killer as its source.

Two warnings came before and were replaced: a ring at the hurt radius (the user
did not like it, and it hid the explosion), then the corpse's last walk frame
swelling from its feet and flashing white, with ten drawn body parts thrown
outwards at the burst. The user replaced both with the drawn clips and had the
body parts deleted - art, generator, `BlastData.fragments` and all.

- **The clock is in core/, the picture in the view.** `detonate()` with a fuse
  emits `fuse_lit` and returns null; a `BlastFuse` carries the blast, its
  centre and its source, and resolves through `detonate_now()` when ADVANCED -
  so the damage lands through the one door every explosion uses and
  `blast_resolved` still announces it. `FuseWarning` advances it once a frame,
  so pausing the tree pauses the fuse. A fuse is generic: a grenade can have one.
- **It holds its source STRONGLY**, which is safe because the source never holds
  its fuses, and necessary because the usual source is a corpse whose node has
  gone. It drops every reference the moment it goes off.
- **The corpse's clips and facing are read while its node still exists**:
  `ON_DEATH` fires before the node is freed, and `Actor.mirror_for()` says how
  to turn a sheet the way it faced. A creature with no clips shows nothing while
  its fuse burns. The `FuseWarning` outlives the fuse to play the embers.
- **The validator warns** about a death clip on a creature with no fused death
  blast (never seen) and about a death blast that hides its flash with no burst
  clip to stand in (goes off unseen) - verified by breaking burstback.tres.
- **Its blast still reaches only players** (`reach` HOSTILE). Letting it hurt
  the horde too was proposed with the fuse and not yet taken up.

EVERY OTHER EXPLOSION IS DRAWN without art: `BlastFlash` adds a white-hot core
and small square shell chips flung outwards from the disc, which ends exactly at
the hurt radius - 0.4 s in all, long enough to read, short enough not to look
like a puddle. A pale shockwave ring past the edge was tried and removed. The
Burstback's blast draws none of it (`BlastData.shows_flash` false): its embers
clip paints its own flash and sparks.

Measured, --capture-circle against Burstbacks only, shots 0.05 s apart: the
corpse shows the reddening sac and the flame on the frames `fuses=` counts it
burning, at the size and floor line of the living bugs beside it and facing the
way it walked; `blasts=` rises on the frame the detonation clip starts, and the
sparks fall away over the next 0.7 s while `fuses=` already counts it gone.

THE LYREHORN SHOOTS, the first role given. An orb grows between its horns for a
second, then flies straight at where the player is when it lets go - 8 ranged
damage every 3 seconds, through the same damage path as everything else, so a
player's armor halves it. Measured at
`--capture-wave=4 --capture-circle`: `shots=` reads 3/3/3 as three Lyrehorns
charge, the orbs launch, the kiting player goes 100 -> 92 -> 84, and orbs that
miss leave the count once off screen.

IT IS DRAWN IN LAYERS (`LayeredFlipbookData`): a body walk and an idle head on
one walk clock, and an attacking head that replaces the idle one while it
fires - so the legs KEEP WALKING through an attack, which a whole-creature clip
(`Armament.clip`, the Spinecaster's) cannot do. The horns light up red and the
orb is red to match; every colour of that light is the `glow` object at the top
of `output/enemies/lyrehorn/poses.cjs`, and the orb's is `horn_orb.tres`'s tint.

- **Where everything sits is the generator's**, written as
  `art/enemies/lyrehorn/layers.json` beside the sheets and referenced from the
  appearance as a JSON resource - cell origins, per walk frame the transform
  the attacking head rides the neck with, per frame the point between the
  horns, and the shadow. Read and cached once; the validator refuses a layout
  that disagrees with its sheets.
- **The orb rides the head** (`Armament.follows_head`): `Enemy` re-stands the
  weapon on the horns every frame, and a charging shot follows its weapon, so
  the orb grows where the horns are now. `position` is ignored.
- **The horns let go when the orb does.** The attack frames before
  `release_frame` are STRETCHED over the projectile's charge, whatever
  `charge_time` is authored; the rest play at 20 fps after it. The validator
  warns when the drawn attack outlasts the interval between attacks, and
  refuses `follows_head` on a creature with no layered head - both verified by
  breaking the files.

Measured, --capture-circle against Lyrehorns only: the head is on the neck
facing either way, `shots=` counts the charges, and the screenshots show the
red horns with the orb growing between them while the body walks.

THE SICKLEWING WANDERS (`WanderBehavior`, above): it never follows anybody,
crossing the arena in straight legs and turning near the edges. It flies at
450, the one species FASTER than the shared 300 (play-testing: too slow), with
its `cycle_length` scaled 120 -> 180 so its wings beat at the same 40 frames a
second. `FASTER` in core_test is where that is written down.

TEN SPECIES' ROLES ARE DECIDED, and written down in `docs/enemy_list.md`
under *The roster as decided*; the Ironbloom is drawn and waits for its role,
chasing on the shared base until then. Its burst exposes an open problem
written there - `FiringBurst.shot_interval` does not scale with ATTACK_SPEED -
left alone until enemies are given attack speed.

THE SPINECASTER SHOOTS SPINES, the second shooter: it keeps its distance with the
Lyrehorn's numbers and picks one of two attacks at random each time - a VOLLEY
of three spines at once in a +/-25 degree cone round the player
(`SpreadCone`), or a BURST of three, each aimed as it leaves, a quarter second
apart (`FiringBurst`). 8 ranged damage a spine, 3 s between attacks. Both
weapons sit at the bell. The warning is the attack CLIP the user's animation
tool drew - red glow up the neck into the spines - and nothing drawn on top;
streaks gathering in front of the bell were previewed and dropped.

- **An attack can WIND UP: `WeaponData.attack_lead`.** The weapon commits to
  an attack that long before its first shot and aims when it lets go. It is
  taken INSIDE the interval - the lead-in starts once the cooldown is within it
  of running out - so the rate is the authored one, asserted in `weapon_test`.
  Once started it finishes, as a burst does, and attack speed shortens it as it
  shortens the interval. Not a projectile's `charge_time`: a charge holds one
  shot and blocks the weapon, so a burst could never charge; this holds the
  whole attack, whatever its pattern.
- **An armament can carry a CLIP: `Armament.clip`**, a `FlipbookData` played
  once on a clock (`frames_per_second`, 20) from the start of the lead-in,
  sped up by the attack speed the attack began at. 0.8 s is frame 16, where both
  clips release. While it plays the creature STANDS - the clip's legs do not
  walk - and faces its target; the walk then restarts from frame 0, which every
  clip is drawn to begin and end on, so the return is seamless. The crowd push
  and knockback still move it; measured at most 31 units in a 1.8 s clip, kiting.
  On the armament, not the weapon, for the reason its point is.
- **Armaments can TAKE TURNS: `EnemyData.armaments_take_turns`.** One weapon
  may start attacks; when its attack ENDS (`Weapon.attack_finished`, after a
  whole burst) the next is drawn uniformly on the COMBAT stream, repeats
  allowed, and inherits the cooldown the last one left
  (`WeaponModel.take_turn_from`) - otherwise the second fired the instant the
  first finished, its own cooldown long run out. Two attacks therefore come as
  often as one. A boss's moveset is the same field.
- **A shot can be drawn as a SPINE** (`ProjectileData.shape`, append-only enum):
  the thorn the user picked from a preview, `length` long, tip first. The HIT is
  still the collider's circle at its centre.
- The validator warns about a lead-in not shorter than the interval, a clip
  ending before its lead-in, a clip outlasting its attack's cycle, a clip on a
  weapon with no lead-in, and turns with fewer than two armaments - each verified
  by breaking the authored files.

Measured, --capture-circle against Spinecasters only: `clips=` counts 16 bursts
and 11 volleys started in 11 s by the living ones, picked at random, and the
screenshots show the red clips facing the player and spines flying at it. Scuttleback, Archback and Vaultshell stay ordinary
chasers, set to die to a basic weapon in 1, 2 and 3 hits; Shinglehide is the
armoured one, at 50% (ARMOR 15) with a little more HP. Those are NUMBERS, and
wait for the user to set them with the damage scale - every behaviour is now in.

THE SHIELDBROW CHARGES, the second role (`ChargeBehavior`, above): it walks in,
stops for 0.8 s 350 units out, and dashes 750 units straight at where the
player was when the stop ended. It is two thirds larger than it was.

IT KEEPS ITS DISTANCE (`KeepDistanceBehavior`, above): walks in, holds and
circles between 280 and 530 units, flees straight away when the player comes
closer, and shoots in every one of those. Measured, same seed and run, the
player kiting at --capture-wave=4 --capture-circle: `gun=` - the distance to the
nearest Lyrehorn - bottomed out at 87-98 while they chased, and holds at 280-550
with the new behaviour until the player, faster at 440 against 300, runs into
them. The flee itself is asserted headless rather than photographed: a capture
player walking at a Lyrehorn (--capture-chase) dies to the rest of the wave
before reaching one, on the unarmed debug character.

THE OLD ROSTER IS GONE. Eleven enemies were authored as concept tests on
placeholder circles - spitter, brute, swarmling, lurker, warden, charger,
splitter, hive, popper and the Queen boss on top of the chaser - and the user
deleted all of them, with the acid-spitting weapon and projectile and with the
mechanics nothing else used: `OrbitBehavior`, `ChargeBehavior`, `MovementState`
and `ActorTint`. What those mechanics taught is kept under *Load-bearing
decisions*; git history has the files. `MovementState` came back for the
Lyrehorn and `ChargeBehavior` was written anew for the Shieldbrow, to the
user's own spec rather than restored. Kept on purpose, because they are shared
with the player side or with waves: enemy WEAPONS (the Lyrehorn is meant to
shoot), blasts, spawns, spawn patterns and boss waves. `docs/enemy_list.md` was
rewritten around the eight species and lists what a new role costs.

BOSS WAVES HAPPEN. `spawn_boss` used to be rolled, stored, emitted and printed
with nothing reading it, so a boss wave was announced and then played out
identically to any other. `WaveTable.boss_entries` says what a boss wave puts
down and `boss_every` says how often one comes - on the TABLE, because the only
thing that ever set the flag was an effect no authored content used, which made
a boss unreachable in a real run whatever the director did. The run seeds the
cadence BEFORE `CALCULATE_WAVE`, so an effect can still only ever add a boss to
a wave that was not going to have one. The boss arrives on the FIRST frame of
its wave and costs no budget: a boss wave should be harder than the wave it
replaces, and charging the budget for it would quietly empty the rest. The Stiltfang
is the boss: one on wave 10, three on 20.

THE ARENA HAS A FLOOR, one of eight picked when the run starts - white_sand,
sandstone, ash, basalt, oasis, moon_ruins, fossil_bed and amethyst, all dark so the HUD's white text and the pale robot
read over them. `WorldData.floors` is the authored list of `FloorData` - a
texture and the mounds dug out of it - and `pick_floor()`
rolls on the VISUALS stream, so a fixed `run_seed` replays the same floor. `run_seed` is 0, so every run -
and every capture - draws a new seed and with it a new floor; it was a fixed
20260804, which put every run on white_sand. `Arena` stretches the image over the arena rectangle (a round arena
keeps the flat colour), and the validator warns about a floor not of the
arena's shape, verified by pointing one at a walk sheet. Changing a floor's
colours or decorations is re-running its generator, then `--import` - the
game reads the IMPORTED copy, so without it the old picture stays; a new
palette is also a line in `test_arena.tres`. Measured with all eight: seeds 1-10
drew moon_ruins, oasis, moon_ruins, sandstone, oasis, amethyst, sandstone,
fossil_bed, amethyst, ash.

A run can be PAUSED and RESTARTED: any device opens one shared menu with resume,
restart and quit, and the same menu opens itself when the run ends, so a wipe no
longer means closing the executable.

The game starts in a LOBBY: up to four players join by pressing SPACE or A on
the device they intend to play with, one player per device. The solo/co-op
toggle and the run rules it will still grow are decisions taken before a run
exists, and this is the place that has them.

CHARACTER SELECT IS IN IT, as a shared RACK with one cursor per player. Four
seat panels sit along the top and every character in the roster sits in a grid
below them, carrying a cursor per joined player in that player's own colour.
The seat panel describes whatever its cursor is on - the robot standing on a
stage in the player's colour, its starting weapon, authored prose and the derived
stat and ability lines. A confirms and FREEZES that player's cursor, B
backs out (to browsing, then out of the lobby), and START begins the run only
once every joined player has confirmed. The picks are injected into the run
beside the devices - so a restart brings back both who was playing and what they
were playing.

The rack is 16 x 4 small tiles, so the whole roster is on screen at once; past
64 characters it scrolls, following the cursor that moved last. SIXTY-ONE
characters are authored (`docs/character_list.md`): eight originals, mostly stat
lines, and fifty-three built around one effect each. `furnace` is the first character with an ability
and needed no new effect class; `prospector` paid for wiring CURRENCY_GAIN; and
`blood_bank` buys EVERYTHING — items, weapons and rerolls — with max HP at 0.3
per unit of price, which is the content the shop's stat-payment path was built
for and never given.

Weapons carry CLASS TAGS, and holding several of a class grants authored stat
bonuses at authored thresholds, cumulative and authored per count.

120 WEAPON FAMILIES are for sale, four tiers each, and THEY ARE GENERATED: one
line per family in `tools/weapon_families.gd`, turned into 444 weapons, their
shots, their names, the shop's pool and the list in `docs/weapon_list.md` by

```bash
"C:\Godot\Godot_v4.7.1-stable_win64_console.exe" --headless --path . --script res://tools/build_weapons.gd
```

- **An ordinary ARSENAL, not a joke shop** - the user's call. 179 families were cut
  to these: the silly ones (dinner plates, a leaf blower, a typewriter) and every
  weapon that circled its holder went, and 23 kept their mechanic under a real
  gun's, grenade's or blade's name. A new family looks like something that exists
  and must PLAY unlike every other one. Orbiting blades still work, nothing sells
  them.
- **Edit the table, never those files** - the next run overwrites them, and
  deletes what the table no longer names. `--check` writes nothing and fails
  when a file is not what the table says. An enemy's weapon is not in the table
  and is still authored by hand.
- **A weapon's LOOK is drawn, not authored**: every family has its own
  `output/weapons/<family>/draw.cjs`, as every species does, built from the shared
  pieces in `output/weapons/parts.cjs`. It writes `art/weapons/<family>/` - the
  picture and `layout.json`, the numbers for grip and muzzle - which the build turns
  into `content/weapon_looks/`. ALL 120 have one and the build fails a family
  without; what sets a machine down also writes `machine.png`, and `gun.png` if
  something turns on it. After drawing: `--import`, then the build, with
  `mipmaps/generate=true` in the new `.import`, then `output/weapons/lineup.cjs`.
  The style is the creatures': a dark outline, flat colour in three hard bands
  (light, body, shadow), rivets, no gradient and no glow. `S`, `B` and `C` in
  `parts.cjs` shade a shape that way from one colour. The user's
  rules: no triggers, no white guns (the white robot is only a base for every
  character's own look), drawn at full size even when that is too big for the
  robot - a strong gun may be.
- **A tier is damage x1.55 and price x2.2**, at least one point of damage a tier.
- **Tune a weapon by its pace (`every`), not its damage.** Damage lands in whole
  points, so on a 3 one step is a third, and it moves which bugs die in one hit.
- **They were levelled by playing each one ALONE**: Standard Unit, a shop selling
  that family and nothing else of its kind, class bonuses off -
  `simulate.gd -- --group=weapons --bonuses=off`. Results are at the end of
  `docs/weapon_list.md`.
- **A slow weapon is levelled by how MANY it hits, not how hard**: against 2 HP
  bugs more damage is wasted, and speeding it up makes a sniper into a rifle.
  Give it piercing, a wider blast or a push.
- **The five classes are unchanged** - gun, blade, rapid, bouncy, bloody - and
  many families carry no tag at all. New classes are a decision for later.

MONEY LIES ON THE FLOOR NOW. Killing something no longer pays anybody: it drops
scrap through the spawn channel, and somebody has to walk out and collect it
before the wave ends or it is gone. Three tiers are authored, PICKUP_RANGE is
wired, and the payout ROTATES through the living players rather than going to
whoever got there first.

Measured, two players kiting, same seed: without a base magnet, 8 of 48 pieces
collected and $4 each; with the authored magnet, 26 of 48 and $13 each, 22 left
behind.

THE HORDE CAN MAKE MORE OF ITSELF - in principle. `EffectSpawn` (on death, or on
a clock) plus `SpawnRequest` is the channel `core/` uses to ask for entities it
cannot build. A bug that splits and a nest that releases young were authored on
it and deleted with the old roster; today every scrap drop rides it, which is
why `spawns=N/M` still reads non-zero.

AREA DAMAGE IS IN. `BlastData` (how far, how hard, whose side) plus
`EffectBlast` (on death, on a kill, on impact) covers every family either prose
list asked for: **Chain Detonator** detonates whatever you kill, **Shaped
Charge** is +30% AREA_SIZE and +4 elemental damage with no code at all, and the
**Slag Mortar** is a lobbed charge whose
explosion is 60% of the gun's own damage, so all four tiers scale with one
authored number. A bug that bursts on death is one more `.tres` away.

Measured in a capture run, same seed, one player, --capture-circle: without the
detonator `blasts=0/0` and the wave goes 13 -> 4 enemies in six seconds; with it
`blasts=18/57` and the field is empty at four.

WEAPONS MERGE. Two carried copies of the same tier combine into one of the next
through a MERGE / SELL / CLOSE menu on the owned tile, which is also where
selling now lives. Duplicates are carried rather than folded together on sight,
so four copies of one weapon complete a class set while one merged copy is
stronger - and six slots mean you cannot have both. The only automatic merge is
a purchase onto a full rack that duplicates something upgradeable.

DEFENCE AND HEALING ARE WIRED. Dodge is rolled first and capped at 0.6, armor
then takes `armor / (armor + 15)` of what is left, lifesteal takes its share of
what actually landed, and HP_REGEN pays out once a second in every phase. No
authored item is decorative any more.

WEAPONS ARE BOUGHT AND SOLD like items. They roll from their own pool at an
authored chance, take a WEAPON_SLOTS slot, appear in the hands the moment the
model changes, sit in a rack of their own beside the items, and describe
themselves on the same kind of card. A character
now carries its own `starting_weapons`; `main.tscn` no longer holds a loadout.

THE SHOP IS CARDS, the user's pick over a list with one description: every offer
shows everything it does at once, in its tier's colour, with a green price
button when it can be paid for and a red one when it cannot (`ShopManager.can_pay`,
the rule the till itself uses). Under the cards are the items and the weapon
rack, one tile per weapon SLOT; a player alone also has their stats beside it.

- **The same cards at 1 to 4 players.** `ShopLayout.regions()` gives a row of
  them in a full screen and in a quarter, and two rows in the tall half a
  two-player screen leaves. Every size on a card is a multiple of the panel's
  text size, so there is one card and not three.
- **A weapon says which stat feeds it with that stat's ICON**: "Damage 3 [50%
  (bullet)]", as Brotato does.
- **`EntryLines` is WHAT a card says, `ShopPanel` how it is drawn.** The first
  touches no Node, so the suite reads every weapon, item and character on sale
  and fails on an empty line or a raw key.
- **Overflow: the text shrinks**, to 62% at most, until a card holds it, and
  owned tiles shrink to half before the rack scrolls. Nothing on a card scrolls.
- **The cursor moves by GEOMETRY** (`ShopLayout.step`): the nearest thing in
  that direction, read off the same rectangles that are drawn. The suite asserts
  that everything can be reached.
- An owned tile opens a card above itself, with Merge / Sell / Close inside it.
  TAB swaps the cards for every stat and what it means.
- The font is a system one (Bahnschrift, then Segoe UI), so nothing is shipped;
  a machine with neither falls back to the engine's.

The archback is drawn 1.5x the scuttleback (height 72, collider 36) - enemy
kinds are not meant to share one size - and its `cycle_length` is 66, TWICE what
keeps its feet planted at that size (49.5) - the user found the arching too fast
- scaled with the speed rise to 247.5, so it still arches just over once a
second.

**Working but temporary:**
- `content/characters/unarmed.tres` - Standard Unit with no weapons and 1,000,000
  MAX_HP, for looking at a crowd: point `main.tscn`'s `character_data` at it. No
  scene names it otherwise, so the validator warns that it cannot be played.
- `RunModel.auto_intermission` is now **0**: the shop waits for every living
  player to declare ready and does not close itself. Capture runs set it back,
  because a scripted player never presses anything and would sit in the shop
  forever — any `--capture` gets 3 seconds unless `--capture-intermission=N`
  says otherwise.
- `player_count` and `player_devices` on `main.tscn` are now INJECTED by the
  lobby and matter only when that scene is launched on its own. To test co-op,
  join in the lobby or pass `--capture-players=N`.
- `test_character` carries eight `starting_items` purely to exercise bleed: two
  barbed edges and six serrated rounds, which is +90% bleed chance on top of
  each item's own base and therefore certain on every ranged hit. It is NO
  LONGER what anybody plays - it is main.tscn's own fallback and the rig
  `_test_the_authored_character_bleeds_on_every_hit` asserts against, so
  launching main.tscn directly is not launching the same character the lobby
  starts. Strip the items before judging anything about balance, and note that
  the roster no longer needs them: bloodletter and the serrated drill exercise
  bleed as authored content now.
- `death_rule` is an export on `main.tscn`. When challenge modes arrive it wants
  to live in a `RunRulesData.tres` alongside `revive_hp_fraction` and whatever
  else a challenge varies, so a mode is one authored resource.

**Known gaps, worst first:** no save system, no item icons, art for the players,
the enemy species, the arena floor and the weapons only (shots other than a gun's
round, pickups and the arena wall are still drawn from plain shapes), and no
rendering of bought items on the robot.

The effect library is **thirty-three files** for 146 items and 61 characters, because
each covers a FAMILY. Most of the newer half are one idea split in two: WHEN
(`EffectOnEvent`, an abstract base with every occasion - a kill, a hit taken, a
step, a pickup, a sale, a timer - plus every/chance/cooldown) and WHAT (its
subclasses: a buff, healing, scrap, a blast, damage, a status, a random stat).
A new "on X, do Y" is a `.tres`; a new X is one line in the base.

- **A live value is REPLACED, never adjusted**: `StatsManager.replace_from_source`
  swaps an effect's whole contribution with ONE change signal. Stripping and
  re-adding a MAX_HP bonus in two steps lowered and raised the ceiling every
  tick, which healed the holder.
- **An effect that reads a STAT needs `max_steps`** (`EffectStatPerValue`): two
  of them reading each other would climb for ever. The validator refuses one
  without it.
- **A share of a bonus the holder does not have is nothing**, so currency keeps
  the fraction it could not pay (`_currency_owed`): +5% on drops worth 1 pays
  every twentieth.
- **A step is 144 units walked** (`EntityModel.walk`), fired by the view for
  players only.

ITEMS HAVE FIVE TIERS, weapons four. A weapon family already carried is twice as
likely to be offered (`ShopData.owned_family_weight`), so merging is a plan
rather than luck.

`EffectPriceModifier` closed the last gap the character list found — nothing in
content had ever driven `CALCULATE_PRICE`, so "items cost 20% less" and "you pay
in blood" were unauthorable despite the machinery being finished and only two
test doubles had ever exercised it. `EffectBlast` covers
three families with one class because the only thing separating them is where
the centre is: a bug that bursts when it dies, an item that detonates whatever
you kill, and a projectile that goes off where it lands.

**The game reads in ENGLISH now.** `content/locale/en.po` translates every
authored key - every stat name and its description, every item, all 52 weapons,
the classes, the enemies and the characters - and `project.godot` loads it
directly by `res://` path. That last part is the reason it is a `.po` and not a
CSV: a CSV imports into `.godot/imported/`, which is gitignored, so the project
setting would point at a path that does not survive a move to another machine.
A `.po` is referenced where it actually lives and re-imports itself like any
other resource.

This was deferred on purpose for a long time and stopped being the right call
once there was content worth judging: the shop reading `WEAPON_BOLT_DRIVER_I`
beside `ITEM_WHETSTONE` makes a playtest into a lookup exercise.

**Names are mechanical, prose is written.** A name comes straight from its key
(`WEAPON_BOLT_DRIVER_I` -> "Bolt Driver I"), so a new weapon needs one obvious
line. The stat descriptions and the character descriptions are hand-written
and are the only authored player-facing prose in the game.

**The validator refuses a pickup that pays nothing** and warns about one that
attracts from further than it can travel. Both load fine and both are invisible
at runtime: a value of 0 is a node that costs frames and credits nobody, and a
magnet with no speed looks exactly like a player who did not walk close enough.

**The validator refuses an explosion that cannot work**: a blast with no radius
reaches nobody and a blast with no damage catches everybody and does nothing to
them, and neither logs a thing at runtime. It also refuses an effect on a
PROJECTILE that does not declare `ON_IMPACT` - `Projectile._run_projectile_effects`
calls `execute()` directly rather than through a dispatcher, so it never consults
`get_hooks()` and an effect authored for any other occasion would simply fire at
the wrong moment for ever. Verified by breaking `slag_charge.tres` on purpose and
watching it fire.

**The validator fails a key with no English behind it.** A missing entry renders
as the key itself and nothing errors - which is exactly how the whole game read
until this existed, and exactly what adding the forty-ninth weapon would do. The
check reads the `.po` as TEXT rather than through `TranslationServer`, so it
reports on the file in the repo rather than on whatever the engine loaded for
the current locale. It was verified by blanking one entry and watching it fire.

**A sentence with a name inside it is translated where it is BUILT.**
`BlastData.describe()` and `EffectPriceModifier.describe()` call `tr()`
themselves, because a caller handed the whole string can only translate all of
it or none of it - which is why the shop used to read "scales 50% with
STAT_RANGED_DAMAGE". That does not break the layer rule: `tr()` is an `Object`
method reading the engine's translation server, not a Node and not a project
autoload.

**The game launches fullscreen** (`window/size/mode=3`, borderless rather than
exclusive). The 1280x720 window override stays, because it is what a windowed
run and every capture uses. Run from the editor with the Game tab's "embed"
option on, the game sits inside the editor instead and no setting here applies.

**Settled: the base resolution is 1920×1080 and stays there.** `stretch/aspect`
is `"keep"` (16:9 fills, 21:9 letterboxes). **Pixel art is ruled out** — the user
does not want it, so the low base with integer scaling that pixel art would have
demanded is not on the table, and with it goes the whole reason the base was ever
in question.

This matters mainly for what it UNBLOCKS. Every spatial number in `content/` —
collider radii, reach, `base_extents`, speeds, knockback — is denominated in
these units, and the fear of having to rescale all of them was the one argument
against authoring content at volume early. That argument is gone.

An earlier version of this file listed the art style as *Undecided* and framed it
as gating the base resolution via pixel art. That was never a decision anybody
had made; it was a hypothesis written down as though it were a live option, and a
later session duly treated it as one. **A guess recorded here reads exactly like a
decision.** If something is genuinely open, say who has to settle it and what
depends on it — or leave it out.

**Settled: simple, low-detail sprites in the spirit of Brotato — but NOT pixel
art.** Plain readable shapes and flat colour, authored as ordinary rasters and
scaled smoothly. No integer scaling, no retro pixel grid, no `scale_mode`
change. The reason is production cost rather than taste: a few hundred item
icons is the dominant art expense in this genre, and simple sprites are what
makes that volume tractable.

Sprites are authored for the LARGEST they will ever appear. `stretch/mode` is
`canvas_items`, so a 4K monitor scales the whole 1920 canvas by 2×, and
`ArenaCamera.default_zoom = 1.0` is the CLOSEST framing (`min_zoom = 0.25` only
pulls further back). Maximum on-screen size is therefore
`drawn radius × 2 × 1.0 × 2`:

| entity | drawn radius | largest on 1920 | largest on 4K |
|---|---|---|---|
| every enemy (for now) | 32 | 64 px | 128 px |
| scuttleback (96 x 45) | - | 96 px long | 192 px long |
| robot body (60 tall, ~40 wide) | - | 60 px tall | 120 px tall |
| weapons | 12–14 | 24–28 px | 48–56 px |
| bullet | 8 | 16 px | 32 px |

**128×128 covers every body on the arena today.** A boss re-authored larger
than the player will need more. Item icons are a
separate case: they are HUD-space, not world-space, so their size follows
whatever the shop grid ends up being rather than any of the above.

Art swaps in without touching gameplay: `EntityData` keeps `icon` and `sprite`
in a different group from `collider_radius`.

**On-screen scale is a CAMERA setting, not a content one.** If everything
should look bigger or smaller, that is `default_zoom` alone. The one exception
was the move to Brotato's units above, which rescaled content ON PURPOSE so the
numbers could be compared with Brotato's; it changed nothing on screen. Do not
rescale `.tres` files again to change apparent size.

---

## Authoring content: the order matters

**The item and weapon list comes FIRST, in prose, before any `.tres`. Effect
classes are derived from it, never invented ahead of it.** Ten effects thought
up in advance are ten solutions looking for a problem; a hundred items written
down first group themselves, and the repeats are the classes worth writing.

**FOUR OF THESE LISTS ALREADY EXIST AND ARE LIVE DOCUMENTS**, not a record of
work already done. Read the relevant one before authoring anything of that kind
and extend it rather than starting a new one:

| list | state |
|---|---|
| `docs/weapon_list.md` | 120 families x 4 tiers, all authored; the table in it is generated |
| `docs/item_list.md` | 146 items in five tiers, all authored |
| `docs/character_list.md` | 61 characters, all authored |
| `docs/enemy_list.md` | 16 species, their numbers and the waves they come in |

Each ends with a section naming what it could NOT express, and those sections
are the real backlog - every one of them has turned into a commit. The enemy
list's is the one with entries still open, and it also records what turned out
NOT to be needed, which is the more valuable half: the expensive mistake at this
point is building machinery that already exists.

For each item, note the name, tier, rough price and then EITHER its stat lines
OR its behaviour in one sentence. That split is the whole point:

| kind | cost |
|---|---|
| a bundle of stat modifiers | **zero code** — a `.tres` and nothing else |
| a behaviour | one effect class, which usually covers a whole family |

In this genre most items are the first kind, so the majority of a list lands
without a line of GDScript. `EffectStatPerCounter` already covers every "for
every N of something, gain X" — when writing the list, mark which behaviours are
that same pattern with different numbers.

### Four of the 47 stats do nothing, and every one of them needs a SYSTEM

| state | stats |
|---|---|
| **read by something** | 43 of 47 |
| **needs a whole system** | LUCK, HARVESTING, ENGINEERING — no luck rolls, no harvesting, no turrets |

PICKUP_RANGE left that list with the drop system: `Pickup` reads it off the
player every frame and adds it to the scrap's own magnet, so an item widening it
works with nothing else wired.

ELEMENTAL_DAMAGE left that list with area damage, and it cost nothing to wire:
`BlastData.damage_scaling` follows the rule `WeaponData` already had, where an
empty table means "all of my own damage type" - and a blast's own type is
ELEMENTAL by default. AREA_SIZE is the 46th stat and arrived wired, as did BURN_SPREAD_TARGETS, the 47th.

There is no longer a "cheap to wire" row. CURRENCY_GAIN was the last entry in it
and is wired now, in `add_currency` — the ONE door currency comes through, so no
caller had to learn the stat exists and none of them can forget it. It scales
what is EARNED and never what is spent (the same call takes a negative amount
when the shop charges), and its floor of -1.0 lives in `StatTypes.FLOORS` rather
than as a clamp, so the stat sheet shows the number the arithmetic uses.

**Do not measure this with `grep "Stat.<NAME>"` alone.** That was the method
here and it is now wrong: the eleven per-status axes plus `STATUS_CHANCE` and
the three status damage stats are reached by a `.tres` naming them through
`StatusScaling`, so no code ever mentions them and the grep reports them dead.
Count the content too, or the number will be off by fifteen.

The status stats used to be a third row waiting on authored content. That
content exists now, which is why the row is gone.

### The holder's stats reach their weapons through ONE method

`WeaponModel.combined_stat()` is how a weapon reads any stat, and every one of
the eleven sites that used to read `stats.get_stat()` directly now goes through
it. Before that, only MELEE_DAMAGE and RANGED_DAMAGE ever crossed from a holder
to their weapon: an ITEM granting attack speed, crit, range or spread moved a
number in the stat sheet and changed nothing about a shot, which made four
authored items decorative.

Three rules live in that one method, and each was a bug before it existed:

**`StatTypes.NEUTRALS` doubles as the COMBINATION RULE.** A stat's neutral is
the value at which it contributes nothing - 0 for a quantity, 1.0 for a
multiplier - so an additive identity means the two are added and a
multiplicative identity means they are multiplied. One table rather than two,
because the two facts must never disagree: adding a holder's 1.0 attack speed to
a weapon's 1.0 doubles every weapon's rate of fire out of nowhere.

*(This file previously predicted the rule would live on `StatMetadata`. It could
not: `StatMetadata` describes a stat for the UI and is loaded from `content/`,
which `core/` models cannot reach. `FLOORS` - a genuine gameplay property of a
stat - was already a const on `StatTypes`, and that is where this belongs too.)*

**Only the DEVIATION from neutral is shared.** Half of a 1.4 attack speed is
1.2, not 0.7. Halving the value would hand a well-equipped player a slower
weapon than an empty-handed one.

**Every entity is seeded with its multiplicative neutrals** (`EntityModel._seed_neutrals`).
A player's ATTACK_SPEED used to read its FLOOR of 0.05 because nothing ever set
a base, and the moment weapons started inheriting it that would have slowed
every gun to a twentieth. A floor is not a default.

**A holder's PERCENT scales the WEAPON, not their own copy of the stat.** This
was the second bug, found while testing the first: `machined_sights` grants -20%
SPREAD_ANGLE, the holder's own spread is zero, and a fifth of nothing is
nothing. What the player means by -20% spread is a fifth off the gun they are
holding, so `_combine_additive` reads the holder's POOLS apart - flat adds,
percent scales, and a share applies to both alike.

### A weapon's damage can come from any stat

`WeaponData.damage_scaling` is a list of (stat, coefficient): empty means "all
of my own damage type", which is what every weapon did implicitly before.

That one table covers two things at once. `(RANGED_DAMAGE, 0.5)` is the balance
lever for fast weapons - a flat bonus applies PER HIT, so without it the fastest
weapon in the game converts every damage item into more DPS than a slow one, and
wins by more the longer a run goes on. `(MAX_HP, 0.1)` and
`(MOVEMENT_SPEED, -0.03)` are weapons built for a build, and they cost no code.

An entry naming the weapon's OWN damage type is a share of the holder's bonuses;
one naming a FOREIGN stat contributes that stat's VALUE. Different operations,
deliberately, because "half my ranged damage" and "a tenth of my max HP" are
different sentences.

Only STATS can appear there. "The lower your health, the harder you hit" reads
`current_hp`, which is state rather than a stat and changes between shots -
that belongs in a `CALCULATE_DAMAGE` effect, which already exists. The table for
stats, the hook for state.

**There is no cap on how many stats one weapon reads, and signs may be mixed.**
Thirty entries with alternating signs are asserted in `weapon_test`, and a shot
scaled below zero deals NOTHING rather than healing what it hits, because
`DamageEvent.final_amount()` floors at zero. One practical limit rather than
a rule: `inheritance_share` scans its list per read, so a very long table is
linear work on a hot path.

`WeaponData.stat_inheritance` is the same shape for the other question: how much
of the holder's attack speed, crit or range reaches this weapon at all. Unlisted
stats transfer in FULL, so a weapon says only what it withholds.

Both are DERIVED onto the weapon's card by `EntryLines`, because a
mechanic the player cannot see reads as a bug - buy +50% ranged damage, watch
half of it vanish, conclude the item is broken.

**DO NOT wire these one at a time as they come up.** They are not independent:
ARMOR, DODGE and MAX_HP are one defensive system, and whether dodge is checked
before armor, whether armor scales with max HP, and whether either has
diminishing returns is a SINGLE decision. Wiring them piecemeal produces five
ad-hoc formulas that do not compose. LIFESTEAL and HP_REGEN have the same
problem through `CALCULATE_HEAL`. The plan is to settle them together once the
item list shows what the stats are actually for.

**DAMAGE LANDS IN WHOLE POINTS, ROUNDED DOWN, AT LEAST 1.** `StatTypes.whole_damage`,
called ONCE in `EntityModel.apply_damage` after every pipeline and after armor,
so it covers shots, swings, blasts and status ticks alike. The user's call, and
the reason is the size of the numbers: the game is meant to run on SMALL ones
(100 is a lot), with early enemies a few HP apart so that a weak fast gun kills
one in a hit and needs two for its tougher cousin - a BREAKPOINT the player then
breaks by investing. A fraction must not cross a breakpoint invisibly, and a
percent on a small weapon must not creep it up by tenths.

- Floored ONCE, on the finished blow, never per bonus. A weapon scaling 50% off
  a stat gains nothing from one +1 and a whole point from two - asserted in
  `weapon_test`. Rounding each +0.5 on the way would lose it every time and a
  half-scaling weapon could never grow at all.
- At least 1, because a shot that visibly lands for 0 reads as a bug. Anything
  already at or below zero stays zero (a shot scaled below nothing, a blow an
  effect soaked entirely).
- Written back through `DamageEvent.absorbed`, so every listener reading
  `final_amount()` sees what came off the bar. That makes `absorbed` slightly
  NEGATIVE when a hit under 1 is raised to the minimum.
- An epsilon keeps float noise (2.9999999) from costing a point.

Player-facing text never showed a computed per-hit figure - the shop lists
modifiers, which are authored whole numbers - so nothing on screen had to change.
The weapon, item and enemy NUMBERS are on that
small scale now: enemies first, then weapons from the breakpoints they make.

**ARMOR and DODGE are done, and were settled together as that rule demands.**
Dodge is rolled first, armor takes a share of what is left:

- `reduction = armor / (armor + StatTypes.ARMOR_HALF_POINT)`, the half point
  being 15. Diminishing in REDUCTION and linear in SURVIVAL - every point adds
  1/15 of the holder's health as effective health, so armor never stops paying,
  while reduction approaches 1.0 without reaching it. Something always gets
  through, which is what keeps "when you take damage" effects alive at any
  armor value.
- `StatTypes.CAPS` is the twin of `FLOORS` and holds DODGE at 0.6. Applied in
  `get_stat`, so the capped value is what the STAT SHEET shows too and a player
  can see they have stopped gaining.
- Dodge answers HITS only, via `DamageEvent.is_hit()`. Dodging a tick of
  bleeding reads as nonsense and would make every status scale with dodge.
- Armor takes its share of what REMAINS after flat absorption, never of the
  original amount, or a hit an effect already soaked would be charged twice.

Both are seeded onto `DamageEvent` before `TAKE_DAMAGE` and resolved after it -
the shape `StatusEvent.chance` uses - so "you cannot dodge fire" or "+8 armor
against melee" is an effect adjusting a number, with the model doing the rolling.

**LIFESTEAL and HP_REGEN are done too, through `CALCULATE_HEAL`**, which the
heal path already ran - nothing had to be built, only called:

- Lifesteal takes its share of what LANDED, not of what was intended, so a
  heavily armoured target heals its attacker less. Applied after
  `ON_DAMAGE_DEALT`, so an effect that adds damage on hit has had its say.
- Both lifesteal and dodge answer HITS only (`DamageEvent.is_hit()`). A bleed
  applied once would otherwise heal its applier for the whole duration, and
  every status would quietly become a healing item.
- HP_REGEN is HP PER SECOND, paid out once a second on the run's heartbeat.
  Sixty heals a second would fire CALCULATE_HEAL and ON_HEAL sixty times for
  fractions of a point, so every "when you are healed" effect would go off
  constantly for nothing. It ticks in every phase, though only a wave can use
  it: each one starts on full health.
- Regeneration goes through `heal()` rather than writing `current_hp`, so
  "healing is 50% less effective on you" reaches it like anything else. A
  corpse does not regenerate; standing up goes through `revive()` alone.

`riot_shield` and `bloodstone` therefore both work now, each asserted against
its authored file. **No authored item is decorative any more.**

**Weapons are cheaper than items.** They decompose onto four axes that already
exist — `FiringPattern` × delivery × `SpreadPattern` × `TargetSelector` — so
most new weapons are a new combination rather than new code. Naming those four
per weapon immediately exposes what the engine is missing. All six
delivery kinds are implemented.

**The list wants a SCALING COLUMN** beside the four axes: which stats feed each
weapon's damage and at what share, and how much attack speed or crit it
withholds. Both are authored tables now, so that column costs nothing but a
decision - and a fast weapon without one is the balance hole the whole mechanism
exists to close.

Authoring one is ONE LINE in `tools/weapon_families.gd` and a run of
`tools/build_weapons.gd` (see *Current state*). A new CLASS is its own `.tres`
plus an entry in `default_classes.tres`. Nothing else — its stat lines are already
`StatModifier`s, so the shop describes it, prices it, sells it and buys it back
with no code. The validator fails a weapon in the pool priced at 0, warns when
the pool and `weapon_offer_chance` disagree, and warns about a tier whose weight
is zero at every wave, which is content that loads fine and is never seen.

---

## Keeping this file and the tests honest

**This document is part of the work, not a report about it.** A stale
`CLAUDE.md` is worse than none, because a fresh session trusts it. Update it in
the SAME commit as the change, never as a follow-up.

What goes stale fastest, and what to do about it:

| when you… | update |
|---|---|
| add a `Hooks.Hook` value | the count in *Architecture* and whether it fires |
| finish a system | move it out of *Known gaps* into *Current state* |
| add a debug knob | say so under *Current state* — and delete the note when reverted |
| add a capture flag | the table and notes in *Verifying visual behaviour* |
| add a signal `core/` emits for the view | the table under *A model the view never wires* — and wire it in `_watch` |
| lose time to a non-obvious trap | *Rules that break things when violated* |
| settle something open | replace it with the decision AND its reason |
| add or remove tests | the assertion count in *How to run things* |
| author a new content type | a check in `validate_content.gd`, then the tree |

**Tests ship with the change, not after it.**

- Anything in `core/` is testable headless, so it comes with assertions in the
  same commit. No exceptions — that layer is Node-free precisely to make this
  cheap, and skipping it wastes the constraint everything else pays for.
- A **bug fix** gets a regression test that fails without the fix. Several bugs
  here recurred in a second place (the cooldown debt lived in four firing
  patterns) and only a test in the shared base caught that.
- `scenes/` cannot be unit tested. It ships with a **capture run in the commit
  message** instead: the numbers before and after, or an A/B with one variable
  changed. "Looks right" is not a result.
- New content types get a check in `tools/validate_content.gd`. At the target
  scale a broken `.tres` loads as null and fails silently mid-wave.

**Run all four suites plus the validator before committing.** They take a few
seconds and have caught regressions in layers that seemed unrelated to the
change.

## Working style that has worked here

Verify by **running and measuring**, not by asserting. Several real bugs were
found only by instrumented runs: cooldown debt firing a weapon every frame after
an idle gap, a melee weapon swinging at air because it targeted further than it
could reach, enemies merging into one dot without separation, and a parse error
that silently skipped 11 assertions while the suite still reported green.

Commit messages in this repo are deliberately long and explain **why**, not
what. `git log` is a genuine knowledge base — read it when a decision looks
arbitrary.
