class_name AppearanceLayer
extends Resource

## One picture on top of a robot's plain boxes: an eye, a hat, a bow tie. It has
## no effect on play. It moves, squashes and mirrors with the body.
##
## A character's own are in AppearanceData.layers, a bought item's in
## ItemData.worn, and an item takes the slot from whatever was there.

## What it is drawn after. What is on or behind the head rises with it.
## APPEND-ONLY.
enum Place {
	BEHIND,
	ON_TORSO,
	ON_HEAD,
	BEHIND_HEAD,
	IN_FRONT,  ## on the torso, over the head
	ON_HAND,  ## over each hand, turned and mirrored with it
	ON_FOOT,  ## over each foot
	ON_LEG,  ## at each foot too, under it: the robot has no drawn legs
}

## When a layer of several frames moves. APPEND-ONLY, and at most three: the
## clocks of whoever draws it are a Vector3 in this order.
enum Plays {
	ALWAYS,
	WALKING,
	ATTACKING,
}

## Drawn facing right, like the body. One row of equal frames when it moves.
@export var picture: Texture2D
@export_range(1, 32) var frames: int = 1
@export var frames_per_second: float = 10.0
@export var plays: Plays = Plays.ALWAYS
## Where on the robot it sits, as output/robot_base/slot_map_v4.png names it.
@export var slot: StringName = &""
@export var place: Place = Place.ON_HEAD
## Its middle, in world units, from the middle of the body, or of the hand or
## foot it is on.
@export var offset: Vector2 = Vector2.ZERO
@export var height: float = 10.0
## How far it lifts the head while it is worn.
@export var head_lift: float = 0.0
## An item's layer shows from this many copies on, so a second radar is a
## second layer.
@export var from_copy: int = 1

func size() -> Vector2:
	return AppearanceData.sized(picture, height, true) / Vector2(maxi(1, frames), 1.0)

## The part of the picture showing once `plays` has gone on for CLOCK seconds.
func frame_region(clock: float) -> Rect2:
	var cell := picture.get_size() / Vector2(maxi(1, frames), 1.0)
	return Rect2(Vector2(cell.x * float(frame_at(clock)), 0.0), cell)

func frame_at(clock: float) -> int:
	return posmod(floori(clock * frames_per_second), maxi(1, frames))

func is_on_head() -> bool:
	return place in [Place.ON_HEAD, Place.BEHIND_HEAD]

## On a part that moves apart from the body, so `offset` starts from that part.
func is_on_limb() -> bool:
	return place in [Place.ON_HAND, Place.ON_FOOT, Place.ON_LEG]

func top() -> float:
	return offset.y - height * 0.5
