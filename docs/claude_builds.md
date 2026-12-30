# Build proposals

Proposals for what comes after the builds and the bridges between them: the general pieces. **What is
described here is not in the game yet.** What goes into the game moves to [builds.md](builds.md)
and is deleted from here. Rapid fire is skipped for now. Every number is a starting value.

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
2. **A blast takes the weapon's `share`** of the holder's stat, and `also` by the same share as the weapon's damage.
3. **A status reads the whole stat**, not the weapon's share: +1 Elemental Damage is +1 on every tick of a fire.
4. **`cleave` above 1 is exponential.** Scythe Arm: 1.2^10 = 6 times. It gets a ceiling or loses it. `keep_pierce` and `keep_bounce` have one: a shot never grows past double (`ProjectileData.MOST_RETAINED`).
5. **`EffectBlast` on a kill has no guard against its own kills**, so it runs through a pack without end. `EffectBlastOnEvent` has one (`busy`).
6. **More copies of an `EffectApplyStatusOnHit`** are more stacks, and more chance for a status that has only one (slow, shock, burn). Items here give a base chance and no chance stat.
7. **`EffectDamageVersusStatus` counts hits only**, never the ticks of a status.
8. **`STATUS_CHANCE` is read by bleed, shock and corrode only.** The `elemental` class steps at 3 and 5 do nothing for fire and cold.
9. **Bleed and poison ticks are counted twice in DAMAGE_DEALT** (`damage_counter` is DAMAGE_DEALT and `apply_damage` adds it too). Harmless in play; bench "dealt" is too high for them.
10. The Siege Gun takes 40% of max health, 14 damage at 20 HP.
11. **A player has 20 HP** and is hit for 1, 2 or 3. +1 Max HP is 5% of a bar, no item gives more than +9. One point of HP Regen is 1 HP every 20 s. A rack of six lands about 10 hits a second, so 1% Lifesteal is about 6 HP a wave: no single source above 1%, and 1.5% for a character who lives on it.
12. **"Deals 1 less" does nothing to a hit for 1 and halves a hit for 2.** Protection is Armor: what it leaves over a whole point is a chance, so every point counts. An effect may add Armor against some attackers only, through `DamageEvent.armor` in TAKE_DAMAGE.

## Shared code, and which build brings it

| piece | first needed by | used again by |
|---|---|---|
| `DamageEvent.pierced` (enemies passed before this one) and `pierces_left` (-1 for what is no shot); conditions PIERCED, FIRST_HIT and NOT_CRITICAL in `EffectConditionalDamage`; a blow's shot straight ahead (`throw_ahead`) | in the game | |
| `DamageEvent.is_blow()`, struck by hand and no shot; condition MELEE_BLOW | in the game | |
| Condition NOT_BLAST and `DamageEvent.from_blast`; hook ON_BLAST | in the game | |
| `share` and `also` reach blasts (builder) | in the game | |
| `StatTypes` MACHINE_SPEED, MACHINE_COUNT and MACHINE_TOW; `WeaponModel.on_a_machine` | in the game | |
| `TargetWithoutStatus` selector; a ceiling on `EffectStatPerWorldCount` | in the game | |
| `EffectPassStatusOnKill` {status, share, most, radius}; `EffectArmorVersusStatus`; points for every stack in `EffectDamageVersusStatus` | in the game | |
| Shock cannot land again on the same enemy for 2 s after it ends (`StatusEffect.rest_time`); `EffectApplyStatusOnHit.required_status` | in the game | |
| ON_DAMAGE_TAKEN and ON_HEAL reach the effects of weapons held (`EntityModel._notify_with_weapons`); flat `buff` in the builder | in the game | |
| `EffectDampenStats` may also amplify (`share_gained`) | in the game | |

---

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

b = bridge, in the game; g = general, not yet. `ground` stays empty.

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
| Piercing x Bouncing | pierces are used first, then the shot bounces with a clean list | a bounce ends Return Stroke; watch Ricochet Kit with Skewer |
| Piercing x Overkill x crit | each enemy passed may start its own chain | Overkill's hits are `echoed`; three at most |
| Shock from three builds | six weapons hold a boss for ever | in the game: 2 s without shock after each |
| Living Battery x Lifesteal x Stim Pump | damage heals, healing deals damage | one step a heal (`busy`) |
| Golden Heart x Siege Gun x Juggernaut | one stat pays three times | caps of 10 HP, 40%, one copy |
| Attack Speed from Pyrojoy, Flywheel, Stim Pump, Marathoner | all add up, and speed multiplies every chance on hit | caps of 10 to 15% an item |

## Order

The builds and the bridges are in the game. The general pieces come next.
