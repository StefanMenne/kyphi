shader_type spatial;
render_mode unshaded, shadows_disabled;
// Treppenloch unter einem durchscheinenden Boden: nur durch das Loch zu sehen

#include "floor_ray.gdshaderinc"

uniform sampler2D albedo : source_color, filter_linear_mipmap_anisotropic;
// x von, z von, x bis, z bis
uniform vec4 hole;
uniform vec4 glow : source_color = vec4(0.0);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at;
	if (crosses_floor(CAMERA_POSITION_WORLD, world, at) && (any(lessThan(at, hole.xy)) || any(greaterThan(at, hole.zw)))) {
		discard;
	}
	ALBEDO = mix(texture(albedo, UV).rgb, glow.rgb, glow.a);
}
