# Sound proposal

How the sounds of this game could be made and played. **An idea, nothing of it is in the
game**; it waits until the builds are done. The user decides.

The aim: six weapons a player and a full screen of bugs should sound busy and pleasant, never
like a wall of noise. Brotato does this well. Its way of playing sounds is worth learning
from; its files are somebody else's and none of them is used.

## Why it sounds good

Most of it is the mix and not the single file. Read from Brotato's scripts and measured on
its files:

| what it does | numbers there |
|---|---|
| several recordings of one weapon, one drawn at random for each shot | pistol 5, SMG 9, minigun 8 |
| a random pitch for each shot | 20% down to 20% up |
| shots are quiet, hits are at full volume, so one hears the hit and not the gun | pistol and SMG -10 dB, minigun -15 dB |
| a limit of sounds at once; when it is full, new ones are dropped | 12 for shots, 12 for hits, one of each started a frame |
| a hit is heard from its place on the map, the player's own shot is not | |
| the faster the weapon, the shorter its sound | the main hit lasts 0.03 s for the SMG, 0.2 to 0.3 s for the pistol, 0.5 to 0.6 s for the sawn-off shotgun |

What the single sounds have in common: a strong low thump at the front. The pistol adds a
sharp crack on top. A punch is a dull thump of about 0.1 s with hardly any high tones.

## How to play them here

- 3 to 5 recordings for each KIND of weapon, not for each of the weapon families.
- Random pitch: 20% either way for light weapons, about 8% for heavy ones, or a sniper rifle
  sounds like a toy every few shots.
- Shots about 10 dB under hits. Very fast weapons lower still.
- A limit of sounds at once. With four players it matters more here than in Brotato. A dropped
  shot is not missed; a player getting hurt must never be dropped.
- Buses for shots, hits, player, interface and music, each with a volume of its own.

## How to make one sound

Three ways: a generator that takes a description (ElevenLabs makes sound effects), free
packs (Kenney, Freesound, the Sonniss bundles), or own recordings. **Check the licence before
anything goes into the game**: it has to allow use in a game that is sold, on Freesound for
each file separately.

A description that works names five things: what it is, its body, its top, how dry it is, how
long it lasts.

> [what], [low part], [sharp part], dry, no reverb, [length], arcade game sound effect

| sound | description to start from |
|---|---|
| pistol | short punchy cartoon pistol shot, deep low thump with a crisp snap on top, dry, no reverb, very short tail, 0.2 seconds, arcade game sound effect |
| fast gun | single very short muted gun tick, soft low thump, little high end, dry, no reverb, no tail, 0.05 seconds, arcade game sound effect |
| shotgun | chunky cartoon shotgun blast, heavy bass punch, short crunchy noise on top, dry, short tail, 0.5 seconds, arcade game sound effect |
| sniper, heavy gun | powerful single cannon-like shot, very deep thump, sharp metallic crack, short tail, 0.6 seconds, arcade game sound effect |
| fist | dull heavy punch on a soft body, deep thump, no high frequencies, dry, 0.1 seconds, game sound effect |
| blade | quick light sword swish, airy, soft, no metal ring, dry, 0.2 seconds, game sound effect |
| bug hit | soft squishy impact on an insect shell, small crunch, satisfying, dry, 0.15 seconds, game sound effect |
| bug dies | small wet pop with a crunchy shell crack, funny, satisfying, dry, 0.25 seconds, game sound effect |
| scrap picked up | tiny bright metal clink, pleasant, short, dry, 0.1 seconds, game sound effect |
| player hurt | hollow metal clang on a robot body, low, alarming, dry, 0.3 seconds, game sound effect |

Then, for each one:

1. Generate 10 or more, keep the 3 to 5 that sound like one family.
2. Cut the silence at the front. The thump has to start at once, or the gun feels late.
3. Cut the tail and fade it out. A generator that cannot make very short sounds is fine: only
   the front is needed.
4. Bring all recordings of one weapon to the same loudness.
5. If it is thin, lay a second, low thump under it. If it tires the ear, lower what is above
   about 6 kHz.

## How to judge it

One shot on its own proves little. Listen to these three:

- one pistol for a minute: is it still pleasant?
- six fast weapons in a horde: can one still hear the hits and getting hurt?
- a slow heavy weapon among fast ones: does it stand out?

## Order

1. Pistol, bug hit and bug death with the rules of playing above. If these three are pleasant in
   a horde, the rest will be too.
2. The other kinds of weapon, scrap, player hurt.
3. Interface, waves, music.
