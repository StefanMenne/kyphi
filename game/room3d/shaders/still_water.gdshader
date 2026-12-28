// Spiegelnde Schicht über dem Eingebrannten (Purpurbucht): stilles Wasser im Tümpel, schwarzes Glas im Übungsfeld.
// Spiegelt den Himmel der Insel, die Sonne und nach Westen die dunkle Klippe.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never;

uniform sampler2D waves : filter_linear_mipmap, repeat_enable;     // Rauschen als Normalenkarte
uniform vec4 tint = vec4(0.0);
uniform float ripple = 1.0;
uniform float gloss = 0.02;                 // Spiegelung bei senkrechtem Blick: Wasser 0,02, Glas mehr
uniform sampler2D sky_picture : source_color, filter_linear;       // Rundumbild wie in island_sky.gdshader
uniform float sky_aspect = 2.37;
uniform vec3 sun = vec3(0.0, 1.0, 0.0);     // Richtung zur Sonne

const float HORIZON = 0.570;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world.xz;
	vec2 slope = texture(waves, p / 1.9 + TIME * vec2(0.012, 0.017)).xy + texture(waves, p.yx / 1.3 - TIME * vec2(0.015, 0.008)).xy - 1.0;
	// Neigung der Fläche selbst (Fugen im Glas), dazu die Wellen
	vec3 n = normalize(cross(dFdy(world), dFdx(world)));
	n = n.y < 0.0 ? -n : n;
	n = normalize(n + vec3(slope.x, 0.0, slope.y) * 0.10 * ripple);
	vec3 view = normalize(world - CAMERA_POSITION_WORLD);
	float mirror = gloss + (1.0 - gloss) * pow(1.0 - max(dot(-view, n), 0.0), 5.0);
	vec3 r = reflect(view, n);
	r.y = abs(r.y);
	float v = HORIZON - asin(clamp(r.y, 0.0, 1.0)) / PI * sky_aspect;
	vec3 sky = textureLod(sky_picture, vec2(clamp(abs(atan(r.x, -r.z)) / PI, 0.002, 0.998), clamp(abs(v), 0.002, 0.998)), 0.0).rgb;
	float cliff = smoothstep(-0.05, -0.30, r.x) * smoothstep(0.62, 0.50, r.y);
	sky = mix(sky, vec3(0.30, 0.27, 0.24), cliff);
	float glint = pow(max(dot(r, sun), 0.0), 500.0);
	float a = clamp(tint.a * (1.0 - mirror) + mirror + glint, 0.0, 1.0);
	ALBEDO = (tint.rgb * tint.a * (1.0 - mirror) + sky * mirror + vec3(1.0, 0.95, 0.85) * glint) / max(a, 0.001);
	ALPHA = a;
}
