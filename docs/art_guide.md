# Art guide

How every picture in the game is made. Read it before changing or adding one.

## The style

Everything shares one look: a dark outline, flat colour in three hard bands (light, body,
shadow), plain shapes that read when small. No pixel art, no gradients, no glow, no fine
noise.

- Art is code. Every picture is drawn by a Node script in `output/`, which is the only
  source. `art/` holds what the scripts write; never edit it by hand.
- A generator writes pictures and JSON, never `.tres`, `.import` or `.gd` files.
- The same script and seed give the same file, byte for byte.
- When you add one thing, leave every other drawing as it is.
- Everything is seen from slightly above and lit from above.
- Draw at twice the world size or more: 1 unit is 1 pixel at 1080p and 2 at 4K.

## Toolchain

| tool | version | from |
|---|---|---|
| Node.js | 24.19.0 | installed on the machine |
| `@napi-rs/canvas`, `sharp` | pinned | `npm ci` inside `output/`, once per clone |
| FFmpeg | any recent | on `PATH`, for the GIFs |

Run every script from the project root:

| what | command | writes |
|---|---|---|
| an enemy | `node output/enemies/<species>/draw.cjs` | its sheets, drawing and GIFs |
| the Lyrehorn | `node output/enemies/lyrehorn/layers.cjs` | its three sheets and `layers.json` |
| a boss or an elite | see [boss_proposal.md](boss_proposal.md#pictures) | its GIFs only, no sheets yet |
| what statuses look like on them | `node output/enemies/status_marks/draw.cjs` | `marks.png`, `marks.json` and a preview with every sheet |
| all enemies side by side | `node output/enemies/lineup.cjs` | `lineup.png`, `lineup.gif` |
| the enemy palette | `node output/enemies/palettes/loess.cjs` | the palette sheet |
| a weapon | `node output/weapons/<family>/draw.cjs` | its picture and `layout.json` |
| all weapons in hand | `node output/weapons/lineup.cjs` | the weapon lineup |
| the robot base | `node output/robot_base/draw.cjs` | head, torso, foot, assembled preview and the V4 slot map |
| a character's look | `node output/robot_looks/draw.cjs [look]` | its head, torso, layers and `content/appearances/<look>.tres` |
| items on the robot | `node output/robot_items/draw.cjs [build]` | `art/robots/items/` and `content/item_looks/` |
| the robot's hands | `node output/robot_base/hands/draw.cjs` | the hand pictures |
| a floor | `node output/floors/desert/draw.cjs [floor]` | `floor.png` |
| its wall | `node output/floors/desert/walls/draw.cjs [floor]` | `walls.png`, `walls.json` |
| its spawn mounds | `node output/enemies/spawn_mounds/draw.cjs [floor]` | five sheets and a GIF |

Then run Godot with `--import`, or the game keeps showing the old picture.

## Previews

When the user asks for a preview or for variants, the repository stays unchanged until they
pick one.

1. Work outside the checkout, in the session's own folder. A generator overwrites the live
   files, so copy it there or redirect everything it writes.
2. Show the variants side by side at game size, labelled, on the floor they will stand on.
   Motion goes into a looping GIF with the variants in step.
3. After the choice, put that version into the generator, run it, import, and check it in
   the game itself.

## Enemies

A species is recognised by its silhouette and motion, the nest by its colours. Name a
species after its anatomy or behaviour, never after a colour.

**Drawing**

- Start from one feature that still reads when shrunk: a tall hump, long front legs.
- Draw in profile, facing left. Show depth with overlapping plates and darker far legs.
- Pick one dominant shell tone from the palette. Amber is for eyes only. Never show HP by
  colour.
- Size it to its role. The robot's body is 60 units tall, a Scuttleback is 96 by 45.

**Palette.** `output/enemies/palettes/loess.gpl`. Generators take colours from it by name.
A new nest gets a palette of its own with the same first eight roles.

**Motion**

- Build the frames from one drawing: move parts about their joints, keep lengths fixed.
- A planted foot moves against the direction of travel and lifts on the way back.
- A walk advances with distance: `speed x frames / cycle_length` frames a second. Above 60
  it strobes, and the validator warns.
- A change of speed or size changes `cycle_length` with it.

**Files.** Sources and GIFs in `output/enemies/<species>/`, the sheet in
`art/enemies/<species>/`, the `FlipbookData` in `content/appearances/`. A sheet is one row
of equal frames, transparent, without a shadow, without repeating the first frame at the
end.

**Clips on a clock.** All play at 20 fps. The game acts on these frames, counted from zero:

| clip | frames | what happens |
|---|---|---|
| Grub hatch | 40 | the Stiltfang is born on 20 |
| Silkpod hatch | 24 | the Silkfang is born on 12 |
| Spinecaster volley | 26 | all three spines leave on 16 |
| Spinecaster burst | 36 | spines leave on 16, 21 and 26 |
| Lyrehorn head attack | 35 | 0-19 stretch over the charge, the orb leaves on 20 |
| Burstback fuse | 12 | stretched over the fuse |
| Burstback embers | 14 | starts with the blast |
| Spawn mound | 30 | 0-19 stretch over the warning, the creature is out on 20 |

**Before handing over**: run the status marks again, watch the loop turn over, look at a group on a real floor beside the
player, and rebuild the lineup.

## Statuses on enemies

The user picked every one of these from previews.

| status | what shows |
|---|---|
| slow | the whole body is blue |
| burn | three flames seated on the back |
| poison | green bubbles rising off the back |
| shock | three jagged discharges circling the body, half behind it and half in front |
| bleed | a dark-edged red smear on the floor behind it, a small puddle under one that stands |
| corrode | nothing yet: it was not discussed, the user decides |

- `output/enemies/status_marks/draw.cjs` draws the flame, the bubble and the discharges, and measures
  where they sit: the top of the body above a few places along the back. A back that bends or bobs
  gets seats for every frame. **Run it again after changing or adding an enemy sheet**, and look
  at its `preview.png`: nothing may float. A test fails for a sheet it has not seen.
- Where the back is not the middle of the picture, or wings pass over it, say so in `OWN` there.
- Smears are drawn by a shader (`scenes/effects/blood_marks.gdshader`), under pickups and enemies.
  Longer behind a big enemy; past 80 bleeding at once all get shorter. They are narrow, end in
  a point and have a dark edge, so that they do not look like a red attack mark.
- A corpse keeps its blue and its flames while it tips over.

## Weapons

`output/weapons/parts.cjs` holds the shared shapes and says what a family's script writes.

- Every weapon looks like something that exists. No triggers, no white guns.
- Drawn at full size, even when a strong gun is too big for the robot.
- Nothing that would have to bend or turn to look right: no chains, no nets.
- After drawing: import, set `mipmaps/generate=true` in the new `.import`, run
  `tools/build_weapons.gd`, then the lineup.

## Floors, walls and mounds

Eight floors. Colours are in `PALETTES` in `output/floors/desert/draw.cjs`; walls and mounds
take theirs from there, so changing one means redrawing all three.

- A floor stays dark, L* 35 at most, so that white text and the pale robot read over it. A
  wall is at most 6 lighter on average.
- Nothing on a floor or wall may look like scrap, a shot, a bug or a red attack mark.

**A wall** is an atlas of pieces that `ArenaWallsData` lays round the arena. Units below are
world units; the atlas is drawn at 2 pixels each.

| piece | how many | size |
|---|---|---|
| band, per edge | 4 | strides of 256, 288, 320 and 352, drawn 48 longer at both ends, up to 96 outwards and 16 inwards |
| corner | 4, all different | 160 along both edges |
| prop, top and bottom | 4 and 5 | 60 to 200 wide, 40 to 80 into the arena |
| prop, side | 4 | 20 to 40 into the arena on Sandstone, 40 to 55 elsewhere |

- Keep those strides: the game adds them up to the exact length of an edge.
- Paint nothing under the rubble. The game carries the floor on beneath it.
- No holes in a band. What has gaps by nature, such as leaves or bones, sets `underlay`.
- Rocks, bones and leaves end in their own outline, never in a cut.
- The top edge is a wall seen from the front, not the bottom one upside down.
- Sides are drawn for the left edge; the game mirrors them.
- Bottom and side props cover the player, so at most one per floor may be massive.
- A new wall also needs `walls` in the floor's `.tres`, and `compress/mode=2`,
  `compress/high_quality=true` and `mipmaps/generate=true` in the atlas's `.import`.

## The robot

Bank Shot, Pinball, Skewer, Bullseye, Wrecker and Brawler have looks of their own. Every other character wears the same white
base: a body, two feet and a hand at each
weapon, drawn as separate floating parts (`AppearanceData`). It is a template. Characters
get looks of their own later, so nothing else may be drawn as white as it is.

The B1 body faces right at 45 degrees. The bare head (`head.png`) and torso
(`body.png`) in `art/robots/base/` use separate textures with the same transparent
frame. Keep the padding on both layers. `RobotFigure` draws them in one rectangle
so the gap survives movement and mirroring. The foot texture faces left.
`output/robot_base/empty_base.png` is the assembled preview for the lineup.
Keep facial features and other decorations out of the base layers.

Draw every robot part at 4 pixels a world unit with an outline of 1.55 units, and set
`mipmaps/generate=true` in its `.import`. The game shrinks the parts, so another size is
blurred and a thinner outline fades. Both numbers are in `output/robot_base/shell.cjs`.

### A character's look

A look is one file in `output/robot_looks/`: colours, what is painted on the planes of the
two boxes, and layers. The generator writes the pictures and the `.tres`, so change neither
by hand.

- **Painted on the box** is what never comes off: a coat, a moustache, a waistcoat.
- **A layer** (`AppearanceLayer`) is what could make room for an item: eyes, a hat, a bow tie.
  It names a slot of the map, one thing to a slot. Its picture is in
  `art/robots/cosmetics/<slot>/`.
- Draw in the plane of the front or the side (`onPlane`), never flat on top.
- The lid is seen almost from the side. What stands on it is narrow or covers all of it.
- Feet and hands are the shared ones, tinted.
- The health bar moves up by itself above whatever sticks out.
- A new picture needs `mipmaps/generate=true` in its `.import`.

### What an item looks like

A plain, recognisable object with its own colours that the robot wears, not a change to its
shell. It is one layer or more, like a character's, and the item names them in `worn`.

The items of a build are one file in `output/robot_items/`; `parts.cjs` holds what they share,
such as a tube standing out of a plane or a flat thing with a thickness.

- **One thing to a slot, the last bought.** It covers what the character came with, and that
  comes back when the item is sold. Two items on one slot both work; one shows.
- `from_copy` shows a layer from that many copies on.
- Keep it inside the area of its slot. The slots beside it may be taken too, and the face of
  the character stays free unless the slot is on it.
- `head_lift` raises the head for as long as the layer shows.
- Whatever joins two parts needs a seat on both: a spring ends in a socket, not in the air.

### A layer that moves

For a thing seen at an angle, such as a fan or wings: the generator draws every frame, because
turning a flat picture looks wrong in this perspective.

- In the build's file give the layer `frames` and `frames_per_second`; `paint(ctx, frame)` is called for
  each. They become one picture, a row of equal frames without repeating the first.
- `plays` says when it moves: `always` (the default), `walking`, or `attacking`, which goes on
  for half a second after every attack of any weapon (`Actor.ATTACK_SHOWN`). When it stops it
  stays on the frame it is on.
- The first frame has to look right by itself: the shop and the lobby show only that one.
- The clocks are in `Actor.layer_clocks`, never on the layer.

### A layer on a hand, a foot or a leg

The places `on_hand`, `on_foot` and `on_leg` draw one picture on both of the pair, moved and
mirrored with each. Draw round (0, 0), which is the middle of that part, in world units, facing
right.

- The robot has no drawn legs. `on_leg` is drawn at each foot but under it, so a thing that
  stands above the foot is seated in it.
- The hand is `hand_back.png` the right way up. The other two hands of a gun have another
  shape, so what is worn there has to suit all three.
- A fist weapon has a hand of its own in its picture and shows no hand layer, so an item for
  the hands needs a second layer elsewhere, as Hand Wraps have on the feet.

The [V4 slot map](../output/robot_base/slot_map_v4.png) is a drawing reference.
It groups paired parts such as feet under one number. The shoulder guard (13) is
retired, leaving 25 slots. Mirror the layout with the body. Hands and feet follow
their own moving parts. The guide does not equip anything in the game.
