shader_type spatial;
// Große Anzeige im Leitstand (Area 52): die Erde vor schwarzem Grund, langsam drehend, mit blauem Rand.
render_mode unshaded;

uniform sampler2D map : source_color, repeat_enable, filter_linear_mipmap;
uniform float radius = 0.27;            // m auf dem Schirm
uniform float turn_speed = 0.03;        // rad/s
uniform float tilt = 0.35;

varying vec2 at;

void vertex() {
	at = VERTEX.xy;
}

void fragment() {
	float r = length(at) / radius;
	vec3 c = vec3(0.004, 0.008, 0.018) + vec3(0.03, 0.16, 0.42) * exp(-max(r - 1.0, 0.0) * 7.0) * 0.8;
	if (r < 1.0) {
		vec3 n = vec3(at / radius, sqrt(1.0 - r * r));
		vec3 q = vec3(n.x, n.y * cos(tilt) + n.z * sin(tilt), n.z * cos(tilt) - n.y * sin(tilt));
		vec2 uv = vec2(atan(q.x, q.z) / TAU + 0.5 - TIME * turn_speed / TAU, 0.5 - asin(clamp(q.y, -1.0, 1.0)) / PI);
		float detail = log2(float(textureSize(map, 0).x) / TAU * fwidth(at.x) / radius);    // ohne Naht am Rand der Karte
		float day = 0.10 + 1.25 * max(dot(n, normalize(vec3(-0.55, 0.35, 0.75))), 0.0);
		c = textureLod(map, uv, max(detail, 0.0)).rgb * day + vec3(0.06, 0.25, 0.60) * pow(r, 6.0) * day;
	}
	ALBEDO = c;
}
