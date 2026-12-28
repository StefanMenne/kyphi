// Wäsche auf der Leine der Vogelwarte: hängt oben fest und weht unten im Wind. Licht ist in der Textur eingebrannt.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform sampler2D albedo : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 glow : source_color = vec4(0.0);
/// Leine: Durchhang, halbe Länge, Gefälle (m)
uniform vec3 line = vec3(0.2, 2.75, 0.018);

void vertex() {
	float x = VERTEX.x / line.y;
	float below = max(0.0, line.x * x * x + line.z * VERTEX.x - VERTEX.y - 0.05);
	float gust = 0.6 + 0.4 * sin(TIME * 0.37 + VERTEX.x * 0.3);
	VERTEX.z += below * gust * (0.07 + 0.09 * sin(TIME * 1.5 + VERTEX.x * 1.1) + 0.03 * sin(TIME * 3.7 + VERTEX.x * 5.0 - VERTEX.y * 4.0));
}

void fragment() {
	ALBEDO = mix(texture(albedo, UV).rgb, glow.rgb, glow.a);
}
