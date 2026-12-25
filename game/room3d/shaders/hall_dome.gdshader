// Kuppel der Scheibenhalle: dunkelblau mit goldenen Sternen wie eine ägyptische Grabdecke
shader_type spatial;
render_mode unshaded, cull_disabled;
#include "hall_haze.gdshaderinc"
varying vec3 world;
varying vec3 local;

void vertex() {
	local = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = vec3(0.02, 0.035, 0.09);
	if (local.y > 0.0) {
		// Reihen rund um die Kuppel; je höher, desto weniger Sterne in einer Reihe
		float high = atan(local.y - 330.0, length(local.xz)) * 15.0;
		float row = floor(high);
		float count = floor(66.0 * cos((row + 0.5) / 15.0)) + 3.0;
		vec2 p = vec2((atan(local.z, local.x) / 6.283 + 0.5) * count + 0.5 * row, high);
		vec2 q = fract(p) - 0.5;
		float a = atan(q.y, q.x);
		float r = length(q);
		float star = 1.0 - smoothstep(0.0, 0.05, r - 0.13 - 0.12 * pow(abs(cos(2.5 * a)), 3.0));
		c += vec3(0.95, 0.70, 0.30) * star;
	}
	ALBEDO = haze(c, world, CAMERA_POSITION_WORLD);
}
