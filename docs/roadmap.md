# Roadmap

The main document: what the game has, what is being worked on, what comes later.
Update it whenever a decision is made or a piece of work ends. How the code is built
is in [CLAUDE.md](../CLAUDE.md).

## The game

Local co-op horde survivor in the vein of Brotato, for Steam. One to four players
share a screen. The players are box robots, the enemies are bugs of one nest.

## What is in the game

| area | state |
|---|---|
| Run | 20 waves, 30 s growing to 65 s, a shop after each, victory and defeat, pause and restart |
| Players | 1 to 4, keyboard and pads, lobby with character select |
| Characters | 69; Bank Shot, Pinball, Skewer, Bullseye, Wrecker, Brawler, Pyromaniac, Frostbite, Toxicologist, Bloodletter, Demolitionist, Tesla, Porcupine, Marathoner, Hoarder, Field Surgeon, Foreman, Alchemist, Trapper, Sapper, Lightning Rod, Tycoon, Standard Unit, Lone Gun, Collector, Bargain Bin, Phoenix and Prototype have their own look, the rest wear the white [B1 robot](art_guide.md#the-robot); see [character_list.md](character_list.md) |
| Weapons | 131 families in four tiers, all drawn; see [weapon_list.md](weapon_list.md) |
| Items | 198 in five tiers, those of the settled builds drawn on the robot; see [item_list.md](item_list.md) |
| Enemies | 16 species, all drawn and animated; see [enemy_list.md](enemy_list.md) |
| Arena | 8 floors, each with its own wall and spawn mounds, one picked per run |
| Statuses | bleed, burn, poison, slow, shock, corrode |
| Shop | one per player: buy, sell, merge, reroll |
| Testing | debug menu, bot simulations, capture runs |

## Now: content rebuilt around builds

The weapons, items and characters were designed in bulk and do not add up to builds a
player can aim for. They are being gone through again, one way of playing at a time:

1. Settle the build: what it does, how it feels, what sets it apart from the others.
2. Fit what already exists to it: weapons, items, characters.
3. Design what is missing.
4. Look for combinations with the builds already settled.
5. Put it in the game, and list it below.

Notes and ideas are collected in [builds.md](builds.md). In the game: **bouncing**, **piercing**, **precision**,
**heavy blows**, **fists**, **fire**,
**cold**, **poison**, **bleed**, **explosions**, **lightning**, **tank**, **runner**, **scrap**, **regeneration** and **machines**, and
the **bridges** between them, and what suits **anybody**. Nothing more is proposed. Rapid fire is
skipped for now.

**What is settled lives in `content/weapons`, `items` and `characters`. Everything designed
before waits in `content/old/`** and stays in the game until it is adapted or removed. The debug
menu can make the shop sell new content only.

General weapons and items that suit any build stay part of the game. Whatever fits no
build and is not a good general piece is removed at the very end, not before.

### Settled builds

| build | state |
|---|---|
| Bouncing | in the game, looks picked by the user |
| Piercing | in the game, waiting for the user to play it |
| Precision | in the game, waiting for the user to play it |
| Heavy blows | in the game, waiting for the user to play it |
| Fists | in the game, waiting for the user to play it |
| Fire | in the game, waiting for the user to play it |
| Cold | in the game, waiting for the user to play it |
| Poison | in the game, waiting for the user to play it |
| Bleed | in the game, waiting for the user to play it |
| Explosions | in the game, waiting for the user to play it |
| Lightning | in the game, waiting for the user to play it |
| Tank | in the game, waiting for the user to play it |
| Runner | in the game, waiting for the user to play it |
| Scrap | in the game, waiting for the user to play it |
| Regeneration | in the game, waiting for the user to play it |
| Machines | in the game, waiting for the user to play it |
| Bridges between the builds | in the game, waiting for the user to play them |
| Weapons, items and characters for anybody | in the game, waiting for the user to play them |

## Balance

Waves 1 to 5 are in the best shape. Open:

- waves 7 and 8, the first real wall for every build: whether they get easier is the user's
  decision, after playing. The choices are in [balance.md](balance.md#open-waves-6-to-9);
- waves 10 to 20 after the last increase of 3 to 14% bodies;
- what waits in `content/old/`, sold beside the settled content and with bigger numbers: 51
  weapon families, 76 items and 41 characters;
- a tank that stands still with every item that heals, see balance.md;
- co-op, scaled by a formula and never tested on a couch; it comes last.

Method and findings are in [balance.md](balance.md).

## Later

- **Next: bosses and elites.** Four bosses for wave 20 and three elites for waves 10, 15 and 18 are drawn and
  animated, see [boss_proposal.md](boss_proposal.md). Until they are in the game a Stiltfang stands in on waves
  10 and 20. Livelier attacks come once the user has fought them.
- More enemy species. Special themed waves, once the ordinary ones are approved.
- A look of its own for every other character, and for every other item on the robot.
- Item icons.
- Sound and music. There is none yet.
- Saving progress. There is none yet.
