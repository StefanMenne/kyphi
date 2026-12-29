// Himmel über der Insel (game/room3d/island.gd): Rundumbild über den halben Umlauf, dann gespiegelt; nachts Mondhimmel mit Sternen
shader_type sky;

const float HORIZON = 0.583;     // Horizont im Bild, von oben (kyphi-assets/rooms3d/build/island.py: SKY_HORIZON)

const float DIP = 0.013;         // Das Bild etwas nach unten, damit sein Meer hinter dem des Spiels verschwindet

uniform sampler2D picture : source_color, filter_linear;
uniform float aspect = 2.37;     // Breite durch Höhe des Bilds
uniform float night = 0.0;

// Mond über dem Meer im Osten, tiefer als sein eingebranntes Licht, damit er im Bild steht; wie in island_sea.gdshader
const vec3 MOON = vec3(0.952, 0.208, 0.224);

float hash(vec3 p) {
	return fract(sin(dot(p, vec3(12.99, 78.23, 37.72))) * 43758.55);
}

void sky() {
	float u = abs(atan(EYEDIR.x, -EYEDIR.z)) / PI;
	float up = asin(clamp(EYEDIR.y, -1.0, 1.0));
	float v = HORIZON - DIP - up / PI * aspect;
	// über dem Bild gespiegelt weiter
	vec3 day = textureLod(picture, vec2(clamp(u, 0.002, 0.998), clamp(abs(v), 0.002, 0.998)), 0.0).rgb;
	vec3 dark = day * vec3(0.045, 0.075, 0.155);
	vec3 q = EYEDIR * 160.0;
	float star = step(0.9955, hash(floor(q))) * smoothstep(0.5, 0.1, length(fract(q) - 0.5));
	dark += star * 0.8 * smoothstep(0.03, 0.3, EYEDIR.y);
	float off = distance(EYEDIR, MOON);
	dark = mix(dark, vec3(0.86, 0.90, 0.95), smoothstep(0.021, 0.018, off));
	dark += vec3(0.16, 0.22, 0.34) * exp(-off * 9.0);
	COLOR = mix(day, dark, night);
}
