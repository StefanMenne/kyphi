shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, blend_add, depth_draw_never;
// Licht des Tunnels, das durch die Glaswand in die Kabine fällt (zweiter Durchgang über den eingebrannten Teilen)

uniform sampler2D albedo : source_color, filter_linear_mipmap;
uniform vec3 light : source_color = vec3(0.0);
uniform float power = 0.0;
uniform float gloss = 0.0;        // Anteil, der wie auf Lack streift

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 at = world;
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 n = normalize(cross(dFdx(world), dFdy(world)));      // die eingebrannten Teile haben keine Normalen
	n *= sign(dot(n, eye - world));
	if (at.y < 0.0) {              // Spiegelbild
		at.y = -at.y;
		n.y = -n.y;
	}
	vec3 near = vec3(clamp(at.x, -1.2, 1.2), clamp(at.y, 0.7, 1.95), 0.0);
	vec3 to = near - at;
	float dist = length(to);
	to /= max(dist, 0.05);
	float lit = max(dot(n, to), 0.0) * clamp(to.z * -1.6, 0.0, 1.0) / (1.0 + 0.55 * dist * dist);
	vec3 h = normalize(to + normalize(eye - at));
	float shine = pow(max(dot(n, h), 0.0), 40.0) * gloss / (1.0 + 0.2 * dist * dist);
	ALBEDO = light * power * ((texture(albedo, UV).rgb * 2.5 + 0.035) * lit + 0.22 * shine);
}
