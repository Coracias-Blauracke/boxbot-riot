class_name Actor
extends CharacterBody2D

## Shared view logic for anything that walks around: players, enemies, later
## turrets and destructibles.
##
## NOTE the distinction from what was rejected earlier. Scene inheritance per
## VARIANT (Medic.tscn extending Character.tscn) is out - 40 characters do not
## get 40 scenes. SCRIPT inheritance by RESPONSIBILITY is fine and is what this
## is: it has none of the fragility of inherited scenes, because there is no
## node tree to get out of sync.
##
## The node never creates its own model. A spawner builds the model and injects
## it here, so the model stays the authority and the view merely reads it.

var model: EntityModel
var data: EntityData
## The flipbook this actor wears - `data.flipbook` unless a subclass picked
## another when it was born (EnemyData.flipbook_variants). Everything that steps,
## picks or draws the creature's own frames reads this rather than the data, so
## a picked look is walked and drawn by the one path the base is.
var look: FlipbookData
var world: WorldModel
## EntityData.footprint(), which keeps the whole body off the arena's walls.
var _footprint: Vector2 = Vector2.ZERO

## WHICH GROUP THIS ACTOR'S WEAPONS SHOOT AT.
##
## A property of the WIELDER rather than a constant in the weapon, because the
## weapon system is the same one on both sides: EntityModel and WeaponModel are
## already shared between a player and a bug, and the only thing that ever
## differed was a hardcoded &"enemies" in three places - targeting, the melee
## sweep and a projectile's collision. That single constant is what stopped an
## enemy from ever holding a weapon, since it would have shot the other bugs.
##
## Derived from the faction the subclass joins: a Character shoots enemies, an
## Enemy shoots players. Anything that carries a weapon and forgets to join a
## faction hits nothing, which is a great deal louder than hitting its own side.
var hostile_group: StringName = &""

## Which side this actor is on, in the vocabulary core/ understands. The other
## three - the group it joins, the group it hunts, the layers its attacks use -
## are all derived from this one line by _join_faction.
var faction: WorldTypes.Faction = WorldTypes.Faction.NEUTRAL

## The physics layers named in project.godot, spelled once.
##
## A projectile finds what it hits through LAYERS rather than through a group -
## it is an Area2D and that is what Area2D does - so "whose side is this shot
## on" has to be answered twice, in two different vocabularies. Both answers
## live here so they cannot drift apart, and so no scene file has to carry a
## bare 32 that nobody can read.
const LAYER_ENVIRONMENT := 1
const LAYER_PLAYER_BODY := 2
const LAYER_ENEMY_BODY := 4
const LAYER_PLAYER_HURTBOX := 8
const LAYER_ENEMY_HURTBOX := 16
const LAYER_PLAYER_HITBOX := 32
const LAYER_ENEMY_HITBOX := 64

## A PLAYER'S BODY DELIBERATELY COLLIDES WITH NOTHING BUT THE WORLD.
##
## Touching an enemy hurts, and that is an Area2D question - ContactHitbox
## against Hurtbox - rather than a physics one. Making the two bodies solid as
## well would let a horde pin a player against the arena wall with no move that
## helps, which is the same unfairness SpawnPattern's clearance rule exists to
## prevent, arriving through a different door.
##
## It reads oddly at the boss, because standing inside a 26-unit circle looks
## like a bug even when it is a rule. That is a rendering problem with a
## placeholder, and the answer is art rather than physics.
##
## This was NOT a decision until somebody noticed it in play: both bodies simply
## masked Environment and nothing else, and Environment has no geometry in it at
## all - the arena is drawn by Arena._draw and its walls are enforced by
## world.clamp_body(). No body in this game collided with any other.

## Which layer this actor's attacks live on, and which they look for. The same
## split as hostile_group, for the half of the engine that speaks in layers.
var attack_layer: int = LAYER_PLAYER_HITBOX
var attack_mask: int = LAYER_ENEMY_HURTBOX

## The three vocabularies of "whose side", keyed by the one that decides them.
## Tables rather than a match, so adding a third faction is three entries and no
## new branches anywhere.
const GROUP_FOR: Dictionary = {
	WorldTypes.Faction.PLAYERS: &"players",
	WorldTypes.Faction.ENEMIES: &"enemies",
}
const HITBOX_LAYER_FOR: Dictionary = {
	WorldTypes.Faction.PLAYERS: LAYER_PLAYER_HITBOX,
	WorldTypes.Faction.ENEMIES: LAYER_ENEMY_HITBOX,
}
const HURTBOX_LAYER_FOR: Dictionary = {
	WorldTypes.Faction.PLAYERS: LAYER_PLAYER_HURTBOX,
	WorldTypes.Faction.ENEMIES: LAYER_ENEMY_HURTBOX,
}

## ONE declaration of whose side this is, from which everything else follows:
## the group enemies search, the group this side's weapons hunt, the layers its
## attacks live on and look for, and the faction its MODEL carries so that core/
## can reason about sides with no nodes in sight.
##
## They used to be set one at a time in each subclass. Four facts saying the same
## thing in four places is four chances for them to disagree, and the way they
## disagree is a bug that hits its own side.
func _join_faction(p_faction: WorldTypes.Faction) -> void:
	faction = p_faction
	if model != null:
		model.faction = p_faction
	if not GROUP_FOR.has(p_faction):
		return

	var opponent := (
		WorldTypes.Faction.ENEMIES
		if p_faction == WorldTypes.Faction.PLAYERS
		else WorldTypes.Faction.PLAYERS
	)

	# Typed locals rather than assigning a Dictionary read straight into a typed
	# field: that read is a Variant, and the warning it raises is treated as an
	# error, which skips the whole file rather than failing one line.
	var own_group: StringName = GROUP_FOR[p_faction]
	var enemy_group: StringName = GROUP_FOR[opponent]
	var layer: int = HITBOX_LAYER_FOR[p_faction]
	var mask: int = HURTBOX_LAYER_FOR[opponent]

	add_to_group(own_group)
	hostile_group = enemy_group
	attack_layer = layer
	attack_mask = mask

var placeholder_color: Color = Color.WHITE

## Knockback and recoil arrive here rather than in `velocity`, which is
## overwritten from the stats every frame. Decays on its own.
var impulse: Vector2 = Vector2.ZERO
@export var impulse_decay: float = 6.0

# --- drawn-parts body (see AppearanceData) -----------------------------------
# View-only state: where in its walk cycle the figure is, how much it is walking,
# and which way it faces. None of it is gameplay, so none of it is in the model.
var _gait_phase: float = 0.0
var _gait_motion: float = 0.0
## +1 facing right, -1 facing left. Kept when standing still, so a figure that
## stops keeps looking the way it was going.
var _facing: float = 1.0
## How many times this figure has turned round. Read by the capture state line:
## a crowd whose pictures keep mirroring reads as jerky in a way no single
## screenshot can show.
var turns: int = 0
## Frames in which the body was deflected by another body - move_and_slide
## turning it along someone else's edge. Read by the capture state line.
var deflections: int = 0
## Of those, how many came straight back within FLICKER_WINDOW of the previous
## turn - a picture mirroring back and forth, which is what reads as a jerk.
var flickers: int = 0
const FLICKER_WINDOW := 0.3
var _since_turn: float = INF
## How quickly the walk fades in and out, per second. Without it a figure that
## stops snaps both feet to the ground in one frame.
const GAIT_EASE := 10.0
## Horizontal speed below which the facing is left alone. Moving almost straight
## up or down must not flicker the figure left and right.
const FACING_DEADZONE := 20.0
## How long a new horizontal direction must HOLD before the figure turns to it.
## In a crowd, separation and the crowd push shove a bug left and right for a
## frame or two at a time, and turning on every shove mirrors the whole picture
## back and forth - measured as up to ten flickers in half a second when the
## horde bunched up. A real change of course lasts far longer than this.
const FACING_HOLD := 0.15
var _turn_pending: float = 0.0
## How long each AppearanceLayer.Plays has gone on, in that order.
var layer_clocks: Vector3 = Vector3.ZERO
## A worn thing that moves with attacks goes on this long after each.
const ATTACK_SHOWN := 0.5
var _attack_shown: float = 0.0

@onready var _shape: CollisionShape2D = $CollisionShape2D

func bind(p_model: EntityModel, p_data: EntityData, p_world: WorldModel) -> void:
	model = p_model
	data = p_data
	world = p_world
	# The base look until a subclass picks another in _ready.
	look = p_data.flipbook if p_data != null else null
	_footprint = p_data.footprint() if p_data != null else Vector2.ZERO

	if not model.died.is_connected(_on_model_died):
		model.died.connect(_on_model_died)
	if not model.revived.is_connected(_on_model_revived):
		model.revived.connect(_on_model_revived)

func _ready() -> void:
	# A robot's parts are four pixels a unit, like the weapons: jagged without
	# mipmaps. A creature's sheet is two, which the plain filter shrinks cleanly.
	if data != null and data.appearance != null:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		$WeaponMount.child_entered_tree.connect(_on_weapon_mounted)
	if data != null:
		var circle := CircleShape2D.new()
		circle.radius = data.collider_radius
		_shape.shape = circle
	# Before the first frame, because a spawner sets `position` before add_child
	# and something can already ask where this is on the frame it appears.
	_publish_position()
	queue_redraw()

## THE ONE WRITE of the model's position, and the whole reason core/ can answer
## "what is within 90 units of here" without ever seeing a node.
##
## It is written from OUTSIDE the alive check on purpose: a corpse still has a
## place in the world, and an explosion centred on whatever was just killed reads
## the position off the model rather than off a node that may already be freed.
func _publish_position() -> void:
	if model != null:
		model.world_position = global_position

func _physics_process(delta: float) -> void:
	_publish_position()

	if model == null or not model.is_alive:
		return

	# Speed is read from the model every frame rather than cached, so a slow
	# status or a speed item takes effect immediately with no wiring.
	impulse += model.take_shove()
	var direction := _get_move_direction(delta)
	velocity = direction * model.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED) + impulse + _crowd_push()
	impulse = impulse.lerp(Vector2.ZERO, clampf(impulse_decay * delta, 0.0, 1.0))
	var before := global_position
	move_and_slide()
	# Turned more than ~20 degrees off where it was going by someone's body.
	if get_slide_collision_count() > 0 and absf((global_position - before).angle_to(velocity)) > 0.35:
		deflections += 1

	if world != null:
		global_position = world.clamp_body(global_position, _footprint)

	_advance_gait(global_position - before, delta)

	# Again, AFTER the move. The call at the top is what keeps a corpse honest;
	# this one is what keeps a runner honest, and statuses tick below it - a
	# status reaching outwards must not measure from where its carrier was.
	_publish_position()

	# Each actor advances its own statuses. RunModel.tick() exists for headless
	# tests; calling both would tick players twice.
	model.tick_statuses(delta)

	queue_redraw()

## Measured from where the body actually went rather than from its velocity, so
## walking into the arena wall does not keep the feet running on the spot.
func _advance_gait(moved: Vector2, delta: float) -> void:
	if data == null or (data.appearance == null and look == null):
		return
	var speed := model.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED)
	var travelled := moved.length()
	var wanted := 0.0
	if delta > 0.0 and speed > 0.0:
		wanted = clampf(travelled / delta / speed, 0.0, 1.0)
	_gait_motion = lerpf(_gait_motion, wanted, clampf(GAIT_EASE * delta, 0.0, 1.0))
	if data.appearance != null:
		_gait_phase = data.appearance.advance_phase(_gait_phase, travelled)
		layer_clocks += Vector3(delta, delta * _gait_motion, minf(delta, _attack_shown))
		_attack_shown = maxf(0.0, _attack_shown - delta)
	else:
		_gait_phase = look.advance_phase(_gait_phase, travelled, delta)
	var heading := _facing_motion(moved)
	if delta > 0.0 and absf(heading.x / delta) > FACING_DEADZONE:
		var facing := signf(heading.x)
		if facing == _facing:
			_turn_pending = 0.0
		else:
			_turn_pending += delta
			if _turn_pending >= FACING_HOLD:
				_turn_pending = 0.0
				turns += 1
				if _since_turn < FLICKER_WINDOW:
					flickers += 1
				_since_turn = 0.0
				_facing = facing
	_since_turn += delta

func _on_weapon_mounted(weapon: Node) -> void:
	(weapon as Weapon).attack_finished.connect(func(_done: Weapon) -> void: _attack_shown = ATTACK_SHOWN)

## Which way the figure turns to face, as this frame's movement. A player faces
## where they went; Enemy overrides it with where it MEANT to go.
func _facing_motion(moved: Vector2) -> Vector2:
	return moved

## +1 facing right, -1 facing left.
func facing() -> float:
	return _facing

## A push from whatever this body overlaps, as a velocity. Players overlap
## nothing they are pushed by; enemies shove each other - see Enemy.
func _crowd_push() -> Vector2:
	return Vector2.ZERO

## Overridden by subclasses: input for players, a MovementBehavior for enemies.
func _get_move_direction(_delta: float) -> Vector2:
	return Vector2.ZERO

## Enemies simply vanish. Players go down instead and override this - see
## Character, and RunTypes.DeathRule for who stands up again.
func _on_model_died() -> void:
	queue_free()

func _on_model_revived() -> void:
	queue_redraw()

# --- placeholder rendering -------------------------------------------------
#
# Drawn rather than sprited so the slice needs no art at all. Size comes from
# EntityData, so swapping in real sprites later is a data change.

func _draw() -> void:
	if data == null:
		return

	if data.appearance != null and data.appearance.body != null:
		_draw_parts(worn_look())
		return
	if look is LayeredFlipbookData and look.sheet != null:
		_draw_layered(look as LayeredFlipbookData)
		return
	if look != null and look.sheet != null:
		_draw_flipbook()
		return

	var radius := data.drawn_radius()

	# Downed: flattened, drained of colour, no health bar. It has to read as
	# "still there, but out" from across a 1920-wide screen, because in co-op
	# somebody else has to notice before the wave ends.
	if model != null and not model.is_alive:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
		draw_circle(Vector2.ZERO, radius, placeholder_color.darkened(0.7))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, placeholder_color.darkened(0.4), 4.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	var body := placeholder_color
	draw_circle(Vector2.ZERO, radius, body)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, body.darkened(0.5), 4.0)

	if model == null:
		return

	_draw_health_bar(radius, -radius - 16.0)

## Whether a bar is drawn over this body. Enemy turns it off.
var shows_health_bar: bool = true

func _draw_health_bar(half_width: float, bar_top: float) -> void:
	if not shows_health_bar:
		return
	var maximum := model.get_max_hp()
	if maximum <= 0.0:
		return

	var radius := half_width
	var bar_width := radius * 2.0
	var ratio := clampf(model.current_hp / maximum, 0.0, 1.0)
	draw_rect(Rect2(Vector2(-radius, bar_top), Vector2(bar_width, 6.0)), Color(0, 0, 0, 0.6))
	draw_rect(
		Rect2(Vector2(-radius, bar_top), Vector2(bar_width * ratio, 6.0)),
		Color(0.3, 0.9, 0.4) if ratio > 0.3 else Color(0.9, 0.4, 0.3)
	)

var _worn: AppearanceData = null
var _worn_version := -1

## The look with everything bought so far on it, put together again only when
## that changes.
func worn_look() -> AppearanceData:
	if model == null:
		return data.appearance
	if _worn == null or _worn_version != model.items.version:
		_worn = data.appearance.wearing(model.items)
		_worn_version = model.items.version
	return _worn

## A torso, two feet that walk on their own underneath it and nothing joining
## them. The hands belong to the weapons and are drawn by them, at each grip.
##
## Who is who in co-op is a coloured disc on the floor rather than a tinted body:
## the body's colour belongs to the CHASSIS (AppearanceData.tint), and two
## players on the same chassis must still be told apart.
func _draw_parts(look: AppearanceData) -> void:
	RobotFigure.draw_disc(
		self, look, Transform2D.IDENTITY, data.drawn_radius(), Color(placeholder_color, 0.55)
	)

	# Downed: the torso lies on its side, drained of colour, feet gone.
	if model != null and not model.is_alive:
		var body_size := look.body_size()
		draw_set_transform(
			Vector2(0.0, RobotFigure.floor_y(look) - body_size.x * 0.5), PI * 0.5 * _facing, Vector2.ONE
		)
		RobotFigure.draw_body(self, look, Rect2(-body_size * 0.5, body_size), look.tint.darkened(0.6), layer_clocks)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return

	RobotFigure.draw(self, look, Transform2D.IDENTITY, _facing, _gait_phase, _gait_motion, layer_clocks)

	if model != null:
		_draw_health_bar(data.drawn_radius(), look.top() - 14.0)

## How a sheet facing the way `book` does is mirrored to face the way this
## figure does now - for something that keeps drawing it after this node is
## gone, such as a corpse's death clips.
func mirror_for(book: FlipbookData) -> float:
	return -_facing if book.art_faces_left else _facing

## Whether a body stands on the floor to cast a shadow. Enemy says no once a
## larva has hatched: what is left is skin falling away, not a body.
func _casts_shadow() -> bool:
	return true

## Whether the picture is drawn drained of colour, as something lying dead.
## Enemy keeps a hatching larva's colour: it did not die.
func _drawn_as_corpse() -> bool:
	return model != null and not model.is_alive

## The sheet drawn this instant and the frame of it, as [FlipbookData, int]: the
## walk, at the frame distance travelled picks. Enemy swaps in an attack clip
## while one plays.
func _shown_frame() -> Array:
	return [look, look.frame_at(_gait_phase)]

## The frame of a layered head's attack sheet showing now, or -1 for the idle
## head. Enemy plays it from the weapon that rides the head.
func _head_attack_frame() -> int:
	return -1

## Sheet pixels of a layered picture to this node's space: scaled to world
## units round the collider's centre and mirrored to the way it faces.
static func layered_transform(book: LayeredFlipbookData, mirror: float) -> Transform2D:
	return Transform2D(0.0, Vector2(mirror, 1.0), 0.0, Vector2.ZERO) * book.to_body()

## The soft shadow under a drawn body, `size` of its full size - DeathMark
## shrinks it with the body.
static func draw_shadow(canvas: CanvasItem, book: FlipbookData, mirror: float, size: float = 1.0) -> void:
	var centre := Vector2(0.0, book.offset.y + book.frame_size().y * 0.42)
	var radii := Vector2(1.0, 0.22) * book.frame_size().x * book.shadow_scale
	if book is LayeredFlipbookData:
		var layered := book as LayeredFlipbookData
		centre = layered.shadow_centre() * Vector2(mirror, 1.0)
		radii = layered.shadow_radii()
	canvas.draw_set_transform(centre, 0.0, Vector2(1.0, radii.y / maxf(0.001, radii.x)))
	canvas.draw_circle(Vector2.ZERO, radii.x * size, Color(0.0, 0.0, 0.0, 0.3))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The head and then the body of a layered picture, the head from its attack
## sheet when `attack` is a frame of it rather than -1.
static func draw_layers(canvas: CanvasItem, book: LayeredFlipbookData, placed: Transform2D,
		walk: int, attack: int, colour: Color) -> void:
	if attack >= 0:
		var cell := book.attack_cell()
		canvas.draw_set_transform_matrix(placed * book.attack_mount(walk))
		canvas.draw_texture_rect_region(book.head_attack, Rect2(Vector2.ZERO, cell),
			Rect2(Vector2(cell.x * attack, 0.0), cell), colour)
	else:
		var head := book.head_rect()
		canvas.draw_set_transform_matrix(placed)
		canvas.draw_texture_rect_region(book.head, head,
			Rect2(Vector2(head.size.x * walk, 0.0), head.size), colour)
	var body := book.body_rect()
	canvas.draw_set_transform_matrix(placed)
	canvas.draw_texture_rect_region(book.sheet, body,
		Rect2(Vector2(body.size.x * walk, 0.0), body.size), colour)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## A body and a head on one walk clock, the head swapped for its attack sheet
## while one plays - see LayeredFlipbookData. Shadow, then head, then body: the
## body covers the end of the neck.
func _draw_layered(book: LayeredFlipbookData) -> void:
	draw_shadow(self, book, mirror_for(book))
	_draw_behind(book)
	var colour := _colour_of(book)
	draw_layers(self, book, layered_transform(book, mirror_for(book)),
		book.frame_at(_gait_phase), _head_attack_frame(), colour)
	_draw_on(book, book.frame_at(_gait_phase))

	if model != null and model.is_alive:
		_draw_health_bar(data.drawn_radius(), book.top() - 14.0)

## What every pixel of the picture is multiplied by.
func _colour_of(book: FlipbookData) -> Color:
	return book.tint.darkened(0.6) if _drawn_as_corpse() else book.tint

## Between the shadow and the body, and on top of the body. Enemy draws its statuses.
func _draw_behind(_book: FlipbookData) -> void:
	pass

func _draw_on(_book: FlipbookData, _frame: int) -> void:
	pass

## How the picture is stretched this frame, about its feet. ONE for anything
## that does not react to its own attacks - Enemy overrides it.
func _body_scale() -> Vector2:
	return Vector2.ONE

## One picture, the frame picked by distance travelled, mirrored to the
## direction of travel, over a soft shadow so it reads as standing ON the floor.
func _draw_flipbook() -> void:
	var shown := _shown_frame()
	var book: FlipbookData = shown[0]
	var size := book.frame_size()
	var floor_y := book.offset.y + size.y * 0.42
	if _casts_shadow():
		# Sized by the body the creature WEARS, not by a clip playing over it, so
		# the shadow does not jump when an attack or a hatch starts.
		draw_shadow(self, look if look != null else book, 1.0)

	_draw_behind(book)
	var mirror := -_facing if book.art_faces_left else _facing
	var colour := _colour_of(book)
	# Scaled about the FEET, so a body reacting to its own attack crouches and
	# rises off the floor it stands on rather than about its middle.
	var squash := _body_scale()
	var feet := Vector2(book.offset.x, floor_y)
	draw_set_transform(feet, 0.0, Vector2(mirror * squash.x, squash.y))
	draw_texture_rect_region(
		book.sheet, Rect2(Vector2(-size.x * 0.5, book.offset.y - size.y * 0.5 - floor_y), size),
		book.frame_region(shown[1]), colour)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_on(book, shown[1])

	if model != null and model.is_alive:
		_draw_health_bar(data.drawn_radius(), book.top() - 14.0)
