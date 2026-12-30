shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Dampf der Zugschleuse als Nebel mit Tiefe: Sehstrahl in Schritten durch die Halle, bis zur nächsten Fläche.
// Die Signallampen beleuchten auch die Flächen dahinter. Koordinaten der Schleuse (m): Öffnung bei z = 0, Halle bei z > 0. Unter dem Boden liegt das Spiegelbild.

const int MAX_STEPS = 34;
const int JETS = 6;
const int LAMPS = 3;
const float FAR = 16.0;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler3D noise : filter_linear, repeat_enable;
uniform mat4 to_lock;                  // Welt -> Schleuse
uniform int steps = 34;                // weniger auf langsamen Rechnern
uniform float bank = 0.0;              // Dichte der Nebelwand
uniform float reach = 0.0;             // so weit steht sie in der Halle (m)
uniform float height = 1.0;            // so hoch (m)
uniform float flow = 0.0;              // Weg der Schwaden in die Halle (m)
uniform float streak = 0.0;            // 1 = zum Schott hin langgezogen
uniform float time = 0.0;
uniform vec4 jets[JETS];               // Ursprung, w = Stärke
uniform vec4 aims[JETS];               // Richtung, w = Länge bis zur Spitze (m)
uniform vec3 lamps[LAMPS];
uniform vec3 lamp_color = vec3(1.0, 0.1, 0.05);
uniform vec3 ambient = vec3(0.74, 0.80, 0.88);
uniform float bright = 1.0;            // am Schluss leuchtet der Dampf
uniform float room_glow = 0.0;         // Lampenlicht auf Wänden und Boden

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float puffs(vec3 p) {
	vec3 q = vec3(p.x, p.y - time * 0.35, p.z - flow);
	q.z *= mix(1.0, 0.35, streak);
	float a = texture(noise, q * 0.17).r;
	float b = texture(noise, q * 0.53 + vec3(0.3, a * 0.3, 0.1)).r;
	return clamp((a * 0.6 + b * 0.4 - 0.5) * 1.7 + 0.5, 0.0, 1.0);
}

float density(vec3 p, out float n) {
	n = 0.5;
	if (p.z < -0.15) {
		return 0.0;
	}
	float d = 0.0;
	float away = length(vec2(max(abs(p.x) - 2.2, 0.0), p.z));
	// nur rechnen, wo der dickste Schwaden noch zu sehen wäre
	float top = p.y / (height * 1.45);
	if (away < reach + 1.5 && bank * exp(-top * top) > 0.03) {
		n = puffs(p);
		float edge = reach + (n - 0.5) * 3.0;
		float h = height * (0.55 + 0.9 * n);
		float b = bank * (1.0 - smoothstep(edge - 2.2, edge, away)) * exp(-pow(p.y / h, 2.0));
		d = max(b * 1.45 - (1.0 - n) * 1.25, 0.0) * 2.4;
	}
	for (int i = 0; i < JETS; i++) {
		if (jets[i].w <= 0.0) {
			continue;
		}
		vec3 r = p - jets[i].xyz;
		float s = dot(r, aims[i].xyz);
		if (s < 0.0 || s > aims[i].w) {
			continue;
		}
		float w = 0.03 + 0.15 * s;
		float off = length(r - aims[i].xyz * s) / w;
		if (off < 2.0) {
			vec3 side = r - aims[i].xyz * s;
			float m = texture(noise, side * 1.3 / (0.4 + s * 0.6) + aims[i].xyz * (s * 0.25 - time * 2.6)).r;
			m = clamp((m - 0.5) * 2.4 + 0.5, 0.0, 1.0);
			float tip = 1.0 - smoothstep(aims[i].w * 0.6, aims[i].w, s + (m - 0.5));
			d += jets[i].w * exp(-off * off * 1.6) * tip * (0.15 + 1.9 * m) / (0.2 + s * 0.5);
		}
	}
	return d;
}

vec3 lamp_light(vec3 p) {
	float sum = 0.0;
	for (int i = 0; i < LAMPS; i++) {
		vec3 r = lamps[i] - p;
		sum += 1.0 / (dot(r, r) + 0.12);
	}
	return lamp_color * sum;
}

// Licht von oben und vom Schott her: Schwaden sind dort hell, wo es zum Licht hin dünner wird
vec3 lit(vec3 p, float d, float n) {
	float relief = clamp(0.5 + (n - puffs(p + vec3(0.12, 0.42, -0.22))) * 1.9, 0.0, 1.0);
	return ambient * bright * mix(0.38, 1.15, relief) * mix(1.0, 0.7, clamp(d * 0.4, 0.0, 1.0)) + lamp_light(p) * 0.55;
}

void fragment() {
	vec2 ndc = SCREEN_UV * 2.0 - 1.0;
	vec4 near = INV_PROJECTION_MATRIX * vec4(ndc, 0.5, 1.0);
	vec3 dir = normalize(near.xyz / near.w);
	vec4 hit = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, texture(depth_tex, SCREEN_UV).r) * 2.0 - 1.0, 1.0);
	float end = min(length(hit.xyz / hit.w), FAR);
	mat4 m = to_lock * INV_VIEW_MATRIX;
	vec3 from = (m * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 way = (m * vec4(dir, 0.0)).xyz;

	float step_len = end / float(steps);
	float s = step_len * fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	vec3 color = vec3(0.0);
	float clear = 1.0;
	for (int i = 0; i < min(steps, MAX_STEPS); i++) {
		vec3 p = from + way * s;
		float mirror = p.y < 0.0 ? 0.3 : 1.0;
		p.y = abs(p.y);
		float n;
		// dicht vor der Kamera dünner, sonst füllt ein einziger Schwaden das Bild
		float d = density(p, n) * smoothstep(0.2, 3.2, s);
		if (d > 0.002) {
			float a = 1.0 - exp(-d * step_len * mirror * 1.3);
			color += clear * a * lit(p, d, n);
			clear *= 1.0 - a;
			if (clear < 0.02) {
				break;
			}
		}
		s += step_len;
	}
	vec3 wall = from + way * end;
	color += clear * room_glow * lamp_light(vec3(wall.x, abs(wall.y), wall.z)) * (wall.y < -0.02 ? 0.3 : 1.0);
	ALPHA = 1.0 - clear;
	ALBEDO = color;
}
