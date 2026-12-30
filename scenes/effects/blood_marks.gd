class_name BloodMarks
extends MultiMeshInstance2D

## Blood on the floor: a smear behind every creature that bleeds and walks, a
## puddle under one that stands. One node for the whole arena, under everything
## that lies or stands on the floor.
##
## A smear is laid step by step and never touched again: each step knows when it was
## laid, and the shader narrows and ends it. So the whole arena costs one draw,
## however many bleed. Steps are written round and round the same CAPACITY places,
## and past FULL creatures at once every smear is shorter.

const CAPACITY := 2048
## How many may bleed at once before smears get shorter, and the shortest they get.
const FULL := 80
const SHORTEST := 0.35
## World units walked for one step of a smear.
const STEP := 14.0
## Farther than this between two frames is no walk: thrown, or let out of a mound.
const LEAP := 90.0
## How long a smear is, in world units, behind a creature whose marks are drawn at their
## own size and behind the biggest, and the seconds it stays at most behind a slow one.
const SMEAR := 150.0
const LONGEST := 260.0
const SMEAR_TIME := 1.3
## Seconds without a step before a creature stands in its blood, and how long the
## puddle stays once it leaves.
const STANDING := 0.35
const PUDDLE_TIME := 1.0

## One creature's smear, kept by the creature. Holds no node.
class Trail:
	var bleeding: bool = false
	var end := Vector2.ZERO
	var heading: float = 0.0
	var laid_at: float = 0.0
	var way: float = 0.0
	## How fast it has walked lately, or 0 before its second step.
	var speed: float = 0.0
	## Where its puddle is, or -1, and when that puddle would dry up.
	var puddle: int = -1
	var puddle_until: float = 0.0

## How many steps and puddles were laid, for the capture state line.
var steps: int = 0
var puddles: int = 0

var _now: float = 0.0
var _written: int = 0
var _bleeding: int = 0

func _ready() -> void:
	var quad := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector2Array(
		[Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(
		[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_2D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = quad
	multimesh.instance_count = CAPACITY
	multimesh.visible_instance_count = 0
	# Known to be everywhere: working it out from every step would cost more than drawing.
	RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(-1e5, -1e5, 2e5, 2e5))
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://scenes/effects/blood_marks.gdshader")

func _physics_process(delta: float) -> void:
	_now += delta
	(material as ShaderMaterial).set_shader_parameter(&"now", _now)

## Told every physics frame where the creature's feet are, whether or not it bleeds.
## `size` is StatusMarks.scale_of(), `half_width` that of the body in
## world units.
func follow(trail: Trail, bleeds: bool, feet: Vector2, size: float, half_width: float) -> void:
	if bleeds != trail.bleeding:
		trail.bleeding = bleeds
		_bleeding += 1 if bleeds else -1
		trail.puddle = -1
		_start(trail, feet)
	if not bleeds:
		return
	var moved := trail.end.distance_to(feet)
	if moved > LEAP:
		_start(trail, feet)
	elif moved >= STEP:
		_lay_step(trail, feet, size)
	elif _now - trail.laid_at > STANDING:
		_stand(trail, feet, size, half_width)

## The creature is gone, so it no longer counts among those that bleed.
func forget(trail: Trail) -> void:
	if trail.bleeding:
		trail.bleeding = false
		_bleeding -= 1

## How long a step stays: until the creature has walked the length of its smear, which is
## longer behind a big one and shorter when many bleed.
static func smear_time(size: float, speed: float, bleeding: int) -> float:
	var share := clampf(float(FULL) / maxf(1.0, bleeding), SHORTEST, 1.0)
	return minf(SMEAR_TIME, minf(SMEAR * pow(size, 1.5), LONGEST) / maxf(1.0, speed)) * share

func _start(trail: Trail, feet: Vector2) -> void:
	trail.end = feet
	trail.heading = INF
	trail.laid_at = _now

func _lay_step(trail: Trail, feet: Vector2, size: float) -> void:
	var step := feet - trail.end
	var heading := step.angle()
	var turn := 0.0 if trail.heading == INF else angle_difference(heading, trail.heading)
	# A step back on itself has no edge in common with the last one.
	if absf(turn) > PI * 0.6:
		turn = 0.0
	var at := _next() % CAPACITY
	# After a pause a step starts where the last one ended, as if there had been none.
	var lasted := minf(0.1, _now - trail.laid_at)
	var speed := step.length() / maxf(0.001, lasted)
	trail.speed = speed if trail.speed <= 0.0 else lerpf(trail.speed, speed, 0.25)
	var stays := smear_time(size, trail.speed, _bleeding)
	# The first one comes to a point behind.
	if trail.heading == INF:
		lasted = stays * 0.9
	multimesh.set_instance_transform_2d(at, Transform2D(heading, trail.end))
	multimesh.set_instance_custom_data(at, Color(_now, stays, turn, trail.way))
	multimesh.set_instance_color(at, Color(step.length(), size, 0.0, lasted))
	trail.way += step.length()
	trail.end = feet
	trail.heading = heading
	trail.laid_at = _now
	trail.puddle = -1
	steps += 1

func _stand(trail: Trail, feet: Vector2, size: float, half_width: float) -> void:
	var left := trail.puddle_until - _now
	if trail.puddle >= 0 and _written - trail.puddle < CAPACITY:
		if left < PUDDLE_TIME * 0.6:
			_keep_puddle(trail)
		return
	trail.puddle = _next()
	trail.way = fposmod(trail.way + 1.7, 1000.0)
	var at := trail.puddle % CAPACITY
	multimesh.set_instance_transform_2d(at, Transform2D(0.0, feet))
	multimesh.set_instance_color(at, Color(0.0, size, half_width * 0.75, half_width * 0.27))
	trail.laid_at = _now - STANDING
	_keep_puddle(trail)
	puddles += 1

func _keep_puddle(trail: Trail) -> void:
	trail.puddle_until = _now + PUDDLE_TIME
	multimesh.set_instance_custom_data(trail.puddle % CAPACITY,
		Color(trail.laid_at + STANDING, trail.puddle_until - trail.laid_at - STANDING, 0.0, trail.way))

## How many were written before the next one; its place is that modulo CAPACITY.
func _next() -> int:
	_written += 1
	multimesh.visible_instance_count = mini(_written, CAPACITY)
	return _written - 1
