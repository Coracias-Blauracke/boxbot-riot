# Reaperclaw attack marks

Implement the selected red, flat treatment (B) for both CROSS and WAVE.
The [motion reference](../output/enemies/reaperclaw/marks_flat_red.gif) shows
the two attacks side by side for comparison. Keep the existing attack sequence.
The optional [prototype](../output/enemies/reaperclaw/marks_preview.gd) renders
this version with `-- --red`. Use `Board.flat_mark()` and `Board.ribbon()`.
Keep runtime code independent of `output/`, which Godot skips.

## Runtime changes

- In `content/weapons/scythe_marks.tres`, set both strikes' `flash_color` to
  `#ef3136`. Read that property per strike so each colour stays editable.
- In `scenes/effects/fuse_warning.gd`, use the existing fuse progress in
  `_draw_mark(p)`. The entire boundary is visible immediately. Grow the fill
  from the centreline out to the boundary over each strike's `fuse_time`.
- In `scenes/effects/blast_flash.gd`, use the existing `_draw_cut(t)` with
  normalized flash time. At impact, add a bone-coloured core and fade the
  whole mark. Keep the flash duration independent of the fuse.
- Preserve hit testing, aim, scale, damage, cooldown, scatter, other effects
  and enemy art. No glow, moving glints, stars, sparks or particles.

## Drawing recipe

Use the existing placed strokes and tapered widths. Set
`pigment = flash_color.lerp(Color("85827a"), 0.26)`. During charging use
`fade = 1`. During the cut use `p = 1` and `fade = (1 - t) ** 3`.
Draw these layers in order for each stroke, multiplying every alpha by fade.

| Layer | Colour | Alpha | Width |
|---|---|---|---|
| Closed outline | #181614 | 1 | 6.5 units |
| Background | pigment.darkened(0.52) | 0.72 | Full |
| Charge | pigment | 0.94 | Full times p |
| Closed rim | pigment.lightened(0.32) | 1 | 2.4 units |
| Impact only | #d8cbae | 1 | Full times 0.65 times fade |

Use antialiased outlines. For fills, build a triangle strip from paired
points offset along the local normal by half the current width on each side.
Round the heel and retain both vertices through the tapered tip. Dropping
subpixel vertices caused a stray triangle across WAVE during charging.
Reuse geometry where practical when many marks overlap.

Verify both attacks in motion at 0.7 s and temporarily at 0.2 s. Check that
the flash starts on damage, the WAVE tip stays intact, and changing one
strike's colour leaves the other untouched. Restore the authored timing.
