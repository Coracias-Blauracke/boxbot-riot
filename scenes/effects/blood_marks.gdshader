shader_type canvas_item;

// Blood on the floor. One instance is one step of a smear, or a whole puddle; what
// each number is stands in blood_marks.gd. The edge is worked out here for every
// pixel, so a step is written once and dries by itself.

uniform float now = 0.0;

const vec3 INK = vec3(0.125, 0.086, 0.102);
const vec3 DARK = vec3(0.722, 0.110, 0.200);
// A puddle is darker, so that it is no mound about to open.
const vec3 POOL = vec3(0.600, 0.080, 0.165);
const vec3 RED = vec3(0.847, 0.141, 0.235);

varying vec2 at;
varying float dried;
varying flat float size;  // of the marks; how long a puddle stays, in seconds
varying flat float seed;
varying flat vec2 puddle;

void vertex() {
	float born = INSTANCE_CUSTOM.x;
	float life = INSTANCE_CUSTOM.y;
	size = COLOR.g;
	seed = INSTANCE_CUSTOM.w;
	puddle = COLOR.ba;
	float end = UV.x;
	if (puddle.x > 0.0) {
		at = VERTEX * puddle * 1.25;
		VERTEX = at;
		dried = now - born;
		size = life;
	} else {
		// The end of a step is square to it. Its start is square to the step before,
		// so the two share an edge and a bend shows no gap.
		float across = VERTEX.y * (10.0 * size + 6.0);
		float turn = INSTANCE_CUSTOM.z * (1.0 - end);
		at = vec2(seed + COLOR.r * end, across);
		VERTEX = vec2(COLOR.r * end - sin(turn) * across, cos(turn) * across);
		dried = (now - born + COLOR.a * (1.0 - end)) / life;
	}
	COLOR = vec4(1.0);
}

vec4 over(vec4 below, vec3 colour, float cover) {
	return mix(below, vec4(colour, 1.0), clamp(cover, 0.0, 1.0));
}

void fragment() {
	vec4 blood = vec4(INK, 0.0);
	if (puddle.x > 0.0) {
		float age = dried;
		float spread = smoothstep(0.0, 0.7, age) * (1.0 - smoothstep(size - 0.6, size, age));
		float angle = atan(at.y / puddle.y, at.x / puddle.x);
		float edge = spread * (0.88 + 0.08 * sin(angle * 3.0 + seed) + 0.05 * sin(angle * 5.0 + seed * 2.0));
		// Distance to the edge in world units, close enough for so flat a shape.
		float inside = (edge - length(at / puddle)) * puddle.y;
		float soft = max(fwidth(inside), 0.001);
		blood = over(blood, INK, (inside + 1.5) / soft + 0.5);
		blood = over(blood, POOL, inside / soft + 0.5);
		blood = over(blood, DARK, (inside - 2.0) / soft + 0.5);
		blood.a *= step(0.02, spread);
	} else if (dried < 1.0) {
		float per = 66.0 * size;
		float thin = min(1.0, dried * 7.0) * pow(1.0 - dried, 0.6);
		float soft = max(fwidth(at.y), 0.001);
		for (int band = 0; band < 2; band++) {
			float phase = float(band) * 2.0;
			float half_width = (band == 0 ? 4.2 : 3.0) * size;
			float wave = 1.0 + 0.42 * sin(TAU * at.x / per + phase);
			float middle = (band == 0 ? -3.0 : 3.0) * size + 3.4 * sin(TAU * at.x / (per * 2.5) + phase);
			float off = abs(at.y - middle);
			blood = over(blood, INK, ((half_width + 1.5) * thin * wave - off) / soft + 0.5);
			blood = over(blood, DARK, (half_width * thin * wave - off) / soft + 0.5);
			blood = over(blood, RED, ((half_width - 1.6 * size) * thin * wave - off) / soft + 0.5);
		}
	}
	COLOR = blood;
}
