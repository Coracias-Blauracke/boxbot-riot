class_name ShopLayout

## How the screen is divided between players during the shop phase.
##
##   1 player   the whole screen
##   2 players  left and right halves
##   3 players  quadrants, bottom-right left free
##   4 players  quadrants
##
## Three and four share the SAME corner map as the HUD - P1 top-left, P2
## top-right, P3 bottom-left, P4 bottom-right - so the game teaches one spatial
## rule rather than two that contradict each other. A player learns where they
## are once.
##
## Three deliberately does not give one player a full-width strip and split the
## rest. That makes one panel a different SHAPE from the others, so the panel
## would have to work at three aspect ratios instead of two, and on a shared
## couch a visibly bigger panel for one person reads as unfair. The quadrant
## nobody claims is not wasted - it is where the shared wave line goes, which
## otherwise has nowhere to live once the panels cover the screen.

## From this width a panel has room for the stats beside the cards.
const WIDE_WIDTH := 1400.0

## Gap between cards, and between tiles.
const GAP := 10.0

static func rect_for(index: int, count: int, viewport: Vector2) -> Rect2:
	if count <= 1:
		return Rect2(Vector2.ZERO, viewport)

	var half := viewport * 0.5

	if count == 2:
		return Rect2(Vector2(half.x * float(index), 0.0), Vector2(half.x, viewport.y))

	# index 0 -> top left, 1 -> top right, 2 -> bottom left, 3 -> bottom right.
	var column := index % 2
	@warning_ignore("integer_division")
	var row := index / 2
	return Rect2(Vector2(half.x * float(column), half.y * float(row)), half)

## The quadrant no player claims, for the shared wave line. Empty when every
## slot is taken.
static func free_rect(count: int, viewport: Vector2) -> Rect2:
	if count != 3:
		return Rect2()
	var half := viewport * 0.5
	return Rect2(half, half)

# --- inside one panel ------------------------------------------------------

## Where everything goes in ONE player's panel.
class Regions extends RefCounted:
	var header: Rect2
	var offers: Rect2
	var items: Rect2
	var weapons: Rect2
	## Empty in a panel with no room for them; TAB shows them there.
	var stats: Rect2
	var ready: Rect2
	var offer_columns: int = 4
	var text_size: int = 14
	var tile_size: float = 48.0

## The SAME cards at every player count: a row of them in a wide panel and in a
## quarter, two rows in the tall half a two-player screen gives.
static func regions(panel: Vector2, offer_count: int) -> Regions:
	var made := Regions.new()
	made.offer_columns = maxi(1, offer_count)
	var racks: Rect2
	var weapons_width: float

	if panel.x >= WIDE_WIDTH:
		var width := panel.x - 440.0
		made.text_size = 21
		made.tile_size = 84.0
		made.header = Rect2(40.0, 32.0, width, 52.0)
		made.offers = Rect2(40.0, 108.0, width, 520.0)
		racks = Rect2(40.0, 648.0, width, panel.y - 688.0)
		weapons_width = 316.0
		made.stats = Rect2(panel.x - 380.0, 32.0, 340.0, panel.y - 164.0)
		made.ready = Rect2(panel.x - 380.0, panel.y - 114.0, 340.0, 74.0)
	elif panel.y > panel.x:
		var width := panel.x - 48.0
		made.text_size = 19
		made.tile_size = 68.0
		made.offer_columns = mini(2, made.offer_columns)
		made.header = Rect2(24.0, 22.0, width, 42.0)
		made.offers = Rect2(24.0, 82.0, width, panel.y * 0.62)
		racks = Rect2(24.0, made.offers.end.y + 16.0, width, panel.y - made.offers.end.y - 38.0)
		weapons_width = 260.0
	else:
		var width := panel.x - 36.0
		made.text_size = 14
		made.tile_size = 48.0
		made.header = Rect2(18.0, 14.0, width, 30.0)
		made.offers = Rect2(18.0, 52.0, width, 300.0)
		racks = Rect2(18.0, 362.0, width, panel.y - 376.0)
		weapons_width = 192.0

	made.weapons = Rect2(racks.end.x - weapons_width, racks.position.y, weapons_width, racks.size.y)
	made.items = Rect2(racks.position, Vector2(racks.size.x - weapons_width - GAP, racks.size.y))
	return made

## COUNT equal cells filling AREA, left to right and top to bottom.
static func cells(area: Rect2, count: int, columns: int) -> Array[Rect2]:
	var made: Array[Rect2] = []
	if count <= 0 or columns <= 0:
		return made
	var rows := ceili(float(count) / float(columns))
	var cell := Vector2(
		(area.size.x - GAP * float(columns - 1)) / float(columns),
		(area.size.y - GAP * float(rows - 1)) / float(rows)
	)
	for index in count:
		@warning_ignore("integer_division")
		var place := Vector2(float(index % columns), float(index / columns))
		made.append(Rect2(area.position + place * (cell + Vector2.ONE * GAP), cell))
	return made

## COUNT square tiles in AREA, as large as LARGEST and shrinking until they all
## fit, down to half of it. Past that they run out of the bottom and the panel
## scrolls: sixty items at a readable size beat sixty dots.
static func tiles(area: Rect2, count: int, largest: float) -> Array[Rect2]:
	var made: Array[Rect2] = []
	var side := largest
	var columns := 1
	while true:
		var step := side * 1.12
		columns = maxi(1, int((area.size.x + side * 0.12) / step))
		var rows := ceili(float(count) / float(columns))
		if float(rows) * step - side * 0.12 <= area.size.y or side * 0.94 < largest * 0.5:
			break
		side *= 0.94

	for index in count:
		@warning_ignore("integer_division")
		var place := Vector2(float(index % columns), float(index / columns))
		made.append(Rect2(area.position + place * side * 1.12, Vector2.ONE * side))
	return made

## Which rectangle a nudge in DIRECTION lands on: the nearest one that way.
##
## One rule for cards, the reroll button and both racks, instead of a table of
## "down from here goes there" that has to be rewritten whenever a panel changes
## shape. Sideways it stays level with where it is and WRAPS, up and down it
## stops at the end. Returns FROM when there is nowhere to go.
static func step(rects: Array[Rect2], from: int, direction: Vector2) -> int:
	if from < 0 or from >= rects.size():
		return 0
	var here := rects[from]
	var sideways := absf(direction.x) > 0.0
	var best := from
	var best_cost := INF
	var wrapped := from
	var furthest := 0.0

	for index in rects.size():
		if index == from:
			continue
		var there := rects[index]
		var offset := there.get_center() - here.get_center()
		var ahead := offset.dot(direction)
		var aside: float
		var gap: float
		if sideways:
			aside = maxf(there.position.y - here.end.y, here.position.y - there.end.y)
			gap = maxf(there.position.x - here.end.x, here.position.x - there.end.x)
			if aside >= 0.0:
				continue
		else:
			aside = maxf(there.position.x - here.end.x, here.position.x - there.end.x)
			gap = maxf(there.position.y - here.end.y, here.position.y - there.end.y)
			if gap < 0.0:
				continue

		if ahead > 0.0:
			# The last term only breaks ties: of two tiles under a wide card, the
			# one nearer its middle.
			var cost := maxf(gap, 0.0) + maxf(aside, 0.0) * 2.0 + (offset - direction * ahead).length() * 0.05
			if cost < best_cost:
				best_cost = cost
				best = index
		elif sideways and -ahead > furthest:
			furthest = -ahead
			wrapped = index

	return wrapped if best == from else best
