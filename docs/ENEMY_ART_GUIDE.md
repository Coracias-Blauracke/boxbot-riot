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
| lyrehorn | [walk.png](../art/enemies/lyrehorn/walk.png) | 16 x 256 x 256 | [lyrehorn.tres](../content/appearances/lyrehorn.tres) | lyrehorn |
| burstback | [walk.png](../art/enemies/burstback/walk.png) | 16 x 288 x 192 | [burstback.tres](../content/appearances/burstback.tres) | burstback |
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
full drawing and its walk GIF - never a lineup or an arena scene with others.

Reaperclaw's [profile](../output/enemies/reaperclaw/reaperclaw.png) leaves
two distinct crescents below the jaw. The far scythe has a darker edge.
In the [glide](../output/enemies/reaperclaw/walk.gif), a wave passes down
ten tapering plates to the upturned tip. The scythes swing in opposite
directions. The frame measures 162 x 204 world units and the collider radius
is 64. The 288-unit cycle plays at 16.7 fps at speed 300. Rebuild with
`node output/enemies/reaperclaw/draw.cjs` using the Scuttleback toolchain.

Burstback carries [one swollen sac](../output/enemies/burstback/burstback.png).
The ochre liquid sloshes beneath branching folds of skin as the [walk](../output/enemies/burstback/walk.gif)
travels from tail to head. Four pairs of short legs support the load. Each foot
stays down for ten of sixteen intervals. A 120-unit loop plays at 40 fps at
speed 300. Rebuild with `node output/enemies/burstback/draw.cjs` using the
Scuttleback toolchain.
Its ten [fragments](../output/enemies/burstback/fragments_preview.png) - the
pieces it bursts into - are separate 128 x 128 files in
`art/enemies/burstback/fragments/`, one per piece, so a piece can be added or
dropped without repacking a sheet. Rebuild them and the preview with
`node output/enemies/burstback/fragments.cjs` using the Scuttleback toolchain.

Lyrehorn's [drawing](../output/enemies/lyrehorn/lyrehorn.png) leaves the space
between the horns empty. Short brown tufts follow the round abdomen, with sand highlights along the upper edge. Clay horns share
one fork on the clay forehead. Keep the neck and legs matte. Its [walk](../output/enemies/lyrehorn/walk.gif) alternates two
tripods over 128 units at 37.5 fps at speed 300. Rebuild with
`node output/enemies/lyrehorn/draw.cjs` using the Scuttleback toolchain.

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

## Files and Godot settings

Every file and folder name is **snake_case** (`hand_back.png`, never
`hand-back.png`) - the validator rejects anything else under `art/`,
`content/` and `output/`.

Keep sources and previews in `output/enemies/<species>/`, the alpha PNG sheet in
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
`node output/enemies/scuttleback/draw.cjs`. It needs Node.js 24.19.0,
`@napi-rs/canvas` 0.1.100, `sharp` 0.35.5 and FFmpeg - exactly those: canvas 1.2.1
can change rasterization from the same script - and overwrites the Scuttleback's sheet and
previews. For a new species, set separate output paths before rendering.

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
