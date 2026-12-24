shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// Eingebranntes Teil im Freien, mit demselben Nebel wie im Rundumbild (fog in kyphi-assets/rooms3d/build/outdoor.py)

const vec3 HAZE = vec3(0.030, 0.066, 0.110);
const float RHO = 0.0085;
const float SCALE = 13.0;

uniform sampler2D albedo : source_color, filter_linear_mipmap_anisotropic;

varying float clear;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float a = CAMERA_POSITION_WORLD.y;
	float dh = abs(p.y - a) < 0.01 ? 0.01 : p.y - a;
	float mean = SCALE / dh * (exp(-a / SCALE) - exp(-(a + dh) / SCALE));
	clear = exp(-RHO * distance(p, CAMERA_POSITION_WORLD) * abs(mean));
}

void fragment() {
	ALBEDO = mix(HAZE, texture(albedo, UV).rgb, clear);
}
