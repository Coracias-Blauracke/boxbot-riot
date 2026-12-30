# Builds

Notes on each way of playing, one section a build: how it should work, and ideas for its
weapons, items, characters and mechanics. Nothing here is in the game until its state says
so. The order of work is in [roadmap.md](roadmap.md).

States: **idea** (somebody said it), **agreed** (the user decided it), **in game**.

Every number here is a starting value, class steps included. They are all balanced together
later, by simulation and by playing. Settled content is in `content/`, everything older in
`content/old/`.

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
| Tri Core Cannon | 1 | slow, one in 1.5 s | Elemental, medium: 60% | a 33% chance on every hit to put ONE random status on the enemy: burn, slow or shock | bouncy, elemental | in game |
| Spike Knuckles | 1 | a bit slower than one a second | Melee, medium: 70%; the spike deals half of the blow | a melee weapon: every blow that lands, however many it hits, throws ONE spike at a random other enemy, and the spike bounces on to one more | bouncy, fist | in game |

The chance not to use up a bounce stops at 80%: with Mirror Hull and
Homing Core a shot at 100% would never end.

### Classes

| point | state |
|---|---|
| A class gives something at every count from two weapons up, not only at 3 and 6. | agreed |
| The bouncy class does not make other weapons bounce. | in game |
| Instead it gives more damage after a bounce: 2, 4, 6, 8, 10% at 2 to 6 weapons. | in game |
| From 3 weapons a hit has a 1% chance to heal 1 HP, at 6 weapons 2%. No limit a second. If tests show it heals too much, 1% at 6. | in game |
| That bonus works on hits after a bounce only and multiplies the finished hit. Classes are meant to be subtle. | in game |
| New class `fist`: a little armour and a little dodge. Servo Fists, Brass Knuckles, Combo Gloves and the Spike Knuckles carry it. | in game |
| Its steps: +1 Armor at 2, +2% Dodge at 3, +1 Armor at 4, +2% Dodge at 5, +1 Armor and +2% Dodge at 6. | in game |
| New class `elemental`, for the weapons that grow with Elemental Damage. | in game |
| Its steps: +1 Elemental Damage at 2, 4 and 6, +3% Status Chance at 3 and 5. | in game |

### Items

| item | tier | copies | what it does | state |
|---|---|---|---|---|
| Ricochet Kit | 5 | any | +1 Bouncing for the player, so for every weapon; -35% to ALL damage, melee too | in game |
| Mirror Hull | 3 | 1 | the player's bouncing shots may pick the player as the next target and bounce off them, at no cost in bounces | in game |
| Tracking Chip | 2 | 2 | a bounce has a 25% chance to go to the nearest target instead of a random one | in game |
| Homing Core | 3 | 1 | every bounce goes to the nearest target; -5% Lifesteal, -3 Armor | in game |
| Spare Spring | 1 | any | +1 Max HP, and a 3% chance that a bounce is not used up | in game |

- "Nearest" is measured from where the shot has just hit, not from the player.
- With Mirror Hull the player is one more name in the draw: hardly ever picked in a crowd,
  always against a lone boss. Bouncing off them does no harm and lets the shot hit everybody
  again.
- **The combination**: Mirror Hull and Homing Core while standing next to a boss send a shot
  boss, player, boss. Taking both is what repairs the weak side of the build.

What each looks like on the robot: a belt of rubber balls (Ricochet Kit), a car's wing
mirrors (Mirror Hull), a radar dish on a corner of the head for each copy (Tracking Chip), a
sight in the far eye (Homing Core), the head on a spring (Spare Spring).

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

## 2. Statuses

Not started. Noted while working on bouncing.

### Burn

| point | state |
|---|---|
| A weapon that is a FIRE weapon always sets fire. The elemental ball above is not one. | agreed |
| One stack only, 5 ticks. A new hit starts them again. | in game |
| It is a damage status: worth building on alone, through Burn Damage. | agreed |
| When a burning enemy dies the fire jumps to ONE other, the nearest, within a short distance. The distance is for balancing. | in game |

Today: 3 damage a tick, a tick every half second, more with Burn Damage and Elemental Damage.
The fire jumps up to 180 units, about three robots. Fire weapons light an enemy only by chance,
from 10% a hit on the flamers to 92% on the Flare Gun.

### Poison

| point | state |
|---|---|
| Very small damage, a small chance, no end and no limit of stacks. Many small hits make it, so it suits bouncing. | in game |
