class_name Enemy
extends Actor

## ONE scene for every enemy and every boss. Variety comes from EnemyData:
## a swappable MovementBehavior on one axis, dynamic effects on the other.

var behavior: MovementBehavior

## What this enemy's movement remembers - its zone, which way it circles. Per
## enemy, because the behaviour itself is a .tres shared by the whole wave.
var movement_state := MovementState.new()

## Chosen from the players group rather than assigned once, because in local
## co-op there are up to four of them and they move apart.
var target: Node2D

## Retargeting every frame for a few hundred enemies is wasted work, and
## flip-flopping between two equidistant players looks like indecision.
const RETARGET_INTERVAL := 0.25
var _retarget_timer: float = 0.0

var _contact_interval: float = 0.6
var _contact_timer: float = 0.0
var _touching: Array[Actor] = []

var _separation_radius: float = 0.0
var _separation_weight: float = 0.0
## Whether this one shoves and is shoved, and how hard - see EnemyData.
var _shoves: bool = true
var _crowd_stiffness: float = 0.0
## The overlap push worked out with separation, used by _crowd_push this frame.
var _overlap_push: Vector2 = Vector2.ZERO

## Who stands near whom, for the whole horde, gathered once a physics frame by
## whichever enemy asks first - see CrowdSolver. It holds numbers, never an enemy.
static var _crowd := CrowdSolver.new()
static var _crowd_frame: int = -1
## This one's place in it, or -1 until the first frame it was gathered in.
var _crowd_index: int = -1

## Where the behaviour asked to go this frame, before the crowd had its say.
## The creature faces THIS rather than where it was shoved: in a pile the crowd
## pushes a bug sideways and backwards, and turning with every shove showed
## bugs facing away from the player while sliding past each other - measured at
## 35-44% of chaser frames with a player standing in a wave-4 crowd.
var _intent: Vector2 = Vector2.ZERO

## The facing the weapons were last stood for. A point on the body mirrors with
## the creature, so it is re-pinned whenever this changes.
var _pinned_facing: float = 0.0

## Whose turn it is, for a creature whose armaments take turns - an index into
## its weapons. -1 lets every weapon fire on its own clock.
var _turn: int = -1
## Whether an attack clip played last frame, so the walk restarts from its first
## frame - the one every clip is drawn to begin and end on - when it stops.
var _was_in_clip: bool = false
## How many attack clips this one has started, by sheet file name, and the
## furthest it has moved inside any of them - read by the capture state line,
## because a clip lasts a second and a screenshot cannot say which one played or
## whether the body stood still through it.
var clips_started: Dictionary = {}
var clip_moved: float = 0.0
var _clip_from: Vector2 = Vector2.ZERO
## Emitted once, when this larva hatches into another creature - for the
## capture state line, which is the only place that can count it.
signal hatched
## Seconds alive, for a creature that hatches (EnemyData.hatch_time). Advanced
## by the physics clock, so a paused run does not hatch anything.
var _age: float = 0.0
## Whether it has hatched: the new creature is out, this one has left the fight
## and only the rest of its clip - the skin falling away - is still drawn.
var _hatched: bool = false
## When this one hatches, rolled at birth - EnemyData.roll_hatch_time.
var _hatch_at: float = 0.0

## What was drawn last while it lived, and its head's attack frame: a creature
## killed in the middle of an attack tips over in that pose - see DeathMark.
var _last_shown: Array = []
var _last_head: int = -1

## What its statuses look like now, as bits of StatusMarks, and the clock they move
## by. Each creature starts it somewhere else, or a crowd would flicker as one.
var _marks: int = 0
var _marks_clock: float = 0.0
## The arena's blood and this one's smear in it. Given by whoever builds the node.
var blood: BloodMarks = null
var _trail := BloodMarks.Trail.new()
const MARKS_SUB_STREAM := 2
## Its feet, as it faces right, how big its marks are and half its width: read off the
## look once. A look nobody measured has no marks.
var _marked: bool = false
var _feet := Vector2.ZERO
var _marks_size: float = 1.0
var _half_width: float = 0.0
## StatusMarks.place() of the picture shown last, and what it was worked out for.
var _placed := Transform2D.IDENTITY
var _placed_book: FlipbookData = null
var _placed_facing: float = 0.0

## The armament riding a layered head (Armament.follows_head), by index, or -1.
## Its weapon is re-stood on the head every frame, because the head moves.
var _head_armament: int = -1

## The look this creature was born wearing, by sheet name, or "" when its kind
## has only the one. For the capture state line: three larvae on three idles
## and three on one look the same in any single screenshot.
func look_name() -> String:
	var enemy_data := data as EnemyData
	if enemy_data == null or enemy_data.flipbook_variants.is_empty() or look == null or look.sheet == null:
		return ""
	return look.sheet.resource_path.get_file().get_basename()

@onready var _hitbox: Area2D = $ContactHitbox

func _ready() -> void:
	placeholder_color = Color(1.0, 0.42, 0.36)
	# No bar over a bug, as in Brotato: a swarm of bars is noise over exactly the
	# bodies the player is trying to read.
	shows_health_bar = false
	super()

	# The group weapons find targets through, the group a bug that carries one
	# shoots at, its attack layers and its model's side - see Actor._join_faction.
	_join_faction(WorldTypes.Faction.ENEMIES)

	var radius: float = data.collider_radius if data != null else 16.0
	var enemy_data := data as EnemyData
	if enemy_data != null:
		if model != null and model.rng != null:
			_marks_clock = model.rng.randf_in(RunRandom.Stream.VISUALS, 0.0, 10.0, MARKS_SUB_STREAM)
		look = enemy_data.pick_flipbook(model.rng if model != null else null)
		_measure_marks()
		_hatch_at = enemy_data.roll_hatch_time(model.rng if model != null else null)
		behavior = enemy_data.movement
		_contact_interval = enemy_data.contact_damage_interval
		_separation_radius = radius * enemy_data.separation_radius_scale
		_separation_weight = enemy_data.separation_weight
		_shoves = enemy_data.collides_with_enemies
		_crowd_stiffness = enemy_data.crowd_stiffness

	# The arena as plain numbers, for a behaviour that goes somewhere other than
	# the player - the same trick world_position plays for core/.
	if world != null:
		movement_state.arena = world.walkable(_footprint)

	var hit_shape := CircleShape2D.new()
	hit_shape.radius = radius
	($ContactHitbox/CollisionShape2D as CollisionShape2D).shape = hit_shape

	# What projectiles look for.
	var hurt_shape := CircleShape2D.new()
	hurt_shape.radius = radius
	($Hurtbox/CollisionShape2D as CollisionShape2D).shape = hurt_shape

	_hitbox.area_entered.connect(_on_hitbox_area_entered)
	_hitbox.area_exited.connect(_on_hitbox_area_exited)

	# A bug spits out of itself: no visible weapon, standing at the point its
	# Armament authors on the body, so the shot leaves the creature - between
	# the horns, out of the mouth - rather than a barrel beside it. The weapon
	# still fires: hiding a node does not stop it processing, which is the same
	# thing character.gd relies on for a downed player.
	var mount := $WeaponMount as WeaponMount
	if enemy_data != null and not enemy_data.weapons_visible:
		mount.visible = false

	# The same view-of-the-model the players use. An armed bug gets its weapons
	# from EnemyData.weapons through EntityModel, so nothing here knows whether
	# it is holding one.
	if enemy_data != null and enemy_data.flipbook is LayeredFlipbookData:
		for i in enemy_data.armaments.size():
			if enemy_data.armaments[i] != null and enemy_data.armaments[i].follows_head:
				_head_armament = i
				break

	if model != null:
		model.weapons_changed.connect(_on_weapons_changed)
		_on_weapons_changed()

## Solid to the rest of the horde, or not part of that argument at all.
##
## BOTH SIDES of it, which is why the LAYER moves and not only the mask: clearing
## the mask alone would let this one walk through the swarm while the swarm still
## piled against it, and something that blocks what it cannot see is how bodies
## end up wedged inside each other.
##
## The layer is used for nothing else - the player masks Environment only, and
## projectiles find their targets through hurtboxes - so dropping it is safe and
## costs one less body in every other enemy's broadphase.
func _on_weapons_changed() -> void:
	($WeaponMount as WeaponMount).sync(self)
	_pin_weapons()
	_hand_out_turns()

## Lets exactly one weapon start attacks when the armaments take turns, and
## listens for it to finish. The first turn is drawn like every later one.
func _hand_out_turns() -> void:
	var enemy_data := data as EnemyData
	if enemy_data == null or not enemy_data.armaments_take_turns:
		return
	var weapons := get_weapons()
	if weapons.is_empty():
		return
	for weapon in weapons:
		if not weapon.attack_finished.is_connected(_on_attack_finished):
			weapon.attack_finished.connect(_on_attack_finished)
	if _turn < 0 or _turn >= weapons.size():
		_turn = enemy_data.next_turn(weapons.size(), model.rng)
	_allow_turn()

func _allow_turn() -> void:
	var weapons := get_weapons()
	for i in weapons.size():
		weapons[i].trigger_allowed = i == _turn

## The attack in progress is over: draw who goes next and hand them the cooldown
## the last one left, so two attacks come no faster than one would.
func _on_attack_finished(finished: Weapon) -> void:
	var weapons := get_weapons()
	_turn = (data as EnemyData).next_turn(weapons.size(), model.rng)
	weapons[_turn].model.take_turn_from(finished.model)
	_allow_turn()

## The attack clip playing now, as [FlipbookData, frame], or [] when none is.
## By index, as the points are: weapon i is armament i.
func playing_clip() -> Array:
	var enemy_data := data as EnemyData
	if enemy_data == null or model == null or not model.is_alive:
		return []
	var weapons := get_weapons()
	for i in mini(weapons.size(), enemy_data.armaments.size()):
		var clip := enemy_data.armaments[i].clip
		if clip == null or clip.sheet == null:
			continue
		var seconds := weapons[i].attack_clip_seconds()
		if seconds >= 0.0 and seconds < clip.clip_length():
			return [clip, clip.clip_frame(seconds)]
	return []

func _shown_frame() -> Array:
	if model != null and not model.is_alive and not _hatched and not _last_shown.is_empty():
		return _last_shown
	var hatch := _hatch_frame()
	if hatch >= 0:
		_last_shown = [(data as EnemyData).hatch_clip, hatch]
	else:
		var clip := playing_clip()
		_last_shown = clip if not clip.is_empty() else super()
	return _last_shown

## Stands each weapon on its armament's point for the way the creature faces now.
## By INDEX, matching the order the spawner added them in - the rack of a bug
## never changes, and two copies of one weapon may sit in two places.
func _pin_weapons() -> void:
	var enemy_data := data as EnemyData
	if enemy_data == null or enemy_data.armaments.is_empty():
		return
	_pinned_facing = _facing
	var points: Array[Vector2] = []
	for i in enemy_data.armaments.size():
		var armament := enemy_data.armaments[i]
		if armament == null or armament.weapon == null:
			continue
		if i == _head_armament:
			points.append(_head_anchor())
		else:
			points.append(armament.placed(_facing, enemy_data.art_faces_left()))
	($WeaponMount as WeaponMount).pin(points)

## Where the horns hold the shot this frame, in this node's space: on the
## idle head, or on the attacking one while its sheet plays.
func _head_anchor() -> Vector2:
	var book := data.flipbook as LayeredFlipbookData
	var point := book.anchor(book.frame_at(_gait_phase), _head_attack_frame())
	return Vector2(point.x * mirror_for(book), point.y)

## The head's attack frame, from the weapon riding it: the frames before the
## release stretched over its shot's charge, the rest after it - so the horns
## let go when the orb does. -1 when it is not attacking.
func _head_attack_frame() -> int:
	if _head_armament < 0 or model == null:
		return -1
	if not model.is_alive:
		return _last_head
	var weapons := get_weapons()
	if _head_armament >= weapons.size():
		return -1
	var weapon_data := (data as EnemyData).armaments[_head_armament].weapon
	var charge := weapon_data.projectile.charge_time if weapon_data.projectile != null else 0.0
	_last_head = (data.flipbook as LayeredFlipbookData).attack_frame(
		weapons[_head_armament].attack_clip_seconds(), charge)
	return _last_head

## The crouch and stretch round an attack, from whichever weapon is nearest
## to one. Nothing at all for a creature whose cast_squash is 0.
func _body_scale() -> Vector2:
	var enemy_data := data as EnemyData
	if enemy_data == null or enemy_data.cast_squash <= 0.0 or model == null or not model.is_alive:
		return Vector2.ONE
	var clock := INF
	for weapon in get_weapons():
		var at := weapon.attack_clock(EnemyData.CAST_SETTLE, EnemyData.CAST_WINDUP)
		if absf(at) < absf(clock):
			clock = at
	return enemy_data.cast_scale(clock)

func get_weapons() -> Array[Weapon]:
	return ($WeaponMount as WeaponMount).get_weapons()

func _get_move_direction(delta: float) -> Vector2:
	_intent = Vector2.ZERO
	_retarget_timer -= delta
	if _retarget_timer <= 0.0 or target == null or not is_instance_valid(target):
		_retarget_timer = RETARGET_INTERVAL
		target = _nearest_player()

	if behavior == null or target == null:
		return Vector2.ZERO

	# A hatching larva stands while its skin tears.
	if _hatch_frame() >= 0:
		_separation_direction()
		movement_state.heading = Vector2.ZERO
		return Vector2.ZERO

	# An attack clip's legs stand, so the creature does too: nothing it steers
	# itself. The crowd push still moves it out of a pile, as it moves anybody.
	if not playing_clip().is_empty():
		_separation_direction()
		movement_state.heading = Vector2.ZERO
		return Vector2.ZERO

	var steer := behavior.get_direction(
		model, movement_state, global_position, target.global_position, delta)
	_intent = steer
	# Always worked out, because it also finds the overlaps the crowd push uses.
	var separation := _separation_direction()
	# A committed behaviour - a charger winding up or dashing - takes its own
	# direction as given: steering it round the crowd would make the stop drift
	# and bend the dash, and both are the telegraph the player is reading.
	var combined := steer
	if not movement_state.committed:
		combined += separation * _separation_weight
	if combined.length() <= 0.001:
		movement_state.heading = Vector2.ZERO
		return Vector2.ZERO

	# The behaviour's LENGTH is how much of its speed it is asking for - see
	# MovementBehavior. Normalising it away, which is what this line used to do,
	# meant every enemy moved flat out in whatever direction it was pointed: a
	# skirmisher backed off exactly as fast as it closed in, and no amount of
	# authoring could say otherwise.
	#
	# A behaviour asking for nothing at all is NOT steered by separation: it
	# stands, and only the soft crowd push moves it out of whatever it overlaps.
	# It used to be moved at FULL speed by separation alone, so a Silkfang
	# pausing between darts in a crowd was flung about - measured with 69
	# enemies piled round a standing player: 99% of its paused frames moving
	# over 100 u/s, at 393 on average, faster than it walks.
	var steer_length := steer.length()
	if steer_length <= 0.001:
		movement_state.heading = Vector2.ZERO
		return Vector2.ZERO
	movement_state.heading = combined.normalized() * minf(1.0, steer_length)
	return movement_state.heading

## Faces where the behaviour asked to go, at the speed it asked for. Asking for
## nothing turns nothing, so a bug standing in a pile keeps its facing while it
## is pushed about.
func _facing_motion(_moved: Vector2) -> Vector2:
	var speed := model.stats.get_stat(StatTypes.Stat.MOVEMENT_SPEED) if model != null else 0.0
	return _intent * speed * get_physics_process_delta_time()

## Nearest LIVING player. A dead one must stop attracting the horde, or in co-op
## the swarm would pile onto a corpse while the survivors are ignored.
func _nearest_player() -> Node2D:
	var best: Node2D = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(&"players"):
		var player := node as Actor
		if player == null or player.model == null or not player.model.is_alive:
			continue
		var distance := global_position.distance_squared_to(player.global_position)
		if distance < best_distance:
			best_distance = distance
			best = player
	return best

## Pushes away from nearby enemies, with the push fading to nothing at the edge
## of the separation radius. Without this a swarm converges on one point and
## literally merges into a single dot.
func _separation_direction() -> Vector2:
	var frame := Engine.get_physics_frames()
	if frame != _crowd_frame:
		_crowd_frame = frame
		_gather_crowd()
	if _crowd_index < 0:
		return Vector2.ZERO
	_crowd.part(_crowd_index)
	_overlap_push = _crowd.overlap
	return _crowd.separation

func _gather_crowd() -> void:
	var positions := PackedVector2Array()
	var radii := PackedFloat32Array()
	var reaches := PackedFloat32Array()
	var shoving := PackedByteArray()
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy.data == null:
			continue
		enemy._crowd_index = positions.size()
		positions.append(enemy.global_position)
		radii.append(enemy.data.collider_radius)
		reaches.append(enemy._separation_radius)
		shoving.append(1 if enemy._shoves else 0)
	_crowd.gather(positions, radii, reaches, shoving)

## Straight apart from every enemy this one overlaps, harder the deeper - the
## soft floor under separation. See EnemyData.collides_with_enemies for why it is
## not physics.
func _crowd_push() -> Vector2:
	return _overlap_push * _crowd_stiffness

## Enemies get ON_TICK too, and only when something is actually listening.
##
## RunModel.advance_wave raises it on every PLAYER once a frame, which is where
## regeneration and "for each burning enemy" live. Nothing ever did the same for
## the horde, so an enemy effect on a SCHEDULE - a hive's clock - had no
## heartbeat to hang on at all and could not have been authored.
##
## It lives on Enemy rather than on Actor deliberately: players already get
## theirs from the run, and doing it here as well would tick every player's
## regeneration twice - the same trap Actor.tick_statuses documents.
##
## The guard is not an optimisation of the dispatch, it is an optimisation of the
## PAYLOAD: seventy enemies would otherwise allocate a TickEvent every frame to
## hand it to nothing.
func _tick_effects(delta: float) -> void:
	if model == null or not model.listens_for(Hooks.Hook.ON_TICK):
		return

	var tick := TickEvent.new()
	tick.delta = delta
	tick.census = model.get_census()
	model.notify(Hooks.Hook.ON_TICK, tick)

func _physics_process(delta: float) -> void:
	super(delta)
	if _crowd_index >= 0 and _crowd_frame == Engine.get_physics_frames():
		_crowd.place(_crowd_index, global_position)
	if _hatched:
		_after_hatch(delta)
		return
	if model == null or not model.is_alive:
		return

	_age += delta
	_marks_clock += delta
	_marks = StatusMarks.of(model.statuses)
	_bleed()
	var enemy_data := data as EnemyData
	if enemy_data != null and enemy_data.is_hatched(_age, _hatch_at):
		_hatch(enemy_data)
		return

	_tick_effects(delta)
	_face_while_attacking()

	# A weapon on the head moves with it every frame; the rest only turn round.
	if _facing != _pinned_facing or _head_armament >= 0:
		_pin_weapons()

	_contact_timer -= delta
	if _contact_timer <= 0.0 and not _touching.is_empty():
		_contact_timer = _contact_interval
		for victim in _touching:
			_deal_contact_damage(victim)

## The hatch clip's frame now, or -1 while this one walks.
func _hatch_frame() -> int:
	var enemy_data := data as EnemyData
	if enemy_data == null or model == null or (not model.is_alive and not _hatched):
		return -1
	return enemy_data.hatch_frame(_age, _hatch_at)

## The new creature is born where the larva stands - through the spawn channel,
## the same door a drop uses - and the larva leaves the fight WITHOUT dying, so
## it drops nothing: letting it hatch is the cost, not a payday. What is left is
## a picture: out of the enemies group, touching and hurting nothing, drawn
## until its clip has played out.
func _hatch(enemy_data: EnemyData) -> void:
	_hatched = true
	model.request_spawn(enemy_data.hatches_into)
	model.leave()
	remove_from_group(&"enemies")
	# Out of the crowd too: its old place may be somebody else's by next frame.
	_crowd_index = -1
	_touching.clear()
	for area: Area2D in [_hitbox, $Hurtbox as Area2D]:
		area.set_deferred(&"monitoring", false)
		area.set_deferred(&"monitorable", false)
	hatched.emit()
	queue_redraw()

func _after_hatch(delta: float) -> void:
	_age += delta
	if (data as EnemyData).hatch_finished(_age, _hatch_at):
		queue_free()
		return
	queue_redraw()

func _drawn_as_corpse() -> bool:
	return super() and not _hatched

func _casts_shadow() -> bool:
	return not _hatched

func _exit_tree() -> void:
	if blood != null:
		blood.forget(_trail)

## The floor under it, where a bleeding creature leaves its blood.
func _bleed() -> void:
	var bleeds := _marks & StatusMarks.BLEED != 0
	if blood == null or not _marked or not (bleeds or _trail.bleeding):
		return
	blood.follow(_trail, bleeds, global_position + Vector2(_feet.x * _facing, _feet.y), _marks_size, _half_width)

func _measure_marks() -> void:
	var back := StatusMarks.back_of(look) if look != null else null
	_marked = back != null
	if not _marked:
		return
	var placed := StatusMarks.place(look, -1.0 if look.art_faces_left else 1.0)
	_feet = placed * Vector2(back.middle.x, back.feet)
	_marks_size = StatusMarks.scale_of(back, placed)
	_half_width = back.half_width * placed.y.length()

func _colour_of(book: FlipbookData) -> Color:
	return StatusMarks.tinted(super(book), 0 if _hatched else _marks)

func _draw_behind(book: FlipbookData) -> void:
	if _marks & StatusMarks.SHOCK and not _hatched:
		StatusMarks.draw_behind(self, book, _marks_place(book), _marks, _marks_clock)

func _draw_on(book: FlipbookData, frame: int) -> void:
	if _marks & StatusMarks.ON_BODY and not _hatched:
		StatusMarks.draw_on(self, book, _marks_place(book), frame, _marks, _marks_clock)

## Stretched about the feet with the body.
func _marks_place(book: FlipbookData) -> Transform2D:
	if book != _placed_book or _facing != _placed_facing:
		_placed_book = book
		_placed_facing = _facing
		_placed = StatusMarks.place(book, mirror_for(book))
	var squash := _body_scale()
	if squash == Vector2.ONE:
		return _placed
	var feet := Vector2(book.offset.x, book.offset.y + book.frame_size().y * 0.42)
	return Transform2D(0.0, squash, 0.0, feet) * Transform2D(0.0, -feet) * _placed

## Standing in an attack clip, the creature faces what it is attacking - it is
## not moving, so nothing else would turn it - and once the clip ends the walk
## starts again from its first frame, where the clip left the legs.
func _face_while_attacking() -> void:
	var playing := playing_clip()
	var in_clip := not playing.is_empty()
	if in_clip and not _was_in_clip:
		var sheet: String = (playing[0] as FlipbookData).sheet.resource_path.get_file().get_basename()
		clips_started[sheet] = int(clips_started.get(sheet, 0)) + 1
		_clip_from = global_position
	if in_clip:
		clip_moved = maxf(clip_moved, global_position.distance_to(_clip_from))
	if in_clip and target != null and is_instance_valid(target):
		var across := target.global_position.x - global_position.x
		if absf(across) > FACING_DEADZONE:
			_facing = signf(across)
	if _was_in_clip and not in_clip:
		_gait_phase = 0.0
	_was_in_clip = in_clip

## Goes through the full damage path, so armor, resistances and on-hit effects
## all apply without this knowing anything about them.
func _deal_contact_damage(victim: Actor) -> void:
	if victim == null or victim.model == null or not victim.model.is_alive:
		return
	if victim is Character and not victim.accept_contact((data as EnemyData).swarm_contact_gap):
		return

	var event := DamageEvent.new()
	event.source = model
	event.amount = model.stats.get_stat(StatTypes.Stat.MELEE_DAMAGE)
	event.damage_type = StatTypes.DamageType.MELEE
	victim.model.apply_damage(event)

func _on_hitbox_area_entered(area: Area2D) -> void:
	var actor := area.get_parent() as Actor
	if actor != null and not _touching.has(actor):
		_touching.append(actor)
		# Hit immediately on contact; the timer governs repeats only.
		_deal_contact_damage(actor)
		_contact_timer = _contact_interval

func _on_hitbox_area_exited(area: Area2D) -> void:
	var actor := area.get_parent() as Actor
	if actor != null:
		_touching.erase(actor)

## The node goes at once, as it always did, and leaves a picture of itself tipping
## over. NOT the place to pay anybody: scrap is an EffectSpawn on ON_DEATH.
func _on_model_died() -> void:
	var enemy_data := data as EnemyData
	if enemy_data != null and enemy_data.tips_over() and look != null and look.sheet != null:
		var mark := DeathMark.new()
		mark.setup(look, _shown_frame(), _head_attack_frame(), _facing, _marks, _marks_clock)
		mark.position = position
		get_parent().add_child(mark)
	super()
