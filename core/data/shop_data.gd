class_name ShopData
extends Resource

## The whole shop as one authored file: what it may offer, how much it charges,
## and how the odds shift as the run goes on.
##
## One resource rather than a pool plus a config, because every one of these
## numbers is meaningless without the others - a reroll cost only means anything
## against the prices it competes with.

## Every ITEM that may ever be offered. Tier decides how often, not whether.
@export var pool: Array[ItemData] = []

## Every WEAPON that may ever be offered.
##
## A SECOND POOL rather than weapons dropped into the first one, and this is the
## decision that has to survive a hundred weapons. A merged pool would let the
## mix be decided by how much content happens to exist: authoring thirty weapons
## would silently make items rarer and invalidate every balance judgement made
## before it. That is precisely the reasoning already written into
## ShopManager._draw about weighting tiers rather than items - the odds must
## come from the numbers here, never from the size of a folder.
@export var weapon_pool: Array[WeaponData] = []

@export_group("Offers")
@export var offer_count: int = 4

## Chance that any ONE slot rolls a weapon rather than an item.
##
## Rolled per slot, so a shop is usually a mix and occasionally all of one kind,
## which is what makes a roll feel like a roll. If a wave curve is ever wanted
## here, it belongs beside tier_weight_per_wave below rather than in the shop.
@export_range(0.0, 1.0) var weapon_offer_chance: float = 0.35
## First roll of the opening shops: offer a cheap T1 and another weapon.
@export var opening_weapon_waves := 0
@export var opening_weapon_price := 16

## Chance that a weapon offer is one of the FAMILIES the buyer already carries,
## at whatever tier was rolled. The more copies of a family are carried, the
## likelier it is the one - so a rack of six the same is fed, and a mixed rack
## is offered a bit of everything in it.
##
## A chance and not a weight: with 120 families, a weight of 2 made a carried
## weapon one offer in sixty and nobody could ever upgrade anything. Applied
## INSIDE the tier already rolled, so it never changes how often a weapon or a
## tier is offered. The other half of the offers stays open for a change of plan.
@export_range(0.0, 1.0) var owned_family_chance: float = 0.4

## How much likelier an ITEM is than another of its tier for every weapon the
## buyer holds of a class it carries: 0.5 is 50%. Of several classes the best one
## counts, never the sum. Like the family above it works INSIDE the tier rolled,
## so rare things stay rare and the share of weapons stays what it is.
@export var class_item_step: float = 0.0
## The most all those weapons may add: at 3.0 the item is four times as likely.
@export var class_item_most: float = 0.0

## Whether one roll may show the same item twice.
##
## Off by default. Items stack, so a repeat is not meaningless - but with a
## small pool it fills three of four slots with the same thing and reads as a
## bug rather than as luck. When the pool cannot supply enough distinct items,
## repeats come back rather than leaving slots empty.
@export var allow_duplicate_offers: bool = false

## Fraction added to every price per wave beyond the first. Keeps late-run
## currency from trivialising the shop.
@export var price_per_wave: float = 0.12

## Compounding on top of that, as WaveTable.budget_growth is on the budget. A
## late wave pays by the crowd, and the crowd compounds: with prices only rising
## in a line, a player past wave fifteen buys ten items a shop and nothing can
## touch them. 1.0 disables it.
@export var price_growth: float = 1.0

@export_group("Reroll")
@export var reroll_base_cost: int = 5
## Compounds WITHIN one visit and resets when the shop reopens, so rerolling is
## a decision rather than a free scan of the whole pool.
@export var reroll_cost_growth: float = 1.6

@export_group("Presentation")
## What a price paid in CURRENCY is marked with. A price paid in a STAT takes
## its icon from that stat's StatMetadata instead, which is the whole reason
## StatMetadata carries one.
##
## Here rather than on a screen, because it is authored content: the theme may
## end up being scrap, crystals or blood, and no scene should have to be edited
## to say so. Null draws a placeholder shape, which is what the rest of the game
## does while there is no art.
@export var currency_icon: Texture2D

@export_group("Selling")
## Fraction of the item's AUTHORED price, deliberately not of what it would cost
## today. Buy prices rise with the wave; a refund that tracked them would make
## buying early and selling late print money.
@export var sell_ratio: float = 0.5

## Common, uncommon, rare, epic and legendary. Weapons stop at four.
const TIERS := 5

@export_group("Tier odds")
## Weight of tiers 1-4 on wave one. Index 0 is tier 1.
@export var base_tier_weights: PackedFloat32Array = PackedFloat32Array([100.0, 24.0, 4.0, 0.0, 0.0])
## How much each tier's weight moves per wave. Negative for tier 1, positive for
## the rest, so the shop drifts from junk towards the good stuff on its own
## instead of needing a table per wave.
@export var tier_weight_per_wave: PackedFloat32Array = PackedFloat32Array([-3.0, 1.0, 1.2, 0.9, 0.0])

## Weights for this wave, floored at zero so a declining tier drops out rather
## than going negative and inverting the pick.
func tier_weights_for(wave_number: int) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	var waves_in := float(maxi(1, wave_number) - 1)

	for index in TIERS:
		var base := base_tier_weights[index] if index < base_tier_weights.size() else 0.0
		var slope := tier_weight_per_wave[index] if index < tier_weight_per_wave.size() else 0.0
		result.append(maxf(0.0, base + slope * waves_in))

	return result

## The weight of an item inside its tier, 1.0 being an item like any other, for
## a buyer holding HELD weapons of its class.
func class_item_weight(held: int) -> float:
	return 1.0 + clampf(class_item_step * float(held), 0.0, maxf(0.0, class_item_most))

func price_for(entry: ShopEntryData, wave_number: int) -> int:
	if entry == null:
		return 0
	var waves := float(maxi(1, wave_number) - 1)
	var scale := (1.0 + price_per_wave * waves) * pow(price_growth, waves)
	return maxi(0, roundi(float(entry.base_price) * scale))

func sell_price_for(entry: ShopEntryData) -> int:
	return maxi(0, floori(float(entry.base_price) * sell_ratio)) if entry != null else 0

## Everything offerable, in one list, for the roll pipeline to filter.
##
## Merged HERE rather than authored merged: an effect that says "never offer
## melee" wants one list to filter, while the odds still come from two authored
## pools and the chance above. Copies, because Godot caches .tres globally and
## an effect editing this array would damage every other player's shop.
func all_candidates() -> Array[ShopEntryData]:
	var candidates: Array[ShopEntryData] = []
	for item in pool:
		if item != null:
			candidates.append(item)
	for weapon in weapon_pool:
		if weapon != null:
			candidates.append(weapon)
	return candidates
