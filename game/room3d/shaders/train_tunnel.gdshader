shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
// Blick aus der Glaswand des Zugs in den Tunnel (TrainTunnel). Die Fläche ist nur das Fenster: Jeder Sehstrahl wird mit
// Röhre und Fahrbahn geschnitten. Die Bewegungsunschärfe ist berechnet (Mittel über den Weg blur), deshalb flimmert
// nichts und die Ringe laufen auch bei höchstem Tempo nicht rückwärts.

uniform sampler2D glyphs : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float open = 0.0;         // 0 schwarze Glaswand, 1 klare Sicht
uniform float way = 0.0;          // m, zurückgelegt
uniform float blur = 0.0;         // m, Weg während einer Belichtung
uniform float rush = 0.0;         // 0 einzelne Ringe .. 1 alles verschmilzt zu Lichtströmen
uniform float flash = 0.0;        // Helligkeit des Knalls
uniform vec2 shock = vec2(-1.0);  // m, Abstand der beiden Druckwellen
uniform float bend = 0.0;         // Krümmung der Strecke (1/m)

const float R = 3.1;
const vec2 AXIS = vec2(0.0, 1.75);
const float DECK = -0.55;         // Höhe der Fahrbahn
const float STEP = 14.0;          // m von Ring zu Ring
const float FAR = 260.0;
const vec3 GOLD = vec3(1.0, 0.56, 0.16);
const vec3 CYAN = vec3(0.16, 0.80, 1.0);
const vec3 STONE = vec3(0.075, 0.085, 0.105);

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Fläche unter einer Reihe von Balken der Breite w im Abstand p, von 0 bis z
float area(float z, float p, float w) {
	float k = z / p;
	return (floor(k) * w + min(fract(k) * p, w));
}

// Balken um c (Mitte), über die Länge l gemittelt
float bars(float z, float p, float c, float w, float l) {
	z += w * 0.5 - c;
	return (area(z + l * 0.5, p, w) - area(z - l * 0.5, p, w)) / l;
}

// Reihe weicher Lichter der Breite w im Abstand p, über die Länge l gemittelt; ohne harte Kanten
float train(float z, float p, float c, float w, float l) {
	float wide = sqrt(w * w + l * l * 0.085);
	float k = z - c;
	k -= p * floor(k / p + 0.5);
	float sum = 0.0;
	for (int i = -2; i <= 2; i++) {
		float x = (k + float(i) * p) / wide;
		sum += exp(-0.5 * x * x);
	}
	return sum * w / wide;
}

// Schein eines Rings auf die Wand ringsum
float halo(float z, float p, float c, float l) {
	return 0.62 * train(z, p, c, 0.55, l) + 0.30 * train(z, p, c, 1.7, l) + 0.10 * train(z, p, c, 4.2, l);
}

float noise(vec2 p) {
	float i = floor(p.y);
	float f = fract(p.y);
	return mix(hash(vec2(p.x, i)), hash(vec2(p.x, i + 1.0)), f * f * (3.0 - 2.0 * f));
}

// Licht der Röhre am Punkt q (gegenüber der Achse) in der Tiefe d
vec3 wall(vec2 q, float d) {
	float a = atan(q.x, -q.y);                 // 0 unten, +-PI oben
	float z = way + d;
	float pixel = (d * d + R * R) / R * 0.0013;
	float l = max(blur, 0.02) + pixel;
	float gold = train(z, 2.0 * STEP, 0.0, 0.075, l);
	float cyan = train(z, 2.0 * STEP, STEP, 0.075, l);
	vec3 shine = GOLD * halo(z, 2.0 * STEP, 0.0, l) + CYAN * halo(z, 2.0 * STEP, STEP, l);

	// Stein: Fugen, Rippen mit heller Kante
	float rib = bars(z, 3.5, 1.75, 0.42, l);
	float edge = bars(z, 3.5, 1.52, 0.05, l) + bars(z, 3.5, 1.98, 0.05, l);
	float joint = 1.0 - 0.55 * smoothstep(0.985, 1.0, abs(cos(a * 6.0))) * exp(-d * 0.03);
	float grain = mix(0.8 + 0.4 * noise(vec2(floor(a * 24.0), z * 1.7)), 1.0, clamp(l * 1.2, 0.0, 1.0));
	vec3 stone = STONE * joint * grain * (1.0 - 0.6 * rib) + vec3(0.30, 0.22, 0.12) * edge;
	vec3 c = stone * (0.10 + 9.0 * shine) * (1.0 - 0.75 * rush);
	float bright = dot(shine, vec3(0.45, 0.35, 0.2));

	// Hieroglyphenband auf beiden Seiten, von hinten beleuchtet
	float side = abs(a) - 1.62;
	float band = smoothstep(0.215, 0.205, abs(side));
	if (band > 0.0) {
		vec3 g = vec3(0.0);
		for (int i = 0; i < 24; i++) {
			float zi = z + ((float(i) + 0.5) / 24.0 - 0.5) * l;
			g += textureGrad(glyphs, vec2(zi / 6.7 * sign(a), 0.5 - side / 0.44), vec2(l / 24.0 / 6.7, 0.0), vec2(0.0, 0.002 + pixel * 0.01)).rgb;
		}
		g = pow(g / 24.0, vec3(1.5)) * vec3(1.0, 0.66, 0.34);
		c = mix(c, g * (0.9 + 7.0 * bright + 1.2 * rush), band);
	}
	float trim = smoothstep(0.012, 0.004, abs(abs(side) - 0.225));
	c += GOLD * trim * (0.35 + 4.0 * bright + 1.6 * rush);

	// Ringe
	c += (GOLD * 1.25 * gold + CYAN * 1.1 * cyan) * mix(8.0, 2.2, max(rush, clamp(blur / 12.0, 0.0, 1.0)));

	// Lichtströme bei hohem Tempo: lange Streifen in verschiedenen Bahnen
	if (rush > 0.0) {
		vec3 s = vec3(0.0);
		for (int i = 0; i < 3; i++) {
			float n = 46.0 + 38.0 * float(i);
			float lane = a / 6.28318 * n;
			float id = floor(lane) + 100.0 * float(i);
			float h = hash(vec2(id, 7.0));
			float across = abs(fract(lane) - 0.5) * 2.0;
			float on = smoothstep(0.55, 0.95, noise(vec2(id, z / (55.0 + 90.0 * h) + h * 50.0)));
			s += mix(GOLD, CYAN, step(0.5, hash(vec2(id, 3.0)))) * on * exp(-across * across * 9.0) * (0.4 + 1.6 * h * h);
		}
		c += s * rush * 3.4 * (0.25 + min(d / 25.0, 1.0));
	}

	// Druckwelle: heller Ring, der vorausläuft
	for (int i = 0; i < 2; i++) {
		if (shock[i] > 0.0) {
			float w = 2.0 + shock[i] * 0.10;
			c += vec3(0.75, 0.90, 1.0) * 4.0 * exp(-pow((d - shock[i]) / w, 2.0)) * exp(-shock[i] / 110.0);
		}
	}
	return c;
}

// Mitte der Röhre in der Tiefe d
vec2 centre(float d) {
	return AXIS + vec2(bend * d * d, 0.0);
}

vec3 haze(vec3 c, float d) {
	vec3 end = mix(vec3(0.003, 0.010, 0.017), vec3(1.0, 0.62, 0.24) * 1.1, rush);
	return mix(end, c, exp(-d / mix(48.0, 85.0, rush)));
}

// Tiefe, in der der Strahl p + s * d (je Meter Tiefe) die Röhre trifft
float hit(vec2 p, vec2 s) {
	float d = 0.0;
	for (int i = 0; i < 28; i++) {
		vec2 q = p + s * d - centre(d);
		// so weit, wie der Strahl trotz Kurve sicher noch in der Röhre bleibt
		float slope = length(s - vec2(2.0 * bend * d, 0.0));
		float gap = max(R - length(q), 0.0);
		d = min(d + 2.0 * gap / (slope + sqrt(slope * slope + 4.0 * abs(bend) * gap) + 0.0001), FAR);
	}
	return d;
}

void fragment() {
	// im Spiegelbild unter dem Boden alles an y = 0 zurückspiegeln
	float up = world.y < 0.0 ? -1.0 : 1.0;
	vec3 at = world * vec3(1.0, up, 1.0);
	vec3 eye = CAMERA_POSITION_WORLD * vec3(1.0, up, 1.0);
	// gespiegelt blickt das Auge von unter dem Boden: denselben Punkt vom Fenster aus sehen
	vec3 dir = at - eye;
	float ahead = max(-dir.z, 0.001);
	vec2 s = dir.xy / ahead;
	vec2 p = at.xy;

	float d = hit(p, s);
	float deck = s.y < 0.0 ? (DECK - p.y) / s.y : FAR;
	vec3 c;
	if (deck < d) {
		// polierte Fahrbahn: dunkler Stein, Leitschiene, Spiegelung der Röhre
		vec2 q = p + s * deck;
		vec2 r = vec2(s.x, -s.y);
		float further = hit(q - vec2(bend * deck * deck, 0.0), r - vec2(2.0 * bend * deck, 0.0));
		vec2 w = q + r * further - AXIS - vec2(bend * (deck * deck + 2.0 * deck * further + further * further), 0.0);
		w = normalize(w) * R;
		float fresnel = mix(0.16, 0.75, pow(1.0 - clamp(-s.y, 0.0, 1.0), 4.0));
		c = haze(wall(w, deck + further), further) * fresnel;
		float x = q.x - bend * deck * deck;
		float l = max(blur, 0.02) + deck * deck * 0.0013;
		float z = way + deck;
		float shine = halo(z, STEP, 0.0, l);
		c += STONE * (0.08 + 2.2 * shine) * (1.0 - 0.6 * bars(z, 1.75, 0.0, 0.06, l));
		float soft = 0.004 + deck * 0.0012;
		c += CYAN * (smoothstep(soft + 0.03, 0.03, abs(abs(x) - 0.62)) * (0.8 + 2.0 * rush) + 0.10 * exp(-abs(abs(x) - 0.62) * 6.0));
		c = haze(c, deck);
	} else {
		vec2 q = p + s * d - centre(d);
		c = haze(wall(q, d), d);
	}
	// Dunst leuchtet um den Fluchtpunkt
	vec2 v = p + s * 90.0 - centre(90.0);
	float glow = exp(-length(v) / 14.0);
	c += mix(vec3(0.015, 0.05, 0.07), vec3(1.0, 0.70, 0.36), rush) * (glow * 0.35 * (1.0 - rush) + 2.6 * rush * exp(-length(v) / 5.0));
	c += vec3(0.80, 0.92, 1.0) * flash * (0.07 + 1.9 * exp(-length(v) / 20.0));
	c = 1.0 - exp(-c * 1.15);
	ALBEDO = c;
	ALPHA = open;
}
