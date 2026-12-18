# Spawn mounds

Use the Scuttleback toolchain in the [enemy art guide](../../../docs/ENEMY_ART_GUIDE.md).
Every arena floor has its own five mounds, drawn in its colours with stone
fragments of its own kind. From the project root, the first command redraws
them for every floor, the second for oasis and ash only:

```sh
node output/enemies/spawn_mounds/draw.cjs
node output/enemies/spawn_mounds/draw.cjs oasis ash
```

C has loose fragments, D has stacked slabs, F is low and broad, H has a split
ridge and I has a tilted slab. For each floor it writes one sheet per mound
beside the floor image, for example `art/floors/ash/spawn_mound_c.png`, the
floor's `content/floors/ash.tres` (its texture and the five clips), and a
comparison GIF here, `ash.gif`. Run it again after changing a floor palette in
`output/floors/desert/draw.cjs` or the animation in `mound.cjs`, then
`--import`.

## Playback

Draw the effect in front of the emerging actor. Use the floor point as the
origin and apply the appearance offset (0, -20) once. A 320 x 160 pixel cell
draws at 160 x 80 world units. The floor is at (160, 120) pixels in each cell.
Only the preview GIFs include shadows and a simulated Scuttleback emergence.

Play once at 20 fps using elapsed seconds and `FlipbookData.clip_frame`.
Frame numbers start at zero.

- Frames 0-19 show the warning. Red flashes occupy frames 0-2, 8-10, 14-15 and 18-19.
- Frame 20 (1.00 s) releases the enemy. Trigger this once when elapsed time
  crosses 1.00 s, even if a rendered frame is skipped.
- Frames 20-29 show the mound collapsing and debris dispersing.
- Remove the effect at 1.50 s. The GIF continues for half a second to show
  the actor walking away.
