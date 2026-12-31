# Character list

The 69 characters. **Bold** ones are settled for a build and live in
`content/characters/`; the rest wait in `content/old/characters/`. When one changes, change its row in the same
commit.

## Rules

- **A character is a trade, not a bonus.** Every one gives something up. Standard Unit is
  the exception: it is the baseline, 20 Max HP and 440 Movement Speed, and the lobby shows
  only what differs from it.
- **Max HP is dear**: one point is 5% of the baseline. 5 to 44 today.
- **At most one starting weapon.** A build comes from the shop.
- **MAX_HP and MOVEMENT_SPEED are authored as BASE**, everything else as FLAT or PERCENT, so
  that it adds up with items. A PERCENT on the character scales the weapon in hand.
- **An ability is an ordinary effect** in `innate_effects`, the same type an item uses.
- `weapon_slots` is 6 and `shop_slots` 4 unless the character says otherwise.
- Two players may pick the same one.
- All of them are available from the start.

## The roster

| character | what it is | starts with |
|---|---|---|
| **Standard Unit** | 20 Max HP; 440 Movement Speed | Bolt Driver I |
| Riveter | 18 Max HP; 440 Movement Speed; +25% Attack Speed; -15% Ranged Damage | Rivet Repeater I |
| Bulwark | 33 Max HP; 360 Movement Speed; +6 Armor | Servo Fists I |
| Skirmisher | 14 Max HP; 520 Movement Speed; +20% Dodge; +1 Melee Damage | Circular Saw I |
| **Bloodletter** | 15 Max HP; 440 Movement Speed; Hits have a 30% base chance to cause 1 bleed; 0.5% chance to heal 1 HP when hitting an enemy with bleed | Glaive I |
| Furnace | 23 Max HP; 390 Movement Speed; +20% Burn Chance; -10% Attack Speed; +1 Burn Damage; Hits have a 30% base chance to cause 1 burn; +20% damage to enemies with burn | Scatter Vent I |
| Prospector | 19 Max HP; 440 Movement Speed; +30% Currency Gain; -20% Ranged Damage | Bolt Driver I |
| Blood Bank | 44 Max HP; 410 Movement Speed; +2 HP Regen; -5% Crit Chance; Everything is paid for with Max HP | Bayonet I |
| Pathfinder | 18 Max HP; 460 Movement Speed; -20% Attack Speed; +5% Attack Speed for every 10 steps this wave, up to +80% Attack Speed | Bolt Driver I |
| **Hoarder** | 20 Max HP; 440 Movement Speed; -20% Attack Speed; +1% Attack Speed for every 6 scrap held, up to +40% Attack Speed | Crossbow I |
| Turret | 24 Max HP; 340 Movement Speed; -25% Attack Speed; +15% Attack Speed for every 1s standing still, up to +120% Attack Speed | Rivet Repeater I |
| Daredevil | 17 Max HP; 450 Movement Speed; -2 HP Regen; +9% Attack Speed for every 10% of HP missing | Circular Saw I |
| Exterminator | 20 Max HP; 440 Movement Speed; -25% Melee Damage; -25% Ranged Damage; -25% Elemental Damage; Every 30 kills: +2% Ranged Damage for good; Every 30 kills: +2% Melee Damage for good | Bolt Driver I |
| **Lone Gun** | 20 Max HP; 440 Movement Speed; 1 weapon slot; +100% Melee Damage; +100% Ranged Damage; +100% Elemental Damage; +80% Attack Speed; +3 Piercing; Weapon Slots you collect count for nothing | Battle Rifle I |
| Arsenal | 20 Max HP; 420 Movement Speed; -35% Attack Speed; -10% Ranged Damage; -10% Melee Damage | Bolt Driver I |
| Shopkeeper | 18 Max HP; 430 Movement Speed; -20% Melee Damage; -20% Ranged Damage; -20% Elemental Damage; The first 2 rerolls of a visit are free | Servo Fists I |
| **Pyromaniac** | 20 Max HP; 440 Movement Speed; Hits cause 1 burn; -40% damage | Dragon Breath I |
| **Toxicologist** | 20 Max HP; 440 Movement Speed; Hits have a 20% base chance to cause 1 poison; -30% damage | Toxic Dart I |
| **Frostbite** | 20 Max HP; 440 Movement Speed; Hits have a 40% base chance to cause 1 slow; -25% damage; +60% damage to enemies with slow | Frost Sprayer I |
| **Tesla** | 20 Max HP; 440 Movement Speed; +1 Elemental Damage; -25% Melee Damage; -25% Ranged Damage; Every 1s: deal 4 damage + 60% Elemental Damage to the 3 nearest enemies | Tesla Rifle I |
| **Porcupine** | 20 Max HP; 440 Movement Speed; +3 Armor; -30% Melee Damage; -30% Ranged Damage; -30% Elemental Damage; Each hit you take: deal 4 damage + 50% Armor to the enemy | Shield Bash I |
| **Phoenix** | 10 Max HP; 440 Movement Speed; Survives a killing blow with 100% HP, once a wave | Machete I |
| Filament | 5 Max HP; 470 Movement Speed; +60% Melee Damage; +60% Ranged Damage; +60% Elemental Damage; Blocks the first 4 hits of a wave | Rail Spike I |
| Ghost | 12 Max HP; 470 Movement Speed; +40% Dodge; -10 Armor | Circular Saw I |
| Gambler | 18 Max HP; 440 Movement Speed; +15% Crit Chance; +0.5 Crit Multiplier; +100% odds of tier 3 and above in the shop; Items cost 25% more | Carom Pistol I |
| Banker | 18 Max HP; 430 Movement Speed; -25% Currency Gain; Each wave survived: 25% interest on scrap held (max 40 before Currency Gain) | Bolt Driver I |
| Swarm Caller | 22 Max HP; 440 Movement Speed; -10% Attack Speed; +35% enemies; +2% Attack Speed for every 3 living enemies, up to +80% Attack Speed | Carom Pistol I |
| Hermit | 20 Max HP; 430 Movement Speed; +15% Currency Gain; -10% Attack Speed; -30% enemies | Slag Mortar I |
| Marksman | 16 Max HP; 430 Movement Speed; +150 Range; +50% damage to enemies beyond 400; -40% damage to enemies within 220 | Rail Spike I |
| **Brawler** | 20 Max HP; 440 Movement Speed; -50% Ranged Damage; -50% Elemental Damage; Each hit: +1 Melee Damage for 2s, up to 3 times | Brass Knuckles I |
| Headsman | 20 Max HP; 430 Movement Speed; -20% damage; +120% damage to enemies below 40% HP | Bayonet I |
| Ambusher | 18 Max HP; 450 Movement Speed; -15% Attack Speed; -25% damage; +140% damage to unhurt enemies | Bayonet I |
| **Demolitionist** | 20 Max HP; 440 Movement Speed; +20% Area Size; -30% damage on hits that are not explosions | Slag Mortar I |
| Scavenger | 15 Max HP; 460 Movement Speed; +60 Pickup Range; -10% Currency Gain; Every 40 scrap pickups: +1 Max HP for good | Bolt Driver I |
| **Field Surgeon** | 15 Max HP; 440 Movement Speed; +2 HP Regen; HP Regen you collect counts 25% more; Lifesteal you collect counts for nothing | Suture Gun I |
| Siphon | 14 Max HP; 440 Movement Speed; +2.5% Lifesteal; -5 Armor | Combat Shotgun I |
| Metronome | 20 Max HP; 430 Movement Speed; -15% Attack Speed; One attack in 4 deals x3 damage | Bolt Driver I |
| Auditor | 18 Max HP; 430 Movement Speed; +2% Attack Speed for every item, up to +120% Attack Speed | Carom Pistol I |
| Minimalist | 20 Max HP; 440 Movement Speed; +20% Attack Speed for every empty weapon slot; +4% Crit Chance for every empty weapon slot | Rivet Repeater I |
| **Collector** | 20 Max HP; 440 Movement Speed; -20% Melee Damage; -20% Ranged Damage; -20% Elemental Damage; +8% of each for every different weapon, up to +48% | Bolt Driver I |
| Gunslinger | 17 Max HP; 450 Movement Speed; -50% Melee Damage; +4% Crit Chance for every Gun weapon; +1 Ranged Damage for every 2 Gun weapons | Bolt Driver I |
| Butcher | 24 Max HP; 440 Movement Speed; -50% Ranged Damage; +1 Melee Damage for every Blade weapon | Circular Saw I |
| Berserker | 19 Max HP; 450 Movement Speed; -4 Armor; Each kill: +3% Attack Speed for 4s, up to 25 times | Serrated Drill I |
| Cockroach | 16 Max HP; 460 Movement Speed; +5% Dodge for every 3s without being hurt, up to +50% Dodge | Rivet Repeater I |
| Crash Dummy | 30 Max HP; 420 Movement Speed; -20% Attack Speed; Each hit you take: +8% Attack Speed for the wave, up to 12 times | Scatter Vent I |
| **Marathoner** | 16 Max HP; 440 Movement Speed; -15% Attack Speed; +4% Attack Speed for every 1s on the move, up to +32% Attack Speed | Mine Layer I |
| Late Shift | 22 Max HP; 430 Movement Speed; -30% Attack Speed; +8% Attack Speed for every 5s of the wave | Bolt Driver I |
| **Prototype** | 18 Max HP; 440 Movement Speed; -10% Melee Damage; -10% Ranged Damage; -10% Elemental Damage; Each wave survived: gain 2 at random: +1 Ranged Damage, +1 Melee Damage, +1 Elemental Damage, +1 Max HP, +1 Armor, +3% Attack Speed, +2% Crit Chance | Bolt Driver I |
| Mercenary | 20 Max HP; 440 Movement Speed; Every 8 kills: +1 scrap; Items cost 25% more | Bolt Driver I |
| **Bargain Bin** | 20 Max HP; 440 Movement Speed; Everything costs 25% less; Nothing of tier 4 and above in the shop | Garden Fork I |
| Warden | 15 Max HP; 420 Movement Speed; Blocks one hit every 5s | Bayonet I |
| Colossus | 44 Max HP; 320 Movement Speed; -20% Attack Speed; +1 Melee Damage for every 4 Max HP, up to +40 Melee Damage | Bayonet I |
| **Alchemist** | 20 Max HP; 440 Movement Speed; Hits have a 20% base chance to cause 1 burn, slow, bleed or poison; +40% damage to enemies with 2+ statuses; -30% damage | Tri Core Cannon I |
| Tin Soldier | 20 Max HP; 410 Movement Speed; +2 Armor; -15% Attack Speed; +3% Attack Speed for every 1 Armor, up to +120% Attack Speed | Bolt Driver I |
| **Bullseye** | 20 Max HP; 440 Movement Speed; +10% Crit Chance; -30% damage on hits that are not critical; +30% damage on critical hits | Hand Cannon I |
| Drifter | 17 Max HP; 520 Movement Speed; -20% Attack Speed; Every 5 steps: deal 5 damage + 100% Elemental Damage to the 2 nearest enemies | Suppressed SMG I |
| **Tycoon** | 15 Max HP; 440 Movement Speed; +1 Armor for every 25 scrap held, up to +8 Armor | Shield Bash I |
| Matador | 17 Max HP; 460 Movement Speed; +15% Dodge; Each dodge: explode around you for 14 damage in a 210 radius | Scatter Vent I |
| Powder Keg | 28 Max HP; 400 Movement Speed; -15% Attack Speed; Each hit you take: explode around you for 14 damage in a 230 radius | Servo Fists I |
| Pawnbroker | 17 Max HP; 430 Movement Speed; Each sale: +5 scrap; Each sale: +2% Attack Speed for good, up to 40 times | Carom Pistol I |
| Loaded Dice | 16 Max HP; 440 Movement Speed; -10% Melee Damage; -10% Ranged Damage; -10% Elemental Damage; Each reroll: gain 1 at random: +1 Max HP, +1% Attack Speed, +1% Crit Chance, +10 Range; Rerolls cost 20% less | Carom Pistol I |
| **Bank Shot** | 20 Max HP; 440 Movement Speed; -50% damage before a bounce; +50% damage after a bounce | Carom Pistol I |
| **Pinball** | 20 Max HP; 440 Movement Speed; +1 Bouncing; -30% damage; Melee Damage, Ranged Damage and Elemental Damage you collect count 30% less | Carom Pistol I |
| **Skewer** | 20 Max HP; 440 Movement Speed; +2 Piercing; -40% damage to the first enemy a shot hits | Crossbow I |
| **Wrecker** | 20 Max HP; 440 Movement Speed; -50% Ranged Damage; -50% Elemental Damage; Melee Damage you collect counts 30% more | Baseball Bat I |
| **Foreman** | 20 Max HP; 440 Movement Speed; +1 Machine Count; -20% Machine Attack Speed; -40% Melee Damage; -40% Ranged Damage; -40% Elemental Damage | Mortar Nest I |
| **Trapper** | 20 Max HP; 440 Movement Speed; +1 Engineering; -40% Melee Damage; -40% Ranged Damage; -40% Elemental Damage; Hits have a 25% base chance to cause 1 slow | Mortar Nest I |
| **Sapper** | 20 Max HP; 440 Movement Speed; -30% Melee Damage; -30% Ranged Damage; -30% Elemental Damage; Every 12 steps: explode around you for 10 damage + 50% of Ranged Damage in a 130 radius, after 1s | Mine Layer I |
| **Lightning Rod** | 20 Max HP; 440 Movement Speed; +3 Armor; -25% Melee Damage; -25% Ranged Damage; Each hit you take: deal 5 damage + 100% Elemental Damage to the 3 nearest enemies | Cattle Prod I |
