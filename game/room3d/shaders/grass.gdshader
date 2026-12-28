// Grasbüschel (game/room3d/island.gd). UV.y: Höhe im Halm 0..1, UV.x: 1 = Blüte. INSTANCE_CUSTOM: Zufall, Sonne 0..1, trocken 0..1
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform float night = 0.0;

varying vec3 tone;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float h = UV.y;
	float gust = sin(TIME * 1.7 + at.x * 0.55 + at.z * 0.35) + 0.4 * sin(TIME * 4.1 + at.x * 2.1);
	VERTEX.xz += (vec2(0.05, 0.02) * gust + vec2(0.05, 0.0)) * h * h;
	vec3 top = mix(vec3(0.36, 0.43, 0.13), vec3(0.56, 0.49, 0.21), INSTANCE_CUSTOM.z);
	tone = mix(vec3(0.12, 0.165, 0.042), top, h) * (0.78 + 0.44 * INSTANCE_CUSTOM.x);
	tone = mix(tone, vec3(0.80, 0.34, 0.52) * (0.8 + 0.3 * h), UV.x);
	tone *= mix(0.42, 1.0, INSTANCE_CUSTOM.y);
	tone = mix(tone, tone * vec3(0.13, 0.21, 0.36), night);
}

void fragment() {
	ALBEDO = tone;
}
