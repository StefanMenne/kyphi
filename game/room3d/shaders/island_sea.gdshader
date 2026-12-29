// Meer um die Insel (game/room3d/island.gd): laufende Wellen, spiegelt den Himmel, in der Ferne die Farbe des Himmelsbilds am Horizont
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;

uniform sampler2D waves : filter_linear_mipmap, repeat_enable;     // Rauschen als Normalenkarte
uniform float night = 0.0;
const vec3 MOON = vec3(0.952, 0.208, 0.224);     // wie in island_sky.gdshader
// Brandung (island.gd: add_surf): Land weiß, zum Ufer hin weich; Ursprung und Größe in m
uniform sampler2D shore : filter_linear, repeat_disable, hint_default_black;
uniform vec4 shore_area = vec4(0.0, 0.0, 1.0, 1.0);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 eye = world - CAMERA_POSITION_WORLD;
	float far = length(eye);
	vec2 p = world.xz;
	vec2 big = texture(waves, p / 46.0 + TIME * vec2(0.006, 0.011)).xy + texture(waves, p.yx / 31.0 - TIME * vec2(0.012, 0.004)).xy - 1.0;
	vec2 small = texture(waves, p / 9.0 + TIME * vec2(-0.03, 0.035)).xy + texture(waves, p.yx / 6.1 + TIME * vec2(0.04, 0.02)).xy - 1.0;
	// feine Wellen flimmern in der Ferne
	vec2 slope = big * 0.42 * smoothstep(600.0, 60.0, far) + small * 0.30 * smoothstep(120.0, 15.0, far);
	vec3 n = normalize(vec3(slope.x, 1.0, slope.y));
	vec3 view = eye / far;
	float mirror = 0.03 + 0.97 * pow(1.0 - max(dot(-view, n), 0.0), 5.0);
	vec3 sky = mix(vec3(0.62, 0.76, 0.86), vec3(0.20, 0.42, 0.66), clamp(reflect(view, n).y * 1.6, 0.0, 1.0));
	vec3 deep = mix(vec3(0.012, 0.085, 0.115), vec3(0.03, 0.18, 0.21), clamp(0.5 + 1.6 * slope.y, 0.0, 1.0));
	vec3 c = mix(deep, sky, mirror * 0.65);
	c = mix(c, vec3(0.075, 0.205, 0.275), smoothstep(80.0, 700.0, far));
	vec2 s = (p - shore_area.xy) / shore_area.zw;
	if (all(greaterThan(s, vec2(0.0))) && all(lessThan(s, vec2(1.0)))) {
		float near = texture(shore, s).r;
		near *= smoothstep(0.0, 0.08, min(min(s.x, s.y), min(1.0 - s.x, 1.0 - s.y)));
		float lace = texture(waves, p / 5.0 + TIME * vec2(0.012, -0.009)).x + texture(waves, p.yx / 2.3 - TIME * vec2(0.01, 0.014)).y - 1.0;
		// Schaumkämme laufen auf das Ufer zu, davor bleibt ein Teppich aus Schaum
		float crest = smoothstep(0.55, 1.0, sin(near * 26.0 - TIME * 0.8 + big.x * 5.0 + big.y * 4.0));
		float foam = crest * smoothstep(0.03, 0.18, near) * smoothstep(-0.10, 0.25, lace) + smoothstep(0.32, 0.62, near + lace * 0.7);
		c = mix(c, vec3(0.86, 0.91, 0.92), clamp(foam, 0.0, 1.0) * 0.85);
	}
	// Mondglitzern: ein Streifen aus blinkenden Wellen unter dem Mond
	float street = smoothstep(0.975, 1.0, dot(normalize(eye.xz), normalize(MOON.xz)));
	float spark = texture(waves, p / vec2(38.0, 9.0) + TIME * vec2(0.02, -0.03)).x + texture(waves, p.yx / vec2(7.0, 26.0) + TIME * vec2(-0.03, 0.02)).y;
	float glint = street * (0.12 + 1.6 * smoothstep(0.98, 1.22, spark));
	ALBEDO = mix(c, c * vec3(0.045, 0.075, 0.13) + glint * vec3(0.50, 0.60, 0.72), night);
}
