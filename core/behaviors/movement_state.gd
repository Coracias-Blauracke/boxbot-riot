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
