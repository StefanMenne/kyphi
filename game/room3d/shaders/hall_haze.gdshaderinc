// Dunst der Scheibenhalle: nahe Teile klar, die andere Seite des Rings nur noch ein Schemen

vec3 haze(vec3 color, vec3 world, vec3 eye) {
	float d = length(world - eye);
	float up = clamp((world.y + 360.0) / 600.0, 0.0, 1.0);
	vec3 air = mix(vec3(0.13, 0.25, 0.38), vec3(0.05, 0.095, 0.17), up);
	return mix(color, air, 1.0 - exp(-max(d - 60.0, 0.0) * 0.0021));
}
