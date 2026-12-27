# Melee motions

The four motions below use the existing `SwingPattern` resource; which family
uses which is in `tools/weapon_families.gd`. In a family definition, each entry in
`swing` is one activation. Both cuts of a cross cut belong to one entry. Use the default
`target: "near"` selector to reacquire the nearest living opponent from the
weapon mount every physics step. There is no crowd scoring or target lock.
When the target changes mid-attack the blow slides to the new distance at
900 units a second rather than jumping there.

| Motion key (`m`) | Windup, strike, return in seconds | Contact during the strike |
|---|---|---|
| `overhead` | [0.43, 0.35, 0.30] | One heavy blow at 62%. It hangs at the top for the first 29% and rests on the floor after landing. |
| `uppercut` | [0.20, 0.46, 0.34] | One rising arc through the aim at 50%. |
| `cross_cut` | [0.25, 0.85, 0.40] | Cut down from overhead and rebound upward through the target. Both arcs cross the aim at 20% and 80%. The wrist turn from 40% to 60% deals no damage. |
| `grind` | [0.14, 0.86, 0.20] | Repeated area hits during extension. |

The times are `MOTION_TIMES` in `tools/weapon_families.gd`, one set per motion
and shared by every weapon that uses it. The family builder reads `m`, `reach`
and `size` (hit radius) from a blow. What makes a weapon quick or slow is its
`delay`, the pause after each blow: attack speed takes its whole bonus off the
pause and half of it off the motion. Range scales the reach.
Cross cut reserves 20% of reach for the far ends of the diagonals.

Grind accepts `pulses` (default 10, effective range 1 to 60) and
`turn_limit` (default 155 degrees per second). The turn limit applies during
the strike only. The pulse count stays fixed as attack speed changes. Each pulse
lands halfway through its time slot. With the example timing the slots
are 0.09 seconds apart at normal speed. Pulling out deals no damage.

One activation shares one critical roll. The weapon's damage and knockback are
those of ONE pass, dealt in full by each: a cross cut written with 3 deals 3 and
3. Damage lands in whole points, so splitting it made a saw of 3 and a saw of 19
the same weapon. Every flat bonus counts once per pass, so a grind weapon takes a
small `share` of its holder's, and an on-hit effect gets one chance per pass.
Each pass hits every overlapping enemy once by default, with a fresh target cap
and cleave count. A separate `strike` blast still fires once per activation, on
the first contact.
