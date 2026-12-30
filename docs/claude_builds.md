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
| `DamageEvent.pierced` (enemies passed before this one) and `pierces_left` (-1 for what is no shot); conditions PIERCED and FIRST_HIT in `EffectConditionalDamage`; a blow's shot straight ahead (`throw_ahead`) | in the game | bridges |
| Conditions NOT_CRITICAL, MELEE_BLOW, NOT_BLAST (needs `DamageEvent.from_blast`) | Precision, Heavy, Explosions | |
| `share` and `also` reach blasts (builder) | Fire | Poison, Cold, Explosions, Lightning, Runner, Machines, Regeneration |
| `TargetWithoutStatus` selector | Fire | bridges |
| `EffectPassStatusOnKill` {status, share, most, radius} | Poison | Bleed |
| `is_hit()` check in `EffectDamageVersusStatus` | Cold | |
| Shock cannot land again on the same enemy for 2 s after it ends | Lightning | Cold (Black Ice), Regeneration |
| ON_DAMAGE_TAKEN and ON_HEAL reach the effects of weapons held; flat `buff` in the builder | Tank | Regeneration |
| `EffectDampenStats` may also amplify (own field `share_gained`, own wording) | Heavy | Regeneration |

---

## 7. Precision

**How it plays.** One enemy at a time, the dangerous one first. Keeps its distance.

**Class `precision`** (new): 2: +2% Crit Chance; 3: +20 Range; 4: +2% Crit Chance; 5: +20 Range; 6: +3% Crit Chance.

| weapon | from | dmg I | every | range | grows with | piercing | its one effect | bench |
|---|---|---|---|---|---|---|---|---|
| Long Rifle | changed | 22 | 2.2 s | 1000 | Ranged 100% | 0 | none, the big single shot; crit 25% | 15.4 / 11.0 |
| Overwatch Rifle | changed | 16 | 1.6 s | 950 | Ranged 90% | 0 | shoots the farthest enemy; crit 15% | 11.3 / 11.2 |
| Marksman Rifle | changed | 9 | 1.1 s | 820 | Ranged 60% | 0 | each hit in a row on the same enemy +15%, up to +75%; aims at the toughest | 17.0 / 10.2 |
| Hand Cannon | changed | 12 | 1.4 s | 520 | Ranged 70% | 1 | none, the crowd one; crit 25% | 11.2 / 12.6 |
| Bayonet | changed | 11 | 1.4 s (delay 0.5) | thrust 210, size 35 | Melee 80% | - | crit 25% | 2.8 / 12.7 |

| item | tier | copies | exact effect | slot | looks like |
|---|---|---|---|---|---|
| Glass Eye | 1 | | +3% Crit Chance | near_eye | a big glass eye with a blue iris |
| Spotting Scope | 2 | 2 | +10% damage to enemies beyond 350 | far_eye | a brass telescope |
| Exit Wound | 3 | 1 | A critical shot goes through one more enemy **(code)** | back_of_head | a bent exhaust pipe |
| Hollow Points | 4 | 2 | +0.25 Crit Multiplier (a crit is x2.5, then x3) | neck | a necklace of large cartridges |
| Overkill | 5 | 1 | Damage a kill did not need goes to the nearest enemy within 250, at most 3 times **(code)** | shoulder_top | a short ship's cannon |

**Bullseye**: +10% Crit Chance; critical hits deal 50% more, all others 30% less **(code**: NOT_CRITICAL**)**. Starts with Hand Cannon I.

**Combination**: Long Rifle and Overkill: one shot and up to three more bugs. **Weak side**: crowds. **Repaired by**: Overkill, Exit Wound, Hand Cannon.

**Needs code**: NOT_CRITICAL; one more pierce at launch when the snapshot is a crit; Overkill as an ON_KILL effect that deals the excess as an `echoed` hit, which never starts another Overkill.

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

## General pieces

They suit every build, so nobody's shop is empty. All of them exist.

**Weapons**, for the first waves and for filling a rack:

| weapon | why it stays |
|---|---|
| Bolt Driver, Patrol Carbine, Battle Rifle | the plain pistol, carbine and rifle |
| Scatter Vent, Sawn Pipe | the plain shotguns, middle and short |
| Claw Hammer, Machete, Garden Fork | plain melee: one target, a cut, three at once |
| Laser Sight | never misses |

**Items**:

| tier | items |
|---|---|
| 1 | Scrap Plating, Machined Sights, Bent Antenna, Fridge Magnet, First Aid Kit, Lunch Money, Coupon Book, Overclock Chip |
| 2 | Long Barrel, Belt Feed, Reinforced Chassis, Gyroscope, Leech Wire, Finishing Move, Crash Pad, Training Dummy |
| 3 | Titan Plate, Magnum Load, Emergency Shield, Growth Serum, Display Case, Silver Tongue |
| 4 | Extra Arm, Glass Cannon, Spare Core, Big Game License, Black Market Pass |
| 5 | Phoenix Drive, Arsenal Harness |

**Characters**: they change how one shops or plays, not what one hits with.

| character | from | what it does |
|---|---|---|
| Standard Unit | old | The baseline. |
| Lone Gun | changed | One weapon slot. That weapon deals twice the damage and shoots twice as fast. |
| Collector | changed | +10% damage for every DIFFERENT weapon family, -20% damage to begin with. |
| Bargain Bin | changed | Everything costs 25% less, and tiers 4 and 5 never turn up. |
| Phoenix | old | 9 Max HP; survives a killing blow with full health once a wave. |
| Prototype | changed | Each wave survived gives two random stats for good. Starts with 10% less damage. |

## Bridges

Not judged against the rules for every build yet; they are made last.

A bridge is a reason to leave a build half way, or to hold two of them. It is weaker than a
pure piece for either side and stronger for whoever has both.

### Weapons

| weapon | from | joins | pace | what it does |
|---|---|---|---|---|
| Flame Turret | changed | machines, fire | 0.15 s | A turret that always lights. |
| Tesla Post | old | machines, lightning | 1.05 s | A post that throws arcs. |
| Blast SMG | old | rapid, explosions | 0.58 s | A quarter of its rounds explode. |
| Magnum | old | precision, explosions | 1.3 s | What it kills blows up. |
| Acid Squirter | old | poison, rapid | 0.8 s | Eats five points of armour with every splash. |
| Meat Tenderizer | old | heavy, tank | 1.28 s | Softens the shell for everybody. |
| Needle Pistol | new | bouncing, poison | 1.2 s | One bounce. Every hit has a 25% chance of a dose. |
| Combat Shotgun | old | bleed, regeneration | 1.3 s | Opens them up and heals off the bleeding. |
| Cornered Rat | old | regeneration, precision | 1.05 s | +100% below half health. |

### Items

| item | from | tier | copies | joins | what it does |
|---|---|---|---|---|---|
| Wet Wires | new | 2 | 1 | cold, lightning | Arcs deal 50% more to slowed enemies. **(code)** |
| Thermal Shock | new | 3 | 1 | fire, cold | Lighting a slowed enemy explodes on it for 8 damage in a 120 radius. **(code)** |
| Volatile Gas | new | 3 | 1 | poison, fire | A poisoned enemy that catches fire takes 2 damage for every dose, once every 3 s. **(code)** |
| Whetted Edge | new | 3 | 1 | precision, bleed | A critical hit causes 2 bleed |
| Overflowing Toxins | changed | 3 | 1 | poison, regeneration | +3% Poison Chance; +1 HP Regen for every 200 poisonings, up to +8 |
| Red Harvest | new | 3 | 1 | bleed, tank | You have +5 Armor against enemies that bleed. **(code)** |
| Hot Barrels | new | 2 | 2 | rapid, fire | One attack in 12 lights what it hits. **(code)** |
| Rubber Bullets | new | 2 | 1 | bouncing, heavy | A hit after a bounce knocks back twice as far. **(code)** |
| Live Wire | new | 3 | 1 | bouncing, lightning | Every bounce throws an arc at the nearest enemy: 2 damage + 50% Elemental Damage. **(code)** |
| Fresh Point | new | 3 | 1 | bouncing, piercing | Every bounce gives the shot one piercing back. **(code)** |
| Return Address | new | 4 | 1 | bouncing, explosions | The last hit of a shot that has bounced explodes for 6 damage in a 110 radius. **(code)** |
| Smart Turrets | new | 3 | 1 | machines, precision | Machines gain all your Crit Chance and aim at the strongest enemy in reach. **(code)** |
| Blast Plating | new | 3 | 1 | explosions, tank | Each hit you take: explode around you for 6 damage + 50% Armor. **(code)** |
| Pressure Cooker | new | 3 | 1 | regeneration, explosions | Every 3 HP healed: explode around you for 15 damage in a 200 radius. **(code)** |
| Burning Rubber | new | 3 | 1 | runner, fire | Leave a trail that lights whoever steps on it. **(code)** |
| Momentum | new | 3 | 1 | runner, heavy | +1 Melee Damage for every 5% of extra Movement Speed, up to +8. **(code)** |
| Iron Knuckles | new | 2 | 2 | fists, tank | +1 Melee Damage for every 4 Armor, up to +4 |
| Berserk Circuit | old | 3 | 2 | regeneration, rapid | +4% Attack Speed for every 10% of HP missing |
| Universal Doubler | old | 4 | 1 | every status | +10% Status Chance; 20% chance to apply x2 status stacks |
| Diverse Effect | old | 1 | any | every status | +15% damage to targets with 2+ statuses |

### Characters

| character | from | joins | what it does |
|---|---|---|---|
| Alchemist | changed | every status | +30% damage for every different status on the target. -40% damage to a target without any. **(code)** |
| Trapper | new | cold, machines | Machines slow what they hit. -30% damage of everything held in the hand. **(code)** |
| Sapper | new | explosions, runner | Leaves a mine behind for every 25 steps: 12 damage in a 130 radius. Weapons deal 30% less. **(code)** |
| Vampire | new | bleed, regeneration | Loses 1 HP every 5 s. Every third kill of a bleeding enemy heals 1. **(code)** |
| Gunsmith | new | rapid, precision | Attack Speed above +50% turns into Crit Chance, half for half. **(code)** |
| Lightning Rod | new | tank, lightning | Each hit taken throws an arc at the 4 nearest enemies: 4 damage + 100% Elemental Damage. +4 Armor, -30% damage. |
| Daredevil | changed | fists, regeneration | +8% damage for every 10% of HP missing. Healing stops at 70% of max HP. **(code)** |
| Banker | old | scrap | -25% Currency Gain; 25% interest on scrap held after each wave (max 40). |

---

## Slots

25 on the map. `ground` stays EMPTY on purpose: nothing worn can stand there without sliding or floating, which the user turned down. In brackets: what the game has already.

| slot | items | together |
|---|---|---|
| crown | Tin Bucket 1, Dry Grass 2, Storm Crown 5 | 3 |
| rear_corner | Drip Feed 1, Grounding Rod 3 (Tracking Chip, Clean Exit) | 4 |
| front_corner | Soldering Iron 1, Short Fuse 1 (Tracking Chip, Waxed Rounds) | 4 |
| top_cover | Hot Coil 1, Frost Core 4, Assembly Line 5 | 3 |
| forehead | Coin Slot 1, Direct Hit 2 (Dead End) | 3 |
| temple | Sharp Blade 1, Domino 3, Overflow Valve 3 (Mirror Hull) | 4 |
| near_eye | Glass Eye 1, Close Quarters 2, Compound Interest 4 | 3 |
| far_eye | Spotting Scope 2 (Homing Core) | 2 |
| visor | Second Skin 3, Black Ice 3, Terminal Dose 4 | 3 |
| lower_face | Flash Point 3, Plague Vector 3, Feeding Frenzy 4 | 3 |
| side_panel_head | Frost Vent 2, Bounty Board 2, Chain Detonator 3, Conductor 4 | 4 |
| back_of_head | Nano Paste 2, Oil Can 2, Exit Wound 3 | 3 |
| neck | Damp Rag 1, Hollow Points 4, One-Two 4 (Spare Spring) | 4 |
| shoulder_top | Hydraulic Arm 2, Blueprint 4, Overkill 5 | 3 |
| chest_plate | Pacemaker 2, Thorn Matrix 3, Mirror Plating 4, Golden Heart 5 | 4 |
| core | Spare Parts 1, Pyrojoy 3, Investor's Ledger 3, Stim Pump 4 | 4 |
| side_panel_torso | Whetstone 1, Leaky Canister 1, Flywheel 3 | 3 |
| waist | Tow Cable 3, Title Belt 5 (Ricochet Kit, Railgun Coil) | 4 |
| hands | Hand Wraps 1 | 1 |
| leg_links | Weak Knees 2, Scrap Shrapnel 2, Sprint Spikes 2, Follow-Through 4 | 4 |
| feet | Rubber Treads 1, Static Soles 2, Immovable 5 | 3 |
| back | Dead Weight 5, Firestorm 5, Absolute Zero 5, Concentrate 5, Open Veins 5, Living Battery 5, Slipstream 5 | 7 |
| behind_head | Arterial Spray 3, Juggernaut Frame 4, Singularity Core 5 (Mirror Hull) | 4 |
| above_head | Aftershock 4 (Return Stroke), both on a mast seated in the lid | 2 |

- No build has two items on one slot. The back is the fullest, but all seven are legendaries, and a run rarely holds two.
- Best three to animate first: the fan (Absolute Zero), the wings (Slipstream), the flywheel. All three only turn or swing one part.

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

1. **Precision**: a handful of lines on top of the piercing fields.
2. **Heavy blows**: brings the amplifier.
3. **Fists**: nearly all data.
4. **Fire**: `share` reaches blasts here; needed by six later builds.
5. **Cold**: small, uses the same breath and patch.
6. **Poison**: brings the passing on of stacks.
7. **Bleed**: then needs no code of its own.
8. **Explosions**: blasts are right by now.
9. **Lightning**: the pause between shocks, then its second user Black Ice can be switched on.
10. **Tank**, 11. **Runner**, 12. **Scrap**: data only, but for the Grudge Hammer. Good to fill in whenever code is stuck.
13. **Regeneration**: needs the amplifier and `also` in blasts.
14. **Machines**: two stats and most new behaviour. Then the bridges.

Black Ice waits for step 9 or brings the shock pause forward.
