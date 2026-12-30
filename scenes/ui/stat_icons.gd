class_name StatIcons

## The picture of a stat, for every screen that names one.
##
## Drawn from plain shapes until there is art: a stat whose StatMetadata carries
## an `icon` uses that texture instead, so an artist replaces them one .tres at
## a time and no screen changes. SHAPE says which stat it is, never colour
## alone, because the shares on a weapon card have nothing but the icon to name
## the stat they come from.

## Not a stat: what the shop is paid in, when it is money.
const CURRENCY := -1

const SCRAP := Color("f2c14e")
const _METAL := Color("98a0ab")
const _BURN := Color("ff7a3c")
const _BLEED := Color("d63a4a")
const _POISON := Color("8ed04b")
const _SLOW := Color("8fd8ff")
const _CRIT := Color("ff8f6b")
const _HEART := Color("f0605d")

## `at` is the centre and `half` half the icon's height. `texture` wins when set.
static func draw(canvas: CanvasItem, stat: int, at: Vector2, half: float, texture: Texture2D = null) -> void:
	if texture != null:
		var size := texture.get_size()
		size *= half * 2.0 / maxf(1.0, maxf(size.x, size.y))
		canvas.draw_texture_rect(texture, Rect2(at - size * 0.5, size), false)
		return

	var pen := Pen.new(canvas, at, half)
	match stat:
		CURRENCY:
			_hex_nut(pen, SCRAP, Color("7a5a18"))
		StatTypes.Stat.MAX_HP:
			_heart(pen)
		StatTypes.Stat.HP_REGEN:
			_heart(pen)
			pen.line([0.0, -0.45, 0.0, 0.35], Color.WHITE, 0.22)
			pen.line([-0.4, -0.05, 0.4, -0.05], Color.WHITE, 0.22)
		StatTypes.Stat.LIFESTEAL:
			_heart(pen)
			pen.shape([-0.35, -0.3, -0.05, -0.3, -0.2, 0.3], Color.WHITE)
			pen.shape([0.05, -0.3, 0.35, -0.3, 0.2, 0.3], Color.WHITE)
		StatTypes.Stat.ARMOR:
			pen.shape([-0.75, -0.75, 0.0, -0.95, 0.75, -0.75, 0.7, 0.15, 0.0, 0.95, -0.7, 0.15], Color("8fa9c4"))
			pen.shape([0.0, -0.7, 0.52, -0.56, 0.48, 0.08, 0.0, 0.65], Color("c4d5e6"))
		StatTypes.Stat.DODGE:
			for i in 3:
				var x := -0.8 + float(i) * 0.5
				pen.line([x, -0.6, x + 0.5, 0.0, x, 0.6], Color("7fe0d0"), 0.22)
		StatTypes.Stat.MELEE_DAMAGE:
			pen.shape([0.95, -0.95, 0.8, -0.35, -0.2, 0.5, -0.5, 0.2, 0.35, -0.8], Color("dfe6ee"))
			pen.line([-0.75, -0.05, 0.05, 0.75], Color("d08a3e"), 0.24)
			pen.line([-0.35, 0.35, -0.85, 0.85], Color("d08a3e"), 0.28)
		StatTypes.Stat.RANGED_DAMAGE:
			pen.shape([-0.32, -0.35, -0.2, -0.75, 0.0, -0.98, 0.2, -0.75, 0.32, -0.35], Color("e8854a"))
			pen.shape([-0.32, -0.3, 0.32, -0.3, 0.32, 0.65, -0.32, 0.65], SCRAP)
			pen.shape([-0.42, 0.7, 0.42, 0.7, 0.42, 0.92, -0.42, 0.92], Color("c99632"))
		StatTypes.Stat.ELEMENTAL_DAMAGE:
			pen.shape([0.25, -0.98, -0.65, 0.12, -0.08, 0.12, -0.3, 0.98, 0.65, -0.22, 0.08, -0.22], Color("6fc3ff"))
		StatTypes.Stat.ATTACK_SPEED:
			for i in 2:
				var x := -0.85 + float(i) * 0.8
				pen.shape([x, -0.7, x + 0.9, 0.0, x, 0.7], Color("ffd15c"))
		StatTypes.Stat.CRIT_CHANCE, StatTypes.Stat.CRIT_MULTIPLIER:
			pen.ring(0.68, _CRIT, 0.2)
			for tick: Array in [[0, -1, 0, -0.35], [0, 1, 0, 0.35], [-1, 0, -0.35, 0], [1, 0, 0.35, 0]]:
				pen.line(tick, _CRIT, 0.2)
			if stat == StatTypes.Stat.CRIT_MULTIPLIER:
				pen.dot(0.0, 0.0, 0.24, _CRIT)
		StatTypes.Stat.RANGE:
			pen.line([-0.95, 0.0, 0.95, 0.0], Color("a9d18e"), 0.2)
			pen.shape([0.5, -0.45, 1.0, 0.0, 0.5, 0.45], Color("a9d18e"))
			pen.shape([-0.5, -0.45, -0.5, 0.45, -1.0, 0.0], Color("a9d18e"))
		StatTypes.Stat.PIERCING:
			pen.line([0.0, -0.9, 0.0, 0.9], _METAL, 0.3)
			pen.line([-0.95, 0.0, 0.6, 0.0], SCRAP, 0.2)
			pen.shape([0.45, -0.4, 1.0, 0.0, 0.45, 0.4], SCRAP)
		StatTypes.Stat.BOUNCING:
			pen.line([-0.9, -0.6, -0.1, 0.6, 0.75, -0.55], Color("9be36b"), 0.22)
			pen.dot(0.75, -0.55, 0.26, Color("9be36b"))
			pen.line([-0.8, 0.85, 0.8, 0.85], _METAL, 0.2)
		StatTypes.Stat.MOVEMENT_SPEED:
			pen.shape([-0.2, -0.8, 0.35, -0.8, 0.35, 0.2, 0.95, 0.45, 0.95, 0.75, -0.2, 0.75], Color("c79a6b"))
			pen.line([-0.95, -0.3, -0.45, -0.3], Color.WHITE, 0.16)
			pen.line([-0.95, 0.15, -0.45, 0.15], Color.WHITE, 0.16)
		StatTypes.Stat.PICKUP_RANGE:
			pen.line([-0.55, -0.8, -0.55, 0.1, -0.35, 0.55, 0.0, 0.72, 0.35, 0.55, 0.55, 0.1, 0.55, -0.8], Color("e0564f"), 0.36)
			pen.line([-0.55, -0.9, -0.55, -0.5], Color("dfe6ee"), 0.36)
			pen.line([0.55, -0.9, 0.55, -0.5], Color("dfe6ee"), 0.36)
		StatTypes.Stat.WEAPON_SLOTS:
			for i in 4:
				var corner := Vector2(-0.85 + float(i % 2) * 0.95, -0.85 + float(i >> 1) * 0.95)
				pen.box(corner, Vector2.ONE * 0.75, _METAL)
		StatTypes.Stat.SHOP_SLOTS:
			pen.box(Vector2(-0.65, -0.9), Vector2(1.3, 1.8), _METAL)
			pen.box(Vector2(-0.4, 0.4), Vector2(0.8, 0.28), Color("3a6b3f"))
		StatTypes.Stat.LUCK:
			for leaf: Vector2 in [Vector2(-0.38, -0.38), Vector2(0.38, -0.38), Vector2(-0.38, 0.38), Vector2(0.38, 0.38)]:
				pen.dot(leaf.x, leaf.y, 0.42, Color("5fc46a"))
		StatTypes.Stat.CURRENCY_GAIN:
			_hex_nut(pen, SCRAP, Color("7a5a18"))
			pen.line([0.6, 0.35, 0.6, 0.95], Color.WHITE, 0.18)
			pen.line([0.3, 0.65, 0.9, 0.65], Color.WHITE, 0.18)
		StatTypes.Stat.HARVESTING:
			pen.shape([-0.7, 0.7, -0.6, -0.3, 0.1, -0.85, 0.85, -0.85, 0.8, 0.0, 0.2, 0.6], Color("7bbf5a"))
			pen.line([-0.9, 0.9, 0.4, -0.4], Color("3f6b30"), 0.14)
		StatTypes.Stat.ENGINEERING:
			_hex_nut(pen, _METAL, Color("23262e"))
		StatTypes.Stat.MACHINE_SPEED:
			_hex_nut(pen, _METAL, Color("23262e"))
			pen.line([0.3, 0.9, 0.65, 0.5, 1.0, 0.9], Color.WHITE, 0.2)
		StatTypes.Stat.MACHINE_COUNT:
			_hex_nut(pen, _METAL, Color("23262e"))
			pen.line([0.65, 0.3, 0.65, 1.0], Color.WHITE, 0.2)
			pen.line([0.3, 0.65, 1.0, 0.65], Color.WHITE, 0.2)
		StatTypes.Stat.MACHINE_TOW:
			_hex_nut(pen, _METAL, Color("23262e"))
			pen.line([-0.9, 0.9, 0.9, 0.9], Color.WHITE, 0.2)
		StatTypes.Stat.STATUS_CHANCE:
			_drop(pen, Color("b98cf0"))
		StatTypes.Stat.BLEED_CHANCE, StatTypes.Stat.BLEED_DAMAGE, StatTypes.Stat.BLEED_RATE, StatTypes.Stat.BLEED_MAX_STACKS:
			_drop(pen, _BLEED)
			_axis_mark(pen, stat)
		StatTypes.Stat.POISON_CHANCE, StatTypes.Stat.POISON_DAMAGE, StatTypes.Stat.POISON_RATE, StatTypes.Stat.POISON_MAX_STACKS:
			_drop(pen, _POISON)
			_axis_mark(pen, stat)
		StatTypes.Stat.BURN_CHANCE, StatTypes.Stat.BURN_DAMAGE, StatTypes.Stat.BURN_RATE, StatTypes.Stat.BURN_MAX_STACKS, StatTypes.Stat.BURN_SPREAD_RADIUS, StatTypes.Stat.BURN_SPREAD_TARGETS:
			pen.shape([0.0, -1.0, 0.35, -0.35, 0.7, 0.1, 0.55, 0.7, 0.0, 0.95, -0.55, 0.7, -0.7, 0.1, -0.3, -0.2], _BURN)
			_axis_mark(pen, stat)
		StatTypes.Stat.SLOW_CHANCE, StatTypes.Stat.SLOW_POWER, StatTypes.Stat.SLOW_DURATION:
			for i in 3:
				var arm := Vector2.from_angle(PI * float(i) / 3.0 + PI / 6.0) * 0.95
				pen.line([-arm.x, -arm.y, arm.x, arm.y], _SLOW, 0.2)
		StatTypes.Stat.BOUNCE_SEEK:
			pen.line([-0.9, -0.5, -0.2, 0.6, 0.45, -0.25], Color("7fd0e8"), 0.2)
			pen.dot(0.6, -0.45, 0.32, _CRIT)
		StatTypes.Stat.BOUNCE_KEEP:
			pen.line([-0.95, -0.5, -0.45, 0.6, 0.05, -0.5, 0.5, 0.6, 0.95, -0.5], Color("7fd0e8"), 0.2)
		StatTypes.Stat.ARC_TARGETS:
			pen.line([-0.9, 0.5, -0.35, -0.35, -0.1, 0.35, 0.5, -0.4], Color("6fc3ff"), 0.2)
			pen.dot(0.6, -0.45, 0.32, Color("6fc3ff"))
		StatTypes.Stat.AREA_SIZE:
			pen.dot(0.0, 0.0, 0.4, Color("ffab4a"))
			pen.ring(0.8, Color("ffab4a"), 0.14)
		StatTypes.Stat.SPREAD_ANGLE:
			pen.line([0.8, -0.8, -0.8, 0.0, 0.8, 0.8], Color("a9d18e"), 0.2)
			pen.line([-0.8, 0.0, 0.8, 0.0], Color("a9d18e"), 0.12)
		_:
			pen.box(Vector2(-0.6, -0.6), Vector2(1.2, 1.2), Color("7f8794"))

## Which picture stands for a whole weapon or item that has no icon of its own:
## the stat its first line changes, or what its first effect is about.
static func kind_for(entry: ShopEntryData) -> int:
	if entry is WeaponData:
		return (entry as WeaponData).own_damage_stat()

	for modifier in entry.modifiers():
		if modifier != null:
			return modifier.stat

	for effect in entry.effects():
		if effect is EffectBlast or effect is EffectBlastOnEvent:
			return StatTypes.Stat.AREA_SIZE
		if effect is EffectHealOnEvent or effect is EffectHealWhenHittingStatus or effect is EffectSecondLife:
			return StatTypes.Stat.HP_REGEN
		if effect is EffectGuard or effect is EffectArmorFromMaxHp:
			return StatTypes.Stat.ARMOR
		if effect is EffectNthShot or effect is EffectConditionalDamage:
			return StatTypes.Stat.CRIT_CHANCE
		if (
			effect is EffectCurrencyOnEvent or effect is EffectCurrencyOnWaveEnd
			or effect is EffectPriceModifier
		):
			return CURRENCY
		if effect is EffectTierOdds:
			return StatTypes.Stat.SHOP_SLOTS
		if effect is EffectRandomStatOnEvent:
			return StatTypes.Stat.LUCK
		if effect is EffectApplyStatusOnHit or effect is EffectStatusOnEvent:
			return _status_stat((effect.get(&"status") as StatusEffect))
		if effect is EffectDamageVersusStatus or effect is EffectDoubleStatusStacks:
			return StatTypes.Stat.STATUS_CHANCE
		if effect is EffectDamageOnEvent:
			return StatTypes.Stat.ELEMENTAL_DAMAGE
		# The families that grant a stat all name it `stat`.
		if &"stat" in effect:
			return int(effect.get(&"stat"))
	return StatTypes.Stat.ENGINEERING

static func _status_stat(status: StatusEffect) -> int:
	if status == null:
		return StatTypes.Stat.STATUS_CHANCE
	match status.status_id:
		&"bleed": return StatTypes.Stat.BLEED_CHANCE
		&"poison": return StatTypes.Stat.POISON_CHANCE
		&"burn": return StatTypes.Stat.BURN_CHANCE
		&"slow": return StatTypes.Stat.SLOW_CHANCE
		_: return StatTypes.Stat.STATUS_CHANCE

# --- shapes ----------------------------------------------------------------

static func _hex_nut(pen: Pen, body: Color, hole: Color) -> void:
	var corners: Array = []
	for i in 6:
		var corner := Vector2.from_angle(TAU * float(i) / 6.0 + PI / 6.0)
		corners.append_array([corner.x, corner.y])
	pen.shape(corners, body)
	pen.dot(0.0, 0.0, 0.42, hole)

static func _heart(pen: Pen) -> void:
	pen.dot(-0.4, -0.25, 0.46, _HEART)
	pen.dot(0.4, -0.25, 0.46, _HEART)
	pen.shape([-0.83, -0.08, 0.83, -0.08, 0.0, 0.9], _HEART)

static func _drop(pen: Pen, color: Color) -> void:
	pen.shape([0.0, -0.95, 0.5, 0.1, -0.5, 0.1], color)
	pen.dot(0.0, 0.35, 0.55, color)

## Tells the axes of ONE status apart: how likely, how hard, how fast, how many,
## how far. The body of the icon says which status.
static func _axis_mark(pen: Pen, stat: int) -> void:
	match stat:
		StatTypes.Stat.BLEED_DAMAGE, StatTypes.Stat.POISON_DAMAGE, StatTypes.Stat.BURN_DAMAGE:
			pen.line([0.0, 0.0, 0.0, 0.7], Color.WHITE, 0.2)
			pen.line([-0.35, 0.35, 0.35, 0.35], Color.WHITE, 0.2)
		StatTypes.Stat.BLEED_RATE, StatTypes.Stat.POISON_RATE, StatTypes.Stat.BURN_RATE:
			pen.shape([-0.25, 0.0, 0.4, 0.35, -0.25, 0.7], Color.WHITE)
		StatTypes.Stat.BLEED_MAX_STACKS, StatTypes.Stat.POISON_MAX_STACKS, StatTypes.Stat.BURN_MAX_STACKS:
			for i in 2:
				pen.line([-0.32, 0.2 + float(i) * 0.32, 0.32, 0.2 + float(i) * 0.32], Color.WHITE, 0.16)
		StatTypes.Stat.BURN_SPREAD_RADIUS:
			pen.ring(0.95, _BURN, 0.12)
		StatTypes.Stat.BURN_SPREAD_TARGETS:
			for side in [-0.38, 0.38]:
				pen.dot(side, 0.45, 0.2, Color.WHITE)
		_:
			pen.dot(0.0, 0.42, 0.24, Color(1.0, 1.0, 1.0, 0.45))

## Draws in units of the icon's own half height, so every shape above is
## authored once and scales with whatever size a screen asks for.
class Pen extends RefCounted:
	var _canvas: CanvasItem
	var _at: Vector2
	var _half: float

	func _init(canvas: CanvasItem, at: Vector2, half: float) -> void:
		_canvas = canvas
		_at = at
		_half = half

	func shape(flat: Array, color: Color) -> void:
		_canvas.draw_colored_polygon(_points(flat), color)

	func line(flat: Array, color: Color, width: float) -> void:
		_canvas.draw_polyline(_points(flat), color, width * _half, true)

	func dot(x: float, y: float, radius: float, color: Color) -> void:
		_canvas.draw_circle(_at + Vector2(x, y) * _half, radius * _half, color, true, -1.0, true)

	func ring(radius: float, color: Color, width: float) -> void:
		_canvas.draw_arc(_at, radius * _half, 0.0, TAU, 32, color, width * _half, true)

	func box(corner: Vector2, extent: Vector2, color: Color) -> void:
		_canvas.draw_rect(Rect2(_at + corner * _half, extent * _half), color)

	func _points(flat: Array) -> PackedVector2Array:
		var points := PackedVector2Array()
		for i in range(0, flat.size(), 2):
			points.append(_at + Vector2(float(flat[i]), float(flat[i + 1])) * _half)
		return points
