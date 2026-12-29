shader_type spatial;
// Farbe auf der Haut rund um einen Punkt (Voss' Hand auf dem Lichtstein): als zweite Lage über dem Material der Figur
render_mode unshaded, blend_mul, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 color : source_color = vec3(1.0);
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 center;
uniform float radius = 0.13;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float near = 1.0 - smoothstep(0.7, 1.0, distance(world, center) / radius);
	ALBEDO = mix(vec3(1.0), color, near * amount);
}
