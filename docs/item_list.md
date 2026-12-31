# Item list

The 198 passive items, worded as the shop words them. **Bold** ones are settled for a build
and live in `content/items/`; the rest wait in `content/old/items/`. When an item
changes, change its row in the same commit.

A bundle of stat lines is a `.tres` and no code. A behaviour is one of the classes in
`core/effects/library/`; they cover families ("on X, do Y"), so look there before writing
a new one. Damage lands in whole points and the weakest enemies have 2 HP, so +1 damage on
a fast weapon is a lot.

A player has 20 Max HP and is hit for 1 to 3, so:

- +1 Max HP is 5% of a bar. Tier 1 gives +2 or +3, no item more than +9,
  but for Golden Heart with up to +10 while 300 scrap is held.
- One point of HP Regen heals 1 HP every 20 seconds.
- A rack of six lands about ten hits a second, so 1% Lifesteal is about 6 HP a wave. No item
  gives more.
- A heal is 1 HP, and what matters is how rarely it comes.
- "Hits on you deal 1 less" does nothing to a hit for 1 and halves a 2. Use Armor instead.

`worn` is what the robot wears for it, drawn by `output/robot_items/draw.cjs`; see the
[art guide](art_guide.md#what-an-item-looks-like). Empty is an item that shows nowhere.

`max_copies` limits how many one player may hold; at the limit the item leaves their shop until
they sell one. 0, the default, is no limit.

`tags` names the classes of the build an item belongs to: `bouncy` for Spare Spring, Tracking
Chip, Mirror Hull, Homing Core and Ricochet Kit, `piercing` for Waxed Rounds, Railgun Coil,
Clean Exit, Dead End and Return Stroke, `precision` for Glass Eye, Spotting Scope, Exit Wound,
Hollow Points and Overkill, `heavy` for Whetstone, Hydraulic Arm, Domino, Follow-Through and Dead
Weight, `fist` for Hand Wraps, Close Quarters, Second Skin, One-Two and Title Belt,
`fire` for Hot Coil, Dry Grass, Flash Point, Pyrojoy and Firestorm,
`cold` for Damp Rag, Frost Vent, Black Ice, Frost Core and Absolute Zero,
`chemical` for Leaky Canister, Weak Knees, Plague Vector, Terminal Dose and Concentrate,
`bloody` for Sharp Blade, Pacemaker, Arterial Spray, Feeding Frenzy and Open Veins,
`explosive` for Short Fuse, Direct Hit, Chain Detonator, Aftershock and Singularity Core,
`elemental` for Soldering Iron, Static Soles, Grounding Rod, Conductor and Storm Crown,
`guard` for Tin Bucket, Scrap Shrapnel, Thorn Matrix, Juggernaut Frame and Immovable,
`swift` for Rubber Treads, Sprint Spikes, Flywheel, Mirror Plating and Slipstream,
`medical` for Drip Feed, Nano Paste, Overflow Valve, Stim Pump and Living Battery,
`machine` for Spare Parts, Oil Can, Tow Cable, Blueprint and Assembly Line. A bridge carries the
classes of both its builds, and some items of a build carry the class of another one that has use
for them: see [builds.md](builds.md#17-bridges).
The shop offers it more often to whoever holds weapons of that class, the best held one when there
are several, and its card names the classes. Items for anybody ([builds.md](builds.md#18-for-anybody)), most of the scrap build, which has
no weapons, and all that wait in `old/` have none.

| tier | items | weight on wave 1 | change per wave |
|---|---|---|---|
| 1 common | 42 | 100 | -3 |
| 2 uncommon | 54 | 24 | +1 |
| 3 rare | 53 | 4 | +1.2 |
| 4 epic | 27 | 0 | +0.9 |
| 5 legendary | 22 | -3 | +0.35 |

A weight at or below zero means "not yet": legendaries start to appear on wave 10. Weapons
have four tiers and never roll the fifth.

## Tier 1 - common

| item | price | what it does |
|---|---|---|
| **Scrap Plating** | 12 | +2 Max HP |
| **Whetstone** | 14 | +1 Melee Damage |
| **Machined Sights** | 15 | +1 Ranged Damage; -20% Spread Angle |
| **Soldering Iron** | 14 | +1 Elemental Damage |
| **Sharp Blade** | 16 | Hits have a 10% base chance to cause 1 bleed |
| Serrated Rounds | 18 | +10% Bleed Chance; Hits have a 25% base chance to cause 1 bleed |
| Incendiary Rounds | 18 | +10% Burn Chance; Hits have a 15% base chance to cause 1 burn |
| **Leaky Canister** | 18 | Hits have a 3% base chance to cause 1 poison |
| **Damp Rag** | 14 | Hits have a 10% base chance to cause 1 slow |
| Blood Container | 18 | +1 Bleed Damage; -1 Melee Damage; -1 Ranged Damage |
| **Hot Coil** | 18 | +1 Burn Damage; -1 Max HP |
| Loose Bolts | 15 | +5% Attack Speed |
| **Overclock Chip** | 16 | +6% Attack Speed; -1 Max HP |
| **Rubber Treads** | 12 | +3% Movement Speed |
| Light Frame | 13 | +6% Movement Speed; -1 Max HP |
| Ballast | 14 | +3 Max HP; -3% Movement Speed |
| **Bent Antenna** | 12 | +40 Range |
| **Tin Bucket** | 14 | +1 Armor |
| **Drip Feed** | 14 | +1 HP Regen |
| **Glass Eye** | 14 | +3% Crit Chance |
| Cracked Lens | 15 | +8% Crit Chance; -30 Range |
| **Coin Slot** | 16 | +5% Currency Gain |
| **Fridge Magnet** | 10 | +50 Pickup Range |
| **Short Fuse** | 12 | +10% Area Size |
| Spiked Bumper | 14 | Each hit you take: deal 4 damage to the enemy |
| **Duct Tape** | 14 | Every 60 scrap pickups: heal 1 HP (up to 3 heals per wave) |
| **First Aid Kit** | 14 | Every 6 hits you take: heal 1 HP |
| **Lunch Money** | 16 | Each wave survived: +4 scrap |
| **Coupon Book** | 18 | The first reroll of a visit is free |
| Thrift Manual | 20 | Items cost 5% less |
| Recycling Bin | 12 | Each sale: +3 scrap |
| Warm Engine | 15 | +8% Attack Speed after moving for 2s |
| Steady Base | 15 | +10% Crit Chance after standing still for 1s |
| Bravado | 16 | +1 Armor for every 3 enemies within 220, up to +4 Armor |
| Pedometer | 16 | +1% Attack Speed for every 15 steps this wave, up to +12% Attack Speed |
| Tally Marks | 16 | +1% Crit Chance for every 15 kills this wave, up to +10% Crit Chance |
| Fresh Paint | 15 | +6% Dodge after 5s without being hurt |
| Opening Statement | 15 | +20% damage to unhurt enemies |
| **Spare Spring** | 14 | +1 Max HP; +3% Free Bounce |
| **Hand Wraps** | 16 | Each hit: +1 Melee Damage for 2s, up to 2 times |
| **Waxed Rounds** | 16 | +1 damage to enemies behind the first |
| **Spare Parts** | 14 | +2 Engineering |

## Tier 2 - uncommon

| item | price | what it does |
|---|---|---|
| Barbed Edge | 32 | +15% Bleed Chance; Hits have a 35% base chance to cause 1 bleed |
| Tinderbox | 32 | +15% Burn Chance; Hits have a 20% base chance to cause 1 burn |
| Riot Shield | 28 | +3 Armor; -4% Movement Speed |
| Turbo Springs | 30 | +6% Movement Speed; +4 scrap at the end of a wave |
| Cold Fire | 28 | +40% Burn Rate; +30% Burn Spread Radius; +1 Burn Spread Targets |
| Internal Furnace | 32 | +2 Burn Damage; +25% Burn Spread Radius |
| Green Sandwich | 28 | +2% Poison Chance; 2% chance to heal 1 HP when hitting an enemy with poison |
| **Pacemaker** | 26 | +15% Bleed Rate |
| Shaped Charge | 32 | +20% Area Size; +2 Elemental Damage |
| **Long Barrel** | 30 | +1 Ranged Damage; +70 Range |
| **Hydraulic Arm** | 30 | +3 Melee Damage; -4% Attack Speed |
| **Belt Feed** | 30 | +8% Attack Speed |
| **Reinforced Chassis** | 28 | +4 Max HP |
| **Gyroscope** | 28 | +5% Dodge |
| Targeting Module | 30 | +8% Crit Chance |
| Capacitor | 28 | +2 Elemental Damage |
| **Nano Paste** | 30 | +2 HP Regen |
| **Leech Wire** | 32 | +0.5% Lifesteal |
| Golden Gear | 36 | +10% Currency Gain |
| Adrenal Injector | 34 | Each kill: +3% Attack Speed for 3s, up to 5 times |
| Bull Bar | 30 | +2 Melee Damage after moving for 1.5s |
| Sniper Nest | 32 | +25% Ranged Damage after standing still for 1s |
| Last Stand | 28 | +5 Armor while below 50% HP |
| Piggy Bank | 36 | Each wave survived: 10% interest on scrap held (max 10 before Currency Gain) |
| Tip Jar | 28 | Each scrap you collect, 6% chance: +2 scrap |
| Finishing Move | 30 | +35% damage to enemies below 40% HP |
| **Close Quarters** | 30 | +15% damage to enemies within 200 |
| **Spotting Scope** | 28 | +10% damage to enemies beyond 350 |
| Can Opener | 32 | Ignores 35% of armor on armored enemies |
| **Crash Pad** | 28 | Blocks the first 3 hits of a wave |
| Coiled Spring | 30 | +3% Dodge; Each dodge: +20% Attack Speed for 4s |
| **Scrap Shrapnel** | 30 | Each hit you take: explode around you for 5 damage in a 140 radius |
| Crowd Control | 34 | +1% Attack Speed for every 5 living enemies, up to +15% Attack Speed |
| Empty Holster | 28 | +6% Attack Speed for every empty weapon slot |
| Gunner Manual | 30 | +2% Crit Chance for every Gun weapon |
| Butcher Manual | 30 | +1 Melee Damage for every 2 Blade weapons |
| Field Medic | 30 | Each kill, 2% chance: heal 1 HP |
| **Frost Vent** | 30 | Every 4s: put 1 slow on enemies within 220 |
| Loyalty Card | 28 | Each purchase: +2 scrap |
| **Training Dummy** | 36 | Each wave survived: +1 Max HP for good, up to 6 times |
| **Static Soles** | 30 | Every 10 steps: deal 3 damage + 50% Elemental Damage to the 2 nearest enemies |
| **Tracking Chip** | 30 | +25% Bounce Homing |
| **Railgun Coil** | 32 | +1 Piercing; -8% damage |
| **Dry Grass** | 30 | +1 Burn Spread Targets |
| **Weak Knees** | 30 | +5 Armor against enemies with poison |
| **Direct Hit** | 28 | +25% damage to the enemy nearest the centre of an explosion |
| **Sprint Spikes** | 28 | +2% Dodge; Each dodge: +12% Attack Speed for 3s |
| **Bounty Board** | 30 | Every 30 kills: +2 scrap |
| **Oil Can** | 30 | +5% Machine Attack Speed |
| **Iron Gauntlet** | 30 | +1 Melee Damage for every 3 Armor, up to +3 Melee Damage |
| **Battering Ram** | 30 | +1 Melee Damage for every 2s on the move, up to +3 Melee Damage |
| **Ice Pack** | 30 | Each hit you take: put 1 slow on enemies within 150 |
| **Butcher's Apron** | 30 | +5 Armor against enemies with bleed |
| **Diverse Effect** | 28 | +20% damage to enemies with 2+ statuses |

## Tier 3 - rare

| item | price | what it does |
|---|---|---|
| Bloodstone | 58 | +1% Lifesteal; -10% Max HP |
| Fuel | 55 | +5% Burn Chance; +25% damage to enemies with burn |
| Lucky Charm | 58 | +10% Crit Chance; +5% Currency Gain |
| Molten Core | 60 | +2 Burn Damage; +1 Max HP for every 2000 burn damage dealt |
| **Overflowing Toxins** | 62 | +2% Poison Chance; +1 HP Regen for every 200 enemies poisoned for the first time, up to +4 HP Regen |
| **Pyrojoy** | 60 | +1% Attack Speed for every enemy with burn, up to +15% Attack Speed |
| **Chain Detonator** | 62 | Each kill, 25% chance: explode on the target for 3 damage in a 110 radius |
| Heavy Press | 58 | +4 Melee Damage; -6% Attack Speed |
| Gatling Motor | 62 | +18% Attack Speed; +20% Spread Angle |
| **Titan Plate** | 60 | +5 Armor; -5% Movement Speed |
| Plasma Cell | 58 | +4 Elemental Damage |
| Phase Shifter | 62 | +10% Dodge; -2 Max HP |
| Surgeon Kit | 58 | +4 HP Regen |
| **Magnum Load** | 62 | +3 Ranged Damage; -5% Attack Speed |
| Critical Mass | 60 | +4% Crit Chance; +30% damage on critical hits |
| Fifth Round | 60 | One attack in 5 deals x2 damage |
| Grudge Engine | 56 | Each hit you take: +5% Attack Speed for the wave, up to 8 times |
| Berserk Circuit | 62 | +4% Attack Speed for every 10% of HP missing |
| **Flywheel** | 60 | +2% Attack Speed for every 1s on the move, up to +12% Attack Speed |
| Bunker Mode | 58 | +2 Armor for every 1s standing still, up to +10 Armor |
| **Investor's Ledger** | 60 | +1% Attack Speed for every 15 scrap held, up to +12% Attack Speed |
| Trophy Rack | 62 | +1% Attack Speed for every 10 kills this wave, up to +25% Attack Speed |
| Arc Lamp | 62 | Every 3s: deal 6 damage + 100% Elemental Damage to the 3 nearest enemies |
| **Emergency Shield** | 66 | Blocks one hit every 12s |
| Specialist Badge | 56 | +3% Attack Speed for every different weapon |
| **Plague Vector** | 58 | An enemy you kill hands 50% of its poison, up to 5, to the nearest within 200 |
| **Thorn Matrix** | 58 | +1 Armor; Each hit you take: deal 4 damage + 50% Armor to the enemy |
| **Growth Serum** | 72 | Each wave survived: gain 1 at random: +1 Ranged Damage, +1 Melee Damage, +1 Elemental Damage, +1 Max HP, +1 Armor, +3% Attack Speed, +2% Crit Chance |
| **Silver Tongue** | 62 | Items cost 10% less |
| **Display Case** | 64 | +1 Shop Slots |
| Open Season | 54 | +5% Currency Gain; +15% enemies |
| Quiet Night | 58 | -12% enemies |
| Acid Rounds | 60 | Ignores 40% of armor |
| Scar Tissue | 60 | +2 Max HP; +2 Armor |
| **Mirror Hull** | 64 | Your bouncing shots can also bounce off you, at no cost in bounces |
| **Homing Core** | 62 | +100% Bounce Homing; -1% Lifesteal; -3 Armor |
| **Clean Exit** | 62 | An enemy your projectile kills does not use up its piercing |
| **Dead End** | 60 | +10% damage to the first enemy a shot hits for every piercing it has, up to +50% |
| **Second Skin** | 60 | +1 Armor for every enemy within 200, up to +5 Armor |
| **Domino** | 60 | Whoever a melee blow hits falls on the nearest enemy behind them for 50% of the blow |
| **Exit Wound** | 60 | A critical shot goes through one more enemy |
| **Flash Point** | 60 | +1 Burn Max Stacks |
| **Black Ice** | 60 | Hits on enemies with slow have a 5% base chance to cause 1 shock |
| **Arterial Spray** | 58 | An enemy you kill hands 50% of its bleed, up to 5, to the nearest within 200 |
| **Grounding Rod** | 58 | Ignores 100% of armor with arcs of lightning |
| **Overflow Valve** | 54 | Healing at full health still counts as a heal |
| **Tow Cable** | 54 | +90 Machine Follow Speed |
| **Fresh Point** | 60 | Every bounce gives the shot 1 piercing |
| **Straight Razor** | 58 | Critical hits cause 2 bleed |
| **Spark Plug** | 60 | Each critical hit: deal 3 damage + 40% Elemental Damage to the 2 nearest enemies |
| **Road Flares** | 58 | Every 12 steps: put 1 burn on enemies within 250 |
| **Pressure Cooker** | 60 | Every 3 heals: explode around you for 12 damage in a 180 radius |
| **Parking Meter** | 58 | +1 Engineering for every 40 scrap held, up to +4 Engineering |

## Tier 4 - epic

| item | price | what it does |
|---|---|---|
| Reactor Core | 110 | +20% Attack Speed; +3 Max HP |
| **Universal Doubler** | 105 | 25% chance to apply x2 status stacks |
| **Extra Arm** | 130 | +1 Weapon Slots; -2 Max HP |
| Vampire Engine | 108 | +1% Lifesteal; Every 40 kills: heal 1 HP |
| **Spare Core** | 120 | Survives a killing blow with 40% HP, once a run |
| War Drum | 110 | Each kill: +1% Attack Speed for the wave, up to 35 times |
| **Glass Cannon** | 105 | +30% Melee Damage; +30% Ranged Damage; +30% Elemental Damage; -25% Max HP |
| **Juggernaut Frame** | 112 | +6 Max HP; +3 Armor; -6% Movement Speed |
| Perpetual Motion | 112 | Every 120 steps: +1% Attack Speed for good, up to 40 times |
| Storm Coil | 115 | Every 10 attacks: deal 8 damage + 100% Elemental Damage to the 4 nearest enemies |
| **Compound Interest** | 100 | Each wave survived: 10% interest on scrap held (max 20 before Currency Gain) |
| Trophy Hunter | 108 | Every 250 kills: +1 Max HP for good |
| **Mirror Plating** | 108 | +5% Dodge; Each dodge: explode around you for 10 damage in a 150 radius |
| **Big Game License** | 110 | +20% damage to enemies with 25+ max HP |
| Cluster Charge | 112 | +10% Area Size; Each kill, 20% chance: explode on the target for 8 damage in a 170 radius |
| **One-Two** | 106 | One attack in 4 deals x2 damage |
| **Follow-Through** | 104 | A melee blow that kills: the pause before the next one is 33% shorter |
| **Hollow Points** | 100 | +0.25 Crit Multiplier |
| **Black Market Pass** | 100 | +50% odds of tier 4 and above in the shop |
| Overtime Clause | 106 | +6% Attack Speed for every 10s of the wave |
| **Frost Core** | 106 | +15% damage to enemies with slow |
| **Stim Pump** | 104 | +2 HP Regen; Each heal: +10% Attack Speed for 5s |
| **Terminal Dose** | 106 | +30% Poison Rate |
| **Feeding Frenzy** | 106 | 1% chance to heal 1 HP when hitting an enemy with bleed |
| **Aftershock** | 108 | Explosions of your weapons go off again after 0.5s for 50% of the damage |
| **Conductor** | 108 | +1 Arc Targets |
| **Blueprint** | 110 | +1 Machine Count |

## Tier 5 - legendary

| item | price | what it does |
|---|---|---|
| **Ricochet Kit** | 200 | +1 Bouncing; -35% damage |
| **Singularity Core** | 200 | +15% Area Size; Every 15 kills: explode on the target for 20 damage in a 220 radius |
| Infinite Magazine | 210 | +1 Piercing; One attack in 4 deals x3 damage |
| **Phoenix Drive** | 220 | Survives a killing blow with 50% HP, once a wave |
| Swarm Engine | 200 | +1% Attack Speed for every living enemy, up to +80% Attack Speed |
| **Golden Heart** | 190 | +10% Currency Gain; +1 Max HP for every 30 scrap held, up to +10 Max HP |
| Living Metal | 220 | Each wave survived: +1 Ranged Damage for good; Each wave survived: +1 Melee Damage for good; Each wave survived: +1 Elemental Damage for good |
| **Storm Crown** | 210 | +2 Elemental Damage; Every 1.5s: deal 8 damage + 60% Elemental Damage to the 4 nearest enemies |
| Paradox Battery | 210 | Blocks one hit every 4s, Hits on you deal 1 less |
| **Arsenal Harness** | 220 | +2 Weapon Slots |
| **Return Stroke** | 200 | At the end of its range a projectile turns back once and can hit everybody again; -20% damage |
| **Title Belt** | 200 | Every 10 hits: +1 Melee Damage for the wave, up to 8 times |
| **Dead Weight** | 200 | -15% Attack Speed; +50% damage on melee blows |
| **Overkill** | 200 | Damage a kill did not need goes to the nearest enemy within 250, up to 3 times |
| **Firestorm** | 200 | +4 Burn Spread Targets; +30% Burn Spread Radius; -25% damage |
| **Absolute Zero** | 200 | +50% Slow Power; -10% Movement Speed; Every 0.5s: put 1 slow on enemies within 250 |
| **Concentrate** | 200 | +1 Poison Damage; -25% damage |
| **Open Veins** | 200 | +10 Bleed Max Stacks; -3 Max HP |
| **Immovable** | 200 | +4 Armor; -15% Movement Speed; Hits on you deal 1 less |
| **Slipstream** | 200 | -5 Armor; +12% Dodge after moving for 1s; +15% Attack Speed after moving for 1s |
| **Living Battery** | 190 | Each heal: deal 12 damage + 100% HP Regen to the 2 nearest enemies |
| **Assembly Line** | 200 | +20% Machine Attack Speed; -25% Melee Damage; -25% Ranged Damage |

## What an item cannot do yet

- Give LUCK or HARVESTING: nothing reads those stats.
- Add projectiles: the count belongs to the weapon's `SpreadPattern`.
- Add knockback: weapons have it, there is no stat for it.
- Set down a turret or a drone: only a weapon does.
