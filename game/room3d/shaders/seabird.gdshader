// Seeschwalbe (game/room3d/seabirds.gd): schlägt mit den Flügeln, zwischendurch gleitet sie. INSTANCE_CUSTOM.x: Versatz, .y: Tempo
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 tint = vec3(1.0);

varying float shade;

void vertex() {
	float t = TIME * INSTANCE_CUSTOM.y;
	float beat = sin(t * 19.0 + INSTANCE_CUSTOM.x * 40.0) * smoothstep(-0.7, 0.1, sin(t * 1.7 + INSTANCE_CUSTOM.x * 17.0));
	float out_ = abs(VERTEX.x);
	VERTEX.y += out_ * (0.18 + 0.75 * beat) - 0.8 * out_ * out_ * beat;
	shade = mix(0.93, 0.42, smoothstep(0.24, 0.37, out_));
}

void fragment() {
	ALBEDO = vec3(shade, shade * 1.01, shade * 1.03) * tint;
}
