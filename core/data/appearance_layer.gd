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
}

## Drawn facing right, like the body.
@export var picture: Texture2D
## Where on the robot it sits, as output/robot_base/slot_map_v4.png names it.
@export var slot: StringName = &""
@export var place: Place = Place.ON_HEAD
## Its middle, from the middle of the body, in world units.
@export var offset: Vector2 = Vector2.ZERO
@export var height: float = 10.0
## How far it lifts the head while it is worn.
@export var head_lift: float = 0.0
## An item's layer shows from this many copies on, so a second radar is a
## second layer.
@export var from_copy: int = 1

func size() -> Vector2:
	return AppearanceData.sized(picture, height, true)

func is_on_head() -> bool:
	return place in [Place.ON_HEAD, Place.BEHIND_HEAD]

func top() -> float:
	return offset.y - height * 0.5
