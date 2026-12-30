class_name ItemData
extends ShopEntryData

## A passive item bought in the shop between waves.
##
## display_key, icon, tier and base_price all come from ShopEntryData now: they
## were never item-specific, and a weapon needs every one of them to be sold.

## How many copies one player may hold. At the limit it no longer turns up in
## their shop; selling one brings it back. 0 is no limit.
@export_range(0, 99) var max_copies: int = 0

## The classes of the build it belongs to, the same tags weapons carry. Holding
## weapons of one makes the item turn up more often, see
## ShopData.class_item_step. It does NOT count towards the class. Empty is an
## item for anybody.
@export var tags: Array[StringName] = []

@export_group("Effects")
## Plain numbers - pushed into StatsManager immediately on acquisition.
@export var static_stats: Array[StatModifier] = []

## Behaviour that depends on game state - registered with the EffectDispatcher.
@export var dynamic_effects: Array[DynamicEffect] = []

@export_group("Character appearance")
## What the robot wears for it, see AppearanceData.wearing(). Empty is an item
## that shows nowhere. The files are written by output/robot_items/draw.cjs.
@export var worn: Array[AppearanceLayer] = []

func modifiers() -> Array[StatModifier]:
	return static_stats

func effects() -> Array[DynamicEffect]:
	return dynamic_effects

# --- acquisition -----------------------------------------------------------

## Items stack up to max_copies. A weapon answers this differently, and that
## difference is the whole reason the question is asked of the entry rather than
## decided by the shop.
func can_be_acquired_by(host: Variant) -> bool:
	return max_copies <= 0 or owned_quantity(host) < max_copies

func is_offered_to(host: Variant) -> bool:
	return can_be_acquired_by(host)

func can_be_sold() -> bool:
	return true

func owned_quantity(host: Variant) -> int:
	return (host as EntityModel).items.get_quantity(self)

func acquire(host: Variant) -> void:
	(host as EntityModel).add_item(self)

func release(host: Variant) -> void:
	(host as EntityModel).remove_item(self)
