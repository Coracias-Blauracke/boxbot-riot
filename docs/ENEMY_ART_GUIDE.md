# Boxbot Riot - Enemy Art

The swarm should read as one family even with dozens of bugs on screen. A
species is recognised by its silhouette and its motion, a nest by its colours.
Variants that differ only in stats, such as 4 HP and 8 HP, may share one
appearance resource.

## Reference - Scuttleback

![Scuttleback in profile, alternating tripods](../output/enemies/scuttleback/walk.gif)

[Full drawing on a transparent background](../output/enemies/scuttleback/scuttleback.png) -
[Animation generator](../output/enemies/scuttleback/draw.cjs)

This is the look worn by [scuttleback.tres](../content/enemies/scuttleback.tres).
Name new species after their anatomy or behaviour, never after their colour.

## Species

| species | sheet | frames | appearance | worn by |
|---|---|---|---|---|
| scuttleback | [walk.png](../art/enemies/scuttleback/walk.png) | 16 x 256 x 120 | [scuttleback.tres](../content/appearances/scuttleback.tres) | scuttleback |
| archback | [crawl.png](../art/enemies/archback/crawl.png) | 24 x 320 x 160 | [archback.tres](../content/appearances/archback.tres) | archback |
| shinglehide | [walk.png](../art/enemies/shinglehide/walk.png) | 14 x 288 x 144 | [shinglehide.tres](../content/appearances/shinglehide.tres) | shinglehide |
| vaultshell | [walk.png](../art/enemies/vaultshell/walk.png) | 16 x 256 x 192 | [vaultshell.tres](../content/appearances/vaultshell.tres) | vaultshell |
| sicklewing | [walk.png](../art/enemies/sicklewing/walk.png) | 16 x 256 x 256 | [sicklewing.tres](../content/appearances/sicklewing.tres) | sicklewing |
| shieldbrow | [walk.png](../art/enemies/shieldbrow/walk.png) | 16 x 256 x 160 | [shieldbrow.tres](../content/appearances/shieldbrow.tres) | shieldbrow |
| lyrehorn | [body_walk.png](../art/enemies/lyrehorn/body_walk.png), [head_idle.png](../art/enemies/lyrehorn/head_idle.png), [head_attack.png](../art/enemies/lyrehorn/head_attack.png) | 16 x 224 x 240, 16 x 208 x 240, 35 x 208 x 240 | [lyrehorn.tres](../content/appearances/lyrehorn.tres) (layered) | lyrehorn |
| burstback | [walk.png](../art/enemies/burstback/walk.png) | 16 x 288 x 192 | [burstback.tres](../content/appearances/burstback.tres) | burstback |
| grub | [idle.png](../art/enemies/grub/idle.png) | 80 x 200 x 125 | [grub_idle.tres](../content/appearances/grub_idle.tres) | grub |
| broodweaver | [walk.png](../art/enemies/broodweaver/walk.png) | 32 x 344 x 332 | [broodweaver.tres](../content/appearances/broodweaver.tres) | broodweaver |
| spinecaster | [walk.png](../art/enemies/spinecaster/walk.png) | 16 x 360 x 270 | [spinecaster.tres](../content/appearances/spinecaster.tres) | spinecaster |
| ironbloom | [walk.png](../art/enemies/ironbloom/walk.png) | 16 x 360 x 300 | [ironbloom.tres](../content/appearances/ironbloom.tres) | ironbloom |
| reaperclaw | [walk.png](../art/enemies/reaperclaw/walk.png) | 16 x 324 x 408 | [reaperclaw.tres](../content/appearances/reaperclaw.tres) | reaperclaw |

![Every species on one floor beside the robot, at game proportions](../output/enemies/lineup.png)

The [lineup](../output/enemies/lineup.png) is the ONE place species are compared
with each other and with the robot. It draws every enemy with a flipbook,
smallest collider first, at 8 pixels per world unit from each species' full
drawing, and labels it with its HP, armor, collider and drawn size. Every
number is read from `content/`, so it is never edited by hand: rebuild it with
`node output/enemies/lineup.cjs` using the Scuttleback toolchain after any species
changes. The same run writes [lineup.gif](../output/enemies/lineup.gif): every
species walking, three to a row, at its in-game speed and cycle length - the
picture to send to somebody. A species generator renders only its own species - its sheet, its
full drawing and its walk GIF - never a lineup or an arena scene with others. Every GIF is
encoded with [gif_filter.cjs](../output/enemies/gif_filter.cjs): a palette per
frame and dithering, so soft glows do not break into rings.

### Grub

At spawn each Grub picks one idle with equal probability and keeps it until
Hatch. [Kicks](../output/enemies/grub/idle.gif) lifts the soft
[body](../output/enemies/grub/grub.png) at two fixed points.
[Breath](../output/enemies/grub/idle2.gif) takes two breaths of unequal depth.
It has its own [sheet](../art/enemies/grub/idle2.png) and
[appearance](../content/appearances/grub_idle2.tres). Both loop at 20 fps
over four seconds, both at rest and while moving at speed 40.
The 200 x 125 cells keep all 80 frames in one 16000-pixel row.
[Folds](../output/enemies/grub/idle3.gif) gathers the skin towards the middle
and relaxes it over six seconds. Its [sheet](../art/enemies/grub/idle3.png)
holds 120 cells of 136 x 85 pixels. The [idle3 resource](../content/appearances/grub_idle3.tres)
plays at 20 fps on its own clock.
The original [walk](../output/enemies/grub/walk.gif) remains available as
[grub.tres](../content/appearances/grub.tres) with 24 frames per 160 units.
Walk and Hatch use 384 x 240 cells. All clips share the same world size and floor.
The larva fills only 54% of its cell's width, so each idle sets
`shadow_scale = 0.26` - the default 0.42 spreads the shadow well past the body.

| Clip | Appearance | Frames | Release frame (zero-based) |
|---|---|---|---|
| [Hatch](../output/enemies/grub/hatch.gif) | [grub_hatch](../content/appearances/grub_hatch.tres) | 40 (2.00 s) | 20 (1.00 s) |

Play Hatch once at 20 fps, only when the Grub hatches - a Grub that is killed
dies without it. The skin stretches and tears, then the pieces
fall away. The emerging creature is separate. Use elapsed time for release.
Run `node output/enemies/grub/draw.cjs` with the Scuttleback toolchain to
rebuild all five sheets and previews using the [poses](../output/enemies/grub/attack.cjs).

Spinecaster's [profile](../output/enemies/spinecaster/spinecaster.png) has
a single eye set in the flank. The neck and bell share one outline. The near
lip hides the roots of three spines. In the [walk](../output/enemies/spinecaster/walk.gif)
the eye moves with the surrounding folds and the bell follows the shoulders
with a short delay. Four legs work in diagonal pairs and each claw stays
down for ten intervals. The frame spans 180 x 135 units. The shadow sits
40 units below the collider centre. At speed 300 the 192-unit cycle plays at
25 fps. Rebuild with `node output/enemies/spinecaster/draw.cjs` using the
Scuttleback toolchain.

### Spinecaster attack clips

The same command builds both attack sheets and their previews. The
[pose generator](../output/enemies/spinecaster/attack.cjs) drives the same
body, bell and legs as the walk. The flash and spine regrowth are part of
the sheet. Travelling projectiles and the floor shadow belong to the game.

| Clip | Appearance | Frames | Release frames (zero-based) |
|---|---|---|---|
| [Volley](../output/enemies/spinecaster/volley.gif) | [spinecaster_volley](../content/appearances/spinecaster_volley.tres) | 26 (1.30 s) | 16 (0.80 s), all three |
| [Burst](../output/enemies/spinecaster/burst.gif) | [spinecaster_burst](../content/appearances/spinecaster_burst.tres) | 36 (1.80 s) | 16 (0.80 s) middle, 21 (1.05 s) upper, 26 (1.30 s) lower |

Both clips face left and share the walk's 360 x 270 cells, height and offset.
Play once at 20 fps using elapsed attack time. Select the frame with
`min(floor(seconds * 20), frames - 1)` and return to the walk when the clip
ends. Use the combat clock for release events so skipped frames cannot
drop shots. The distance-based walk clock stops when the creature stands
still. In the game each clip is an `Armament.clip`, and its weapon's
`attack_lead` of 0.8 s is the wait to frame 16.

Ironbloom's [profile](../output/enemies/ironbloom/ironbloom.png) frames
two eyes with a crown of stone plates. Pointed scales overlap in three
rows along the back. In the [walk](../output/enemies/ironbloom/walk.gif)
the near legs emerge from beneath the lowest plates and stay clear of
each other. The inner edge of each shin separates it from the folded thigh.
The claws keep their angle through lift and landing. The tripods alternate
with a one-frame delay between pairs. The back plates tilt in sequence.
The 180 x 150 frame sits over a collider of radius 52. At speed 300 the
192-unit cycle plays at 25 fps. Rebuild with
`node output/enemies/ironbloom/draw.cjs` using the Scuttleback toolchain.

Reaperclaw's [profile](../output/enemies/reaperclaw/reaperclaw.png) leaves
two distinct crescents below the jaw. The far scythe has a darker edge.
In the [glide](../output/enemies/reaperclaw/walk.gif), a wave passes down
ten tapering plates to the upturned tip. The scythes swing in opposite
directions. The frame measures 162 x 204 world units and the collider radius
is 64. The 288-unit cycle plays at 16.7 fps at speed 300. Rebuild with
`node output/enemies/reaperclaw/draw.cjs` using the Scuttleback toolchain.

Burstback carries [one swollen sac](../output/enemies/burstback/burstback.png).
The ochre liquid sloshes beneath branching folds of skin as the [walk](../output/enemies/burstback/walk.gif)
travels from tail to head. Four pairs of short legs support the load. The curved
shin overlaps the thigh inside a single outline, drawn by
[leg.cjs](../output/enemies/burstback/leg.cjs). Each foot
stays down for ten of sixteen intervals. A 120-unit loop plays at 40 fps at
speed 300. Rebuild with `node output/enemies/burstback/draw.cjs` using the
Scuttleback toolchain.

### Burstback death clips

The walk command also builds [Embers](../output/enemies/burstback/death.gif)
using [death.cjs](../output/enemies/burstback/death.cjs). Both sheets face
left. Each 384 x 320 cell adds 48 pixels on each side and 128 above the walk.
Use each clip's own height and offset at the original actor position.

| Clip | Appearance | Frames at 20 fps (zero-based) |
|---|---|---|
| [Pressure](../art/enemies/burstback/fuse.png) | [burstback_fuse](../content/appearances/burstback_fuse.tres) | 0–11, nominally 0.60 s |
| [Detonation](../art/enemies/burstback/embers.png) | [burstback_embers](../content/appearances/burstback_embers.tres) | 0–13, fixed 0.70 s |

In the game they are `EnemyData.fuse_clip` and `burst_clip`. The fuse is
sampled at `min(11, floor(12 * elapsed / fuse_time))`, so only it stretches
when the delay changes. The blast starts Embers frame 0 (combined frame 12 at
the default delay), which plays once at 20 fps and is removed after frame 13.
The flash and 51 sparks are in the sheet; the blast draws no flash of its own.
Only the GIF includes a floor shadow. Damage and radius stay with the model.

Lyrehorn's [drawing](../output/enemies/lyrehorn/lyrehorn.png) leaves the space
between the horns empty. Short brown tufts follow the round abdomen, with sand highlights along the upper edge. Clay horns share
one fork on the clay forehead. Keep the neck and legs matte. Its [walk](../output/enemies/lyrehorn/layered_walk.gif) alternates two
tripods over 128 units at 37.5 fps at speed 300.

It is drawn in LAYERS: a body, an idle head on the same 16 walk frames, and a
35-frame attacking head that rides the neck while the legs keep walking - see
[walking_attack.gif](../output/enemies/lyrehorn/walking_attack.gif). Frames
0-19 are stretched over the orb's charge and frame 20 lets it go; 21-34 play at
20 fps. The shapes and motion are in `poses.cjs`; every colour of the horn
light is its `glow` object, so a recolour is those lines and the orb's tint in
`horn_orb.tres`. `layers.cjs` writes the three sheets and `layers.json` - the
cell origins, the head's mount on each walk frame, the orb point on every frame
and the shadow - and `layer_preview.cjs` builds both GIFs from those files
alone, as the game does. Rebuild with `node output/enemies/lyrehorn/layers.cjs`
using the Scuttleback toolchain.

Shieldbrow's [horned head](../output/enemies/shieldbrow/shieldbrow.png)
sits low under overlapping plates. A warm white (`#EFE6D1`) catches the horn,
the tallest spines and the jaw. This accent belongs to Shieldbrow alone. It was
chosen over bone and pure white by comparing all three beside the robot.
The [walk](../output/enemies/shieldbrow/walk.gif) holds each foot down for
11 of 16 intervals. The brow tips just after the body rocks. The 144-unit
cycle runs at 33.3 fps at speed 300.
Rebuild with `node output/enemies/shieldbrow/draw.cjs` using the Scuttleback toolchain.

Sicklewing's [drawing](../output/enemies/sicklewing/sicklewing.png) pairs a
soft bone ruff with oversized round wings. Bone crescents sit on sand and earth
bands, with stone on the far wing and abdomen. The small smile and rounded feet
keep it looking harmless in the [lineup](../output/enemies/lineup.png).
In [flight](../output/enemies/sicklewing/walk.gif) the legs tuck back against
the abdomen. The wings rotate about the head-to-tail axis, briefly showing
their edges as they pass horizontal. The hindwings follow slightly later.
The body rises after the downstroke and the antennae flex back.
Extra space below the body keeps it above its shadow in the [lineup](../output/enemies/lineup.png).
The 120-unit loop runs at 40 fps at speed 300.
Rebuild with `node output/enemies/sicklewing/draw.cjs` using the Scuttleback toolchain.

Vaultshell's [drawing](../output/enemies/vaultshell/vaultshell.png) uses sand
for the dome, earth for the hooked markings and stone for cheek and knee plates.
The [walk](../output/enemies/vaultshell/walk.gif) offsets the two sides by eight
frames. The shell rocks twice per cycle. At speed 300 the 120-unit loop plays
at 40 fps. Rebuild with `node output/enemies/vaultshell/draw.cjs` using the
Scuttleback toolchain.

Shinglehide's [walk](../output/enemies/shinglehide/walk.gif) travels from tail
to head, two frames between legs and seven between sides. Each foot moves
32 texels in eight planted intervals. At 0.4 units per texel the full cycle
is 22.4 units. It is worn at 80 so that, at speed 300, it keeps the tempo the
planted cycle had at 84 - see the frame-rate note below. Rebuild the
[drawing](../output/enemies/shinglehide/shinglehide.png) and animation with
`node output/enemies/shinglehide/draw.cjs` using the Scuttleback toolchain.

## Loess nest - base game

![Loess nest palette with HEX codes and uses](../output/enemies/palettes/loess.png)

[Palette for importing into an image editor](../output/enemies/palettes/loess.gpl)

| palette role | HEX | use |
|---|---|---|
| `shell_stone` | `#85827A` | large back plates and the forehead |
| `shell_sand` | `#AA9471` | side bands, bulges and the light faces of the legs |
| `shell_earth` | `#70553E` | lower plates, underside and limbs |
| `outline` | `#181614` | outline and pupils |
| `joints` | `#463F37` | joints, eye sockets and gaps |
| `shell_edge` | `#C3AF8B` | short edge highlights |
| `bone` | `#D8CBAE` | pale shells, fangs, claws and small glints |
| `eye` | `#D4A34F` | amber iris and small eyes |
| `shell_light_sand` | `#D6B77D` | light shell faces and warm highlights |
| `shell_ochre` | `#B17C42` | golden plates and faces |
| `shell_clay` | `#996344` | warm brown shells and horns |
| `shell_wet_earth` | `#503629` | deep chestnut plates and recessed faces |
| `shell_basalt` | `#494644` | dark grey shells with a lighter rim |
| `porcelain` | `#EFE6D1` | Shieldbrow highlights only |

Choose one dominant shell tone per species. Other shell tones are optional.
Vary brightness across the nest so a partly hidden back can still be recognised.
Keep the dark outline and joints. Reserve amber for eyes and keep the body
in the earth and stone family. Never signal HP by colour.

Edit the GPL file first and regenerate the sheet with
`node output/enemies/palettes/loess.cjs`. Generators import colours BY NAME
from `loess.cjs`, never by slot, so the GPL may be reordered freely.

## Silhouette and drawing

- Start from one feature that still reads when shrunk - a tall hump, huge
  mandibles, long front legs. Check the bare outline next to the Scuttleback.
- Draw in profile. Show depth by overlapping plates and darker far legs. Both
  rows of feet land under the body, the far row slightly higher on the same
  shadow.
- Use a thick dark outline, thinner inner lines and large flat patches of
  shadow. Highlight selected edges. Avoid gradients and fine noise.
- Separate the eye socket from the mouth with a cheek plate. Leave the
  background visible through an open jaw. Check that no fragment of another
  layer pokes out at the base of the fangs.
- Compare at game scale. The [robot body](../content/appearances/robot_base.tres)
  is 60 units tall. The whole Scuttleback frame is 96 x 45 units, 75% of the body's
  height. Size the next species to its role.

## Motion

Build frames from one drawing and one fixed palette. Move segments about their
joints. Keep limb lengths, leg count, plate proportions and the direction the
knees bend. While a foot is on the ground, move it against the direction of
travel relative to the body; lift it on the way back.

Scuttleback walks on three pairs of legs. The near legs start at offsets of 0, 0.43 and 0.88 cycles. The far legs follow half a cycle later. Each foot stays planted for 56% of the cycle. The head and wing cover rock independently, and the antennae flex with a delay toward the tips.

**Mind the frame rate.** The game shows at most 60 frames a second, and a
flipbook advances by distance: `speed x frames / cycle_length` frames a second.
Above 60 frames are skipped and the loop strobes. Every enemy moves at 300, so
the cycles are long: Scuttleback 300 x 16 / 144 = 33, Archback 300 x 24 / 247.5 = 29,
Shinglehide 300 x 14 / 80 = 52.5. Each keeps the tempo approved by eye and lets
the feet slide; a planted foot at this speed would strobe. The validator warns about any enemy over the limit.

## Preview workflow

When the user asks for a preview, visualization or variants, render a GIF
for review. Keep the game and repository unchanged until the user asks to
integrate a version. An explicit request to implement the change already
authorizes integration.

1. Use the current session's writable directory outside the checkout.
   In Codex, look for the path under `~/.codex/visualizations/` in the
   session's workspace roots. In Claude, use the session scratchpad.
   If neither is available, use a dedicated folder in the system temporary
   directory. Never hard-code a previous session's date, ID or user name.
2. Reuse the installed toolchain and the species' drawing code. Check every
   output path first. Running a production generator can overwrite the live
   sheet and previews. Redirect all draft writes outside the checkout,
   including intermediate frames. Keep the draft generator or its settings
   so the chosen version can be reproduced.
3. Show a full loop on `#1C1F29` with a floor shadow. Compare variants
   side by side with short labels, matching scale and synchronized timing.
   Check at game size. For attacks, include the windup, release and recovery.
4. Embed the GIF in the reply using an absolute path, for example
   `![Walk preview](C:/path/to/walk_preview.gif)`. Identify each variant
   and mention any simulated effects. Remove intermediate frames after
   rendering. Keep the review GIFs available while the user decides.
5. On approval, integrate the selected version using the layout below.
   Include a reproducible generator, transparent sheet, appearance and GIF.
   For timed clips, document fps and zero-based event frames. Verify the
   regenerated animation against the approved preview, import into Godot
   and validate the content. Link the final GIF before retiring the draft.
   Clean up only this task's temporary files once the final assets are safe.

## Files and Godot settings

Every file and folder name is **snake_case** (`hand_back.png`, never
`hand-back.png`) - the validator rejects anything else under `art/`,
`content/` and `output/`.

Keep approved sources and previews in `output/enemies/<species>/`, the alpha PNG sheet in
`art/enemies/<species>/` and the appearance in `content/appearances/`.
`output/` holds a `.gdignore`, so Godot never imports it and it never ships.
A sheet is one horizontal row of equal frames around a fixed reference point.
Leave out the background, the shadow under the bug and the health bar. Do not
repeat the first frame at the end.

| reference parameter | value |
|---|---|
| [Walk sheet](../art/enemies/scuttleback/walk.png) | 4096 x 120 px, 16 frames of 256 x 120 px |
| [FlipbookData](../content/appearances/scuttleback.tres) | `art_faces_left = true`, `height = 45`, `offset = Vector2(0, 8.3)` |
| Distance per loop | `cycle_length = 144` world units |

The [animation engine](../core/data/flipbook_data.gd) picks the frame by
distance travelled. The GIF preview runs at 20 fps. In game, match the loop
length to the stride and the offset to where the feet are. The view mirrors the
picture when the creature turns.

The reference can be rebuilt from the project root with
`node output/enemies/scuttleback/draw.cjs`, which overwrites the Scuttleback's
sheet and previews. For a new species, set separate output paths before rendering.

### The toolchain ("the Scuttleback toolchain")

Every generator under `output/` - each species, the palette and the lineup -
needs the same three things, exactly these versions: canvas 1.2.1 can change
rasterization from the same script.

| tool | version | where it comes from |
|---|---|---|
| Node.js | 24.19.0 | installed on the machine |
| `@napi-rs/canvas` | 0.1.100 | `output/package.json`, pinned with `output/package-lock.json` |
| `sharp` | 0.35.5 | the same |
| FFmpeg | any recent build | installed on the machine and on `PATH` (writes the GIFs) |

On a fresh clone, once:

```bash
cd output
npm ci
```

`npm ci` installs exactly what the lockfile records into `output/node_modules`,
which is gitignored. It lives under `output/` rather than the project root
because `output/` holds a `.gdignore`: at the root Godot would scan thousands of
package files and import every image among them. The validator skips
`node_modules` and accepts the name `package-lock.json`, which npm dictates.

Then run every generator FROM THE PROJECT ROOT, as written throughout this
guide - Node finds the packages from the script's own folder, but several
generators read `content/` and write `.godot/` relative to where they are run.
On Windows FFmpeg installs with `winget install Gyan.FFmpeg`.

Weapons use the same toolchain and the same layout, a folder each: `node
output/weapons/<family>/draw.cjs`. The header of `output/weapons/parts.cjs` says
what it writes.

If the species will shoot, note on the drawing WHERE its shots leave - a mouth,
the gap between horns. That point becomes the `position` of its `Armament`, and
`docs/enemy_list.md` ("How to arm a creature") shows how to turn a pixel on the
drawing into world units.

## Checklist before handing over

1. Watch the full loop in both directions, especially the last frame turning
   into the first.
2. Check the feet on the shadow, the jaw motion, the gaps and the margins in
   the extreme poses.
3. Look at a group on the arena background `#1C1F29` next to the player. Check
   that species can be told apart when shrunk and that the eyes do not outshine
   the player's character.
4. Prepare a motion preview and a picture on a transparent background. If the
   species goes into the game, check the sheet references, the height, the
   position against the collider, the stride and the frame rate above.

## Further nests and DLC

For a new nest create a separate PNG sheet and GPL file in
`output/enemies/palettes/`. Keep the first eight roles in order and append
nest-specific colours as needed. Pick a
new colour family for the whole nest while keeping the brightness hierarchy and
the outline style. Some generators use fixed colours in code. Adding a GPL file alone changes
no existing sheet.
