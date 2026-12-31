# Builds

Notes on each way of playing, one section a build: how it should work, and ideas for its
weapons, items, characters and mechanics. Nothing here is in the game until its state says
so. The order of work is in [roadmap.md](roadmap.md).

States: **idea** (somebody said it), **agreed** (the user decided it), **in game**.

Every number here is a starting value, class steps included. They are all balanced together
later, by simulation and by playing. Settled content is in `content/`, everything older in
`content/old/`.

## Rules for every build

The user's, for everything designed from here on. **A number in them is an example that shows
the order of size, never a target.**

| about | rule |
|---|---|
| pace | An ordinary weapon attacks about once a second at the fastest. Fast ones are few, because they pile up statuses too easily. |
| numbers | Small ones, for damage and for health. Nobody starts with large damage; it grows with the run. |
| health | A player starts with about 20 HP. Enemies hit for 1, 2 or 3, and everything that gives or costs health follows from that. |
| melee | It hits everybody its motion covers, so it has piercing without a limit built in. It also has to come close, and has no mechanic such as bouncing. So it hits a LITTLE harder than a gun, no more. |
| enemies | They do not die in one hit in masses. A special one takes many: in Brotato with raised health, wave 5 has an enemy with about 150 HP against pistols that hit for 4 or 5. |
| no weapon | mows down everything at once. |
| growth | Clearing fast is earned: by a player who puts everything into damage and survives by dodging. |
| bonuses | Small numbers. A large one belongs to a legendary item. |
| weapons | Plain ideas first. No odd conditions, such as +50% damage to unhurt enemies. |
| items | Like the bouncing ones: a mechanic made for its build and not a strong general bonus. |
| shop | It leans towards the build a player is on. In the game: an item carries the class of its build, and among the items of its tier it is 50% likelier for each weapon of that class the player holds, +300% at most, so four times as likely with six. Counted for each player alone. A mixed rack changes little. How often it shows: [balance.md](balance.md#what-the-shop-offers). |
| bridges | Items, weapons and characters that join two builds are made last, once the builds exist. |
| slots | Items are spread over the slots of the robot, so that no slot is crowded and none is empty. |
| size | The rarer the item, the bigger it looks. The key item of a build may take the back. |
| movement | An item on the robot may be animated: a fan with three blades, mechanical wings. |

## 1. Bouncing

### How it should work

| point | state |
|---|---|
| A shot carries a number of bounces. | in game |
| Every hit with a bounce left picks a RANDOM enemy on the map, not the nearest. The shot may leave the crowd chasing the player and hit something far away. | in game |
| It flies there in a straight line. It does not home in. | in game |
| Every projectile in the game is the same kind of thing, whatever let it go, so every bouncing item works on all of them. | in game |
| Whoever gets in the way is hit instead, and the next bounce starts from there. | in game |
| One shot never hits the same enemy twice. | in game |
| With nobody left to pick, the shot still bounces: it flies off and out of the arena. | in game |
| The way it flies off then is random. | in game |
| If the target walks off, the shot flies on, leaves the arena and is gone. Bounces it had left are lost. | in game |
| Weapon range counts for the first flight only. After a bounce there is no range, so it may cross the whole arena. | in game |
| A bounce costs no damage: going to a random enemy is already its price. | in game |
| If that proves too strong, a small loss of about 10% a bounce. | idea |
| Built on guns. A melee weapon belongs here only if it lets go a bouncing shot. | agreed |

### Weapons

| rule | state |
|---|---|
| Settle now: how a weapon works, its bounces, slow or fast, what it grows with, its own effect, its classes. Exact numbers come later, with the balance of all guns. | agreed |
| Nothing shoots much faster than once a second. | agreed |
| No bouncing weapon grows with 100% of a stat, because every bounce earns the bonus again. Medium is about half to four fifths, low is less. | agreed |
| Every bouncing weapon starts with ONE bounce, and a higher tier adds none. More come from items. | agreed |
| Weapons are designed from scratch here. An old one stays only if it fits something below. | agreed |
| Clearing waves is easy, a boss is hard. That is the price of the build. | agreed |

| weapon | bounces | pace | grows with | its own effect | classes | state |
|---|---|---|---|---|---|---|
| Carom Pistol | 1 | a bit slower than one a second | Ranged, medium | none, the plain one | bouncy | in game |
| Lucky Break | 1 | one a second, a bit faster than the Carom Pistol | Ranged, low: 30% | a 20% chance that a bounce is not used up, +5% a tier, so 35% at tier IV | bouncy | in game |
| Roulette Cannon | 1 | slow, one in 1.5 s | Elemental, medium: 60% | a 33% chance on every hit to put ONE random status on the enemy: burn, slow or shock | bouncy, elemental | in game |
| Spike Knuckles | 1 | a bit slower than one a second | Melee, medium: 70%; the spike deals half of the blow | a melee weapon: every blow that lands, however many it hits, throws ONE spike at a random other enemy, and the spike bounces on to one more | bouncy, fist | in game |

The chance not to use up a bounce stops at 80%: with Side Mirrors and
Night Vision a shot at 100% would never end.

### Classes

| point | state |
|---|---|
| A class gives something at every count from two weapons up, not only at 3 and 6. | agreed |
| The bouncy class does not make other weapons bounce. | in game |
| Instead it gives more damage after a bounce: 2, 4, 6, 8, 10% at 2 to 6 weapons. | in game |
| From 3 weapons a hit has a 0.5% chance to heal 1 HP, no more at 6. No limit a second. It is about 3 HP a wave. | in game |
| That bonus works on hits after a bounce only and multiplies the finished hit. Classes are meant to be subtle. | in game |
| New class `fist`: a little armour and a little dodge. Work Gloves, Brass Knuckles, Combo Gloves and the Spike Knuckles carry it. | in game |
| Its steps: +2 Armor at 2, +3% Dodge at 3, +1 Armor at 4, +3% Dodge at 5, +2 Armor and +3% Dodge at 6. | in game |
| New class `elemental`, for the weapons that grow with Elemental Damage. | in game |
| Its steps: +1 Elemental Damage at 2, 4 and 6, +3% Status Chance at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Ricochet Kit | 5 | any | +1 Bouncing for the player, so for every weapon; -35% to ALL damage, melee too | in game |
| Side Mirrors | 3 | 1 | the player's bouncing shots may pick the player as the next target and bounce off them, at no cost in bounces | in game |
| Radar Dish | 2 | 2 | a bounce has a 25% chance to go to the nearest target instead of a random one | in game |
| Night Vision | 3 | 1 | every bounce goes to the nearest target; -1% Lifesteal, -3 Armor | in game |
| Spare Spring | 1 | any | +1 Max HP, and a 3% chance that a bounce is not used up | in game |

- "Nearest" is measured from where the shot has just hit, not from the player.
- With Side Mirrors the player is one more name in the draw: hardly ever picked in a crowd,
  always against a lone boss. Bouncing off them does no harm and lets the shot hit everybody
  again.
- **The combination**: Side Mirrors and Night Vision while standing next to a boss send a shot
  boss, player, boss. Taking both is what repairs the weak side of the build.

What each looks like on the robot: a belt of rubber balls (Ricochet Kit), a car's wing
mirrors (Side Mirrors), a radar dish on a corner of the head for each copy (Radar Dish), a
green eyepiece on a strap (Night Vision), the head on a spring (Spare Spring).

### Characters

| point | state |
|---|---|
| One pure character a build, two when they really play differently. | agreed |
| A character is designed WITHOUT a starting weapon: the player will choose it (see Mechanics). The lists of weapons are made later, with that screen. | agreed |

| character | what it does | state |
|---|---|---|
| Bank Shot | the first hit of a shot deals 50% damage, every hit after a bounce 150%. It does not keep growing. No other stats for now | in game |
| Pinball | +1 Bouncing for every weapon, shotguns too. The price: -30% to all damage, AND the Melee, Ranged and Elemental Damage they collect count 30% less, so 10 is worth 7 | in game |

### Mechanics

| point | state |
|---|---|
| A melee blow can let go a projectile. | in game |
| The player chooses the starting weapon after the character, in the lobby. For the whole game; today every character has one fixed weapon. | agreed |
| Each character has its own list to choose from, tier I weapons, generous: 6 to 10, fewer where the character is about one idea. | agreed |
| The choice is a grid of tiles in two parts with a heading each: Melee Weapons first, Ranged Weapons below. Whatever does not strike by hand counts as ranged. | agreed |
| That screen is made later, after a preview. With several players each gets their own part of the screen, as in the shop. | agreed |
| `LIFESTEAL` is the chance that a hit heals 1 HP, and no longer a share of the damage. | in game |
| Items with a limit of copies: at the limit an item no longer turns up in that player's shop. For the whole game, not only this build. `ItemData.max_copies`. | in game |

## 2. Piercing

One shot goes through the queue. The player runs so that the crowd strings out behind them,
turns and shoots along it: their path decides how many are hit.

### How it should work

| point | state |
|---|---|
| Piercing works for guns, for beams and for the bar of the Rebar Spear. A blow has none. | in game |
| A shot uses up its piercing first and only then bounces. | in game |
| The first enemy a shot hits is the first one only: nobody after it, after a bounce or on the way back counts as the first again. | in game |
| A shot that grows with every enemy it passes stops at double damage. | in game |
| A lone enemy is the weak side. Dead End repairs it, and Return Stroke hits a boss twice. | in game |

### Weapons

All five carry the class `piercing` and nothing else, and take 40 to 60% of their stat.

| weapon | piercing | pace | grows with | its own effect | state |
|---|---|---|---|---|---|
| Crossbow | 2 | a bit slower than one a second | Ranged 60% | none, the plain one | in game |
| Harpoon Gun | 3 | slow, one in 1.6 s | Ranged 50% | shoves back what it hits; loses nothing on the way through | in game |
| Anti Tank Rifle | 6 | slow, one in 1.7 s | Ranged 40% | each enemy passed makes the next hit 20% harder, up to double | in game |
| Coil Lance | 30, so everything | very slow, one in 2.2 s | Ranged 50% | charges for half a second | in game |
| Rebar Spear | 2, for its bar | one in 1.45 s | Melee 60% | a melee weapon: a blow that lands sends ONE bar straight ahead, 400 far, for half the damage | in game |

### Class

| point | state |
|---|---|
| +1 damage to enemies behind the first at 2, 4 and 6 weapons, +15 Range at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Waxed Rounds | 1 | any | +1 damage to enemies behind the first | in game |
| Railgun Coil | 2 | any | +1 Piercing for every weapon; hits deal 8% less, melee too | in game |
| Clean Exit | 3 | 1 | an enemy a projectile kills does not use up its piercing. A shot with none left still stops. Beams are left out | in game |
| Dead End | 3 | 1 | the first enemy a shot hits takes 10% more damage for every piercing the shot has, up to 50% | in game |
| Return Stroke | 5 | 1 | at the end of its range, or at the wall, a projectile turns back once with the piercing it has left and can hit everybody again; hits deal 20% less, melee too | in game |

- A shot that has turned ends where it was fired. It does not follow the player.
- Return Stroke works on whatever its range ends, rockets and shotguns too. It leaves alone
  grenades and mines, homing shots, fragments, beams, and a shot that has bounced.
- **The combination**: Return Stroke with the Coil Lance or the Anti Tank Rifle hits the queue
  on the way out and on the way back.

What each looks like on the robot: a wax candle (Waxed Rounds), a winding of copper wire
(Railgun Coil), a gun-cleaning rod (Clean Exit), a no through road sign (Dead End), a
weathervane that turns when shooting (Return Stroke).

### Characters

| character | what it does | state |
|---|---|---|
| Skewer | +2 Piercing for every weapon, shotguns too; the first enemy a shot hits takes 40% less | in game |

## 3. Precision

One enemy at a time, the dangerous one first, from far away. A rack of six long guns shoots
seldom, so every shot has to count.

### How it should work

| point | state |
|---|---|
| The rifles have no piercing. Hand Cannon has 1. | in game |
| Crits carry the build: the weapons have 10 to 25%, class, items and character add more. | in game |
| A crowd is the weak side. Hand Cannon, Exit Wound and Overkill repair it. | in game |

### Weapons

All five carry the class `precision` and nothing else.

| weapon | crit | pace | range | grows with | its own effect | state |
|---|---|---|---|---|---|---|
| Long Rifle | 25% | very slow, one in 2.2 s | 1000 | Ranged 100%: it hits one enemy | none, the big single shot | in game |
| Overwatch Rifle | 15% | slow, one in 1.6 s | 950 | Ranged 90% | shoots the farthest enemy | in game |
| Marksman Rifle | 10% | one in 1.1 s | 820 | Ranged 60% | each hit in a row on the same enemy 15% harder, up to 75%; aims at the toughest | in game |
| Hand Cannon | 25% | one in 1.4 s | 520 | Ranged 70% | none, the one for crowds: 1 piercing | in game |
| Bayonet | 25% | one in 1.4 s | a thrust, 210 | Melee 80% | none, a melee weapon | in game |

### Class

| point | state |
|---|---|
| +2% Crit Chance at 2 and 4 weapons, +3% at 6, +20 Range at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Glass Eye | 1 | any | +3% Crit Chance | in game |
| Spotting Scope | 2 | 2 | +10% damage to enemies beyond 350 | in game |
| Exit Wound | 3 | 1 | a critical shot goes through one more enemy. Beams and what a blow throws as well; the blow itself has no piercing | in game |
| Hollow Points | 4 | 1 | +0.25 Crit Multiplier: a crit is x2.5 | in game |
| Overkill | 5 | 1 | damage a kill did not need goes to the nearest enemy within 250, and what that one did not need to the next, 3 times at most | in game |

- Overkill passes on a finished number: only the armor of the next enemy still counts, no bonus
  comes twice. Blows and blasts pass it on too, status ticks do not. What it hits never starts
  another Overkill.
- Exit Wound gives its piercing to the whole shot, so all pellets of a shotgun have it.
- **The combination**: Long Rifle and Overkill. One heavy shot and up to three more bugs.

What each looks like on the robot: a glass eye with a blue iris (Glass Eye), a brass telescope
(Spotting Scope), a bent exhaust pipe (Exit Wound), a necklace of cartridges (Hollow Points), a
short ship's cannon on the shoulder (Overkill).

### Characters

| character | what it does | state |
|---|---|---|
| Bullseye | +10% Crit Chance; critical hits deal 30% more, all others 30% less | in game |

## 4. Heavy blows

One slow blow that hits everybody in its way, then a pause to survive.

### How it should work

| point | state |
|---|---|
| A slow blow is a bigger one, so its damage for every second is that of any other melee weapon. | in game |
| The weapons take 50 to 80% of Melee Damage, the gun of the build as well. | in game |
| Being surrounded during the pause is the weak side. Follow-Through and Domino repair it. | in game |

### Weapons

All five carry the class `heavy` and nothing else.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Fire Axe | very slow, one in 2.1 s | Melee 80% | none, the biggest plain blow | in game |
| Pickaxe | very slow, one in 2 s | Melee 80% | ignores 80% of armor | in game |
| Baseball Bat | slow, one in 1.6 s | Melee 60% | knocks far away, so it is slow against a lone boss | in game |
| Steel Pipe | very slow, one in 2.1 s | Melee 50% | two blows, down and back up | in game |
| Slug Gun | one in 1.5 s | Melee 60%, no Ranged Damage | a gun: one slug that knocks back, no piercing | in game |

### Class

| point | state |
|---|---|
| +2 Melee Damage at 2 weapons, +1 at 4 and at 6. Hits ignore 20% of armor at 3 and again at 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Whetstone | 1 | any | +1 Melee Damage | in game |
| Dumbbell | 2 | any | +3 Melee Damage; -4% Attack Speed | in game |
| Domino | 3 | 1 | whoever a melee blow hits falls on the nearest enemy behind them, within 160, for half of the blow | in game |
| Follow-Through | 4 | 1 | a melee blow that kills makes the pause before the next one a third shorter, once a blow | in game |
| Dead Weight | 5 | 1 | melee blows deal 50% more; -15% Attack Speed | in game |

- A melee blow is what is struck by hand. The bar of the Rebar Spear and the spike of the Spike
  Knuckles are shots.
- Domino works for every enemy the blow hits, and what it knocks over knocks nobody over in turn.
- A weapon takes only a share of Melee Damage and a hit loses its fraction, so one Whetstone
  alone changes nothing and two do.
- **The combination**: Fire Axe, Domino and Dead Weight.

What each looks like on the robot: a grindstone with a crank (Whetstone), a dumbbell strapped to the
shoulder that rocks when attacking (Dumbbell), a domino tile for an ear (Domino), a bicycle crank
that turns when walking (Follow-Through), an anvil in a harness (Dead Weight).

### Characters

| character | what it does | state |
|---|---|---|
| Wrecker | the Melee Damage they collect counts 30% more; -50% Ranged and Elemental Damage | in game |

## 5. Fists

Stands in the crowd and does not stop hitting.

### How it should work

| point | state |
|---|---|
| Fists reach 120 to 160, the least of all, and hit about once a second. | in game |
| What the build collects are whole points of Melee Damage. A percentage of a blow of 8 is lost in rounding. | in game |
| Standing in the crowd is the weak side. The class and Second Skin repair it with Armor and Dodge. | in game |

### Weapons

They carry the class `fist` and nothing else. Spike Knuckles of the bouncing build are the fourth.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Work Gloves | one in 1.1 s | Melee 70% | none, the plain one | in game |
| Brass Knuckles | one in 1.2 s | Melee 70% | 20% crit | in game |
| Combo Gloves | one in 1.1 s | Melee 50% | every third blow deals double and knocks back | in game |

### Class

The steps of `fist` are with [bouncing](#classes).

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Hand Wraps | 1 | 2 | each hit: +1 Melee Damage for 2 s, up to 2 times | in game |
| Close Quarters | 2 | 2 | +15% damage to enemies within 200 | in game |
| Second Skin | 3 | 1 | +1 Armor for every enemy within 200, up to +5 | in game |
| One-Two | 4 | 1 | one attack in 4 deals double | in game |
| Title Belt | 5 | 1 | every 10 hits: +1 Melee Damage for the wave, up to 8 times | in game |

- A hit is one enemy hit by anything, so a blow into the crowd counts several times and a gun
  counts as well.
- **The combination**: Title Belt and Second Skin. Staying in pays twice.

What each looks like on the robot: white bandages round hands and ankles (Hand Wraps), a
magnifying glass (Close Quarters), a hockey mask (Second Skin), boxing gloves hung round the neck
(One-Two), a champion's belt (Title Belt). A fist weapon brings its own hands, so with fists
only the bandages at the ankles show.

### Characters

| character | what it does | state |
|---|---|---|
| Brawler | each hit: +1 Melee Damage for 2 s, up to 3 times; -50% Ranged and Elemental Damage | in game |

## 6. Fire

Light as many as possible and let the dead pass it on. The hits barely matter.

### How it should work

| point | state |
|---|---|
| Every fire weapon always lights whoever it hits. | in game |
| One fire an enemy: 3 damage every half second, 5 times. A new hit starts them again. | in game |
| Elemental Damage and Burn Damage count in full for every one of the five. | in game |
| Whoever dies burning hands the fire to the nearest enemy without one, within 180. | in game |
| An enemy that the hit itself kills does not burn, so it passes nothing on. | in game |
| A lone boss is the weak side: one fire is all it can carry. Flash Point repairs it. | in game |

### Weapons

All five carry the classes `fire` and `elemental`.

| weapon | pace | grows with | its own effect besides the fire | state |
|---|---|---|---|---|
| Flare Gun | one in 1.3 s | Elemental 30% | aims at the nearest enemy that does not burn | in game |
| Dragon Breath | one in 1.4 s | Elemental 20% | three wide pellets, close by | in game |
| Molotov | very slow, one in 2.4 s | Elemental 20% | a burning puddle of radius 100 for 3 s | in game |
| Nest Torch | one breath a second | Elemental 25% | three puffs through three enemies each, close by | in game |
| Thermal Lance | one in 1.5 s | Elemental 50% | none, a long thrust of 240; a melee weapon | in game |

The puddle takes the same 20% as the bottle. That is a rule for all: what goes off with a radius
takes the share its weapon takes.

### Class

| point | state |
|---|---|
| +10% Burn Spread Radius at 2, 3, 5 and 6 weapons, +1 Burn Damage at 4. | in game |
| `elemental` comes on top, so six fire weapons burn for 7 instead of 3. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Hot Coil | 1 | 3 | +1 Burn Damage; -1 Max HP | in game |
| Dry Grass | 2 | 2 | +1 Burn Spread Targets: the fire jumps to one more | in game |
| Flash Point | 3 | 2 | +1 Burn Max Stacks: an enemy can carry one fire more | in game |
| Pyrojoy | 3 | 1 | +1% Attack Speed for every burning enemy, up to +15% | in game |
| Firestorm | 5 | 1 | the fire jumps to four more and 30% further; hits deal 25% less, melee too | in game |

- **The combination**: Firestorm and Dry Grass in a thick crowd, one death lights seven.

What each looks like on the robot: a red-hot stove ring on the lid (Hot Coil), a straw hat (Dry
Grass), a gas burner with a blue flame (Flash Point), a stove door with a fire behind the glass
(Pyrojoy), two propane bottles with a burner (Firestorm).

### Characters

| character | what it does | state |
|---|---|---|
| Pyromaniac | every hit lights, whatever the weapon; hits deal 40% less | in game |

## 7. Cold

Makes room and lets something else hit harder. The best partner in co-op, and the weakest build
alone.

### How it should work

| point | state |
|---|---|
| A slow takes 30% of an enemy's speed for 3 s. It does not pile up; Slow Power makes it stronger. | in game |
| Two weapons slow, two hit the slowed harder and do not slow, so a rack needs both. | in game |
| What is not slowed yet is the weak side. Frost Vent repairs it. | in game |
| A shock stops somebody for 0.6 s and cannot land on them again for 2 s, whoever sends it. | in game |
| A slowed enemy is blue all over, a shocked one has three discharges running round it. | in game |

### Weapons

All four carry the classes `cold` and `elemental`.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Frost Sprayer | one breath a second | Elemental 20% | three puffs through four enemies each, 60% to slow | in game |
| Cryo Grenade | very slow, one in 2.8 s | Elemental 20% | a patch of radius 120 for 3 s that always slows | in game |
| Icicle Rifle | one in 1.15 s | Elemental 50% | +50% damage to the slowed | in game |
| Ice Pick | one in 1.2 s | Elemental 50% | a melee weapon, a short stab: +50% damage to the slowed | in game |

### Class

| point | state |
|---|---|
| +5% Slow Chance at 2 and 4 weapons, +5% Slow Power at 3 and 5, both at 6. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Damp Rag | 1 | 3 | 10% of hits slow, and 10% more for each copy | in game |
| Frost Vent | 2 | 1 | every 4 s everybody within 220 is slowed | in game |
| Black Ice | 3 | 1 | 5% of hits on the slowed shock them. Status Chance of the elemental class counts | in game |
| Frozen Gem | 4 | 1 | +15% damage to the slowed | in game |
| Absolute Zero | 5 | 1 | every 0.5 s everybody within 250 is slowed, by 45% instead of 30%; -10% Movement Speed | in game |

- "+% damage to the slowed" is for hits. The ticks of a fire or a poison do not get it.
- **The combination**: Absolute Zero and Ice Picks, a cold build that fights with a blade.

What each looks like on the robot: a wet towel round the neck (Damp Rag), a car's air vent with
moving slats (Frost Vent), mirrored ski goggles (Black Ice), a block of ice on the lid (Frozen
Gem), a fan with three turning blades on the back (Absolute Zero).

### Characters

| character | what it does | state |
|---|---|---|
| Frostbite | 40% of hits slow; hits deal 25% less, and 60% more to the slowed | in game |

## 8. Poison

Leaves many small debts and stays alive until they are paid. Weak in the first seconds, better
the longer something lives.

### How it should work

| point | state |
|---|---|
| A dose is 1 damage a second for ever. It has no end, and an enemy carries 99 at most. | in game |
| A small chance and never a certain one: 10 to 30% a hit for weapons, 3% for a common item. | in game |
| It comes from many hits, so it suits pellets, piercing and bouncing. | in game |
| A crowd that dies at once is the weak side. Plague Vector repairs it: the dose outlives its bug. | in game |

### Weapons

All five carry the class `chemical` and nothing else.

| weapon | pace | grows with | chance of a dose | its own effect | state |
|---|---|---|---|---|---|
| Toxic Dart | one in 1.1 s | Ranged 30% | 30% | 1 piercing | in game |
| Pest Sprayer | one puff a second | Ranged 10% | 10% | three puffs through four enemies each | in game |
| Gas Grenade | very slow, one in 2.6 s | Ranged 20% | 15%, each time it bites | a cloud of radius 120 for 3 s | in game |
| Poison Dagger | one in 1.15 s | Melee 40% | 25%, for two doses | a melee weapon, a short stab | in game |
| Catalyst Rifle | one in 1.5 s | Ranged 50% | none | +1 damage for every dose on the target, up to +10 | in game |

### Class

| point | state |
|---|---|
| +1% Poison Chance at 2 and 4 weapons, +5% Poison Rate at 3 and 5, both at 6. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Leaky Canister | 1 | any | 3% of hits leave a dose; each copy makes it one dose more | in game |
| Weak Knees | 2 | 1 | +5 Armor against whoever carries a dose | in game |
| Plague Vector | 3 | 1 | whoever you kill hands half their doses, rounded up and at most 5, to the nearest enemy within 200 | in game |
| Terminal Dose | 4 | 1 | +30% Poison Rate | in game |
| Concentrate | 5 | 1 | +1 Poison Damage, so a dose is worth two; hits deal 25% less, melee too | in game |

- Plague Vector answers a kill by poison as well.
- **The combination**: Plague Vector beside a boss. The crowd round it pays into one account.

What each looks like on the robot: a dripping green jerrycan (Leaky Canister), knee braces (Weak
Knees), a gas mask with a big filter (Plague Vector), a chemist's goggles (Terminal Dose), a
dented drum with a tap on the back (Concentrate).

### Characters

| character | what it does | state |
|---|---|---|
| Toxicologist | 20% of hits leave a dose, whatever the weapon; hits deal 30% less | in game |

## 9. Bleed

Stay on one strong enemy and keep the wounds open. Its damage is there at once and stops at a
ceiling, where poison starts from nothing and has none.

### How it should work

| point | state |
|---|---|
| A wound is 2 damage a second. An enemy carries ten at most, so 20 a second. | in game |
| All of them close 2.5 s after the last hit that left one. | in game |
| Changing the target loses everything, which is the weak side. Arterial Spray repairs it. | in game |
| One wound source is enough for one enemy: six drills fill the ten in about two seconds. Only then Open Veins pays, and more chance does not. | in game |

### Weapons

All five carry the class `bloody`, Throwing Knives `piercing` as well.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Serrated Drill | one in 1.5 s | Melee 25% | four bites, each 25% to wound | in game |
| Kukri | one in 1.8 s | Melee 50% | two crossed cuts, each 35% to wound | in game |
| Glaive | one in 1.6 s | Melee 50% | a wide sweep, 50% to wound everybody it catches | in game |
| Bone Saw | one in 1.4 s | Melee 50% | +40% damage to the bleeding; leaves no wound | in game |
| Throwing Knives | one a second | Ranged 40% | the gun of the build: 1 piercing, 30% to wound | in game |

### Class

| point | state |
|---|---|
| +3% Bleed Chance at 2, 3 and 5 weapons, +10% Bleed Rate at 4 and 6. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Sharp Blade | 1 | 3 | 10% of hits leave a wound; each copy makes it one wound more | in game |
| Pacemaker | 2 | 3 | +15% Bleed Rate | in game |
| Arterial Spray | 3 | 1 | whoever you kill hands half their wounds, rounded up and at most 5, to the nearest enemy within 200 | in game |
| Feeding Frenzy | 4 | 1 | 1% of hits on the bleeding heal 1 HP | in game |
| Open Veins | 5 | 1 | an enemy can carry ten wounds more; -3 Max HP | in game |

- Only hits heal, never a wound that ticks.
- **The combination**: Serrated Drill and Open Veins on a boss.

What each looks like on the robot: a circular saw blade on a hub (Sharp Blade), a heart monitor
with a running line (Pacemaker), a red shower head on a bent pipe (Arterial Spray), a steel trap
for a jaw that snaps (Feeding Frenzy), two blood bags on a frame (Open Veins).

### Characters

| character | what it does | state |
|---|---|---|
| Bloodletter | 30% of hits leave a wound, whatever the weapon; 0.5% of hits on the bleeding heal 1 HP; 15 Max HP | in game |

## 10. Explosions

Gather a crowd by walking round it, then one shot.

### How it should work

| point | state |
|---|---|
| Every weapon hits somebody first and then goes off. The explosion takes the share of a stat its weapon takes and deals less towards its edge. | in game |
| What an item sets off takes no stat at all. | in game |
| An explosion set off by a kill starts no other of its own kind, so nothing runs through a pack. | in game |
| One fast enemy is the weak side. Rocket Pod and Direct Hit repair it. | in game |

### Weapons

All five carry the class `explosive`, Sledgehammer `heavy` as well.

| weapon | pace | grows with | explosion | its own effect | state |
|---|---|---|---|---|---|
| Slag Mortar | one in 1.8 s | Ranged 50% | radius 130, 60% of the hit | bursts on the first thing it meets | in game |
| Sticky Charge | slow, one in 2 s | Ranged 50% | radius 150, 150% | sticks and goes off 0.8 s later | in game |
| Cluster Bomb | very slow, one in 3 s | Ranged 40% | radius 110, 80%, then five of 70 at half the damage | looks for the crowd | in game |
| Rocket Pod | very slow, one in 2.6 s | Ranged 40% | radius 80, 80% | four rockets that steer | in game |
| Sledgehammer | very slow, one in 2.2 s | Melee 60% | radius 180, 50% | a melee weapon: the floor comes up round the blow and throws them back | in game |

### Class

| point | state |
|---|---|
| +3% Area Size at 2, 3, 4, 5 and 6 weapons. Six catch a third more ground. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Short Fuse | 1 | 3 | +10% Area Size, a fifth more ground | in game |
| Direct Hit | 2 | 1 | an explosion deals 25% more to the enemy nearest its centre | in game |
| Chain Detonator | 3 | 1 | a quarter of kills explode for 3 damage, radius 110 | in game |
| Aftershock | 4 | 1 | an explosion of a weapon goes off again half a second later for half the damage | in game |
| Singularity | 5 | 1 | +15% Area Size; every 15th kill explodes for 20 damage, radius 220 | in game |

- Aftershock leaves alone puddles, what items set off and its own echoes.
- The floor that the Sledgehammer brings up is an explosion and no melee blow: Dead Weight and
  Domino answer the blow alone.
- **The combination**: Sticky Charge and Aftershock on a gathered crowd.

What each looks like on the robot: a lit fuse (Short Fuse), an archery target (Direct Hit), a
plunger box whose handle goes down when attacking (Chain Detonator), a siren lamp on a mast
(Aftershock), a black steel ball in turning gyroscope rings (Singularity).

### Characters

| character | what it does | state |
|---|---|---|
| Demolitionist | +20% Area Size; hits that are not explosions deal 30% less | in game |

## 11. Lightning

Arcs find the nearest enemies by themselves. Collect Elemental Damage and stand where it is thick.

### How it should work

| point | state |
|---|---|
| An arc is a jump of a weapon's hit, or what an item or the character strikes the nearest enemies with. It never starts another arc. | in game |
| An arc of an item starts at the player, whatever they hold, and reaches 450. | in game |
| Small hits, so armor is the weak side. Grounding Rod repairs it. | in game |
| A lone boss is the other one: Tesla Rifle has nobody to jump to. Capacitor Pistol repairs it. | in game |

### Weapons

All four carry the class `elemental`, Stun Grenade `explosive` as well.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Tesla Rifle | one in 1.1 s | Elemental 40% | jumps to three more within 190 for 70% of the hit | in game |
| Capacitor Pistol | one in 1.1 s | Elemental 50% | every fifth shot deals three times as much | in game |
| Stun Grenade | slow, one in 2 s | Elemental 30% | an explosion of radius 140, 40% to shock | in game |
| Cattle Prod | one in 1.5 s | Elemental 60% | a melee weapon: a thrust, 40% to shock | in game |

### Class

The class `elemental` with the steps it has: +1 Elemental Damage at 2, 4 and 6 weapons, +3%
Status Chance at 3 and 5. Weapons of fire and cold count towards it too, and the shop shows
these items to whoever holds those.

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Soldering Iron | 1 | any | +1 Elemental Damage | in game |
| Static Soles | 2 | 2 | every 10 steps, so every 3 seconds, 3 damage and half of Elemental Damage to the 2 nearest enemies | in game |
| Grounding Rod | 3 | 1 | arcs ignore armor | in game |
| Conductor | 4 | 1 | +1 Arc Targets: every arc, from weapons and items, hits one more enemy | in game |
| Storm Crown | 5 | 1 | +2 Elemental Damage; every 1.5 s 8 damage and 60% of Elemental Damage to the 4 nearest enemies | in game |

- What a weapon hits first is no arc, only its jumps are.
- **The combination**: Conductor with Static Soles, Storm Crown and the character.

What each looks like on the robot: a soldering iron in its stand (Soldering Iron), rubber boots
with a spark (Static Soles), a lightning rod with a copper ball (Grounding Rod), a fuse box with a
knife switch (Conductor), a Tesla coil with sparks (Storm Crown).

### Characters

| character | what it does | state |
|---|---|---|
| Tesla | once a second 4 damage and 60% of Elemental Damage to the 3 nearest enemies; +1 Elemental Damage; -25% Melee and Ranged Damage | in game |

## 12. Tank

Wants to be hit. Armor and health feed the weapons, attackers hurt themselves.

### How it should work

| point | state |
|---|---|
| What answers a hit also answers one that armor takes whole. | in game |
| Small bugs die on the player. A big one bites seldom, so it hardly hurts itself. | in game |
| Standing still kills nobody at once and saves nobody either: with everything the build has it costs 2.9 bars on wave 8 and 4.4 on wave 12, by a bot that never moves. | in game |
| Its guns hit one bug at a time and have no piercing, which is the weak side. Scrap Shrapnel and Steel Thorns repair it. | in game |

### Weapons

All four carry the class `guard`, Grudge Hammer `heavy` as well.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Shield Bash | one in 1.4 s | 80% of Armor, Melee 30% | a melee weapon that shoves | in game |
| Siege Gun | one in 1.5 s | 40% of Max HP, Ranged 30% | none: 14 damage with 20 health | in game |
| Port Gun | one in 1.4 s | 60% of Armor, Ranged 30% | none, the gun of the build | in game |
| Grudge Hammer | one in 1.9 s | Melee 50% | a melee weapon: each hit its holder takes gives it +2 damage for 4 s, four times at most | in game |

### Class

| point | state |
|---|---|
| +1 Armor at 2, 4 and 6 weapons, +1 Max HP at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Tin Bucket | 1 | any | +1 Armor | in game |
| Scrap Shrapnel | 2 | 1 | each hit taken explodes round the player for 5 damage, radius 140 | in game |
| Steel Thorns | 3 | 1 | +1 Armor; each hit taken deals 4 damage and half of Armor to whoever hit | in game |
| Roll Cage | 4 | 1 | +6 Max HP; +3 Armor; -6% Movement Speed | in game |
| Immovable | 5 | 1 | +4 Armor; hits deal 1 less; -15% Movement Speed | in game |

- "1 less" does nothing to a hit for 1. What gets a 1 down is Armor.
- With Immovable and Roll Cage a player still outruns Scuttlebacks, Archbacks and a
  Reaperclaw, and a Silkfang only just: about 350 against its 330.
- **The combination**: Steel Thorns, Porcupine and Immovable.

What each looks like on the robot: a bucket upside down on the head (Tin Bucket), shin guards of
bolted sheet metal (Scrap Shrapnel), a plate with long spikes (Steel Thorns), a roll cage on the
back (Roll Cage), concrete blocks for shoes (Immovable).

### Characters

| character | what it does | state |
|---|---|---|
| Porcupine | +3 Armor; each hit taken deals 4 damage and half of Armor to the attacker; -30% to all damage stats | in game |

## 13. Runner

Never stands. Shoots behind itself and leaves things on the floor.

### How it should work

| point | state |
|---|---|
| "On the move" is any walking. Standing for a moment starts the count again. | in game |
| A dodged hit is answered at once, by whatever says "each dodge". | in game |
| Speed alone does not win a wave: three pairs of Roller Skates save a bot that keeps its distance 7% of the health it loses on wave 8. | in game |
| Corners and stopping are the weak side. Dodge repairs them. | in game |

### Weapons

All four carry the class `swift`, Mine Layer `explosive` as well.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Kinetic Rifle | one in 1.2 s | 1.8% of Movement Speed, Ranged 40% | none: 12 damage at the ordinary speed of 440, 14 with 15% more | in game |
| Rear Guard | one in 1.1 s | Ranged 60% | one shot forwards, one backwards | in game |
| Mine Layer | slow, one in 2.2 s | Ranged 40% | a mine that waits 12 s and explodes, radius 120 | in game |
| Claw Scythe | one in 1.8 s | 1% of Movement Speed, Melee 40% | a melee weapon: one wide cut | in game |

### Class

| point | state |
|---|---|
| +2% Movement Speed at 2, 4 and 6 weapons, +3% Dodge at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Roller Skates | 1 | 3 | +3% Movement Speed | in game |
| Sprint Spikes | 2 | 2 | +2% Dodge; each dodge gives 12% Attack Speed for 3 s | in game |
| Flywheel | 3 | 1 | +2% Attack Speed for every second on the move, up to 12% | in game |
| Chrome Breastplate | 4 | 1 | +5% Dodge; each dodge explodes round the player for 10 damage, radius 150 | in game |
| Slipstream | 5 | 1 | after a second on the move +12% Dodge and +15% Attack Speed; -5 Armor | in game |

- **The combination**: Chrome Breastplate and Slipstream, running through a pack is an attack.

What each looks like on the robot: skates whose wheels turn when walking (Roller Skates), running
blades on the legs (Sprint Spikes), a spoked flywheel that spins when walking (Flywheel), a chrome
breastplate (Chrome Breastplate), mechanical wings that beat when walking (Slipstream).

### Characters

| character | what it does | state |
|---|---|---|
| Marathoner | -15% Attack Speed; +4% for every second on the move, up to 32%, lost on stopping; 16 Max HP | in game |

## 14. Scrap

Spend it, or keep it because it makes you stronger. It has no weapons and no class: any rack.

### How it should work

| point | state |
|---|---|
| What counts is the scrap in the purse right now. Buying something takes the bonus away at once. | in game |
| Everything has a ceiling, reached at 180, 240 and 300 scrap. A bot earns 110 on wave 4, 170 on wave 8 and 250 on wave 12. | in game |
| Income does not feed itself: gains are shares of what a wave pays, and interest stops at 20 a wave before Currency Gain. | in game |
| A piece kept is not spent, which is the weak side. Compound Interest and Golden Heart repair it. | in game |

### Items

They have no class, so the shop offers them equally often to everybody. Golden Heart alone carries
`guard`, because a tank has use for its health.

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Coin Slot | 1 | 3 | +5% Currency Gain | in game |
| Bounty Board | 2 | 1 | 2 scrap for every 30 kills | in game |
| Investor's Ledger | 3 | 1 | +1% Attack Speed for every 15 scrap held, up to 12% | in game |
| Compound Interest | 4 | 1 | after a wave 10% interest on the scrap held, 20 at most before Currency Gain | in game |
| Golden Heart | 5 | 1 | +10% Currency Gain; +1 Max HP for every 30 scrap held, up to 10 | in game |

- **The combination**: one full purse feeds the Ledger, the Heart and the character, and one
  shopping trip takes it all away.

What each looks like on the robot: a vending machine's coin slot (Coin Slot), a cork board with a
notice (Bounty Board), a leather ledger with a clasp (Investor's Ledger), a gold monocle (Compound
Interest), a large gold heart (Golden Heart).

### Characters

| character | what it does | state |
|---|---|---|
| Hoarder | -20% Attack Speed; +1% for every 6 scrap held, up to 40%. Starts with a Crossbow, as the build has no weapon of its own | in game |

## 15. Regeneration

Loses health and gets it back, and every heal does something.

### How it should work

| point | state |
|---|---|
| One point of HP Regen is 1 HP every 20 s, about 3 in the whole of wave 8. | in game |
| Drip Feed and Healing Ointment together give 7 points, 22 HP on wave 8. More of either is not for sale. | in game |
| Field Surgeon with every item and six weapons has 17 or 18 points, a heal every 1.1 s. | in game |
| It heals through mistakes and not through a crowd: with the whole set of the tank as well, standing still kills on wave 8 after 49 s instead of 35. | in game |
| At full health nothing is healed, so nothing happens. That is the weak side, and Overflow Valve repairs it. | in game |

### Weapons

All four carry the class `medical` and nothing else.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Suture Gun | one in 1.1 s | Ranged 60% | goes through one enemy; each kill has a 2% chance to heal 1 HP | in game |
| Feedback Rifle | one in 1.4 s | Ranged 60% | each heal of its holder gives it +3 damage for 6 s, three times at most | in game |
| Pulse Emitter | one in 2.0 s | all of HP Regen, nothing else | hits everybody within 170 of the player | in game |
| Defibrillator | one in 1.5 s | Melee 60% | a melee weapon: each hit has a 1% chance to heal 1 HP | in game |

### Class

| point | state |
|---|---|
| +1 HP Regen at 2, 4 and 6 weapons, +1 Max HP at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Drip Feed | 1 | 3 | +1 HP Regen | in game |
| Healing Ointment | 2 | 2 | +2 HP Regen | in game |
| Overflow Valve | 3 | 1 | a heal at full health still counts as a heal | in game |
| Stim Pump | 4 | 1 | +2 HP Regen; each heal gives +10% Attack Speed for 5 s | in game |
| Living Battery | 5 | 1 | each heal deals 12 damage and all of HP Regen to the 2 nearest enemies | in game |

- What Living Battery strikes with is lightning, so Conductor adds a target and Grounding Rod
  takes armor away from it.
- **The combination**: Overflow Valve, Stim Pump and Living Battery, a heartbeat that hits.

What each looks like on the robot: an infusion bottle on a stand (Drip Feed), a tube of ointment in
a clip (Healing Ointment), a red tap wheel that turns (Overflow Valve), a glass pump with a moving
piston (Stim Pump), a car battery with thick cables (Living Battery).

### Characters

| character | what it does | state |
|---|---|---|
| Field Surgeon | +2 HP Regen; HP Regen counts 25% more, Lifesteal nothing; 15 Max HP | in game |

## 16. Machines

Sets down turrets, then holds the place.

### How it should work

| point | state |
|---|---|
| A machine takes its damage from Engineering and from no other damage stat, the old Zap Drone excepted. Pace it takes from Machine Attack Speed and from the player's own Attack Speed. | in game |
| Whatever a machine hits, the player hit: kills, crits, statuses and every item that answers a hit. | in game |
| One weapon keeps two out. Foreman and Blueprint add one each, so six weapons have 12, 18 or 24. | in game |
| With one more to keep, each lasts that much longer, because a weapon sets them down no faster. | in game |
| Whoever stands still among them dies: Foreman with every item is dead after 13 s of wave 8 and 11 s of wave 12. | in game |
| The fight moves away from what stands, which is the weak side. Tow Cable repairs it. | in game |

### Weapons

All four carry the class `machine` and nothing else.

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Pocket Turret | sets one down every 5 s, which shoots once a second | Engineering 50% | two that stand, 11 s each | in game |
| Mortar Nest | one every 6 s, which fires every 1.8 s | Engineering 50% | two that stand, 12 s each, and shell the thickest crowd within 700; radius 115 | in game |
| Wasp Drone | one every 5 s, which shoots every 1.1 s | Engineering 40% | two that fly with the player, 11 s each | in game |
| Monkey Wrench | one in 1.5 s | Melee 50% | a melee weapon: each hit gives +15% Machine Attack Speed for 2 s, once a wrench | in game |

### Class

| point | state |
|---|---|
| +1 Engineering at 2, 4 and 6 weapons, +4% Machine Attack Speed at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Spare Parts | 1 | 2 | +2 Engineering, a point of damage for a turret | in game |
| Oil Can | 2 | 3 | +5% Machine Attack Speed | in game |
| Tow Cable | 3 | 1 | machines that stand roll after the player, 90 a second, from 250 away | in game |
| Blueprint | 4 | 1 | +1 Machine Count: one more from every weapon that sets them down | in game |
| Assembly Line | 5 | 1 | +20% Machine Attack Speed; -25% Melee and Ranged Damage | in game |

- **What to watch**: items of other builds that answer a hit, because so many barrels hit so often.
  Worst measured is Ricochet Kit with Radar Dish, see [balance.md](balance.md).
- **The combination**: Tow Cable and Mortar Nest, a fort that walks.

What each looks like on the robot: an open toolbox (Spare Parts), an oil can with a long spout
(Oil Can), a winch with a hook (Tow Cable), rolled plans in a drawing tube (Blueprint), a conveyor
belt that runs (Assembly Line).

### Characters

| character | what it does | state |
|---|---|---|
| Foreman | +1 Machine Count; -20% Machine Attack Speed; -40% to Melee, Ranged and Elemental Damage, which machines do not feel. Starts with a Mortar Nest | in game |

## 17. Bridges

A reason to leave a build half way, or to hold two of them: weaker than a pure piece for either
side, stronger for whoever has both.

| point | state |
|---|---|
| A weapon and an item carry the classes of both builds. The shop counts the better held one. Scrap has no class, so its bridges carry the other one alone. | in game |
| None of them gives plain Attack Speed or Lifesteal. | in game |

### Weapons

| weapon | classes | pace | grows with | its own effect | state |
|---|---|---|---|---|---|
| Needle Pistol | bouncy, chemical | one in 1.25 s | Ranged 30% | one bounce, and every hit has a 25% chance to leave a dose of poison | in game |
| Magnum | precision, explosive | one in 1.4 s | Ranged 60% | 20% crit; what it kills explodes for 60% of the damage, radius 110. What an explosion kills does not | in game |
| Combat Shotgun | bloody, medical | one in 1.4 s | Ranged 20% | four pellets, each 20% to wound; a hit on a bleeding enemy has a 0.5% chance to heal 1 HP | in game |
| Flame Turret | machine, fire, elemental | sets one down every 6 s, which fires every 1.2 s | Engineering 25% | two that stand 12 s and set fire to whoever is within 270 | in game |
| Tesla Post | machine, elemental | one every 6 s, which strikes every 1.2 s | Engineering 35% | two that stand 12 s; the strike jumps to two more within 190 for 70% | in game |

The fire of a Flame Turret grows with the player's Burn Damage, and Conductor and Grounding Rod
reach the arcs of a Tesla Post.

### Items

| item | tier | copies | classes | what it does | state |
|---|---|---|---|---|---|
| Duct Tape | 1 | 1 | medical | every 60 scrap pickups heal 1 HP, three times a wave at most | in game |
| Iron Gauntlet | 2 | 1 | fist, guard | +1 Melee Damage for every 3 Armor, up to 3 | in game |
| Battering Ram | 2 | 1 | heavy, swift | +1 Melee Damage for every 2 s on the move, up to 3 | in game |
| Ice Pack | 2 | 1 | cold, guard | each hit taken slows everybody within 150 | in game |
| Butcher's Apron | 2 | 1 | bloody, guard | +5 Armor against enemies that bleed | in game |
| Diverse Effect | 2 | 1 | fire, cold, chemical, bloody, elemental | +20% damage to enemies with two statuses or more | in game |
| Fresh Point | 3 | 1 | bouncy, piercing | after a bounce the shot goes through one more enemy | in game |
| Straight Razor | 3 | 1 | precision, bloody | a critical hit leaves two wounds | in game |
| Spark Plug | 3 | 1 | precision, elemental | each critical hit strikes the 2 nearest for 3 and 40% of Elemental Damage | in game |
| Road Flares | 3 | 1 | swift, fire | every 12 steps, so every 4 s, sets fire to everybody within 250 | in game |
| Overflowing Toxins | 3 | 1 | chemical, medical | +2% Poison Chance; +1 HP Regen for every 200 enemies poisoned for the first time, up to 4 | in game |
| Pressure Cooker | 3 | 1 | medical, explosive | every third heal explodes round the player for 12 damage, radius 180 | in game |
| Parking Meter | 3 | 1 | machine | +1 Engineering for every 40 scrap held, up to 4 | in game |
| Universal Doubler | 4 | 1 | chemical, bloody | 25% of all statuses land twice | in game |

- Fresh Point is for crowds. Against a lone boss the shot goes through it and out of the arena, and
  its other bounces are lost. A bounce off the player gives nothing.
- Spark Plug answers attacks and explosions, never its own arcs.
- One purse feeds Parking Meter, Tycoon, Investor's Ledger, Golden Heart and Hoarder. Each has its
  ceiling, and one shopping trip empties all of them.

What each looks like on the robot: silver tape round wrists and shoes (Duct Tape), a plate
gauntlet on a corner of the head (Iron Gauntlet), an iron ram's head (Battering Ram), an ice bag on
a strap (Ice Pack), a leather apron (Butcher's Apron), four glass vials on a headband (Diverse
Effect), a brass pencil sharpener (Fresh Point), a barber's pouch with a razor (Straight Razor), a
spark plug that sparks (Spark Plug), a lit road flare (Road Flares), a flask that boils over
(Overflowing Toxins), a lid with a whistling valve (Pressure Cooker), a parking meter (Parking
Meter), a jeweller's double loupe (Universal Doubler).

**Pieces of a build that carry a second class**, because another build has use for them:

| piece | its build | also |
|---|---|---|
| Sledgehammer | explosions | heavy |
| Grudge Hammer | tank | heavy |
| Stun Grenade | lightning | explosive |
| Mine Layer | runner | explosive |
| Throwing Knives | bleed | piercing |
| Black Ice | cold | elemental |
| Scrap Shrapnel | tank | explosive |
| Second Skin | fists | guard |
| Exit Wound | precision | piercing |
| Chrome Breastplate | runner | explosive |
| Static Soles | lightning | swift |
| Feeding Frenzy | bleed | medical |
| Golden Heart | scrap | guard |

### Characters

| character | joins | what it does | state |
|---|---|---|---|
| Alchemist | fire, cold, poison, bleed | every hit has a 20% chance of one of burn, slow, bleed and poison; +40% damage to enemies with two statuses or more; -30% to all damage. Starts with a Roulette Cannon | in game |
| Trapper | cold, machines | every hit has a 25% chance to slow; +1 Engineering; -40% to Melee, Ranged and Elemental Damage, which machines do not feel. Starts with a Mortar Nest | in game |
| Sapper | explosions, runner | every 12 steps leaves a charge that goes off a second later for 10 damage and half of Ranged Damage, radius 130; -30% to all damage stats. Starts with a Mine Layer | in game |
| Lightning Rod | tank, lightning | +3 Armor; each hit taken strikes the 3 nearest for 5 and all of Elemental Damage; -25% Melee and Ranged Damage. Starts with a Cattle Prod | in game |
| Tycoon | scrap, tank | 15 Max HP; +1 Armor for every 25 scrap held, up to 8. Starts with a Shield Bash | in game |

## 18. For anybody

What suits every build, so that nobody's shop is empty. None of it carries a class.

### Weapons

| weapon | pace | grows with | its own effect | state |
|---|---|---|---|---|
| Bolt Driver | one in 1.15 s | Ranged 70% | goes through one enemy, 10% crit | in game |
| Patrol Carbine | one a second | Ranged 70% | none, and reaches 620 | in game |
| Battle Rifle | one in 1.4 s | Ranged 80% | goes through one enemy, 10% crit, reaches 700 | in game |
| Blunderbuss | one in 1.5 s | Ranged 25% | five pellets that fade with distance to a half | in game |
| Sawn Pipe | one in 1.5 s | Ranged 20% | seven pellets, reaches 300 | in game |
| Laser Sight | one a second | Ranged 60% | a beam, so it never misses; goes through one enemy | in game |
| Claw Hammer | one in 1.2 s | Melee 60% | a melee weapon: every fourth blow is twice as hard | in game |
| Machete | one in 1.85 s | Melee 50% | a melee weapon: two crossed cuts | in game |
| Garden Fork | one in 1.45 s | Melee 60% | a melee weapon: one thrust wide enough for three | in game |

### Items

Most of them are a line or two of stats, listed in [item_list.md](item_list.md) with prices. What
is worth knowing:

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Dented Hubcap, Machined Sights, Bent Antenna | 1 | any | +2 Max HP; +1 Ranged Damage and a fifth less spread; +40 Range | in game |
| Fridge Magnet | 1 | 3 | +50 Pickup Range | in game |
| First Aid Kit | 1 | 1 | every sixth hit taken heals 1 HP, one that armor takes whole counts too | in game |
| Lunch Money | 1 | 3 | 4 scrap after every wave | in game |
| Coupon Book | 1 | 2 | the first reroll of a visit is free | in game |
| Computer Fan | 1 | 2 | +6% Attack Speed, -1 Max HP | in game |
| Long Barrel, Jack Stands, Gyroscope | 2 | any | +1 Ranged Damage and +70 Range; +4 Max HP; +5% Dodge | in game |
| Belt Feed | 2 | 2 | +8% Attack Speed | in game |
| Leech Wire | 2 | 2 | +0.5% Lifesteal | in game |
| Crash Pad | 2 | 2 | blocks the first 3 hits of a wave | in game |
| Training Dummy | 2 | 1 | +1 Max HP for good after every wave, six times | in game |
| Knight's Visor | 3 | 2 | +5 Armor, -5% Movement Speed | in game |
| Magnum Load | 3 | 2 | +3 Ranged Damage, -5% Attack Speed | in game |
| Emergency Shield | 3 | 1 | blocks one hit every 12 s | in game |
| Growth Serum | 3 | 1 | one random stat after every wave | in game |
| Display Case | 3 | 2 | one more offer in the shop | in game |
| Silver Tongue | 3 | 2 | items cost 10% less | in game |
| Extra Arm | 4 | 1 | one more weapon, -2 Max HP | in game |
| Glass Cannon | 4 | 1 | +30% Melee, Ranged and Elemental Damage, -25% Max HP | in game |
| Wind-Up Key | 4 | 1 | survives a killing blow with 40% health, once a run | in game |
| Big Game License | 4 | 1 | +20% damage to enemies of 25 Max HP and more | in game |
| Black Market Pass | 4 | 1 | +50% odds of tiers 4 and 5 in the shop | in game |
| Phoenix Feathers | 5 | 1 | survives a killing blow with 50% health, once a wave | in game |
| Arsenal Harness | 5 | 1 | two more weapons | in game |

- Whatever gives plain damage or pace has a limit or a price, because it adds up with every build.
  Glass Cannon is 30% and not less, because below that a gun that hits for 5 gains nothing.
- Finishing Move, +damage to enemies below 40% health, waits in `old/`: it is the kind of condition
  the user does not want.

What each looks like on the robot: a dented hubcap (Dented Hubcap), a ring sight on a hinged arm
(Machined Sights), a TV's rabbit ears (Bent Antenna), horseshoe magnets on the shoes (Fridge
Magnet), a green box with a white cross (First Aid Kit), a tin lunch box (Lunch Money), a hat folded
from coupons (Coupon Book), a cooler whose fan turns (Computer Fan), a gun barrel behind the head
(Long Barrel), an ammunition box (Belt Feed), axle stands over the feet (Jack Stands), a toy
gyroscope that spins (Gyroscope), jump leads (Leech Wire), a strapped pillow (Crash Pad), a fencing
mask (Training Dummy), a knight's visor (Knight's Visor), a cartridge held like a cigar (Magnum
Load), an open umbrella (Emergency Shield), a seedling in a pot (Growth Serum), a glass dome over a
gold gear (Display Case), a silver megaphone (Silver Tongue), a third arm in a striped sleeve (Extra
Arm), a cannon of blue glass (Glass Cannon), a wind-up key that turns (Wind-Up Key), a great tooth
on a cord (Big Game License), a black eye patch (Black Market Pass), a fan of tail feathers (Phoenix
Feathers), a shoulder harness with holsters (Arsenal Harness).

### Characters

| character | what it does | state |
|---|---|---|
| Standard Unit | nothing; everybody else is measured against it | in game |
| Lone Gun | one weapon slot, and nothing adds another; twice the damage stats, +80% Attack Speed, +3 Piercing. Starts with a Battle Rifle | in game |
| Collector | -20% to all damage stats, +8% for every different weapon, up to 48%. Tiers of one family are one weapon | in game |
| Bargain Bin | everything costs a quarter less, and the shop shows nothing of tier 4 and above. Merging still gets there. Starts with a Garden Fork | in game |
| Phoenix | 10 Max HP; survives a killing blow with full health once a wave. Starts with a Machete | in game |
| Prototype | 18 Max HP; -10% to all damage stats; two random stats after every wave | in game |

## 19. Where items sit on the robot

How many settled items want each slot. One shows at a time, the last bought. `ground` is empty.

| slot | items | slot | items | slot | items |
|---|---|---|---|---|---|
| crown | 6 | far_eye | 4 | core | 5 |
| above_head | 6 | visor | 5 | waist | 6 |
| top_cover | 6 | lower_face | 5 | side_panel_torso | 5 |
| forehead | 5 | side_panel_head | 4 | hands | 2 |
| temple | 5 | back_of_head | 6 | leg_links | 5 |
| near_eye | 4 | neck | 6 | feet | 6 |
| front_corner | 5 | shoulder_top | 6 | behind_head | 6 |
| rear_corner | 5 | chest_plate | 6 | back | 7 |

No bridge shares a slot with an item of either of its two builds.
