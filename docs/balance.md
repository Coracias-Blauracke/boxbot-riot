# Campaign balance playtest

Status: human review required. Use the same character, loadout, shop access
and seeds in paired tests. Compare normal shopping against the controls.
A strong build clearing early is allowed. Check how often typical runs go sparse.

## Play first

PowerShell from the project root. For ordinary play select Standard Unit in the lobby.

```powershell
$godot = 'C:\Godot\Godot_v4.7.1-stable_win64_console.exe'
& $godot --path . -- --balance-trace
# Quick human test. Use --balance-standard because main.tscn by itself uses test_character.
& $godot --path . res://scenes/main.tscn -- --balance-standard --capture-wave=5 --balance-rack=bolt_driver_1 --balance-trace
```

Try waves 1, 3 and 5 with the starter alone. Repeat 5 with a normal mixed
rack, then try 8, 9, 15 and 19 with a saved loadout. Supply a comma-separated
list of up to six resource basenames to `--balance-rack`. Repeat
`--capture-item=res://content/items/barbed_edge.tres` for each desired copy.
Rate density, weapon feel, danger, readability and satisfaction from 1 to 5.
Record whether you could run laps without buying anything and whether the
first shop let you equip a useful second weapon. Reject a routinely empty
screen, unavoidable hits or a trivial starter-only wave 8. Review co-op with
players together and apart before shipping. Keep human notes with the traces.

The opt-in trace writes 10 Hz JSONL in Godot user data and prints the path.
It follows player one and the shared camera. Input replay repeats sampled
directions for one wave. Match the seed, character, wave, items and rack
manually. Position and RNG can diverge. Replay stops at the end of the trace.

## Automated checks

```powershell
$sim = @('--headless','--path','.','--fixed-fps','30','--script','res://tools/simulated_run.gd','--')
& $godot @sim --style=no_shop --seed=1 --result=.godot/starter.json
& $godot @sim --style=play --stop-after=6 --seed=1 --result=.godot/shop.json
& $godot @sim --bench=flow --rate=4 --rack=bolt_driver_1,combat_shotgun_1 --style=orbit --result=.godot/flow.json
& $godot @sim --capture-wave=5 --seed=1 --replay=user://your_trace.jsonl --rack=bolt_driver_1
& $godot --headless --path . --script res://tools/simulate.gd -- --group=idle --seeds=10
& $godot --headless --path . --script res://tools/simulate.gd -- --group=weapons --only=bolt_driver,bayonet --style=orbit --bench=mixed --seeds=10
node tools/balance_report.cjs .godot/starter.json .godot/shop.json .godot/flow.json
```

The report accepts simulation folders and human JSONL. Keep different test
conditions in separate folders. Medians use runs reaching each wave, including
partial last waves. Check sample counts and time survived before interpreting them.
Use 10 seeds for screening, 30 for a first comparison, 50-100 for outliers and
400+ for a win-rate estimate. Only full mortal runs count toward win rate.
The idle guard uses mean *completed* waves. Still, no weapon and no shop receive
no gifts. Only three_weapons receives two more weapons after wave one.

Try play, hunt, orbit and collector. Fixed 30 s benchmarks disable stamping,
restore HP and skip shopping. Swarm, mixed, armor, boss and surround start
together. Flow delivers a requested rate for 25 s. Sweep 2, 4, 6, 8 and 10
bodies/s. Below 95% killed by the end signals backlog. Check damage alongside
this metric. T80 measures first hit to 80% killed and stays absent if unreached.
Overkill uses damage after mitigation. Targets per connecting shot deduplicates
enemies per shot snapshot and excludes misses and damage without a snapshot.
For item interactions compare base, A, B and both on matched seeds and racks.
For a positive throughput metric X, inspect X(AB)*X(base)/(X(A)*X(B)) above
1.35. Check whether a strong result requires deliberate investment.

## Scheduling

Solo planned counts before caps, boss groups, cancelled burrows and offspring,
in wave order: 68, 146, 239, 391, 502, 568, 638, 711, 960, 765, 796, 896, 954, 1464, 1162, 1290, 1411, 1542, 2745, 1924.
Each entry in default_waves.tres has one count per wave. Chapter caps cover
five waves each. The shared major limit is three per player through wave 10,
then six. Skip capped arrivals with no catch-up. Bosses and hatchlings bypass
the admission check but count toward later limits. Grub digs stop at least
18 s before the end. Hordes exclude Burstbacks. Scrap chances affect enemy
pickup drops independently of player effects. Keep this table and the counts
in sync when tuning. The legacy budget curve is for unscheduled tables.

## First pass observations

On seed 1 the old opening had 36 planned bodies, visible median 1 and
96.8% of active time below four. The new one had 68, median 6 and 10.8%.
The ten-seed Standard Unit screen reached wave 5 on all ten runs. Visible
median on wave 1 ranged from 6 to 7. On seed 1 the starter-only control
died on wave 2, the three-weapon control on wave 4. These are bot controls,
not human difficulty estimates. Full play seeds 1, 2 and 3 won, 7 died on
wave 7. Winning builds entered wave 20 with 81, 64 and 51 items respectively.
Seed 1 still cleared too quickly across many middle waves. Investigate
summons and item stacking before increasing all spawn counts again.

Sparse time excludes the first 2 s and last 3 s. Visible floors are 4, 7,
12, 18, 22 and 30 starting on waves 1, 2, 4, 7, 11 and 16. Flag median time
below them over 25%, 20%, 15%, 15%, 12% and 10% respectively. These are
initial tuning targets. A passing automated run still needs human review.
