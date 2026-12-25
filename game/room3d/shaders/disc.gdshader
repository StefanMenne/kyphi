// Scheibe der Scheibenhalle. Das Metall ist rundherum geschliffen: Der Glanz steht als heller Fächer still, während
// die Scheibe sich dreht. INSTANCE_CUSTOM.x: 1 = dreht sich, 0 = steht; .y: Versatz, damit nicht alle gleich laufen
shader_type spatial;
render_mode unshaded;
#include "hall_haze.gdshaderinc"
uniform float lift = 0.0;                       // Mauszeiger auf den Scheiben
const float RING = 500.0;
const vec3 LAMP = vec3(0.0, 360.0, 680.0);     // Mitte der Kuppel
varying vec3 world;
varying vec3 center;
varying vec3 local;
varying vec3 axis;
varying flat vec3 state;                      // dreht sich, Versatz, Flimmern des Rands

void vertex() {
	local = VERTEX - vec3(RING, 0.0, 0.0);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	center = (MODEL_MATRIX * vec4(RING, 0.0, 0.0, 1.0)).xyz;
	axis = normalize(mat3(MODEL_MATRIX) * vec3(0.0, 0.0, 1.0));
	state = vec3(INSTANCE_CUSTOM.xy, 0.84 + 0.16 * sin(TIME * 23.0 + INSTANCE_CUSTOM.y * 40.0) * sin(TIME * 7.3));
}

// weiche Linie der halben Breite w bei x = 0, in der Ferne ausgeblendet statt flimmernd
float line(float x, float w, float px) {
	return (1.0 - smoothstep(w, w + px, abs(x))) * clamp(2.0 * w / px, 0.0, 1.0);
}

void fragment() {
	float r = length(local.xy);
	float phi = atan(local.y, local.x);
	float px = max(fwidth(r), 0.01);
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 view = normalize(eye - world);
	vec3 n = normalize(cross(dFdx(world), dFdy(world)));      // das GLB enthält keine Normalen
	bool face = abs(dot(n, axis)) > 0.5;
	n = face ? axis * sign(dot(axis, view)) : normalize(world - center - axis * dot(world - center, axis));
	float spin = state.x;
	float turn = phi - TIME * 1.1 * spin + state.y * 6.28;
	// Metall, Bronzeringe
	vec3 steel = vec3(0.30, 0.325, 0.36);
	vec3 bronze = vec3(0.56, 0.37, 0.17);
	float band = 0.0;
	if (face) {
		float k = (r - 40.0) / 9.0;
		if (r > 38.0 && r < 116.0) {
			band = line((fract(k) - 0.5) * 9.0, 0.9, px);
		}
		band = max(band, 1.0 - smoothstep(32.0, 33.0, r));
	} else {
		// Zähne am Rand, nur an der stehenden Scheibe zu sehen
		float tooth = smoothstep(0.35, 0.65, abs(fract(turn * 180.0 / 6.283) * 2.0 - 1.0));
		float seen = clamp(1.0 - fwidth(phi) * 60.0, 0.0, 1.0);
		steel *= 1.0 - (0.55 * tooth) * seen * (1.0 - spin);
		steel *= 1.25;
	}
	vec3 base = mix(steel, bronze, band);
	// Licht: von oben aus der Kuppel, blau aus der Tiefe, Glanz quer zur Schliffrichtung
	vec3 to_light = normalize(LAMP - world);
	vec3 half_way = normalize(to_light + view);
	vec3 along = normalize(cross(n, normalize(world - center)));
	float th = dot(along, half_way);
	float streak = pow(max(1.0 - th * th, 0.0), 14.0);
	float diffuse = 0.42 + 0.38 * max(dot(n, to_light), 0.0) + 0.22 * clamp((world.y + 255.0) / 300.0, 0.0, 1.0);
	vec3 c = base * diffuse + mix(vec3(0.55, 0.66, 0.80), vec3(0.95, 0.66, 0.34), band) * streak * (face ? 0.62 : 0.20);
	c += vec3(0.02, 0.09, 0.17) * clamp((-world.y - 70.0) / 190.0, 0.0, 1.0);
	// drehende Schlieren
	float smear = sin(turn * 3.0 + r * 0.21) * sin(turn * 7.0 + r * 0.13);
	c *= 1.0 + (face ? 0.17 * smear : 0.10 * sin(turn * 24.0) + 0.08 * smear) * (0.4 + 0.6 * spin);
	if (face) {
		// Nabe: Bolzen, nur an der stehenden Scheibe scharf zu sehen
		float bolt = length(vec2((fract(turn * 12.0 / 6.283) - 0.5) * 6.283 / 12.0 * r, r - 28.0));
		c *= 1.0 - 0.55 * (1.0 - spin) * (1.0 - smoothstep(1.3, 1.7 + px, bolt));
		c *= 1.0 - 0.35 * line(r - 119.0, 1.6, px);
		// Schatten der Nachbarscheibe zur Welle hin
		c *= mix(0.55, 1.0, smoothstep(20.0, 120.0, r));
	}
	// blau flimmernder Rand
	float glow = face ? line(r - 140.0, 1.3, px) + 0.30 * exp(-abs(r - 140.0) * 0.16) : 0.12;
	c = haze(c, world, eye);
	c += vec3(0.25, 0.66, 1.0) * glow * state.z * spin * exp(-length(world - eye) * 0.0012);
	ALBEDO = c + vec3(1.0, 0.9, 0.5) * lift;
}
