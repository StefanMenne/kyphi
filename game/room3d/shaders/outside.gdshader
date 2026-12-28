// Was draußen unter dem Boden der Halle liegt (Meer, Austritt): Durch den durchscheinenden Boden wäre es statt des
// Spiegelbilds zu sehen, deshalb fehlt es, wo der Sehstrahl durch den Boden der Halle geht (z größer als EDGE).
// mirrored: umgekehrt das Spiegelbild des Himmels, das nur dort zu sehen sein darf, und nur durch das Tor (gate: x von, x bis,
// Höhe; Vorderkante bei z = 0), sonst scheint es durch Lücken anderer Spiegelbilder
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
#include "floor_ray.gdshaderinc"

const float EDGE = -1.2;

uniform bool mirrored = false;
uniform vec3 gate = vec3(0.0);
uniform sampler2D albedo : source_color, filter_linear_mipmap_anisotropic;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at;
	bool through_floor = crosses_floor(CAMERA_POSITION_WORLD, world, at) && at.y > EDGE;
	if (through_floor != mirrored) {
		discard;
	}
	if (mirrored) {
		vec3 eye = CAMERA_POSITION_WORLD;
		vec3 q = mix(eye, world, eye.z / (eye.z - world.z));
		if (world.z > 0.0 || q.x < gate.x || q.x > gate.y || q.y < -gate.z) {
			discard;
		}
	}
	ALBEDO = texture(albedo, UV).rgb;
}
