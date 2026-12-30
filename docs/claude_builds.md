# Build proposals

Claude's proposal for every build after bouncing, for the user to go through. **Everything
here is an idea and nothing is in the game.** What the user accepts moves to
[builds.md](builds.md); what they reject is deleted from this file.

## How to read it

- Every number is a starting value. Tier multipliers of weapons stay as they are.
- **From** says where a thing comes from: `old` is taken as it is from `content/old/`,
  `changed` is an old one with a new rule, `new` does not exist. An old weapon keeps what it
  does; its class and what it grows with are part of the proposal.
- "Grows with": low is about 30% of the stat, medium 50 to 80%, full 100%.
- **(code)** marks what the game cannot do yet. Everything else is data.
- Characters have no starting weapon, as agreed for the whole game.

The same rules as in bouncing: classes are subtle and give something at every count from two
to six, a weapon does one thing, and every build has a weak side that one of its own items
repairs.

## The builds at a glance

| no. | build | in one sentence | weak side | what repairs it |
|---|---|---|---|---|
| 2 | Fire | light one, let the crowd burn | a lone boss carries one fire only | Flash Point |
| 3 | Poison | every hit is a debt that never ends | the crowd dies before poison matters | Plague Vector |
| 4 | Bleed | pick a victim and do not let go | changing the target loses everything | Arterial Spray |
| 5 | Cold | slow them down, then shatter them | weak against what is not slowed yet | Frost Vent |
| 6 | Lightning | the stat hits for you, not the weapon | armour, short reach | Grounding Rod |
| 7 | Precision | few shots, each of them counts | crowds | Overkill |
| 8 | Rapid fire | a wall of small bullets | armour | Acid Belt |
| 9 | Explosions | one shot for the whole pack | a single fast target | Direct Hit |
| 10 | Heavy blows | one swing, one corpse | being surrounded | Domino |
| 11 | Fists | the longer the fight, the harder the punch | has to stand in the crowd | Second Skin |
| 12 | Machines | build a fort and hold it | the fight moves away from the fort | Tow Cable |
| 13 | Tank | armour is the weapon | kills slowly, so earns less scrap | Thorn Matrix |
| 14 | Regeneration | healing is the ammunition | does nothing at full health | Overflow Valve |
| 15 | Runner | never stop | stopping, and corners | Coiled Spring |
| 16 | Scrap | rich now or strong now | every coin kept is a coin not spent | Golden Heart |
| 17 | Piercing | line them up, one shot for the queue | a lone enemy | Dead End |

Statuses are four builds here and not one, because they ask for different play: fire wants
many targets, poison wants time, bleed wants one target, cold wants a partner.

---

## 2. Fire

**How it plays.** Every fire weapon always lights what it hits. There is one fire per enemy,
so a second hit on a burning one is half wasted. The player sweeps over the crowd instead of
finishing anybody, and the dead pass the fire on.

**Class `fire`**: 2: +10% Burn Spread Radius, 3: +1 Burn Damage, 4: +10% Burn Spread Radius,
5: +10% Burn Spread Radius, 6: +1 Burn Damage. Burn deals 3 a tick, so one point is already a third.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Flare Gun | changed | 1.3 s | Elemental, low | Always lights. Aims at an enemy that is not burning yet. **(code)**: such a target selector |
| Dragon Breath | changed | 1.3 s | Elemental, low | A shotgun, short range. Every pellet lights, so it opens on a whole front rank. |
| Molotov | changed | 2.4 s | Elemental, low | A puddle that lights whoever walks through it. |
| Nest Torch | changed | stream | Elemental, low | Short range, always lights. The steady one, for armour and bosses. |
| Thermal Lance | changed | 1.5 s | Melee, medium | Melee: a long thrust through a line, lights all of it. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Hot Coil | old | 1 | any | +2 Burn Damage; -4 Max HP |
| Dry Grass | new | 2 | 2 | +1 Burn Spread Targets |
| Flash Point | new | 3 | 1 | A hit on a burning enemy deals the five ticks of its fire at once, then lights it again if the weapon does. **(code)** |
| Pyrojoy | changed | 3 | 1 | +2% Attack Speed for every burning enemy, up to +40%. **(code)** |
| Firestorm | new | 5 | 1 | A burning enemy that dies lights EVERYBODY within the spread radius; hits deal 25% less |

| character | from | what it does |
|---|---|---|
| Pyromaniac | changed | Every hit lights, whatever the weapon. Hits themselves deal 50% less. |

**The combination**: Firestorm in a horde is a chain that runs through the whole arena.
Flash Point does nothing there and everything on the boss, so a full build wants both.

## 3. Poison

**How it plays.** One dose is 1 damage a second for ever, and doses add up without a limit.
The player looks for the most HITS, not the biggest ones, and then stays alive while the
debt is collected. The best boss build in the game and the slowest start.

**Class `chemical`**: 2: +1% Poison Chance, 3: +5% Poison Rate, 4: +1% Poison Chance,
5: +5% Poison Rate, 6: +1% Poison Chance and +5% Poison Rate.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Toxic Dart | old | 0.85 s | Ranged, low | One dart, one certain dose. |
| Pest Sprayer | changed | stream | nothing | 1 damage and a 5% chance of a dose on every hit. |
| Gas Grenade | old | 2.4 s | Elemental, low | A cloud that doses whoever stands in it. |
| Poison Dagger | old | 1.15 s | Melee, low | Melee: two doses with every stab. |
| Catalyst Rifle | new | 1.5 s | Ranged, medium | No poison of its own. +1 damage for every dose on the target, up to +20. **(code)** |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Leaky Canister | old | 1 | any | +2% Poison Chance; Hits have a 3% base chance to cause 1 poison |
| Weak Knees | new | 2 | 1 | Enemies with 5 or more doses deal 20% less damage. **(code)** |
| Plague Vector | changed | 3 | 1 | A poisoned enemy that dies hands half its doses to the nearest one. **(code)** |
| Terminal Dose | new | 4 | 1 | An enemy whose poison would kill it within 3 seconds dies at once. **(code)** |
| Concentrate | new | 5 | 1 | +1 Poison Damage, so every dose counts twice; hits deal 50% less |

| character | from | what it does |
|---|---|---|
| Toxicologist | changed | Every hit leaves a dose. Hits themselves deal 70% less. |

**The combination**: Plague Vector lets the crowd carry the poison to the boss. Kill the
little ones next to him and their doses land on him.

## 4. Bleed

**How it plays.** Up to ten stacks, gone after two and a half seconds without a new one. Ten
stacks are 20 damage a second, so the player glues themselves to one strong enemy. Mostly
melee.

**Class `bloody`** (exists, new steps): 2: +4% Bleed Chance, 3: +4% Bleed Chance,
4: +10% Bleed Rate, 5: +4% Bleed Chance, 6: +1 Bleed Damage. That last point doubles the
status, so it comes only at the end.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Serrated Drill | old | 1.5 s | Melee, low | Melee: seven small bites, each may wound. Fills the stacks fastest. |
| Kukri | old | 1.7 s | Melee, medium | Melee: two crossed cuts, two chances. |
| Glaive | old | 1.5 s | Melee, medium | Melee: long reach, everybody it catches bleeds. |
| Bone Saw | old | 1.4 s | Melee, medium | Melee: half its cuts wound, +50% against the bleeding. |
| Throwing Knives | changed | 0.85 s | Ranged, low | The ranged one: each knife has a 35% chance of a wound. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Sharp Blade | old | 1 | any | +10% Bleed Chance; Hits have a 20% base chance to cause 1 bleed |
| Pacemaker | old | 2 | any | +25% Bleed Rate |
| Arterial Spray | new | 3 | 1 | An enemy that dies with 5 or more stacks passes 5 to the nearest one. **(code)** |
| Feeding Frenzy | new | 4 | 1 | +20% Attack Speed while any enemy carries a full 10 stacks. **(code)** |
| Open Veins | new | 5 | 1 | Bleeding has no limit of stacks; hits deal 30% less |

| character | from | what it does |
|---|---|---|
| Bloodletter | changed | Heals 1 HP for every 40 bleed damage dealt, and in no other way: no regeneration, no lifesteal. **(code)**: switching off the rest |

**The combination**: Serrated Drill with Open Veins on a boss. Nothing is safer to give an
absurd ceiling to, because it needs the player to stand next to him the whole time.

## 5. Cold

**How it plays.** Slow alone kills nobody. It buys room, and the weapons of this build hit
much harder whatever is already slowed. One weapon slows, the rest shatter. The best partner
in co-op, because everybody uses the slow.

**Class `cold`**: 2: +5% Slow Chance, 3: +5% Slow Power, 4: +5% Slow Chance, 5: +5% Slow Power,
6: +5% of both.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Frost Sprayer | old | stream | Elemental, low | A short cold fog. Slows, hardly hurts. |
| Cryo Grenade | old | 2.8 s | Elemental, low | Leaves a patch of winter. |
| Icicle Rifle | old | 1.05 s | Ranged, medium | +70% against the slowed. |
| Ice Pick | old | 1.05 s | Melee, medium | Melee: double against the slowed. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Damp Rag | old | 1 | any | +5% Slow Chance; Hits have a 12% base chance to cause 1 slow |
| Frost Vent | old | 2 | 1 | Every 4s: put 1 slow on enemies within 260 |
| Black Ice | new | 3 | 1 | A hit on a slowed enemy has a 10% chance to shock it, so it stops for 0.6 s. **(code)** |
| Frost Core | old | 4 | any | +20% Slow Chance; Hits have a 10% base chance to cause 1 slow; +25% damage to targets with slow |
| Absolute Zero | new | 5 | 1 | Everybody within 250 of you is always slowed, twice as strongly; -15% Movement Speed |

| character | from | what it does |
|---|---|---|
| Frostbite | changed | Every hit slows. +40% damage to the slowed, -40% to everybody else. |

**The combination**: Absolute Zero and Ice Pick turn the coldest build into a melee one.

## 6. Lightning

**How it plays.** Arcs jump to the nearest enemies by themselves. The weapon hardly matters;
Elemental Damage does, because every arc earns all of it. The player collects one stat and
walks where the crowd is thickest.

**Class `elemental`**: as agreed in builds.md.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Tesla Rifle | old | 1 s | Elemental, medium | One enemy, then the next three. |
| Capacitor Pistol | old | 1 s | Elemental, medium | Every fifth shot lets the whole charge go. |
| Stun Grenade | old | 1.9 s | Elemental, medium | Stuns half of what it catches. |
| Cattle Prod | old | 1.5 s | Elemental, full | Melee: one hard jolt that always shocks. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Soldering Iron | old | 1 | any | +1 Elemental Damage |
| Static Soles | changed | 2 | any | Every 20 steps: deal 3 damage + 50% Elemental Damage to the 2 nearest enemies |
| Grounding Rod | new | 3 | 1 | Arcs ignore armour and have a 15% chance to shock. **(code)** |
| Conductor | new | 4 | 2 | Every arc, from weapons and items, hits one more enemy. **(code)** |
| Storm Crown | old | 5 | 1 | +3 Elemental Damage; Every 1s: deal 8 damage + 100% Elemental Damage to the 4 nearest enemies |

| character | from | what it does |
|---|---|---|
| Tesla | changed | Every attack that hits also throws an arc at the 2 nearest enemies: 2 damage + 100% Elemental Damage, at most three times a second. Weapons deal 50% less. **(code)**: the limit |

**The combination**: Conductor improves Static Soles, Storm Crown and the character at once.

## 7. Precision

**How it plays.** A shot every second or two, and each one kills something that matters.
Keeps its distance, stands still for a moment, lets the crowd come and picks out the
dangerous ones.

**Class `precision`**: 2: +3% Crit Chance, 3: +30 Range, 4: +3% Crit Chance, 5: +30 Range,
6: +5% Crit Chance.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Long Rifle | old | 2.2 s | Ranged, full | The sniper. |
| Overwatch Rifle | old | 1.6 s | Ranged, full | Shoots the farthest enemy, harder beyond 450. |
| Marksman Rifle | old | 0.95 s | Ranged, medium | Every hit on the same enemy lands harder. The boss weapon. |
| Hand Cannon | old | 1.3 s | Ranged, full | One big round through three. The crowd weapon. |
| Bayonet | old | 1.25 s | Melee, full | Melee: one long thrust, a quarter of them crit. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Glass Eye | old | 1 | any | +4% Crit Chance |
| Spotting Scope | old | 2 | 2 | +20% damage to enemies beyond 350 |
| Exit Wound | new | 3 | 2 | A critical shot goes through one more enemy. **(code)** |
| Hollow Points | old | 4 | any | +0.5 Crit Multiplier; +5% Crit Chance |
| Overkill | new | 5 | 1 | Damage a kill did not need goes to the nearest enemy, and on while there is any left. **(code)** |

| character | from | what it does |
|---|---|---|
| Bullseye | changed | Critical hits deal four times the damage instead of twice. All others deal half. |

**The combination**: Overkill with a Long Rifle. A shot of 200 into bugs of 2 HP cleans out a
pack, which is exactly what this build cannot do otherwise.

## 8. Rapid fire

**How it plays.** The noise build. Many small bullets, everything that counts attacks or
hits works overtime. Each bullet is so small that an armoured shell shrugs it off.

**Class `rapid`** (exists, new steps): +3% Attack Speed at 2, 3, 4 and 5, +6% at 6.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Rivet Repeater | old | 0.5 s | Ranged, low | The plain one. |
| Suppressed SMG | old | 0.24 s | Ranged, low | A stream at whatever is weakest. |
| Heavy Stubber | old | 0.27 s | Ranged, low | Hard and fast until it overheats. |
| Belt Feeder | old | 0.91 s | Ranged, low | Spins up to three times its pace. |
| Tommy Gun | old | 0.85 s | Ranged, low | Every hit speeds it up, until you pause. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Loose Bolts | old | 1 | any | +5% Attack Speed |
| Adrenal Injector | old | 2 | 2 | Each kill: +3% Attack Speed for 3s, up to 5 times |
| Acid Belt | new | 3 | 2 | Hits have a 4% base chance to cause 1 corrode: -5 Armor, up to 5 times |
| Tracer Belt | new | 4 | 1 | One attack in 10 deals x4 damage |
| Red Line | new | 5 | 1 | +60% Attack Speed; every 40 attacks cost 1 HP. **(code)** |

| character | from | what it does |
|---|---|---|
| Riveter | changed | +40% Attack Speed. The Melee, Ranged and Elemental Damage collected count 50% less. |

**The combination**: Tracer Belt on a stream weapon is a heavy round several times a second.

**Watch out**: this build multiplies every "chance on hit" of the others. Statuses from items
have to be balanced against it first.

## 9. Explosions

**How it plays.** Slow, and the target is a place rather than an enemy. The player gathers a
crowd by walking round it, then removes it with one shot.

**Class `explosive`**: +4% Area Size at 2, 3, 4 and 5, +8% at 6.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Slag Mortar | old | 1.7 s | Ranged, medium | Bursts on the first thing it meets. |
| Sticky Charge | old | 1.9 s | Ranged, medium | Lands, blinks, then takes the crowd with it. |
| Cluster Bomb | old | 2.8 s | Ranged, low | One bomb, then six small ones. |
| Rocket Pod | old | 2.6 s | Ranged, low | Four small rockets that steer themselves. The answer to fast ones. |
| Sledgehammer | old | 2.18 s | Melee, medium | Melee: comes down once, and the floor comes up. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Short Fuse | old | 1 | any | +10% Area Size |
| Direct Hit | new | 2 | 2 | An explosion deals 30% more to the enemy nearest its centre. **(code)** |
| Chain Detonator | old | 3 | 2 | Explodes on every kill for 3 damage in a 140 radius |
| Aftershock | new | 4 | 1 | Every weapon explosion repeats after half a second, in the same place, at 40% damage. **(code)** |
| Singularity Core | old | 5 | 1 | +20% Area Size; Every 10 kills: explode on the target for 20 damage in a 260 radius |

| character | from | what it does |
|---|---|---|
| Demolitionist | changed | +25% Area Size, and every kill explodes for 3 in a 140 radius. Hits that are not explosions deal 40% less. **(code)** |

**The combination**: Chain Detonator kills bugs of 2 HP, so one shot into a pack of
Scuttlebacks can take all of it. An Aftershock never repeats itself.

## 10. Heavy blows

**How it plays.** Slow melee weapons that kill whatever they touch and send it flying. The
player decides who dies next and has to survive the pause after it. Armour does not matter.

**Class `heavy`**: 2: +1 Melee Damage, 3: ignores 5% of armour, 4: +1 Melee Damage,
5: ignores 5% of armour, 6: +2 Melee Damage.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Pickaxe | old | 1.48 s | Melee, full | Shells do not slow it down. |
| Fire Axe | old | 1.7 s | Melee, full | The biggest plain blow. |
| Baseball Bat | old | 1.45 s | Melee, full | Sends one enemy to the other side of the arena. |
| Crowbar | old | 1.45 s | Melee, full | Extra damage to armoured ones. |
| Slug Gun | changed | 1.3 s | Melee, medium | The ranged one: a fat slug that knocks them flying and grows with Melee. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Whetstone | old | 1 | any | +1 Melee Damage |
| Hydraulic Arm | old | 2 | any | +2 Melee Damage |
| Domino | new | 3 | 1 | An enemy knocked back hurts those it runs into, for 30% of the blow. **(code)** |
| Follow-Through | new | 4 | 1 | A melee blow that kills skips half the pause before the next one. **(code)** |
| Dead Weight | new | 5 | 1 | Melee blows deal twice the damage; -40% Attack Speed. **(code)** |

| character | from | what it does |
|---|---|---|
| Wrecker | new | The Melee Damage collected counts 50% more, and blows knock twice as far. Ranged and elemental weapons deal half. **(code)**: the knockback |

**The combination**: Baseball Bat and Domino. The bug that flies away is the projectile.

## 11. Fists

**How it plays.** Quick melee in the middle of the crowd. The punches are plain; what grows is
the combo: hits without a pause make the next ones stronger, and a break of two seconds ends
it. The opposite of heavy blows, which want room.

**Class `fist`**: as agreed in builds.md.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Servo Fists | old | 1 s | Melee, medium | Left, right, left, right. |
| Brass Knuckles | old | 1.15 s | Melee, medium | Uppercuts, a fifth of them crit. |
| Combo Gloves | old | 1.08 s | Melee, medium | Jab, jab, and then the one that lands. |
| Spike knuckles | agreed | open | Melee, medium | From the bouncing build. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Hand Wraps | new | 1 | any | Combo: each melee hit gives +1% damage, up to +10%, until 2 s pass without one. **(code)** |
| Close Quarters | old | 2 | 2 | +20% damage to enemies within 200 |
| Second Skin | new | 3 | 1 | +1 Armor for every 2 enemies within 200, up to +6 |
| One-Two | new | 4 | 1 | Every third melee attack strikes twice. **(code)** |
| Title Belt | new | 5 | 1 | The combo has no limit and only ends when you are hit. **(code)** |

| character | from | what it does |
|---|---|---|
| Brawler | changed | Has a combo from the start, up to +40%. Range of all weapons is halved. **(code)** |

**The combination**: Title Belt makes dodge and blocked hits an attacking stat.

## 12. Machines

**How it plays.** Weapons that set down turrets and drones. The player chooses the place and
then defends it, or carries the light ones along. It gives the stat ENGINEERING, which is
read by nothing today, its meaning: **damage of machines**. **(code)**

**Class `machine`**: 2: +1 Engineering, 3: machines shoot 5% faster, 4: +1 Engineering,
5: machines shoot 5% faster, 6: +2 Engineering.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Pocket Turret | old | 0.55 s | Engineering, medium | Two turrets that stand where you put them. |
| Mortar Nest | old | 1.4 s | Engineering, full | Shells the crowd from far away. |
| Wasp Drone | old | 0.45 s | Engineering, medium | Flies with you. For those who do not want to stand. |
| Monkey Wrench | changed | 1.45 s | Melee and Engineering, medium | Melee: every blow that lands makes your machines shoot 15% faster for 2 s. **(code)** |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Spare Parts | new | 1 | any | +1 Engineering |
| Oil Can | new | 2 | any | Machines shoot 12% faster. **(code)** |
| Tow Cable | new | 3 | 1 | Every 8s your standing machines are set down again around you. **(code)** |
| Blueprint | new | 4 | 1 | Every weapon that sets down machines sets down one more. **(code)** |
| Assembly Line | new | 5 | 1 | Every 30 kills by machines set down a Pocket Turret until the end of the wave, at most 5. **(code)** |

| character | from | what it does |
|---|---|---|
| Foreman | new | +1 machine for every weapon that sets them down. Everything held in the hand deals 60% less. **(code)** |

**The combination**: Tow Cable and Mortar Nest, a fort that walks. In co-op a fort is worth
more, because the others can come back to it.

**The most expensive build to make**: nearly every item needs code. Best left for last.

## 13. Tank

**How it plays.** Wants to be hit. Armour and health are what the weapons grow with, and
attackers hurt themselves. In co-op the one the crowd is busy with.

**Class `guard`**: 2: +1 Armor, 3: +5 Max HP, 4: +1 Armor, 5: +5 Max HP, 6: +2 Armor.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Shield Bash | old | 1.4 s | Armor | Melee: the armour is the weapon. |
| Siege Gun | old | 1.3 s | Max HP, 6% | Fires a piece of you. |
| Port Gun | new | 1.4 s | Armor | A gun behind a small shield: Shield Bash for those who want range. |
| Grudge Hammer | new | 1.8 s | Melee, medium | Melee: all damage taken since the last blow is added to the next one, up to twice its own. **(code)** |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Tin Bucket | old | 1 | any | +1 Armor |
| Loudspeaker | new | 2 | 1 | Enemies within 500 go for you and not for the other players; +2 Armor. Alone it is only the armour. **(code)** |
| Thorn Matrix | old | 3 | any | +1 Armor; Each hit you take: deal 5 damage + 100% Armor to the enemy |
| Juggernaut Frame | old | 4 | any | +45 Max HP; +4 Armor; -6% Movement Speed |
| Immovable | new | 5 | 1 | No hit takes more than 8% of your max HP; -20% Movement Speed |

| character | from | what it does |
|---|---|---|
| Porcupine | changed | Each hit taken deals 5 damage + 200% Armor to the attacker. Weapons deal 40% less. |
| Colossus | old | 220 Max HP, 320 Movement Speed, -20% Attack Speed; +1 Melee Damage for every 20 Max HP, up to +40. |

**The combination**: Siege Gun, Juggernaut Frame and Colossus make one stat pay three times.

**Watch out**: scrap falls from the dead, so a tank that only survives is poor. Thorns have to
be good enough to kill the small ones by themselves.

## 14. Regeneration

**How it plays.** Loses health all the time and gets it back. The weapons are driven by
healing that really happened: at full health nothing is healed, so this one steps INTO
danger where everybody else steps out. That is what makes it different from the tank, who
does not lose health in the first place.

**Class `medical`**: 2: +0.2 HP Regen, 3: +4 Max HP, 4: +0.2 HP Regen, 5: +4 Max HP,
6: +0.4 HP Regen.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Suture Gun | new | 0.9 s | Ranged, medium | The plain one. One kill in ten heals 1 HP. |
| Feedback Rifle | new | 1.3 s | Ranged, medium | +2 damage for every HP healed in the last 5 seconds, up to +20. **(code)** |
| Pulse Emitter | new | by healing | HP Regen | Has no pace: every 5 HP healed let go a shock wave round you. **(code)** |
| Defibrillator | new | 1.5 s | Melee, medium | Melee: a jolt that shocks and heals 1 HP when it hits. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Drip Feed | old | 1 | any | +0.2 HP Regen |
| Nano Paste | old | 2 | any | +0.5 HP Regen |
| Overflow Valve | new | 3 | 1 | Healing above full health becomes a shield, up to 20% of max HP, and counts as healing. **(code)** |
| Stim Pump | old | 4 | 2 | +1 HP Regen; Each heal: +15% Attack Speed for 2s |
| Living Battery | new | 5 | 1 | Every HP healed deals 4 damage to the nearest enemy. **(code)** |

| character | from | what it does |
|---|---|---|
| Field Surgeon | changed | HP Regen counts double, and starts at +1. Lifesteal does nothing, -25 Max HP. **(code)** |
| Medic | new | Half of what is healed also goes to every other living player within 300. +1 HP Regen, -20% damage. Alone it goes to nobody, so alone it regains the 20%. **(code)** |

**The combination**: Overflow Valve and Pulse Emitter. The shield is always being chipped, so
the healing never stops and neither do the waves.

**Watch out**: a build that cannot die is boring. The numbers have to leave it dead when it
takes three strong hits in a row.

## 15. Runner

**How it plays.** Damage and safety come from moving. It never fights where it stands, it
shoots behind itself and leaves things on the floor. Stopping costs everything.

**Class `swift`**: 2: +2% Movement Speed, 3: +2% Dodge, 4: +2% Movement Speed, 5: +2% Dodge,
6: +3% Movement Speed.

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Kinetic Rifle | old | 1.1 s | Movement Speed | The faster your legs, the harder it hits. |
| Rear Guard | old | 1 s | Ranged, medium | One forwards, one backwards. |
| Mine Layer | old | 2 s | Ranged, medium | Mines left on the way, for whoever follows. |
| Scythe Arm | changed | 1.8 s | Melee and Movement Speed, low | Melee: a cut in passing. The more it catches, the harder it cuts. |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Rubber Treads | old | 1 | any | +3% Movement Speed |
| Coiled Spring | old | 2 | 2 | +3% Dodge; Each dodge: +20% Attack Speed for 4s |
| Flywheel | old | 3 | 2 | +3% Attack Speed for every 1s on the move, up to +24% Attack Speed |
| Mirror Plating | old | 4 | 1 | +8% Dodge; Each dodge: explode around you for 12 damage in a 190 radius |
| Slipstream | new | 5 | 1 | While moving +20% Dodge and +25% damage; while standing -10 Armor |

| character | from | what it does |
|---|---|---|
| Marathoner | changed | +10% Attack Speed for every second on the move, up to +80%. Standing still for half a second loses all of it. 80 Max HP. |
| Matador | old | +15% Dodge, and each dodge explodes round the player. |

**The combination**: Mirror Plating makes running THROUGH a pack an attack.

**Watch out**: the player already outruns every chaser. Speed items make a safe thing safer,
so the class gives little of it.

## 16. Scrap

**How it plays.** Every shop asks the same question: spend it, or keep it because it makes
you stronger. **It has no weapons and no class on purpose**: money suits any rack, and four
weapons about coins would be joke weapons.

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Coin Slot | old | 1 | any | +5% Currency Gain |
| Piggy Bank | old | 2 | 1 | Each wave survived: 10% interest on scrap held (max 10) |
| Investor's Ledger | changed | 3 | 1 | +1% damage for every 10 scrap held, up to +25% |
| Compound Interest | old | 4 | 1 | Each wave survived: 15% interest on scrap held (max 35) |
| Golden Heart | old | 5 | 1 | +20% Currency Gain; +1 Max HP for every 5 scrap held, up to +100 Max HP |

| character | from | what it does |
|---|---|---|
| Hoarder | changed | +1% damage for every 4 scrap held, up to +80%. Without scrap 30% less. |
| Pawnbroker | old | Each sale gives +5 scrap and +2% Attack Speed for good, up to 40 times. |

**The combination**: Hoarder with Investor's Ledger and Golden Heart: one full purse pays
three times, and one shopping spree takes all of it away.

---

## 17. Piercing

**How it plays.** One shot goes through the whole queue. The player runs so that the crowd
strings out behind, turns round and shoots along it. Where bouncing leaves the target to
chance, here the player's own path decides how many get hit.

**Rules.** Piercing counts for guns and beams. A blow has no piercing, because it already hits
everything its motion covers. A shot uses up its piercing first and only then bounces. No
weapon here grows with a full stat, for the same reason as in bouncing: every enemy on the way
earns the bonus again.

**Class `piercing`**: enemies behind the first one take more damage: 2: 3%, 3: 6%, 4: 9%,
5: 12%, 6: 15%. **(code)**

| weapon | from | pace | grows with | what it does |
|---|---|---|---|---|
| Crossbow | changed | 1.15 s | Ranged, medium | The plain one: a bolt through one enemy into the next. No longer slows. |
| Anti Tank Rifle | old | 1.5 s | Ranged, low | Through six. Each one it passes makes the next hit 30% harder. |
| Harpoon Gun | old | 1.6 s | Ranged, medium | Through two, and shoves them back hard. |
| Coil Lance | old | 1.9 s | Ranged, medium | Charges for half a second, then goes through everything. |
| Rebar Spear | changed | 1.45 s | Melee, medium | Melee: a long thrust. When it lands, a bar flies on straight ahead for half the damage, through two. **(code)** |

| item | from | tier | copies | what it does |
|---|---|---|---|---|
| Waxed Rounds | new | 1 | any | Enemies behind the first one take 5% more damage. **(code)** |
| Line Finder | new | 2 | 1 | Guns with piercing aim where the most enemies stand in one line. **(code)** |
| Railgun Coil | old | 3 | any | +1 Piercing; +1 Ranged Damage |
| Dead End | new | 3 | 1 | With nobody behind the target, every piercing the shot has left adds 20% damage, up to +100%. **(code)** |
| Return Stroke | new | 5 | 1 | At the end of its range a shot turns back once, with the piercing it has left, and may hit everybody again. **(code)** |

| character | from | what it does |
|---|---|---|
| Skewer | new | +3 Piercing. The first enemy a shot hits takes 50% less. **(code)** |

**The combination**: Return Stroke with an Anti Tank Rifle and Railgun Coils. The shot comes
back through the same queue already at several times its damage.

**Next to precision**: Hand Cannon and Long Rifle pierce too, but they stay there. Precision
picks one target and makes it count, piercing does not care who stands first.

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
| Phoenix | old | 45 Max HP; survives a killing blow with full health once a wave. |
| Prototype | changed | Each wave survived gives two random stats for good. Starts with 10% less damage. |

## Bridges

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
| Overflowing Toxins | changed | 3 | 1 | poison, regeneration | +3% Poison Chance; +0.1 HP Regen for every 100 poisonings, up to +2 |
| Red Harvest | new | 3 | 1 | bleed, tank | Enemies that bleed deal 2 less damage to you. **(code)** |
| Hot Barrels | new | 2 | 2 | rapid, fire | One attack in 12 lights what it hits. **(code)** |
| Rubber Bullets | new | 2 | 1 | bouncing, heavy | A hit after a bounce knocks back twice as far. **(code)** |
| Live Wire | new | 3 | 1 | bouncing, lightning | Every bounce throws an arc at the nearest enemy: 2 damage + 50% Elemental Damage. **(code)** |
| Fresh Point | new | 3 | 1 | bouncing, piercing | Every bounce gives the shot one piercing back. **(code)** |
| Return Address | new | 4 | 1 | bouncing, explosions | The last hit of a shot that has bounced explodes for 6 damage in a 110 radius. **(code)** |
| Smart Turrets | new | 3 | 1 | machines, precision | Machines gain all your Crit Chance and aim at the strongest enemy in reach. **(code)** |
| Blast Plating | new | 3 | 1 | explosions, tank | Each hit you take: explode around you for 6 damage + 50% Armor. **(code)** |
| Pressure Cooker | new | 3 | 1 | regeneration, explosions | Every 15 HP healed: explode around you for 15 damage in a 200 radius. **(code)** |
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
| Vampire | new | bleed, regeneration | Loses 1 HP a second. Every kill of a bleeding enemy heals 2. **(code)** |
| Gunsmith | new | rapid, precision | Attack Speed above +50% turns into Crit Chance, half for half. **(code)** |
| Lightning Rod | new | tank, lightning | Each hit taken throws an arc at the 4 nearest enemies: 4 damage + 100% Elemental Damage. +4 Armor, -30% damage. |
| Daredevil | changed | fists, regeneration | +8% damage for every 10% of HP missing. Healing stops at 70% of max HP. **(code)** |
| Banker | old | scrap | -25% Currency Gain; 25% interest on scrap held after each wave (max 40). |

---

## How much of it there is

| | with everything accepted | today |
|---|---|---|
| items | 134 | 150 |
| weapon families | 89 | 123 |
| characters | 36 | 63 |

Whatever is in neither this file nor builds.md would go at the very end, as agreed.

## What has to be decided

| question | Claude's proposal |
|---|---|
| **Will a player find their build in the shop?** A shop screen shows about 2.6 items. With this file accepted whole there are 134 in the pool and five of them belong to any one build, so one turns up about every tenth screen, bridges not counted. | Do for items what weapons already have: 2 item offers in 10 come from the classes on the rack. That is one about every other screen. Without it no build here comes together. |
| Are sixteen builds too many? | Not to design, but to make at once. The order is below. |
| Do slow and shock work on bosses? | Half as strong, or the cold build switches the boss off. |
| May two builds have a character with the same idea ("every hit does X, hits deal less")? | Yes for fire, poison and cold. It is the clearest way to start a status build. |

**Order**, by how much is ready and how little code it needs:

1. Precision, rapid fire, heavy blows: mostly old pieces, and the base the others are measured against.
2. Fire, poison, bleed, cold: the statuses exist, one or two new rules each.
3. Explosions, lightning, tank.
4. Piercing, regeneration, runner, fists, scrap.
5. Machines, then the bridges, once both sides of each are in the game.

**The weakest three, in Claude's own opinion**: runner, because the player is already faster
than everything; fists, which live off one mechanic, the combo; scrap, which is a way of
shopping more than a way of fighting. If something has to go, these first.
