# Character list

Prose before `.tres`, as CLAUDE.md requires - and before the select screen is
written, because the screen has to draw whatever a character turns out to be.

**Setting**: the players are box-shaped robots, the enemies are Factorio-style
bugs. A character is a CHASSIS: same box, different build.

---

## What a character already is

`CharacterData` exists and needs no new fields for anything below:

| field | what it says |
|---|---|
| `base_stats` | the chassis - MAX_HP, MOVEMENT_SPEED and whatever else it is born with |
| `starting_weapons` | granted through the same path a purchase takes, so it can be sold |
| `starting_items` | the same, and listing one twice grants two copies |
| `weapon_slots` | applied as a BASE modifier to WEAPON_SLOTS |
| `shop_slots` | the same, to SHOP_SLOTS; 0 means ShopData decides |
| `innate_effects` | abilities, the SAME type as item effects |

`innate_effects` is **declared and used by no authored character**, which is why
this list deliberately spends some of its roster on it. In this repo a path that
is built and unexercised has three times turned out to be quietly wrong.

### The authoring convention

Authoring eight characters must not mean eight independent decisions about how a
number is written down.

- **MAX_HP and MOVEMENT_SPEED are authored as BASE**, absolutely. They are what
  the chassis IS, so a character says `160`, not `+60`.
- **Everything else is a FLAT or PERCENT modifier**, so it lands in the same
  pool an item would land in and composes with items rather than replacing them.
- **A PERCENT on the holder reaches their weapons.** `-15%` RANGED_DAMAGE on a
  character whose own ranged damage is 0 still takes a sixth off the gun they
  are holding - that is what `WeaponModel.combined_stat` does now, and it is the
  only reason a damage penalty on a character means anything at all.

### The baseline

**Standard Unit is 100 HP and 440 speed**, which is exactly what
`test_character` already carries. Every character below is a delta from it, and
the deltas are written in the table so they can be compared at a glance rather
than reconstructed from eight files.

It is also the baseline in the ENGINE: `CharacterSet.baseline` names it, and the
select screen shows only the stats a chassis changes relative to it. That is why
the numbers in the table are the right way to think about a character - the
screen shows exactly this column and nothing else, and Standard Unit's panel
reads *no trades*. The long-term intent is that health and speed converge on one
frame, so that a character that moves either one is SAYING something.

### Rules the roster follows

**A character is a TRADE, not a bonus.** Every entry gives something up. A
roster of upside-only characters collapses into one correct pick, and the pick
is whichever number the current build happens to reward.

**No character is a tutorial for another.** Standard Unit exists as a control -
the thing every balance judgement is measured against - not as "the weak one you
graduate from".

**Two players may pick the same character.** Forbidding it invents rules nobody
asked for: what happens when the catalogue is smaller than the player count,
what happens when a player leaves and frees a pick, and what four players do
with two authored characters. "We both want the tank" is not a problem worth
code on a shared couch.

**A character starts with at most ONE weapon.** Six slots and a shop full of
weapons is where a build comes from; a character handing over three of them
spends the interesting decision before the run starts.

---

## The roster

61 characters. The first eight are the original roster, whose reasons are under
*The first eight*; the rest were written around one idea each - usually one
effect no other character has, and often a large minus to pay for it. Printed
from `content/characters/`.

| character | what it is | starts with |
|---|---|---|
| Standard Unit | 100 Max HP; 440 Movement Speed | Bolt Driver I |
| Riveter | 90 Max HP; 440 Movement Speed; +25% Attack Speed; -15% Ranged Damage | Rivet Repeater I |
| Bulwark | 165 Max HP; 360 Movement Speed; +6 Armor | Servo Fists I |
| Skirmisher | 70 Max HP; 520 Movement Speed; +20% Dodge; +1 Melee Damage | Circular Saw I |
| Bloodletter | 95 Max HP; 460 Movement Speed; +6% Lifesteal; +15% Bleed Chance; +1 Bleed Damage | Serrated Drill I |
| Furnace | 115 Max HP; 390 Movement Speed; +20% Burn Chance; +1 Burn Damage; -10% Attack Speed; Hits have a 30% base chance to cause 1 burn; +20% damage to targets with burn | Scatter Vent I |
| Prospector | 95 Max HP; 440 Movement Speed; +30% Currency Gain; -20% Ranged Damage | Bolt Driver I |
| Blood Bank | 220 Max HP; 410 Movement Speed; +0.5 HP Regen; -5% Crit Chance; Everything is paid for with Max HP | Hydraulic Shears I |
| Pathfinder | 90 Max HP; 460 Movement Speed; -20% Attack Speed; +5% Attack Speed for every 10 steps this wave, up to +80% Attack Speed | Bolt Driver I |
| Hoarder | 95 Max HP; 430 Movement Speed; -20% Ranged Damage; -20% Melee Damage; +1% Attack Speed for every 4 scrap held, up to +80% Attack Speed | Carom Pistol I |
| Turret | 120 Max HP; 340 Movement Speed; -25% Attack Speed; +15% Attack Speed for every 1s standing still, up to +120% Attack Speed | Rivet Repeater I |
| Daredevil | 85 Max HP; 450 Movement Speed; -0.5 HP Regen; +9% Attack Speed for every 10% of HP missing | Circular Saw I |
| Exterminator | 100 Max HP; 440 Movement Speed; -25% Melee Damage; -25% Ranged Damage; -25% Elemental Damage; Every 30 kills: +2% Ranged Damage for good; Every 30 kills: +2% Melee Damage for good | Bolt Driver I |
| Lone Gun | 100 Max HP; 450 Movement Speed; +100% Melee Damage; +100% Ranged Damage; +100% Elemental Damage; +100% Attack Speed | Rail Spike I |
| Arsenal | 100 Max HP; 420 Movement Speed; -35% Attack Speed; -10% Ranged Damage; -10% Melee Damage | Bolt Driver I |
| Shopkeeper | 90 Max HP; 430 Movement Speed; -20% Melee Damage; -20% Ranged Damage; -20% Elemental Damage; The first 2 rerolls of a visit are free | Servo Fists I |
| Pyromaniac | 90 Max HP; 450 Movement Speed; +15% Burn Chance; +1 Burn Damage; +2 Burn Spread Targets; Hits have a 45% base chance to cause 1 burn; +3% Attack Speed for every enemy with burn | Scatter Vent I |
| Toxicologist | 95 Max HP; 440 Movement Speed; +1 Poison Damage; -25% Ranged Damage; -25% Melee Damage; Hits have a 40% base chance to cause 1 poison | Needle Array I |
| Frostbite | 100 Max HP; 410 Movement Speed; +10% Slow Chance; -15% Attack Speed; Hits have a 35% base chance to cause 1 slow; +35% damage to targets with slow | Bolt Driver I |
| Tesla | 85 Max HP; 430 Movement Speed; +1 Elemental Damage; Every 1s: deal 4 damage + 100% Elemental Damage to the 3 nearest enemies | Needle Array I |
| Porcupine | 140 Max HP; 410 Movement Speed; +4 Armor; -15% Attack Speed; Each hit you take: deal 5 damage + 150% Armor to the enemy | Scatter Vent I |
| Phoenix | 45 Max HP; 450 Movement Speed; Survives a killing blow with 100% HP, once a wave | Hydraulic Shears I |
| Filament | 25 Max HP; 470 Movement Speed; +60% Melee Damage; +60% Ranged Damage; +60% Elemental Damage; Blocks the first 4 hits of a wave | Rail Spike I |
| Ghost | 60 Max HP; 470 Movement Speed; +40% Dodge; -10 Armor | Circular Saw I |
| Gambler | 90 Max HP; 440 Movement Speed; +15% Crit Chance; +0.5 Crit Multiplier; +100% odds of tier 3 and above in the shop; Items cost 25% more | Carom Pistol I |
| Banker | 90 Max HP; 430 Movement Speed; -25% Currency Gain; Each wave survived: 25% interest on scrap held (max 40) | Bolt Driver I |
| Swarm Caller | 110 Max HP; 440 Movement Speed; -10% Attack Speed; +35% enemies; +2% Attack Speed for every 3 living enemies, up to +80% Attack Speed | Pinball Launcher I |
| Hermit | 100 Max HP; 430 Movement Speed; +15% Currency Gain; -10% Attack Speed; -30% enemies | Slag Mortar I |
| Marksman | 80 Max HP; 430 Movement Speed; +150 Range; +50% damage to enemies beyond 400; -40% damage to enemies within 220 | Rail Spike I |
| Brawler | 130 Max HP; 460 Movement Speed; -40% Ranged Damage; +50% damage to enemies within 190 | Hydraulic Shears I |
| Headsman | 100 Max HP; 430 Movement Speed; -20% damage; +120% damage to enemies below 40% HP | Hydraulic Shears I |
| Ambusher | 90 Max HP; 450 Movement Speed; -15% Attack Speed; -25% damage; +140% damage to unhurt enemies | Hydraulic Shears I |
| Demolitionist | 95 Max HP; 420 Movement Speed; -20% Ranged Damage; +15% Area Size; Explodes on every kill for 3 damage in a 140 radius | Slag Mortar I |
| Scavenger | 75 Max HP; 460 Movement Speed; +60 Pickup Range; -10% Currency Gain; Every 8 scrap you collect: +1 Max HP for good | Bolt Driver I |
| Field Surgeon | 100 Max HP; 440 Movement Speed; +1 HP Regen; Each heal: +30% Attack Speed for 1.5s | Circular Saw I |
| Siphon | 70 Max HP; 440 Movement Speed; +10% Lifesteal; -5 Armor | Sanguine Sprayer I |
| Metronome | 100 Max HP; 430 Movement Speed; -15% Attack Speed; One attack in 4 deals x3 damage | Bolt Driver I |
| Auditor | 90 Max HP; 430 Movement Speed; +2% Attack Speed for every item, up to +120% Attack Speed | Carom Pistol I |
| Minimalist | 100 Max HP; 440 Movement Speed; +20% Attack Speed for every empty weapon slot; +4% Crit Chance for every empty weapon slot | Rivet Repeater I |
| Collector | 95 Max HP; 440 Movement Speed; -20% Attack Speed; +10% Attack Speed for every different weapon | Carom Pistol I |
| Gunslinger | 85 Max HP; 450 Movement Speed; -50% Melee Damage; +4% Crit Chance for every Gun weapon; +1 Ranged Damage for every 2 Gun weapons | Bolt Driver I |
| Butcher | 120 Max HP; 440 Movement Speed; -50% Ranged Damage; +1 Melee Damage for every Blade weapon | Circular Saw I |
| Berserker | 95 Max HP; 450 Movement Speed; -4 Armor; Each kill: +3% Attack Speed for 4s, up to 25 times | Serrated Drill I |
| Cockroach | 80 Max HP; 460 Movement Speed; +5% Dodge for every 3s without being hurt, up to +50% Dodge | Rivet Repeater I |
| Crash Dummy | 150 Max HP; 420 Movement Speed; -20% Attack Speed; Each hit you take: +8% Attack Speed for the wave, up to 12 times | Scatter Vent I |
| Marathoner | 80 Max HP; 480 Movement Speed; -25% Attack Speed; +10% Attack Speed for every 1s on the move, up to +80% Attack Speed | Rivet Repeater I |
| Late Shift | 110 Max HP; 430 Movement Speed; -30% Attack Speed; +8% Attack Speed for every 5s of the wave | Bolt Driver I |
| Prototype | 75 Max HP; 430 Movement Speed; -10% Melee Damage; -10% Ranged Damage; -10% Elemental Damage; Each wave survived: gain 1 at random: +1 Ranged Damage, +1 Melee Damage, +1 Elemental Damage, +5 Max HP, +1 Armor, +3% Attack Speed, +2% Crit Chance; Each wave survived: gain 1 at random: +1 Ranged Damage, +1 Melee Damage, +1 Elemental Damage, +5 Max HP, +1 Armor, +3% Attack Speed, +2% Crit Chance | Bolt Driver I |
| Mercenary | 100 Max HP; 440 Movement Speed; Every 8 kills: +1 scrap; Items cost 25% more | Bolt Driver I |
| Bargain Bin | 100 Max HP; 430 Movement Speed; Everything costs 25% less | Servo Fists I |
| Warden | 75 Max HP; 420 Movement Speed; Blocks one hit every 5s | Hydraulic Shears I |
| Colossus | 220 Max HP; 320 Movement Speed; -20% Attack Speed; +1 Melee Damage for every 20 Max HP, up to +40 Melee Damage | Hydraulic Shears I |
| Alchemist | 100 Max HP; 440 Movement Speed; +15% Status Chance; -15% Ranged Damage; -15% Melee Damage; Hits have a 25% base chance to cause 1 bleed; Hits have a 20% base chance to cause 1 burn; Hits have a 4% base chance to cause 1 poison; 30% chance to apply x2 status stacks | Needle Array I |
| Tin Soldier | 100 Max HP; 410 Movement Speed; +2 Armor; -15% Attack Speed; +3% Attack Speed for every 1 Armor, up to +120% Attack Speed | Bolt Driver I |
| Bullseye | 85 Max HP; 440 Movement Speed; +15% Crit Chance; -25% damage; +100% damage on critical hits | Rail Spike I |
| Drifter | 85 Max HP; 520 Movement Speed; -20% Attack Speed; Every 5 steps: deal 5 damage + 100% Elemental Damage to the 2 nearest enemies | Needle Array I |
| Tycoon | 65 Max HP; 420 Movement Speed; +10% Currency Gain; +1 Armor for every 10 scrap held, up to +20 Armor | Carom Pistol I |
| Matador | 85 Max HP; 460 Movement Speed; +15% Dodge; Each dodge: explode around you for 14 damage in a 210 radius | Scatter Vent I |
| Powder Keg | 140 Max HP; 400 Movement Speed; -15% Attack Speed; Each hit you take: explode around you for 14 damage in a 230 radius | Servo Fists I |
| Pawnbroker | 85 Max HP; 430 Movement Speed; Each sale: +5 scrap; Each sale: +2% Attack Speed for good, up to 40 times | Carom Pistol I |
| Loaded Dice | 80 Max HP; 440 Movement Speed; -10% Melee Damage; -10% Ranged Damage; -10% Elemental Damage; Each reroll: gain 1 at random: +2 Max HP, +1% Attack Speed, +1% Crit Chance, +10 Range; Rerolls cost 20% less | Pinball Launcher I |

---

## The first eight

As first written, in the old half-size units and before damage was rescaled;
the table above holds the numbers in the game. Deltas from 100 HP / 220 speed. Percentages are PERCENT modifiers, bare numbers
are FLAT.

| # | character | chassis | modifiers | starts with | costs |
|---|---|---|---|---|---|
| 1 | **Standard Unit** | 100 / 220 | - | Bolt Driver I | nothing |
| 2 | **Riveter** | 90 / 220 | ATTACK_SPEED +25%, RANGED_DAMAGE -15% | Rivet Repeater I | nothing |
| 3 | **Bulwark** | 165 / 165 | ARMOR +6, weapon_slots 5 | Servo Fists I | nothing |
| 4 | **Skirmisher** | 70 / 300 | DODGE +0.20, MELEE_DAMAGE +4 | Circular Saw I | nothing |
| 5 | **Bloodletter** | 95 / 230 | LIFESTEAL +0.06, BLEED_CHANCE +0.15, BLEED_DAMAGE +1 | Serrated Drill I | nothing |
| 6 | **Furnace** | 115 / 195 | BURN_CHANCE +0.20, BURN_DAMAGE +1, ATTACK_SPEED -10% | Scatter Vent I | two existing effects |
| 7 | **Prospector** | 95 / 220 | CURRENCY_GAIN +30%, SHOP_SLOTS +2, RANGED_DAMAGE -20% | Bolt Driver I | one stat read |
| 8 | **Blood Bank** | 220 / 205 | HP_REGEN +0.5, CRIT_CHANCE -0.05 | Hydraulic Shears I | one new effect class |

All eight are authored. The costs column is what each turned out to need, and
six of the eight needed nothing.

**1. Standard Unit** is `test_character` with its eight bleed items stripped -
those were debug scaffolding for the status system and are called out as
temporary in CLAUDE.md. It keeps the Bolt Driver, which the weapon list already
names as the starting weapon.

**2. Riveter** is the rapid build with the drawback the rapid weapons already
have written into them: a flat damage bonus is worth less per second when every
shot is small. Its `-15%` scales the gun, so it is a real cost rather than a
number in the sheet.

**3. Bulwark** is the armor formula made playable. At `armor / (armor + 15)`, 6
armor is 29% off every hit, and 165 HP behind it is another 65%. It gives up a
weapon slot, which is the only stat in the game that cannot be bought back
cheaply, and a quarter of its speed - the horde catches it, which is the whole
point of having armor at all.

**4. Skirmisher** starts at a third of the dodge cap and never gets hit by the
first bug through the door. 70 HP means two mistakes end it. It carries flat
MELEE_DAMAGE rather than a percent so its saw is worth swinging on wave one.

**5. Bloodletter** is the bleed character the four authored bleed items were
waiting for, and the reason `Serrated Drill` exists. Lifesteal only answers
HITS, so the drill (fast, melee, already bleeding everything) is the weapon that
makes the 6% mean anything.

**6. Furnace** is the first character with an ABILITY: *enemies that are burning
take 20% more damage from you*. That is `EffectDamageVersusStatus`, which
already exists and is already used by an item - so the ability costs a `.tres`
and nothing else. It is here specifically to walk `innate_effects` end to end.
It also lights them itself (30% a hit): its BURN_CHANCE did nothing until an item
brought a fire, and so did the ability.

**7. Prospector** buys its way through the run: a third more currency, two more
shop slots, and a fifth off its damage to pay for it. **CURRENCY_GAIN is not
read by anything today** - see below.

**8. Blood Bank** pays for EVERYTHING in MAX HP instead of currency - items and
weapons alike - at 0.3 HP per unit of price, which is why it is a 220 HP
chassis. It is the character the shop's stat-payment path was built for and
never given: `PriceEvent` carries `uses_stat_payment` and `pay_with_stat`,
`ShopManager` spends whichever is named, and no effect in
`core/effects/library` set either one. Only a test double did.

An earlier draft had it pay in blood for ITEMS only, so that its currency still
bought weapons. That was rejected: max HP is meant to BE this character's
currency, and a kind it could not buy with blood would be a kind it could barely
buy at all. The consequence is deliberate and worth knowing - **its currency now
pays for rerolls and nothing else**, because a reroll is priced by `ShopData`
and never goes through `CALCULATE_PRICE`. Making rerolls cost blood too is a
change in `ShopManager`, not in any content file.

The kind filter it no longer uses stayed on the effect class, because "weapons
cost 20% less" is the same sentence with a different subject and it is one
authored field rather than a second class.

---

## What the list exposes as missing in the engine

Six of the eight need no code at all, which is the same ratio the item list
produced and the reason the prose comes first.

1. **CURRENCY_GAIN was a dead stat** - metadata, a row in the stat sheet, and no
   reader anywhere, because `add_currency()` credited the raw amount. FIXED, in
   the one place currency enters the model, so no caller had to learn the stat
   exists and none of them can forget it either. It scales what is EARNED and
   never what is spent: the same call takes a negative amount when the shop
   charges, and a "+30% currency" stat that also inflated prices would be a
   curse wearing a bonus's name. The floor went onto the stat (-1.0) rather than
   into a clamp, so the sheet shows the number the arithmetic uses.

2. **Nothing drove `CALCULATE_PRICE` from content.** The pipeline existed, the
   shop honoured both a changed price and a stat payment, and the only things
   that had ever used either were two test doubles inside `core_test.gd`. FIXED
   by `EffectPriceModifier`: a price share, a kind filter, and an optional
   payment stat with its own rate. One class covers Blood Bank, every "items
   cost 20% less" item, and every future character that pays in something other
   than money - which is the bar this repo sets for writing an effect class at
   all. It knows nothing about characters: the same file works in an item, on a
   weapon, or on a weapon class threshold.

3. **The shop could not SAY what an offer is paid with.** Found by playing the
   first content that uses it: a Blood Bank player saw an item at 3 beside a
   weapon at 16 with nothing to distinguish blood from money. Every price
   now carries the icon of what it is paid in: a hex nut or the stat's own.

3. **A character has no portrait.** `EntityData.icon` exists and nothing draws
   it; the select screen will show a name and derived stat lines, exactly as the
   shop's card does. Not a gap in the engine, but it is the first screen
   that will look empty without art.

4. **Nothing distinguishes a character from an enemy in the shop's eyes.** Both
   are `EntityData`, both carry an unused `tier` and `base_price`. That is the
   deliberate trade written into CLAUDE.md and it costs nothing here - but it
   does mean the validator cannot tell a character file from an enemy file by
   type alone, only by which folder it is in and which class it declares.

---

## Open questions

**1. May a character start with a weapon a shop would never offer at wave one?**
Every starting weapon above is tier I and in the shop pool, so nothing here
tests it. A "starts with a tier III weapon and no shop for three waves" design
is expressible today and nobody has decided whether it should be.

**2. Does the roster want an unlock system?** Every character below is available
from the first launch. Brotato gates most of its roster behind wins, which is a
save-system feature and there is no save system. Deferred, deliberately: the
gate is one boolean per character once saving exists.

**3. Does the select screen want a filter?** The rack scrolls, so 61 characters
fit. Whether anybody can FIND one among them is a question for play.

Settled while writing this:

**Duplicate picks are allowed**, for the reasons under *Rules the roster
follows*.

**The default pick prefers a character nobody else is on.** With eight
characters and four players, the common case is four different chassis and
nobody has to press anything to get there. It is a DEFAULT, not a rule: the
second player may still cycle back onto the first player's pick.

**Selections live in `PlayerRoster`, beside the devices.** They are decided
before a run and re-decided between runs, which is the same argument that put
the roster in the lobby - and it is what makes a restart keep both who was
playing AND what they were playing.
