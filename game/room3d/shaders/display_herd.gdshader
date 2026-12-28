shader_type spatial;
// Die Herde auf der großen Anzeige: jeder Punkt ein Satellit auf seiner Bahn. Aus dem Mesh: NORMAL = Achse der Bahn,
// VERTEX.x = Winkel auf der Bahn, VERTEX.y = Halbmesser (Erde = 1), VERTEX.z = Helligkeit.
render_mode unshaded, blend_add, cull_disabled;

uniform float radius = 0.27;
uniform vec2 half_size = vec2(0.88, 0.51);
uniform float speed = 0.06;

varying vec3 tone;

void vertex() {
	vec3 axis = NORMAL;
	float a = VERTEX.x + TIME * speed / pow(VERTEX.y, 1.5);
	vec3 u = normalize(cross(axis, vec3(0.31, 0.11, 0.94)));
	vec3 p = (u * cos(a) + cross(axis, u) * sin(a)) * VERTEX.y;
	vec2 s = p.xy * radius;
	bool hidden = (p.z < 0.0 && dot(p.xy, p.xy) < 1.0) || any(greaterThan(abs(s), half_size));
	tone = mix(vec3(0.35, 0.75, 1.0), vec3(1.0, 0.95, 0.85), step(0.93, VERTEX.z)) * (0.25 + 0.75 * VERTEX.z) * (p.z < 0.0 ? 0.45 : 1.0);
	vec4 view = MODELVIEW_MATRIX * vec4(s, 0.002, 1.0);
	POSITION = hidden ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * view;
	float size = 0.0026 * VIEWPORT_SIZE.y * PROJECTION_MATRIX[1][1] * 0.5 / max(-view.z, 0.1);
	POINT_SIZE = max(size, 1.0);
	tone *= min(size * size, 1.0) * 0.6 + 0.12;
}

void fragment() {
	ALBEDO = tone;
}
