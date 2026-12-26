shader_type canvas_item;

uniform vec2 poly[512];
uniform int poly_count = 0;
uniform float fade_px = 12.0;
uniform float brightness = 0.80;

bool point_in_poly(vec2 p) {
	bool inside = false;
	int j = poly_count - 1;
	for (int i = 0; i < poly_count; i++) {
		vec2 a = poly[i];
		vec2 b = poly[j];
		if (((a.y > p.y) != (b.y > p.y)) && (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y + 0.0001) + a.x)) {
			inside = !inside;
		}
		j = i;
	}
	return inside;
}

float dist_to_edge(vec2 p) {
	float best = 9999.0;
	int j = poly_count - 1;
	for (int i = 0; i < poly_count; i++) {
		vec2 a = poly[j];
		vec2 b = poly[i];
		vec2 ab = b - a;
		float t = clamp(dot(p - a, ab) / max(dot(ab, ab), 0.0001), 0.0, 1.0);
		best = min(best, length(p - (a + ab * t)));
		j = i;
	}
	return best;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	vec2 p = FRAGCOORD.xy;
	float grey_a = 1.0;
	if (poly_count >= 3 && point_in_poly(p)) {
		float d = dist_to_edge(p);
		grey_a = 1.0 - smoothstep(0.0, fade_px, d);
	}
	float g = dot(tex.rgb, vec3(0.30, 0.50, 0.20)) * brightness;
	COLOR = vec4(g * 0.92, g * 0.96, g * 1.05, tex.a * grey_a);
}
