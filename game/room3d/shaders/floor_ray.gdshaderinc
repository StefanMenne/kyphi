// Wo der Sehstrahl von der Kamera zum Punkt p den Boden (y = 0) schneidet; false, wenn beide auf derselben Seite sind
bool crosses_floor(vec3 eye, vec3 p, out vec2 at) {
	at = vec2(0.0);
	if ((eye.y > 0.0) == (p.y > 0.0)) {
		return false;
	}
	at = mix(eye, p, eye.y / (eye.y - p.y)).xz;
	return true;
}
