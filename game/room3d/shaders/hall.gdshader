// Große Teile der Scheibenhalle: eingebrannte Textur im Dunst
shader_type spatial;
render_mode unshaded;
#include "hall_haze.gdshaderinc"
uniform sampler2D baked : source_color, filter_linear_mipmap_anisotropic;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	ALBEDO = haze(texture(baked, UV).rgb, world, CAMERA_POSITION_WORLD);
}
