shader_type canvas_item;

uniform vec2 poly[160];
uniform int poly_count = 0;
uniform vec4 fog_color = vec4(0.05, 0.10, 0.20, 0.62);
uniform float fade_px = 12.0;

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
	vec2 p = FRAGCOORD.xy;
	float alpha = fog_color.a;
	if (poly_count >= 3 && point_in_poly(p)) {
		float d = dist_to_edge(p);
		alpha *= 1.0 - smoothstep(0.0, fade_px, d);
	}
	COLOR = vec4(fog_color.rgb, alpha);
}
