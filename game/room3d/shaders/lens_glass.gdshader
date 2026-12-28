shader_type spatial;
// Leuchtfeuerlinse (Leitstand, Area 52): acht Scheiben aus ringförmigen Prismen, unten und in der Haube waagerechte Prismenringe.
// Jedes Prisma knickt den Blick anders, deshalb zeigt es ein eigenes, auf dem Kopf stehendes Stück Himmel und Meer.
// Koordinaten des Modells: Achse der Linse x = z = 0, Boden y = 0. Maße aus kyphi-assets/rooms3d/area_52_control_room/scene.py.
render_mode unshaded, cull_disabled;

const float PANEL = 0.7853982;          // Winkel einer Scheibe
const vec2 PANE = vec2(1.30, 2.06);     // Höhe der Scheiben von, bis
const float CENTER = 1.68;

varying vec3 at;
varying vec3 eye;

void vertex() {
	at = VERTEX;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

// Licht aus Richtung d: Himmel, Horizont, Meer, dazu die Sonne
vec3 outside(vec3 d) {
	float h = d.y;
	vec3 sky = mix(vec3(0.80, 0.86, 0.84), vec3(0.27, 0.50, 0.68), smoothstep(0.02, 0.75, h));
	vec3 sea = mix(vec3(0.22, 0.42, 0.44), vec3(0.09, 0.23, 0.25), smoothstep(0.0, 0.6, -h));
	float sun = pow(max(dot(d, normalize(vec3(-0.27, 0.45, -0.73))), 0.0), 60.0);
	return mix(sea, sky, smoothstep(-0.03, 0.03, h)) + vec3(1.0, 0.86, 0.6) * sun * 0.8;
}

void fragment() {
	vec3 look = normalize(at - eye);
	float k = floor(atan(at.x, at.z) / PANEL + 0.5) * PANEL;
	vec3 side = vec3(cos(k), 0.0, -sin(k));
	vec3 out_dir = vec3(sin(k), 0.0, cos(k));
	vec2 p = vec2(dot(at, side), at.y - CENTER);
	bool pane = at.y > PANE.x && at.y < PANE.y;
	float r = pane ? length(p) : abs(p.y);
	vec2 away = pane ? p / max(r, 0.001) : vec2(0.0, sign(p.y));
	float pitch = pane ? 0.034 : (at.y < PANE.x ? 0.039 : 0.040);
	float core = pane ? 0.085 : 0.0;    // glatte Linse in der Mitte
	float ring = max(r - core, 0.0) / pitch;
	float saw = fract(ring);
	float bend = r < core ? r / core * 0.4 : 0.25 + min(ring * 0.03, 0.3) + saw * 0.35;
	vec3 radial = side * away.x + vec3(0.0, away.y, 0.0);
	vec3 d = normalize(look - radial * bend);
	vec3 c = outside(d) * vec3(0.74, 0.84, 0.78);
	float edge = fwidth(ring);
	float joint = r < core ? 0.0 : (1.0 - smoothstep(0.0, 0.10 + edge, min(saw, 1.0 - saw))) * clamp(1.6 - edge * 2.0, 0.0, 1.0);
	c = mix(c, vec3(0.03, 0.075, 0.065), joint * 0.8);
	// Glanz auf der oberen Kante der Prismen
	vec3 n = normalize(out_dir + radial * (saw - 0.4) * 1.1);
	float shine = pow(max(dot(reflect(look, n), normalize(vec3(-0.5, 0.55, 0.75))), 0.0), 24.0);
	c += vec3(0.9, 0.95, 0.9) * shine * 0.35;
	c *= 0.75 + 0.45 * saw * step(core, r) + 0.25 * step(r, core);    // jedes Prisma wird zur Kante hin heller
	ALBEDO = pow(c, vec3(1.6));
}
