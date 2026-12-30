# Build proposals

Proposals for every build after bouncing. **What is described here is not in the game yet.** A
build that goes into the game moves to [builds.md](builds.md) and is deleted from here. Rapid
fire is skipped for now. Every number is a starting value.

## How to read it

- **every** is the whole time between attacks. For melee, `delay` for the table is given too; the motion takes the rest.
- **grows with** is `share` (or `also`) in tools/weapon_families.gd. 50% = 0.5.
- **Melee damage** follows one scale: a whole attack deals 8.5 for every second between attacks, 6 to 7.5 with a status or another extra, split over its blows. A gun that hits two or more has 7 to 8, one that hits a single enemy and nothing else up to 10. So a slow weapon only looks big.
- **bench** is `mixed / boss` in seconds: time from the first hit to 80% of 45 bugs dead, and to 900 HP dead, six tier I weapons, no stats, class bonuses off, seed 1. Guns by the `play` bot, melee by `hunt`. One seed, so only for comparing. `-` = not dead in 30 s. These were run with the NEW numbers in a throwaway copy of the project. "est." = not run in this form.
- **Yardstick**, finished build: Carom Pistol 16.5 / - (785 of 900), Lucky Break 11.4 / -, Tri Core 10.5 / 22.7, Spike Knuckles 2.5 / 17.0.
- A weapon carries ONLY its build's class, plus `elemental` when its damage is elemental. Drop `gun`, `blade` and `rapid` from what is taken over, as bouncing did.
- "Hits deal N% less" = `EffectConditionalDamage`, ALWAYS, negative bonus. It does not touch status ticks.
- Characters are 20 Max HP and 440 Movement Speed unless it says otherwise.
- **(code)** = the game cannot do it yet. No mark = data only.
- `copies` empty = any number.

## Facts the numbers rest on

1. **Whole points swallow small percentages.** Damage is floored once, at the end. A 5-damage pistol with +10% is 5.5, so 5: nothing. A cut costs a whole point at once: 5 x 0.95 = 4. So small class steps here are flat (+1), and percentages below about 15% are used only where hits are big or the reward is not damage. An ordinary melee blow is 8 to 11 too: +10% of an 8 is nothing.
2. **`share` does not reach explosions.** A weapon's blast reads `combined_stat`, which takes 100% of the holder's stat times the blast's own share. Every launcher, Molotov, cloud and strike breaks the "not 100%" rule today, whatever its row says. Fix once, in tools/build_weapons.gd: a row with a `share` and a blast or a strike also writes `stat_inheritance` for its own damage stat with that share. Tested in the copy; it is two lines.
3. **`also` does not reach explosions either.** `_blast()` writes only the weapon's own stat. Needed by Mortar Nest and Pulse Emitter.
4. **`cleave` above 1 is exponential.** Scythe Arm: 1.2^10 = 6 times. It gets a ceiling or loses it. `keep_pierce` and `keep_bounce` have one: a shot never grows past double (`ProjectileData.MOST_RETAINED`).
5. **`EffectBlast` on a kill has no guard against its own kills**, so Chain Detonator runs through a pack without end. `EffectBlastOnEvent` has one (`busy`).
6. **`EffectApplyStatusOnHit` on an item grows with the square of the copies** when the item also gives chance: 3 copies are 3 stacks at a higher chance. Items here give a base chance and no chance stat.
7. **`EffectDamageVersusStatus` does not ask `is_hit()`**, so on an item or a character it also multiplies burn, bleed and poison ticks. Add the check before Cold ships.
8. **`STATUS_CHANCE` is read by bleed, shock and corrode only.** The `elemental` class steps at 3 and 5 do nothing for fire and cold.
9. **Bleed and poison ticks are counted twice in DAMAGE_DEALT** (`damage_counter` is DAMAGE_DEALT and `apply_damage` adds it too). Harmless in play; bench "dealt" is too high for them.
10. The Siege Gun in the game takes 66% of max health, 19 damage at 20 HP. The proposal below is 40%.
11. **A player has 20 HP** and is hit for 1, 2 or 3. +1 Max HP is 5% of a bar, no item gives more than +9. One point of HP Regen is 1 HP every 20 s. A rack of six lands about 10 hits a second, so 1% Lifesteal is about 6 HP a wave: no single source above 1%, and 1.5% for a character who lives on it.
12. **"Deals 1 less" does nothing to a hit for 1 and halves a hit for 2.** Protection is Armor: what it leaves over a whole point is a chance, so every point counts. An effect may add Armor against some attackers only, through `DamageEvent.armor` in TAKE_DAMAGE.

## Shared code, and which build brings it

| piece | first needed by | used again by |
|---|---|---|
| `DamageEvent.pierced` (enemies passed before this one) and `pierces_left` (-1 for what is no shot); conditions PIERCED, FIRST_HIT and NOT_CRITICAL in `EffectConditionalDamage`; a blow's shot straight ahead (`throw_ahead`) | in the game | bridges |
| Conditions MELEE_BLOW, NOT_BLAST (needs `DamageEvent.from_blast`) | Heavy, Explosions | |
| `share` and `also` reach blasts (builder) | Fire | Poison, Cold, Explosions, Lightning, Runner, Machines, Regeneration |
| `TargetWithoutStatus` selector | Fire | bridges |
| `EffectPassStatusOnKill` {status, share, most, radius} | Poison | Bleed |
| `is_hit()` check in `EffectDamageVersusStatus` | Cold | |
| Shock cannot land again on the same enemy for 2 s after it ends | Lightning | Cold (Black Ice), Regeneration |
| ON_DAMAGE_TAKEN and ON_HEAL reach the effects of weapons held; flat `buff` in the builder | Tank | Regeneration |
| `EffectDampenStats` may also amplify (own field `share_gained`, own wording) | Heavy | Regeneration |

---

## 10. Heavy blows

**How it plays.** One slow blow, then a pause to survive.

**Class `heavy`** (new): 2: +1 Melee Damage; 3: hits ignore 5% of armor; 4: +1 Melee Damage; 5: ignore 5% more; 6: +1 Melee Damage.

| weapon | from | dmg I | every | reach, size | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Fire Axe | changed | 18 | 2.1 s (delay 1.1) | sweep 210, 60 | Melee 80% | none, the biggest plain blow | 2.3 / 14.8 |
| Pickaxe | changed | 15 | 2.0 s (delay 0.9) | overhead 205, 60 | Melee 80% | ignores 60% of armor | 2.2 / 18.1 |
| Baseball Bat | changed | 12 | 1.6 s (delay 0.6) | sweep 210, 60 | Melee 60% | knocks far away (knock 1200) | 3.2 / 25.9 |
| Steel Pipe | changed | 8 | 2.1 s (delay 0.6) | cross cut 190, 44 | Melee 50% | two blows, down and back up | 2.3 / 19.1 |
| Slug Gun | changed | 14 | 1.5 s | range 480 | Melee 60% (`share` 0, `also` MELEE_DAMAGE 0.6) | knocks back (700); no piercing | 16.7 / 15.1 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Whetstone | 1 | | +1 Melee Damage | side_panel_torso | a small round grindstone with a crank |
| Hydraulic Arm | 2 | | +2 Melee Damage; -4% Attack Speed | shoulder_top | an excavator piston, pumps on a blow (animated) |
| Domino | 3 | 1 | An enemy knocked back by a blow hurts the first 2 enemies it runs into for 20% of the blow **(code)** | temple | a big domino tile hung as an ear |
| Follow-Through | 4 | 1 | A melee blow that kills takes a third off the pause before the next one **(code)** | leg_links | a bicycle crank and chainring, turns when walking (animated) |
| Dead Weight | 5 | 1 | Melee blows deal 50% more; -25% Attack Speed **(code**: MELEE_BLOW**)** | back | an anvil in a harness |

**Wrecker**: Melee Damage you collect counts 30% more; -50% Ranged and Elemental Damage; -10% Attack Speed **(code)**. Starts with Baseball Bat I.

**Combination**: Baseball Bat and Domino. **Weak side**: surrounded during the pause. **Repaired by**: Follow-Through and Domino.

**Needs code**: Domino needs the view: a shoved enemy remembers who shoved it for 0.4 s and reports whom it meets; its damage is an `echoed` hit and starts no second Domino. If it takes more than an afternoon, leave Domino for the end. A `share` on `EffectReloadOnEvent`. Amplifying in `EffectDampenStats`.

## 11. Fists

**How it plays.** Stands in the crowd and does not stop hitting.

**Class `fist`**: in game, unchanged. Four weapons, the Spike Knuckles among them.

| weapon | from | dmg I | every | reach, size | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Servo Fists | changed | 9 | 1.1 s (delay 0.2) | thrust 120, 36 | Melee 70% | none, the plain one | 3.4 / 16.5 |
| Brass Knuckles | changed | 8 | 1.2 s (delay 0.2) | uppercut 130, 43 | Melee 70% | crit 20% | 2.5 / 16.8 |
| Combo Gloves | changed | 7 | 1.1 s (delay 0.2) | 125, 125, 160 | Melee 50% | every third blow deals double and shoves | 2.5 / 18.2 |
| Spike Knuckles | in game | 9 | 1.15 s | thrust 125, 38 | Melee 70% | throws a spike | 2.5 / 17.0 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Hand Wraps | 1 | 3 | Each hit: +1% Melee Damage for 2 s, up to 10 times | hands | white bandages round both hands |
| Close Quarters | 2 | 2 | +10% damage to enemies within 200 | near_eye | a magnifying glass |
| Second Skin | 3 | 1 | +1 Armor for every 2 enemies within 200, up to +4 | visor | a hockey mask |
| One-Two | 4 | 1 | One attack in 4 deals x2 damage | neck | a pair of red boxing gloves hung by the laces |
| Title Belt | 5 | 1 | Each hit: +1% Melee Damage, up to +40%, until you are hurt **(code)** | waist | a champion's belt with a gold plate |

**Brawler**: Each hit: +1% Melee Damage for 2 s, up to 20 times; -50% Ranged and Elemental Damage. Starts with Brass Knuckles I.

**Combination**: Title Belt with dodge and Second Skin. **Weak side**: must stand in the crowd. **Repaired by**: Second Skin and the class.

**To settle when it is built**: Hand Wraps give an 8-damage fist nothing, 8 x 1.1 is still 8, and the +20% of the Brawler is one point at most.

**Needs code**: `Lasts.UNTIL_HURT` appended in `EffectBuffOnEvent`. The rest is data.

## 2. Fire

**How it plays.** Every fire weapon always lights. One fire an enemy, so sweep over the crowd and let the dead pass it on.

**Class `fire`** (new, beside `elemental`): +10% Burn Spread Radius at 2, 3, 5 and 6; +1 Burn Damage at 4.

| weapon | from | dmg I | every | range | grows with | piercing, blast | its one effect (always lights) | bench |
|---|---|---|---|---|---|---|---|---|
| Flare Gun | changed | 8 | 1.3 s | 600 | Elemental 30% | 0, no blast | aims at the nearest enemy that is not burning **(code)** | 11.4 / 18.2 (nearest target) |
| Dragon Breath | changed | 3 x 6 | 1.4 s | 360 | Elemental 20% | 0 | a wide shotgun | 9.4 / 9.8 |
| Molotov | changed | 5 | 2.4 s | 440 | Elemental 20% | puddle 120, 60% every 0.5 s for 3 s | a burning puddle | 5.1 / 17.4 |
| Nest Torch | changed | 4 x 3 | **1.0 s** | 260 | Elemental 25% | 3 | one breath a second, spread 12, no longer a stream | 6.4 / 10.8 |
| Thermal Lance | changed | 9 | 1.5 s (delay 0.6) | thrust 240, 34 | Elemental 50% | - | a long thrust through a line; no armor effect | 3.1 / 19.5 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Hot Coil | 1 | 3 | +1 Burn Damage; -1 Max HP | top_cover | a red-hot stove ring over the whole lid |
| Dry Grass | 2 | 2 | +1 Burn Spread Targets | crown | a straw hat |
| Flash Point | 3 | 2 | +1 Burn Max Stacks: one enemy can carry one fire more | lower_face | a gas burner with a blue flame (animated) |
| Pyrojoy | 3 | 1 | +1% Attack Speed for every burning enemy, up to +15% **(code**: a ceiling**)** | core | a stove door, fire flickers behind the glass (animated) |
| Firestorm | 5 | 1 | +4 Burn Spread Targets; +30% Burn Spread Radius; hits deal 25% less | back | two red propane bottles with a burner |

**Pyromaniac**: every hit lights, whatever the weapon; hits deal 40% less. Starts with Flare Gun I.

**Combination**: Firestorm, two Dry Grass and Hot Coils: measured with Flare Guns, mixed 11.4 to 6.9 s; the boss gets slower, 18 to 21. **Weak side**: a lone boss. **Repaired by**: Flash Point; two of them 18.2 to 15.1.

**Needs code**: the selector, the ceiling, `share` in blasts.

## 5. Cold

**How it plays.** Two weapons slow, two hit the slowed harder. Best partner in co-op.

**Class `cold`** (new, beside `elemental`): 2: +5% Slow Chance; 3: +5% Slow Power; 4: +5% Slow Chance; 5: +5% Slow Power; 6: +5% of both.

| weapon | from | dmg I | every | range | grows with | piercing, blast | its one effect | bench |
|---|---|---|---|---|---|---|---|---|
| Frost Sprayer | changed | 2 x 3 | **1.0 s** | 280 | Elemental 20% | 3 | one cold breath a second, 60% to slow | 7.3 / 27.8 |
| Cryo Grenade | changed | 3 | 2.8 s | 440 | Elemental 20% | patch 150, 70% every 0.5 s for 3 s | always slows whoever stands in it | 12.4 / - |
| Icicle Rifle | changed | 9 | 1.15 s | 620 | Elemental 50% | 0 | +50% to slowed enemies; does not slow | 15.3 / 16.3 (nobody slowed) |
| Ice Pick | changed | 9 | 1.2 s (delay 0.3) | thrust 140, 33 | Elemental 50% | - | +50% to slowed enemies; does not slow | 2.6 / 15.6 (nobody slowed) |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Damp Rag | 1 | 3 | Hits have a 10% base chance to cause 1 slow | neck | a wet towel round the neck, drips |
| Frost Vent | 2 | 1 | Every 4 s: put 1 slow on enemies within 220 | side_panel_head | a car's air vent with moving slats |
| Black Ice | 3 | 1 | Hits on slowed enemies have a 5% base chance to shock **(code)** | visor | mirrored ski goggles |
| Frost Core | 4 | 2 | +15% damage to slowed enemies | top_cover | a block of ice over the whole lid |
| Absolute Zero | 5 | 1 | Every 0.5 s: put 1 slow on enemies within 250; +50% Slow Power; -10% Movement Speed | back | **a fan with three turning blades** and frost on its cage (animated) |

**Frostbite**: hits have a 40% base chance to slow; hits deal 25% less, and 60% more to slowed enemies (1.2 times together). Starts with Frost Sprayer I.

**Combination**: Absolute Zero and Ice Pick, a cold build that fights with a blade. **Weak side**: whatever is not slowed yet. **Repaired by**: Frost Vent.

**Needs code**: Black Ice (a required status on `EffectApplyStatusOnHit`), the `is_hit()` fix, `share` in blasts.

## 3. Poison

**How it plays.** A dose is 1 damage a second for ever. Looks for many hits, then stays alive while the debt is paid.

**Class `chemical`** (new): 2: +1% Poison Chance; 3: +5% Poison Rate; 4: +1% Poison Chance; 5: +5% Poison Rate; 6: +1% and +5%.

| weapon | from | dmg I | every | range | grows with | piercing, blast | its one effect | bench |
|---|---|---|---|---|---|---|---|---|
| Toxic Dart | changed | 6 | 1.1 s | 600 | Ranged 30% | 0 | 50% to leave one dose | 23.9 / 15.9 with 5 damage |
| Pest Sprayer | changed | 2 x 3 | **1.0 s** | 280 | Ranged 10% | 3 | one puff a second, 15% for a dose | 7.3 / 14.5 |
| Gas Grenade | changed | 3 | 2.6 s | 480 | Ranged 20% | cloud 150, 100% every 0.75 s for 3 s | 25% for a dose, each time it bites | 5.3 / 16.1 |
| Poison Dagger | changed | 8 | 1.15 s (delay 0.25) | thrust 150, 34 | Melee 40% | - | 40% to leave two doses | 3.4 / 12.0 |
| Catalyst Rifle | new | 8 | 1.5 s | 640 | Ranged 50% | 0 | no poison; +1 damage for every dose on the target, up to +10 **(code)** | est. |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Leaky Canister | 1 | | Hits have a 3% base chance to cause 1 poison | side_panel_torso | a green jerrycan that drips |
| Weak Knees | 2 | 1 | You have +5 Armor against enemies with 3 or more doses **(code)** | leg_links | a pair of knee braces |
| Plague Vector | 3 | 1 | A poisoned enemy that dies hands half its doses, at most 5, to the nearest within 200 **(code)** | lower_face | a gas mask with a big round filter |
| Terminal Dose | 4 | 1 | +30% Poison Rate | visor | large chemist's goggles |
| Concentrate | 5 | 1 | +1 Poison Damage, so a dose is worth two; hits deal 40% less | back | a dented chemical drum with a tap |

**Toxicologist**: hits have a 20% base chance to leave a dose; hits deal 30% less. Starts with Toxic Dart I.

**Combination**: Plague Vector beside a boss. **Weak side**: a crowd dies before poison matters. **Repaired by**: Plague Vector, which keeps those doses.

**Needs code**: `EffectPassStatusOnKill` (it must also answer kills made by the poison itself); a per-stack `flat` and a ceiling on `EffectDamageVersusStatus`; Weak Knees, a TAKE_DAMAGE effect that looks at the attacker's status and raises `DamageEvent.armor`.

## 4. Bleed

**How it plays.** Up to ten stacks, gone 2.5 s after the last. Ten are 20 damage a second, so stay on one strong enemy.

**Class `bloody`** (exists, new steps): 2: +3% Bleed Chance; 3: +3%; 4: +10% Bleed Rate; 5: +3%; 6: +10% Bleed Rate.

| weapon | from | dmg I | every | reach, size | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Serrated Drill | changed | 3 x 4 bites | 1.5 s (delay 0.3) | grind 165, 38 | Melee 25% | each bite 25% to wound | 3.2 / 12.2 |
| Kukri | changed | 6 x 2 | 1.8 s (delay 0.3) | cross cut 200, 38 | Melee 50% | each cut 35% to wound | 2.3 / 12.8 |
| Glaive | changed | 11 | 1.6 s (delay 0.6) | sweep 235, 62 | Melee 50% | 50% to wound everyone it catches | 1.9 / 14.4 |
| Bone Saw | changed | 10 | 1.4 s (delay 0.4) | sweep 195, 70 | Melee 50% | +40% to bleeding enemies; does not wound | 1.8 / 15.5 |
| Throwing Knives | changed | 6 | 1.0 s | range 460 | Ranged 40% | 30% to wound; piercing 1 | 12.4 / 15.6 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Sharp Blade | 1 | 3 | Hits have a 10% base chance to cause 1 bleed | temple | a circular saw blade on a hub |
| Pacemaker | 2 | 3 | +15% Bleed Rate | chest_plate | a heart monitor with a running line (animated) |
| Arterial Spray | 3 | 1 | A bleeding enemy that dies hands half its stacks, at most 5, to the nearest within 200 **(code, from Poison)** | behind_head | a red shower head on a bent pipe |
| Feeding Frenzy | 4 | 1 | 2% chance to heal 1 when hitting an enemy with bleed | lower_face | a steel trap for a jaw, snaps (animated) |
| Open Veins | 5 | 1 | +10 Bleed Max Stacks, so up to 20; hits deal 25% less | back | two blood bags on a frame |

**Bloodletter**: hits have a 30% base chance to cause 1 bleed; 1% chance to heal 1 when hitting an enemy with bleed; 15 Max HP. Starts with Serrated Drill I.

**Combination**: Serrated Drill and Open Veins on a boss, sustained by Feeding Frenzy. **Weak side**: changing the target loses everything. **Repaired by**: Arterial Spray.

**Needs code**: only what Poison already brought.

## 9. Explosions

**How it plays.** Gather a crowd by walking round it, then one shot.

**Class `explosive`** (new): +3% Area Size at 2, 3, 4, 5 and 6.

| weapon | from | dmg I | every | range | grows with | blast | its one effect | bench |
|---|---|---|---|---|---|---|---|---|
| Slag Mortar | changed | 12 | 1.8 s | 500 | Ranged 50% | 130, 60% (edge 40%) | bursts on the first thing it meets | 11.0 / 14.4 |
| Sticky Charge | changed | 8 | 2.0 s | 520 | Ranged 50% | 150, 150% (edge 60%), fuse 0.8 s | sticks, blinks, goes off | 10.2 / 16.8 |
| Cluster Bomb | changed | 9 | 3.0 s | 480 | Ranged 40% | 110, 80%, then 5 of 70 at half | one bomb, then five small ones | 6.2 / - |
| Rocket Pod | changed | 4 x 4 | 2.6 s | 680 | Ranged 40% | 80, 80% | four rockets that steer | 12.4 / 18.1 |
| Sledgehammer | changed | 14 | 2.2 s (delay 1.1) | overhead 190, 56 | Melee 60% | ring 180, 50% | the floor comes up round the blow | 4.4 / 13.3 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Short Fuse | 1 | | +5% Area Size | front_corner | a lit fuse, sparks (animated) |
| Direct Hit | 2 | 1 | An explosion deals 25% more to the enemy nearest its centre **(code)** | forehead | an archery target |
| Chain Detonator | 3 | 1 | Each kill, 25% chance: explode on the target for 3 damage in a 110 radius, no stat added | side_panel_head | a plunger box, the handle goes down on a kill (animated) |
| Aftershock | 4 | 1 | A weapon's explosion repeats after 0.5 s in the same place at 30% **(code)** | above_head | a siren lamp on a mast, turns (animated) |
| Singularity Core | 5 | 1 | +15% Area Size; Every 15 kills: explode on the target for 20 damage in a 220 radius, no stat added | behind_head | a black steel ball in turning gyroscope rings (animated) |

**Demolitionist**: +20% Area Size; hits that are not explosions deal 30% less **(code**: NOT_BLAST**)**. Starts with Slag Mortar I.

**Combination**: Sticky Charge and Aftershock on a gathered crowd. **Weak side**: one fast target. **Repaired by**: Rocket Pod, Direct Hit.

**Needs code**: `from_blast`; a multiplier for the nearest victim in `BlastData.resolve`; Aftershock through the existing `BlastFuse`, leaving alone puddles and its own echoes.

## 6. Lightning

**How it plays.** Arcs find the nearest enemies by themselves. Collect Elemental Damage, stand where it is thick.

**Class `elemental`**: in game, unchanged.

| weapon | from | dmg I | every | range | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Tesla Rifle | changed | 4 | 1.1 s | 420 | Elemental 40% | jumps to three more within 190 at 70% | 13.1 / - (668) |
| Capacitor Pistol | changed | 7 | 1.1 s | 520 | Elemental 50% | every fifth shot x3; no chain | 20.4 / 19.3 with 6 damage |
| Stun Grenade | changed | 7 | 2.0 s | 440 | Elemental 30% | blast 140, 40% to shock | 8.1 / 20.1 |
| Cattle Prod | changed | 10 | 1.5 s (delay 0.6) | thrust 190, 28 | Elemental 60% | 40% to shock | 3.1 / 19.5 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Soldering Iron | 1 | | +1 Elemental Damage | front_corner | a soldering iron in its stand |
| Static Soles | 2 | 2 | Every 20 steps: deal 3 damage + 50% Elemental Damage to the 2 nearest enemies | feet | rubber boots with a spark |
| Grounding Rod | 3 | 1 | Arcs ignore armor **(code)** | rear_corner | a lightning rod with a copper ball |
| Conductor | 4 | 1 | Every arc, from weapons and items, hits one more enemy **(code)** | side_panel_head | a fuse box with a knife switch |
| Storm Crown | 5 | 1 | +2 Elemental Damage; Every 1.5 s: deal 8 damage + 60% Elemental Damage to the 4 nearest enemies | crown | a Tesla coil, sparks jump on it (animated) |

**Tesla**: +1 Elemental Damage; Every 1 s: deal 4 damage + 60% Elemental Damage to the 3 nearest enemies; -25% Melee and Ranged Damage. Starts with Tesla Rifle I.

**Combination**: Conductor with Static Soles, Storm Crown and the character. **Weak side**: armor, short reach. **Repaired by**: Grounding Rod.

**Needs code**: stat ARC_TARGETS (appended), read by `EffectChain` and by `EffectDamageOnEvent` with `targets`; an arc flag for Grounding Rod (`echoed` for chains, set it on item arcs too); the pause between shocks.

## 13. Tank

**How it plays.** Wants to be hit. Armor and health feed the weapons, attackers hurt themselves.

**Class `guard`** (new): 2: +1 Armor; 3: +1 Max HP; 4: +1 Armor; 5: +1 Max HP; 6: +1 Armor.

| weapon | from | dmg I | every | range | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Shield Bash | changed | 9 | 1.4 s (delay 0.5) | thrust 140, 52 | Armor 80%, Melee 30% | shoves (800) | 3.3 / 26.9 |
| Siege Gun | changed | 6 | 1.5 s | 560 | Max HP 40%, Ranged 30% | 14 damage at 20 HP; no piercing | 15.1 / 13.5 |
| Port Gun | new | 7 | 1.4 s | 420 | Armor 60%, Ranged 30% | a gun behind a small shield; none | est. |
| Grudge Hammer | new | 13 | 1.9 s (delay 0.8) | overhead 175, 60 | Melee 50% | each hit you take: +2 damage on this weapon for 4 s, up to 4 times | est. |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Tin Bucket | 1 | | +1 Armor | crown | a bucket upside down on the head |
| Scrap Shrapnel | 2 | 2 | Each hit you take: explode around you for 5 damage in a 140 radius, no stat added | leg_links | shin guards of bolted sheet metal |
| Thorn Matrix | 3 | 2 | +1 Armor; Each hit you take: deal 4 damage + 50% Armor to the enemy | chest_plate | a plate with long steel spikes |
| Juggernaut Frame | 4 | 2 | +6 Max HP; +3 Armor; -6% Movement Speed | behind_head | a roll cage |
| Immovable | 5 | 1 | +4 Armor; Hits on you deal 2 less; -15% Movement Speed | feet | concrete blocks instead of shoes |

**Porcupine**: +3 Armor; Each hit you take: deal 4 damage + 100% Armor to the attacker; -30% Melee, Ranged and Elemental Damage. Starts with Shield Bash I.

**In play.** Early every point of Armor is felt. At 15 Armor a Scuttleback bites every second time, and thorns answer each try: a hit that Armor takes whole still counts as a hit you take. With Immovable no blow is above 1, and with 15 Armor it is half a point whoever gives it. It is a legendary, but check it first when Tank is built.

**Combination**: Thorn Matrix, Porcupine and Immovable: small ones die on him. **Weak side**: kills slowly, so earns less. **Repaired by**: Thorn Matrix, Scrap Shrapnel.

**Needs code**: Grudge Hammer only. A weapon's own effects are told of shots, hits, kills and the clock, not of a hit on its holder or a heal: pass ON_DAMAGE_TAKEN (here) and ON_HEAL (Feedback Rifle) on to the weapons held. The builder's `buff` also needs a flat variant, today it writes a percentage.

## 14. Regeneration

**How it plays.** Loses health and gets it back, and every heal does something.

**Class `medical`** (new): 2: +1 HP Regen; 3: +1 Max HP; 4: +1 HP Regen; 5: +1 Max HP; 6: +1 HP Regen.

| weapon | from | dmg I | every | range | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Suture Gun | new | 8 | 1.1 s | 540 | Ranged 60% | each kill, 2% chance: heal 1 | est., like Crossbow |
| Feedback Rifle | new | 10 | 1.4 s | 620 | Ranged 60% | each heal: +3 damage on this weapon for 6 s, up to 3 times | est. |
| Pulse Emitter | new | 5 | 2.0 s | ring 170 round you | HP Regen 100% | a shock wave round the wielder | est. |
| Defibrillator | new | 11 | 1.5 s (delay 0.6) | thrust 150, 36 | Melee 60% | each hit, 1% chance: heal 1 | est. |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Drip Feed | 1 | | +1 HP Regen | rear_corner | an infusion bottle on a stand, drips |
| Nano Paste | 2 | | +2 HP Regen | back_of_head | a thick tube of paste in a clip |
| Overflow Valve | 3 | 1 | Healing at full health still counts as a heal **(code)** | temple | a red tap wheel, turns on a heal (animated) |
| Stim Pump | 4 | 2 | +2 HP Regen; Each heal: +10% Attack Speed for 5 s | core | a glass pump with a moving piston (animated) |
| Living Battery | 5 | 1 | Each heal: deal 12 damage + 100% HP Regen to the 2 nearest enemies | back | a car battery with thick cables |

**Field Surgeon**: +4 HP Regen; HP Regen you collect counts 50% more; 15 Max HP; Lifesteal you collect counts 100% less. Starts with Suture Gun I.

**In play.** 4 points are 1 HP in 5 s, 10 to 13 HP a wave, more than half a bar. The build should end near 12 points; above that it stops dying. A heal is a rare event, one in 20 / points seconds, so "each heal" effects last long; their durations are calculated and not run.

**Combination**: Overflow Valve, Stim Pump and Living Battery: a heartbeat that hits. **Weak side**: nothing happens at full health. **Repaired by**: Overflow Valve.

**Needs code**: ON_HEAL passed on to weapons (see Tank); a flag on HealEvent so ON_HEAL fires with `applied` 0; amplifying from Heavy; HP_REGEN into the strike (`also` in blasts).

## 15. Runner

**How it plays.** Never stands. Shoots behind itself and leaves things on the floor.

**Class `swift`** (new): 2: +1% Movement Speed; 3: +2% Dodge; 4: +1% Movement Speed; 5: +2% Dodge; 6: +1% of both.

| weapon | from | dmg I | every | range | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Kinetic Rifle | changed | 5 | 1.2 s | 600 | Movement Speed 1.8%, Ranged 40% | 13 damage at 440 speed; no piercing | 15.6 / 12.0 |
| Rear Guard | changed | 8 | 1.1 s | 520 | Ranged 60% | one forwards, one backwards | 12.5 / 13.6 |
| Mine Layer | changed | 10 | 2.2 s | 220 | Ranged 40% | mines, blast 120, wait 12 s | 8.8 / 16.0 |
| Scythe Arm | changed | 9 | 1.8 s (delay 0.8) | sweep 230, 55 | Movement Speed 1%, Melee 40% | a wide cut in passing; no cleave bonus | 2.0 / 18.1 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Rubber Treads | 1 | 3 | +2% Movement Speed | feet | small caterpillar tracks that run (animated) |
| Sprint Spikes | 2 | 2 | +2% Dodge; Each dodge: +12% Attack Speed for 3 s | leg_links | running blades strapped to the legs |
| Flywheel | 3 | 1 | +2% Attack Speed for every 1 s on the move, up to +12% | side_panel_torso | a spoked flywheel that spins with speed (animated) |
| Mirror Plating | 4 | 1 | +5% Dodge; Each dodge: explode around you for 10 damage in a 150 radius, no stat added | chest_plate | a polished chrome breastplate |
| Slipstream | 5 | 1 | After 1 s on the move: +12% Dodge and +15% Melee, Ranged and Elemental Damage; -5 Armor | back | **mechanical wings**, beat while running (animated) |

**Marathoner**: -15% Attack Speed; +4% Attack Speed for every 1 s on the move, up to +32%, lost on stopping; 16 Max HP. Starts with Kinetic Rifle I.

**Combination**: Mirror Plating and Slipstream: running through a pack is an attack. **Weak side**: stopping, and corners. **Repaired by**: Sprint Spikes and dodge.

**Needs code**: nothing. Slipstream is four `EffectStatPerValue` with one step.

## 16. Scrap

**How it plays.** Spend it, or keep it because it makes you stronger. No weapons and no class: any rack.

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Coin Slot | 1 | | +5% Currency Gain | forehead | a vending machine's coin slot |
| Bounty Board | 2 | 1 | Every 30 kills: +2 scrap | side_panel_head | a cork board with a notice |
| Investor's Ledger | 3 | 1 | +1% Melee, Ranged and Elemental Damage for every 15 scrap held, up to +12% | core | a leather ledger with a clasp |
| Compound Interest | 4 | 1 | Each wave survived: 10% interest on scrap held (max 20) | near_eye | a gold monocle |
| Golden Heart | 5 | 1 | +10% Currency Gain; +1 Max HP for every 30 scrap held, up to +10 | chest_plate | a large gold heart |

**Hoarder**: -20% Melee, Ranged and Elemental Damage; +1% of each for every 6 scrap held, up to +40%. Starts with Bolt Driver I, a general weapon, as the build has none.

**Combination**: one full purse feeds all three, one shopping trip takes it away. **Weak side**: a coin kept is not spent. **Repaired by**: Golden Heart and Compound Interest.

**Needs code**: nothing. Check that the ceiling is reached: a late wave earns several hundred.

## 12. Machines (build last)

**How it plays.** Sets down turrets, then holds the place.

**ENGINEERING** = damage of machines. This needs no code: `share` 0 and `also: {"ENGINEERING": x}` on the machine's weapon.

**Class `machine`** (new): 2: +1 Engineering; 3: +4% Machine Attack Speed; 4: +1 Engineering; 5: +4% Machine Attack Speed; 6: +1 Engineering.

| weapon | from | dmg I | machine attacks every | range | grows with | its one effect | bench |
|---|---|---|---|---|---|---|---|
| Pocket Turret | changed | 5 | 0.9 s | 520 | Engineering 40% | two turrets, 11 s, one set down every 5 s | 17.0 / 14.7 |
| Mortar Nest | changed | 10 | 1.8 s | 700 | Engineering 50% | two, shells the crowd, blast 130, fuse 0.4 s | 5.4 / 21.1 |
| Wasp Drone | changed | 6 | 0.9 s | 520 | Engineering 40% | one drone flies with you | 23.6 / 24.1 with 5 damage |
| Monkey Wrench | changed | 11 | 1.5 s (delay 0.5) | sweep 175, 64 | Melee 50% | each hit: +15% Machine Attack Speed for 2 s, once | 1.8 / 16.5 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Spare Parts | 1 | | +1 Engineering | core | a small open toolbox |
| Oil Can | 2 | 3 | +8% Machine Attack Speed | back_of_head | an oil can with a long spout |
| Tow Cable | 3 | 1 | Machines that stand roll after you, slowly (90 a second, beyond 250) **(code)** | waist | a winch with a hook |
| Blueprint | 4 | 1 | +1 Machine Count: one more from every weapon that sets them down | shoulder_top | rolled plans in a drawing tube |
| Assembly Line | 5 | 1 | +1 Machine Count; +20% Machine Attack Speed; -25% Melee and Ranged Damage | top_cover | a conveyor belt with gears, runs (animated) |

**Foreman**: +1 Machine Count; -40% Melee, Ranged and Elemental Damage, which machines do not feel. Starts with Pocket Turret I.

**Combination**: Tow Cable and Mortar Nest, a fort that walks. **Weak side**: the fight moves away. **Repaired by**: Tow Cable.

**Needs code**: stats MACHINE_SPEED and MACHINE_COUNT (appended; read in weapon.gd `_deploy` and by a machine's own weapon); Tow Cable, a few lines in summon.gd.

---

## Bridges

A bridge is a reason to leave a build half way, or to hold two of them: weaker than a pure
piece for either side, stronger for whoever has both.

- An item carries the classes of BOTH builds in `tags`. The shop takes the best one held. Scrap has no class, so its bridges carry the other one alone.
- A weapon carries both classes too, as Tri Core Cannon and Spike Knuckles do already.
- Nothing here gives plain Attack Speed or Lifesteal.

### Weapons

| weapon | from | classes | dmg I | every | range | grows with | piercing | its one effect | price | bench |
|---|---|---|---|---|---|---|---|---|---|---|
| Needle Pistol | new | bouncy, chemical | 4 | 1.25 s | 540 | Ranged 30% | 0, one bounce | every hit has a 25% chance to leave one dose; crit 5% | 18 | 16.5 / 22.8 |
| Magnum | changed | precision, explosive | 10 | 1.4 s | 540 | Ranged 60% | 0 | what it kills explodes: 60% of the damage, 110 radius (edge 60%); crit 20% | 20 | 10.0 / 15.4 |
| Combat Shotgun | changed | bloody, medical | 3 x 4 | 1.4 s | 380, spread 14 | Ranged 20% | 0 | each pellet 20% to wound; 1% chance to heal 1 when hitting an enemy with bleed | 22 | 12.6 / 12.6 |
| Flame Turret | changed | machine, fire, elemental | 3 x 3 | machine: 1.2 s | 270, spread 12 | Engineering 25% | 2 | two turrets, 12 s, one set down every 6 s; always lights | 22 | 7.5 / 16.8 |
| Tesla Post | changed | machine, elemental | 4 | machine: 1.2 s | 380 | Engineering 35% | - | two posts, 12 s, one set down every 6 s; jumps to two more within 190 at 70% | 22 | 15.7 / 25.3 |

- Magnum: the blast belongs to the weapon and has the `busy` guard, so what a blast kills does not explode. Needs `share` in blasts (Fire).
- Both turrets: `share` 0 and `also: {"ENGINEERING": x}`, as every machine. Not Elemental Damage: a character with -40% of it would take a whole point off a 4.
- The burn of the Flame Turret still grows with the player's Burn Damage, and Conductor and Grounding Rod reach the arcs of the Tesla Post.
- **Needs**: no code of their own. Only the Needle Pistol has no picture: a slim pistol with a glass ampoule of green on top.

**Second classes for weapons the builds bring already.** One word in `tags`, nothing else changes:

| weapon | its build | add | why |
|---|---|---|---|
| Sledgehammer | explosive | heavy | a slow overhead blow that grows with Melee |
| Grudge Hammer | guard | heavy | the same |
| Stun Grenade | elemental | explosive | a blast of 140; Area Size is what it wants |
| Mine Layer | swift | explosive | mines are explosions |
| Throwing Knives | bloody | piercing | one piercing; Waxed Rounds and Railgun Coil work on it |

### Items

| item | from | tier | price | copies | tags | exact effect | needs | slot | looks like |
|---|---|---|---|---|---|---|---|---|---|
| Duct Tape | old | 1 | 14 | 1 | medical (joins Scrap) | Every 60 scrap pickups: heal 1 HP (up to 3 heals per wave) | nothing | hands, second layer on the feet | a roll of silver tape round each wrist, a strip round each shoe |
| Iron Gauntlet | new | 2 | 30 | 1 | fist, guard | +1 Melee Damage for every 3 Armor, up to +4 | nothing | front_corner | a knight's plate gauntlet, clenched and standing on its cuff |
| Battering Ram | new | 2 | 30 | 1 | heavy, swift | +1 Melee Damage for every 2 s on the move, up to +3 | nothing | forehead | an iron ram's head with curled horns, as on the end of a siege ram |
| Ice Pack | new | 2 | 30 | 1 | cold, guard | Each hit you take: put 1 slow on enemies within 150 | nothing | temple | a blue rubber ice bag with a screw cap, on a strap |
| Butcher's Apron | new, was Red Harvest | 2 | 30 | 1 | bloody, guard | You have +5 Armor against enemies with bleed | the effect of Weak Knees, with bleed and from 1 stack | core | a leather apron with a pocket and stains |
| Diverse Effect | changed | 2 | 28 | 2 | fire, cold, chemical, bloody, elemental | +20% damage to targets with 2+ statuses | the `is_hit()` check (Cold) | forehead | a headband holding four glass vials: red, blue, green, yellow |
| Fresh Point | new | 3 | 60 | 1 | bouncy, piercing | Every bounce gives the shot 1 piercing | **code**, 1 | back_of_head | a big brass pencil sharpener with a pencil in it |
| Straight Razor | new, was Whetted Edge | 3 | 58 | 1 | precision, bloody | Critical hits cause 2 bleed | **code**, 2 | waist | a barber's belt pouch with an open razor |
| Spark Plug | new | 3 | 60 | 1 | precision, elemental | Each critical hit: deal 3 damage + 40% Elemental Damage to the 2 nearest enemies | nothing | above_head | a large spark plug screwed into the lid, sparks jump at its tip (animated) |
| Road Flares | new, was Burning Rubber | 3 | 58 | 1 | swift, fire | Every 12 steps: put 1 burn on enemies within 150 | nothing | rear_corner | a lit red road flare in a bracket (animated) |
| Overflowing Toxins | changed | 3 | 62 | 1 | chemical, medical | +2% Poison Chance; +1 HP Regen for every 200 poisonings, up to +4 | nothing, 3 | shoulder_top | a round flask that boils over, green foam down its side |
| Pressure Cooker | new | 3 | 60 | 1 | medical, explosive | Every 3 heals: explode around you for 12 damage in a 180 radius (edge 50%), no stat added | nothing | top_cover | the lid of a pressure cooker with its whistling valve, puffs (animated) |
| Parking Meter | new | 3 | 58 | 1 | machine (joins Scrap) | +1 Engineering for every 40 scrap held, up to +4 | nothing | above_head | a parking meter, its post seated in the lid |
| Universal Doubler | changed | 4 | 105 | 1 | chemical, bloody | 25% chance to apply x2 status stacks | nothing | far_eye | a jeweller's double loupe on a brass arm |

How each is written:

| item | effect |
|---|---|
| Duct Tape | as it is in content/old, plus `max_copies` 1 and the tag |
| Iron Gauntlet | `EffectStatPerValue` STAT ARMOR, step 3, max_steps 4, MELEE_DAMAGE FLAT 1 |
| Battering Ram | `EffectStatPerValue` MOVING_SECONDS, step 2, max_steps 3, MELEE_DAMAGE FLAT 1 |
| Ice Pack | `EffectStatusOnEvent` HURT, slow, radius 150 |
| Spark Plug | `EffectDamageOnEvent` CRIT, damage 3, ELEMENTAL_DAMAGE 0.4, targets 2, radius 400 |
| Road Flares | `EffectStatusOnEvent` STEP, every 12, burn, radius 150. 12 steps are 4 s at 440 |
| Overflowing Toxins | the second line is `EffectStatPerValue` COUNTER ENEMIES_POISONED, step 200, max_steps 4, HP_REGEN FLAT 1 |
| Pressure Cooker | `EffectBlastOnEvent` HEAL, every 3; `damage_scaling` with a coefficient of 0 |
| Parking Meter | `EffectStatPerValue` SCRAP_HELD, step 40, max_steps 4, ENGINEERING FLAT 1 |
| Universal Doubler | the Status Chance line goes: only bleed, shock and corrode read it |

1. A field on `ImpactEvent`, `pierce_after_bounce`, set by a small effect on ON_IMPACT and added to `pierce_left` in the bounce branch of `Projectile._hit`. It cannot raise `pierce_left` itself: the shot would then pierce instead of bouncing. A bounce off the player (Mirror Hull) gives none.
2. A field on `EffectApplyStatusOnHit`, `only_critical`, and its wording. Base chance 100%, 2 stacks. Damage of status ticks is left out already.
3. NOT `EffectStatPerCounter`, which the old item uses: that one has no ceiling.

**Second classes for items the builds bring already.** One word in `tags`:

| item | its build | add | why |
|---|---|---|---|
| Black Ice | cold | elemental | the shock grows with the Status Chance of that class |
| Scrap Shrapnel | guard | explosive | an explosion for every hit taken; it makes "Blast Plating" needless |
| Second Skin | fist | guard | up to +4 Armor |
| Exit Wound | precision | piercing | one more enemy for a critical shot |
| Mirror Plating | swift | explosive | an explosion for every dodge |
| Static Soles | elemental | swift | paid by steps |
| Feeding Frenzy | bloody | medical | every heal sets off what the other build has |
| Golden Heart | (Scrap) | guard | Max HP for the Siege Gun |

### Characters

20 Max HP and 440 Movement Speed unless it says otherwise. None needs code but for one word on a card.

| character | from | joins | exact effect | starts with | look |
|---|---|---|---|---|---|
| Alchemist | changed | fire, cold, poison, bleed | Hits have a 20% base chance to cause 1 burn, slow, bleed or poison; +50% damage to targets with 2+ statuses; -25% damage (1.12 times together) | Tri Core Cannon I | a Renaissance scholar: wine red velvet cap with ear flaps, gold pince-nez, forked white beard, a belt of coloured flasks |
| Trapper | new | cold, machines | Hits have a 25% base chance to cause 1 slow; +1 Engineering; -40% Melee, Ranged and Elemental Damage, which machines do not feel | Pocket Turret I | a raccoon hat with its striped tail, a buckskin coat with fringes, a steel trap on the belt |
| Sapper | new | explosions, runner | Every 12 steps: explode where you stood for 10 damage + 50% Ranged Damage in a 130 radius, 1 s later; -30% Melee, Ranged and Elemental Damage | Mine Layer I | an army engineer: olive steel helmet with a net and leaves, black paint under the eyes, a reel of wire on the back |
| Lightning Rod | new | tank, lightning | +3 Armor; Each hit you take: deal 5 damage + 100% Elemental Damage to the 3 nearest enemies; -25% Melee and Ranged Damage | Cattle Prod I | a great helm of copper gone green, a lightning rod on top, a cable down to the ground clamp on his shoe |
| Tycoon | changed | scrap, tank | 15 Max HP; +1 Armor for every 25 scrap held, up to +8 | Port Gun I | a black silk top hat, white side whiskers, a black coat with a fur collar and a gold watch chain |

- Alchemist: `EffectRandomStatusOnHit`, `EffectDamageVersusStatus` with a count of 2, `EffectConditionalDamage` ALWAYS. 20% shared by four is 5% for a dose. Shock is left out, so nobody is held still.
- Trapper: a machine's hits are the player's, so the plain effect reaches them.
- Sapper: `EffectBlastOnEvent` STEP, every 12, `fuse_time` 1.0, scaling RANGED_DAMAGE 0.5. `BlastData.describe` has to name the fuse: "after 1 s". That is the one word.
- Lightning Rod: `EffectDamageOnEvent` HURT, targets 3. A hit that Armor takes whole counts too. Conductor and Grounding Rod reach it.
- Tycoon against Hoarder: one turns the purse into Armor, the other into damage. `EffectStatPerValue` SCRAP_HELD, step 25, max_steps 8.

### How each build is reached

In brackets: only a second class on what is there already.

| build | weapons | items | characters |
|---|---|---|---|
| Bouncing | Needle Pistol (Tri Core Cannon, Spike Knuckles) | Fresh Point | |
| Piercing | (Throwing Knives) | Fresh Point (Exit Wound) | |
| Precision | Magnum | Straight Razor, Spark Plug (Exit Wound) | |
| Heavy blows | (Sledgehammer, Grudge Hammer) | Battering Ram | |
| Fists | (Spike Knuckles) | Iron Gauntlet (Second Skin) | |
| Fire | Flame Turret | Road Flares, Diverse Effect | Alchemist |
| Cold | | Ice Pack, Diverse Effect (Black Ice) | Alchemist, Trapper |
| Poison | Needle Pistol | Overflowing Toxins, Universal Doubler, Diverse Effect | Alchemist |
| Bleed | Combat Shotgun (Throwing Knives) | Straight Razor, Butcher's Apron, Universal Doubler, Diverse Effect | Alchemist |
| Explosions | Magnum (Stun Grenade, Mine Layer, Sledgehammer) | Pressure Cooker (Scrap Shrapnel, Mirror Plating) | Sapper |
| Lightning | Tesla Post (Tri Core Cannon, Stun Grenade) | Spark Plug, Diverse Effect (Black Ice, Static Soles) | Lightning Rod |
| Tank | (Grudge Hammer) | Iron Gauntlet, Ice Pack, Butcher's Apron (Scrap Shrapnel, Second Skin, Golden Heart) | Lightning Rod, Tycoon |
| Regeneration | Combat Shotgun | Overflowing Toxins, Pressure Cooker, Duct Tape (Feeding Frenzy) | |
| Runner | (Mine Layer) | Battering Ram, Road Flares (Mirror Plating, Static Soles) | Sapper |
| Scrap | | Duct Tape, Parking Meter (Golden Heart) | Tycoon |
| Machines | Flame Turret, Tesla Post | Parking Meter | Trapper |

### Checked against the dangers

| meets | what happens | the guard |
|---|---|---|
| Fresh Point x Ricochet Kit x Clean Exit | each bounce is two hits instead of one, and kills are free | every shot hits an enemy once; the bounce off the player gives nothing; chance to keep a bounce stops at 80% |
| Fresh Point x a lone boss | after a bounce the shot goes through the boss and out of the arena, and the bounces it had left are lost | none. It is the weak side of the item: it is for crowds |
| Needle Pistol and Combat Shotgun x a chance on hit | two hits a shot, four pellets a shot | one bounce, four pellets, once in 1.25 and 1.4 s |
| Combat Shotgun x Feeding Frenzy x Bloodletter | 1 + 2 + 1% on enemies with bleed; six shotguns land about 8 such hits a second, so 14 HP a wave | the most any bridge gives, and it takes three pieces. Look at it first when Bleed and Regeneration are played |
| Pressure Cooker x Lifesteal x Living Battery | a blast heals, a heal feeds the blast | every 3rd heal only, and 20 victims at 1% are 0.2 heals: it dies out |
| Overflowing Toxins x the medical items | +4 of the 12 points the build should end near | the ceiling, one copy |
| Spark Plug x a critical build | six weapons at 25% are about one crit a second: 6 damage a second | it answers attacks and blasts, never its own arcs; one copy |
| Road Flares x Dry Grass x Firestorm | 15 damage of fire each, every 4 s, to whoever is within 150 | one fire an enemy |
| Parking Meter, Tycoon, Investor's Ledger, Golden Heart, Hoarder | one purse feeds five | ceilings of +4, +8, 12%, +10, 40%; a shopping trip empties all of them |
| Iron Gauntlet x Shield Bash | Armor counts twice: at 12 Armor +9.6 and +1.2 | the ceiling of +4, of which that weapon takes 30% |

## General pieces

They suit every build, so nobody's shop is empty. They have no `tags`, weapons included: `gun`,
`blade` and `rapid` stay with the old content.

### Weapons

| weapon | dmg I, old | dmg I | every | range, reach | grows with | piercing | what changes | price | bench |
|---|---|---|---|---|---|---|---|---|---|
| Bolt Driver | 10 | **9** | 1.15 s | 560 | Ranged 70% (was 125%) | 1 | crit 10% stays | 12 | 11.7 / 16.3 |
| Patrol Carbine | 7 | **8** | **1.0 s** (was 0.85) | 620 | Ranged 70% (was 90%) | 0 | slower, a little harder | 14 | 16.6 / 17.6 |
| Battle Rifle | 22 | **11** | 1.4 s | 700 | Ranged 80% (was 125%) | 1 | twice a pistol for its pace; crit 10% | 18 | 12.6 / 15.4 |
| Scatter Vent | 5 x 6 | **4 x 5** | 1.5 s | 500, fades from 240 to 480 to 50% | Ranged 25% (was 105%) | 0 | one pellet less | 20 | 12.0 / 10.5 |
| Sawn Pipe | 5 x 9 | **3 x 7** | 1.5 s | 300, spread 22 | Ranged 20% | 0 | no longer throws the shooter back | 16 | 10.5 / 9.0 |
| Laser Sight | 6 | **7** | 1.0 s | 640 | Ranged 60% (was 90%) | 1 | a beam, never misses | 18 | 8.3 / 19.7 |
| Claw Hammer | 8 | 8 | 1.18 s (delay 0.1) | overhead 175, **60** (was 92) | Melee 60% | - | every fourth blow deals x2, not x3 | 14 | 2.6 / 14.4 |
| Machete | 5 x 2 | **7 x 2** | 1.85 s (delay 0.35) | cross cut 205, 35 | Melee 50% | - | a plain double cut: the +300% to enemies below 35% goes, it is an odd condition | 16 (was 20) | 2.5 / 18.4 |
| Garden Fork | 7 | **10** | 1.45 s (delay 0.55) | thrust 200, 54 | Melee 60% | - | 7 was half of what the scale gives | 16 | 2.9 / 18.7 |

"dmg I, old" is what the table holds now, after the melee step of the small scale.

**The guns cannot change alone.** Waves 1 to 9 were tuned with the old ones. Real waves, four
seeds, a bot that cannot die; bars = damage taken / Max HP:

| wave | rack | bars | scrap | alive on average |
|---|---|---|---|---|
| 1 | Bolt Driver, old and new | 0.64, 0.64 | 30, 30 | 9.6, 9.6 |
| 3 | three guns, old and new | 0.93, 1.19 | 94, 87 | 17, 20 |
| 5 | five guns, old and new | 2.7, 3.5 | 174, 152 | 18, 27 |
| 5 | five guns of bouncing and piercing, in the game | 3.0 | 164 | 21 |
| 8 | six guns, old and new | 18, 37 | 222, 176 | 28, 44 |
| 8 | six guns of bouncing and piercing, in the game | 34 | 175 | 39 |

So the new general guns land where the settled ones are, which is right, and wave 8 is about
twice as hard for either as for the old rack it was made for. A Battle Rifle of 14 and a sixth
pellet did not help (30 bars). Do not make the guns stronger for it: look at waves 6 to 9 once
the builds are in, and until then change these guns last.

### Items

Slots are chosen so that each holds something of another build. Not named: right as it is.

| item | tier | price | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|---|
| Scrap Plating | 1 | 12 | | +2 Max HP | chest_plate | a dented hubcap |
| Machined Sights | 1 | 15 | | +1 Ranged Damage; -20% Spread Angle | near_eye | a ring sight with cross wires on a hinged arm |
| Bent Antenna | 1 | 12 | | +40 Range | crown | a TV's rabbit ears, one of them bent |
| Fridge Magnet | 1 | 10 | 3 | +50 Pickup Range | feet | a red horseshoe magnet on the toe of each shoe |
| First Aid Kit | 1 | 14 | **1** | **Every 6 hits you take**: heal 1 HP | side_panel_torso | a green box with a white cross and a handle |
| Lunch Money | 1 | 16 | **3** | Each wave survived: +4 scrap | waist | a tin lunch box hung on a belt |
| Coupon Book | 1 | 18 | **2** | The first reroll of a visit is free | crown | a hat folded from a page of coupons |
| Overclock Chip | 1 | 16 | **3** | **+6% Attack Speed**; -1 Max HP | top_cover | a processor's cooler with a turning fan (animated) |
| Long Barrel | 2 | 30 | | +1 Ranged Damage; +70 Range | behind_head | a long gun barrel slung behind the head |
| Belt Feed | 2 | 30 | **3** | **+8% Attack Speed** | shoulder_top | an olive ammunition box, its belt runs while shooting (animated) |
| Reinforced Chassis | 2 | 28 | | +4 Max HP | leg_links | a pair of axle stands, one over each foot |
| Gyroscope | 2 | 28 | | +5% Dodge | above_head | a toy gyroscope on its pin, spins (animated) |
| Leech Wire | 2 | 32 | **2** | +0.5% Lifesteal | neck | red and black jump leads with crocodile clips |
| Crash Pad | 2 | 28 | **2** | **Blocks the first 3 hits of a wave** | back_of_head | a striped pillow strapped on |
| Training Dummy | 2 | 36 | **1** | Each wave survived: +1 Max HP for good, **up to 6 times** | visor | a fencing mask |
| Titan Plate | 3 | 60 | 2 | +5 Armor; -5% Movement Speed | visor | a knight's steel visor |
| Magnum Load | 3 | 62 | | +3 Ranged Damage; -5% Attack Speed | lower_face | one huge cartridge held in the mouth like a cigar |
| Emergency Shield | 3 | 66 | **1** | Blocks one hit every 12 s | above_head | an open umbrella, its handle seated in the lid |
| Growth Serum | 3 | 72 | **1** | as it is: one random stat a wave | crown | a seedling in a clay pot |
| Display Case | 3 | 64 | **2** | +1 Shop Slots | top_cover | a glass dome with a gold gear under it |
| Silver Tongue | 3 | 62 | **2** | Items cost 10% less | lower_face | a silver megaphone |
| Extra Arm | 4 | 130 | **1** | +1 Weapon Slots; -2 Max HP | side_panel_torso | a third hand on a jointed arm |
| Glass Cannon | 4 | 105 | **1** | **+25%** Melee, Ranged and Elemental Damage; **-25% Max HP** | shoulder_top | a small cannon of clear blue glass on wheels |
| Spare Core | 4 | 120 | **1** | Survives a killing blow with 40% HP, once a run | back_of_head | a big brass wind-up key, turns (animated) |
| Big Game License | 4 | 110 | **1** | **+25% damage** to enemies with 25+ max HP | neck | one great tooth on a leather cord |
| Black Market Pass | 4 | 100 | **1** | +50% odds of tier 4 and above in the shop | far_eye | a black eye patch |
| Phoenix Drive | 5 | 220 | **1** | Survives a killing blow with 50% HP, once a wave | behind_head | a wide fan of red and gold tail feathers |
| Arsenal Harness | 5 | 220 | **1** | +2 Weapon Slots; **the Attack Speed goes** | chest_plate | a leather shoulder harness with a holster on each side |

Why:

- **First Aid Kit was the hole in the new scale.** Most hits are for 1, so 1 HP for every 3 hits gave back a third, two copies two thirds and three copies everything, for 42 scrap. A hit that Armor takes whole counts as well. One copy, every 6 hits, is about what 3 Armor do.
- Crash Pad blocked 1 to 3 points for 28 scrap while Scrap Plating gives 2 for 12. Three hits are about 4 points.
- Glass Cannon at +40% was a legendary's number. Arsenal Harness gave two weapons and +24% Attack Speed on top.
- **Finishing Move leaves the list**: "enemies below 40% HP" is the kind of condition the user does not want. Tier 2 keeps seven.

### Characters

| character | exact effect | starts with | look |
|---|---|---|---|
| Standard Unit | none; the baseline | Bolt Driver I | the bare white robot, straight from the factory: a number on the chest, a tag on the ear |
| Lone Gun | One weapon slot, and nothing adds another; +100% Melee, Ranged and Elemental Damage; **+60% Attack Speed; +3 Piercing** | Battle Rifle I (was Rail Spike) | a private eye: brown fedora, turned up collar of a trench coat, stubble |
| Collector | -20% Melee, Ranged and Elemental Damage; **+8%** of each for every different weapon family, **up to +48%** | Bolt Driver I | a butterfly collector: pith helmet, round glasses, a net on the back |
| Bargain Bin | Everything costs 25% less; no tier 4 and 5 in the shop | Claw Hammer I | a market trader: striped apron with price tags, paper cap, a pencil behind the ear |
| Phoenix | **10 Max HP** (was 9); survives a killing blow with full health once a wave | Machete I | a golden beak and a crest of orange feathers, an ash grey body with glowing seams |
| Prototype | **18 Max HP** (was 15); -10% Melee, Ranged and Elemental Damage; each wave survived: two random stats, as today | Bolt Driver I | bare unpainted steel, one panel open on coloured wires, black and yellow tape, two different eyes |

- **Lone Gun was measured**, because multipliers do not save one gun from a crowd. A Battle Rifle of the tier the same scrap buys (II, III, IV), four seeds; bars and kills on waves 3, 5 and 8:

| variant | wave 3 | wave 5 | wave 8 |
|---|---|---|---|
| an ordinary rack of new guns | 1.0, 126 | 3.2, 203 | 30, 172 |
| +100% damage, +100% Attack Speed (the old proposal) | 1.9, 101 | 17.4, 144 | 26, 172 |
| two slots, +80% damage, +20% Attack Speed | 2.8, 112 | 12.0, 160 | 27, 153 |
| **+100% damage, +60% Attack Speed, +3 Piercing** | 0.7, 125 | 9.6, 203 | 15, 193 |

  It was run with 14 damage on the rifle, not 11, so expect a little less. Wave 5 stays his hard one.
- Lone Gun **needs a guard (code)**: Extra Arm would double him and the Arsenal Harness triple him. `EffectDampenStats` on WEAPON_SLOTS with 100% lost would take his own slot too, because it counts BASE. It has to leave BASE alone for that stat; Field Surgeon and Pinball do not notice.
- Collector **needs one line**: DIFFERENT_WEAPONS counts tiers of one family as different, so two Bolt Drivers of tiers I and II pay twice. It has to compare families. Three `EffectStatPerValue`, max_steps 6.
- Bargain Bin is data: `EffectTierOdds` from tier 4 with -100%. 4 shop slots (3 today). Merging to tier IV still works.

---

## Slots

New: b = bridge, g = general. `ground` stays empty.

| slot | builds | added | together |
|---|---|---|---|
| crown | 3 | Bent Antenna g, Coupon Book g, Growth Serum g | 6 |
| rear_corner | 4 | Road Flares b | 5 |
| front_corner | 4 | Iron Gauntlet b | 5 |
| top_cover | 3 | Pressure Cooker b, Overclock Chip g, Display Case g | 6 |
| forehead | 3 | Battering Ram b, Diverse Effect b | 5 |
| temple | 4 | Ice Pack b | 5 |
| near_eye | 3 | Machined Sights g | 4 |
| far_eye | 2 | Universal Doubler b, Black Market Pass g | 4 |
| visor | 3 | Training Dummy g, Titan Plate g | 5 |
| lower_face | 3 | Magnum Load g, Silver Tongue g | 5 |
| side_panel_head | 4 | | 4 |
| back_of_head | 3 | Fresh Point b, Crash Pad g, Spare Core g | 6 |
| neck | 4 | Leech Wire g, Big Game License g | 6 |
| shoulder_top | 3 | Overflowing Toxins b, Belt Feed g, Glass Cannon g | 6 |
| chest_plate | 4 | Scrap Plating g, Arsenal Harness g | 6 |
| core | 4 | Butcher's Apron b | 5 |
| side_panel_torso | 3 | First Aid Kit g, Extra Arm g | 5 |
| waist | 4 | Straight Razor b, Lunch Money g | 6 |
| hands | 1 | Duct Tape b | 2 |
| leg_links | 4 | Reinforced Chassis g | 5 |
| feet | 3 | Fridge Magnet g | 4 |
| back | 7 | | 7 |
| behind_head | 4 | Long Barrel g, Phoenix Drive g | 6 |
| above_head | 2 | Spark Plug b, Parking Meter b, Gyroscope g, Emergency Shield g | 6 |

- No bridge shares a slot with an item of either of its two builds.
- Animate first: the gyroscope, the cooler's fan, the wind-up key. Each only turns one part.

## Dangers across builds

| what meets | why it runs away | the guard |
|---|---|---|
| any "chance on hit" x pellets, breaths, piercing, bounces, arcs | the chance is rolled for every hit: a Scatter Vent rolls six times a shot | item chances of 3 to 10%, characters 20 to 40%, no streams at all |
| Elemental Damage x item explosions | an empty `damage_scaling` means 100% of it | coefficient 0 on Chain Detonator, Singularity Core, Scrap Shrapnel, Mirror Plating |
| on-kill explosions x hordes | wave 19 has 1406 bodies | `busy`, a chance, every 15 kills |
| Piercing x Bouncing | pierces are used first, then the shot bounces with a clean list | a bounce ends Return Stroke; watch Ricochet Kit with Skewer |
| Piercing x Overkill x crit | each enemy passed may start its own chain | Overkill's hits are `echoed`; three at most |
| Shock from three builds | six weapons hold a boss for ever | 2 s without shock after each |
| Living Battery x Lifesteal x Stim Pump | damage heals, healing deals damage | one step a heal (`busy`) |
| Golden Heart x Siege Gun x Juggernaut | one stat pays three times | caps of 10 HP, 40%, two copies |
| Attack Speed from Pyrojoy, Flywheel, Stim Pump, Marathoner | all add up, and speed multiplies every chance on hit | caps of 12 to 15% an item |

## Order

1. **Heavy blows**: brings the amplifier.
2. **Fists**: nearly all data.
3. **Fire**: `share` reaches blasts here; needed by six later builds.
4. **Cold**: small, uses the same breath and patch.
5. **Poison**: brings the passing on of stacks.
6. **Bleed**: then needs no code of its own.
7. **Explosions**: blasts are right by now.
8. **Lightning**: the pause between shocks, then its second user Black Ice can be switched on.
9. **Tank**, 10. **Runner**, 11. **Scrap**: data only, but for the Grudge Hammer. Good to fill in whenever code is stuck.
12. **Regeneration**: needs the amplifier and `also` in blasts.
13. **Machines**: two stats and most new behaviour. Then the bridges.

Black Ice waits for step 8 or brings the shock pause forward.
