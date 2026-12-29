class_name MovementState
extends RefCounted

## What ONE enemy's movement remembers between frames.
##
## A MovementBehavior is a .tres, and Godot caches those globally: every enemy
## carrying the same behaviour shares one resource. Anything kept on it - which
## way to circle, which zone it was in - would be shared by the whole wave, and
## every Lyrehorn would turn the same way on the same frame. So the ENEMY owns
## one of these and hands it in on every call, the split EffectInstance exists
## for on the effect side.
##
## Deliberately a few plain fields rather than a dictionary, so a typo is an
## error and not a silent new key.

## Which zone the behaviour put the enemy in last frame. Its meaning belongs to
## the behaviour; 0 means "not decided yet", which is how a fresh enemy starts.
var zone: int = 0

## +1 or -1: which way round the target the enemy circles. 0 until chosen.
var turn: float = 0.0

## The direction the enemy actually moved last frame, separation included -
## written by the view, read by a behaviour that wants to continue a motion
## rather than start a new one.
var heading: Vector2 = Vector2.ZERO

## Seconds left in a timed phase - a wind-up, a dash. Its meaning belongs to the
## behaviour.
var clock: float = 0.0

## A direction the behaviour has COMMITTED to, such as where a charge goes. Kept
## apart from heading because it must not follow the target once chosen.
var aim: Vector2 = Vector2.ZERO

## True while the behaviour wants its direction taken exactly as given: crowd
## separation steering is skipped, so a wind-up stays still and a dash goes
## straight. The soft crowd push still applies - it is not steering but bodies
## not sitting inside each other.
var committed: bool = false

## The arena this body can walk, written by the view, for a behaviour that goes somewhere other
## than the player. Empty until the view writes it - a behaviour must cope.
var arena: Rect2 = Rect2()

## How far from the edge it is heading at the current leg turns, as a share of
## the arena's size on that axis. Rolled per leg by a wanderer.
var edge_margin: float = 0.0

## A point the behaviour is walking to, such as the end of a stroll.
var goal: Vector2 = Vector2.ZERO

## Where the target was last frame and how fast it is moving, smoothed - for a
## behaviour that heads for where the target is GOING rather than where it is.
## Measured from the positions handed in, so core/ needs nothing from the view.
var target_last: Vector2 = Vector2.ZERO
var target_velocity: Vector2 = Vector2.ZERO
