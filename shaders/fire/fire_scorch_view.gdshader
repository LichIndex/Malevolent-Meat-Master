// LIVE ULTRA (v0.7.5): draws the scorch under the mutants: patchy dark char, and coals that
// glow and flicker while they're hot. Pixel-crisp (2 x 2 game pixels), premultiplied.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform float char_max = 0.62;

float sc_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float sc_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(sc_hash(i), sc_hash(i + vec2(1.0, 0.0)), u.x),
			   mix(sc_hash(i + vec2(0.0, 1.0)), sc_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float bayer4(vec2 px) {
	ivec2 p = ivec2(mod(floor(px), 4.0));
	int i = p.x + p.y * 4;
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[i]) + 0.5) / 16.0;
}

void fragment() {
	vec4 s = texture(TEXTURE, UV);
	vec2 px = floor(UV * vec2(640.0, 360.0));
	float patchy = 0.45 + 0.55 * sc_noise(px * 0.18);
	float ch = clamp(s.r * patchy * 1.4, 0.0, 1.0);
	float lvl = ch * 4.0;
	float a = (floor(lvl) + step(bayer4(px), fract(lvl))) / 4.0 * char_max;
	float co = s.g;
	float ember = step(0.6 - 0.25 * co, sc_noise(px * 0.45 + vec2(TIME * 0.6, 0.0))) * co;
	float flick = 0.65 + 0.35 * sin(TIME * 9.0 + sc_hash(px) * 6.283);
	vec3 glow = mix(vec3(0.85, 0.18, 0.02), vec3(1.0, 0.62, 0.18), co) * ember * flick;
	COLOR = vec4(vec3(0.05, 0.035, 0.025) * a + glow, a);
}
