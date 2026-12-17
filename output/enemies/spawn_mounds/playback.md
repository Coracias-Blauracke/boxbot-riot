# Spawn mounds

Use the Scuttleback toolchain in the [enemy art guide](../../../docs/ENEMY_ART_GUIDE.md).
From the project root, rebuild all five variants and the [comparison GIF](spawn_mounds.gif)
with the first command. The second rebuilds just C and H, leaving the comparison untouched.

```sh
node output/enemies/spawn_mounds/draw.cjs
node output/enemies/spawn_mounds/draw.cjs C H
```

C has loose fragments, D has stacked slabs, F is low and broad, H has a split
ridge and I has a tilted slab. Each ID selects a matching sheet and appearance,
for example `art/enemies/spawn_mounds/spawn_mound_c.png` and
`content/appearances/spawn_mound_c.tres`.

## Playback

Draw the effect in front of the emerging actor. Use the floor point as the
origin and apply the appearance offset (0, -20) once. A 480 x 240 pixel cell
draws at 160 x 80 world units. The floor is at (240, 180) pixels in each cell.
Only the preview GIFs include shadows and a simulated Scuttleback emergence.

Play once at 20 fps using elapsed seconds and `FlipbookData.clip_frame`.
Frame numbers start at zero.

- Frames 0-19 show the warning. Red flashes occupy frames 0-2, 8-10, 14-15 and 18-19.
- Frame 20 (1.00 s) releases the enemy. Trigger this once when elapsed time
  crosses 1.00 s, even if a rendered frame is skipped.
- Frames 20-29 show the mound collapsing and debris dispersing.
- Remove the effect at 1.50 s. The GIF continues for half a second to show
  the actor walking away.
