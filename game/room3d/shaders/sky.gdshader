shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Rundumbild der Antarktis (kyphi-assets/rooms3d/build/outdoor.py): Bild und bewegtes Polarlicht. In einem Raum mit
// gespiegeltem Boden (floor_radius > 0) zeigt das Original nur, was neben dem Boden liegt, das Spiegelbild den Rest.

#include "floor_ray.gdshaderinc"

uniform sampler2D body : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D aurora : source_color, filter_linear_mipmap, repeat_enable;
uniform float floor_radius = 0.0;
uniform bool mirrored = false;
uniform float flash = 0.0;

varying vec3 world;

float hash(float n) {
	return fract(sin(n) * 43758.5453);
}

// glattes Rauschen über den Umlauf, n Stützstellen, ohne Naht
float wave(float u, float n, float seed) {
	float t = fract(u) * n;
	float i = floor(t);
	float f = smoothstep(0.0, 1.0, t - i);
	return mix(hash(i + seed), hash(mod(i + 1.0, n) + seed), f);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (floor_radius > 0.0) {
		vec2 at;
		bool on_floor = crosses_floor(CAMERA_POSITION_WORLD, world, at) && length(at) < floor_radius;
		if (on_floor != mirrored) {
			discard;
		}
	}
	// Strahlen wandern seitlich, breite Felder werden heller und dunkler
	float slow = wave(UV.x + TIME * 0.004, 11.0, 3.0) * wave(UV.x - TIME * 0.006, 17.0, 40.0);
	float fast = wave(UV.x + TIME * 0.011, 160.0, 7.0);
	vec2 sway = vec2(0.0012 * sin(TIME * 0.5 + UV.x * 60.0 + UV.y * 9.0), 0.0);
	vec3 light = texture(aurora, UV + sway).rgb;
	ALBEDO = texture(body, UV).rgb + light * vec3(0.8, 1.0, 0.72) * (0.35 + 1.2 * slow + 0.35 * fast) + light * vec3(1.3, 0.2, 1.6) * flash;
}
