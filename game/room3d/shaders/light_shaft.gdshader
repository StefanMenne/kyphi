shader_type spatial;
// Lichtsäule durch die Öffnung in der Decke: gezeichnet wird die Rückseite eines Zylinders, so hell, wie der Sehstrahl darin lang ist.
// Was in der Säule steht, verdeckt das Licht dahinter.
render_mode unshaded, blend_add, cull_front, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(0.8, 0.9, 1.0);
uniform float strength = 0.3;
uniform vec2 axis;       // x, z
uniform float radius = 1.9;
uniform float height = 9.6;

varying vec3 world;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 ray = world - CAMERA_POSITION_WORLD;
	float across = max(length(ray.xz), 0.001);
	vec2 dir = ray.xz / across;
	float chord = min(2.0 * radius * abs(dot(dir, normalize(world.xz - axis))), across) / (2.0 * radius);
	float slope = max(across / length(ray), 0.5);
	vec3 middle = world - ray * (chord * radius / across);
	float dust = 0.82 + 0.36 * noise(middle * vec3(1.1, 0.5, 1.1) + vec3(0.0, TIME * 0.05, TIME * 0.03));
	ALBEDO = color;
	ALPHA = clamp(strength * pow(chord, 1.4) / slope * mix(0.45, 1.0, smoothstep(0.0, height, world.y)) * dust, 0.0, 1.0);
}
