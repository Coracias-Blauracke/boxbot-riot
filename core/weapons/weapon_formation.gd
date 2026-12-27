class_name WeaponFormation

## Where a player's weapons float: two columns, one either side of the body, so
## no gun lies across the head or the feet. Filled right, left, right, left, and
## each column from the top down.

## From the middle of the body to a column's middle weapon.
const SIDE := 40.0
## How much closer in the ends of a column sit, so it curves round the body.
const TUCK := 6.0
## Between two weapons in a column, and the most a column may be tall: past
## three it packs closer instead of reaching below the feet.
const GAP := 30.0
const TALLEST := 72.0

## A stock longer than this pushes its weapon outwards, off the body, by at
## most FURTHEST_OUT.
const FREE_STOCK := 18.0
const FURTHEST_OUT := 16.0

static func spot(index: int, total: int, stock: float = 0.0) -> Vector2:
	var side := 1.0 if index % 2 == 0 else -1.0
	@warning_ignore("integer_division")
	var row := index / 2
	@warning_ignore("integer_division")
	var rows := (total + 1) / 2 if side > 0.0 else total / 2
	var middle := float(rows - 1) * 0.5
	var gap := minf(GAP, TALLEST / maxf(1.0, float(rows - 1)))
	var from_middle := (float(row) - middle) / maxf(1.0, middle)
	var out := SIDE - TUCK * absf(from_middle) + clampf(stock - FREE_STOCK, 0.0, FURTHEST_OUT)
	return Vector2(out * side, (float(row) - middle) * gap)
