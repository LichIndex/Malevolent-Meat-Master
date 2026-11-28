// LIVE ULTRA: renders per-fuel ground residue under the mutants (2 x 2 game pixels, premultiplied):
//   0 Grease: glossy dark fat slick + smoldering amber embers
//   1 Gel:    thick black-olive tar mat + slow popping lime-amber blisters
//   2 Slag:   cracked white-orange cooling molten iron crust
//   3 Plasma: dark ozone burn + snapping electric cyan static arcs
//   4 Jet:    clean light flash-scorch
//   5 Sludge: glowing Cherenkov green radioactive fallout puddles
//   6 Mist:   spattered golden-brown sizzling oil droplets
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform float char_max = 0.64;
uniform vec4 scorch_col4[4];
uniform vec4 regime4 = vec4(0.0);

float pick4v(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
}

vec4 col4v(int i) {
	return i == 0 ? scorch_col4[0] : (i == 1 ? scorch_col4[1] : (i == 2 ? scorch_col4[2] : scorch_col4[3]));
}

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
	int slot = int(clamp(floor(s.b * 4.0), 0.0, 3.0));
	int reg = int(pick4v(regime4, slot) + 0.5);
	vec4 scol = col4v(slot);

	float patchy = 0.45 + 0.55 * sc_noise(px * 0.18);
	float ch = clamp(max(s.r, s.a * 0.85) * patchy * 1.35, 0.0, 1.0);
	float lvl = ch * 4.0;
	float a = (floor(lvl) + step(bayer4(px), fract(lvl))) / 4.0 * char_max * clamp(0.45 + 0.65 * scol.a, 0.35, 1.1);

	vec3 base_stain = vec3(0.045, 0.032, 0.024);
	float co = clamp(s.g, 0.0, 1.0);
	float wet = clamp(s.a, 0.0, 1.0);
	vec3 glow = vec3(0.0);

	if (reg == 1) {
		// GEL (Napalm): glossy dark-olive tar mat + slow popping bog blisters
		base_stain = vec3(0.04, 0.055, 0.02);
		a = max(a, step(0.42, wet * patchy) * 0.72);
		float blister = step(0.68 - 0.22 * co, sc_noise(px * 0.32 + vec2(0.0, -TIME * 1.4))) * co;
		glow = mix(vec3(0.32, 0.55, 0.06), scol.rgb, co) * blister * 0.85;
	} else if (reg == 2) {
		// SLAG (Thermite): bright white-orange cracked molten metal crust
		float crust = sc_noise(px * 0.36);
		float crack = step(0.52 - 0.30 * co, crust) * co;
		glow = mix(vec3(0.92, 0.25, 0.04), vec3(1.0, 0.94, 0.72), co * crust) * crack * 1.35;
	} else if (reg == 3) {
		// PLASMA (Ion): indigo-tinted ozone burn + snapping static sparks
		base_stain = vec3(0.025, 0.035, 0.065);
		float rdg = 1.0 - abs(sc_noise(px * 0.25 + floor(TIME * 16.0) * vec2(2.7, -1.9)) * 2.0 - 1.0);
		float spark = step(0.91 - 0.12 * co, rdg) * co;
		glow = mix(scol.rgb, vec3(0.9, 0.98, 1.0), 0.45) * spark * 1.4;
	} else if (reg == 5) {
		// SLUDGE (Rad Syrup): persistent glowing Cherenkov fallout puddle!
		base_stain = vec3(0.03, 0.08, 0.02);
		float pool_mask = step(0.36, max(wet, co) * (0.55 + 0.45 * sc_noise(px * 0.15)));
		a = max(a, pool_mask * 0.62);
		float pulse = 0.68 + 0.32 * sin(TIME * 5.5 + sc_noise(px * 0.12) * 6.283);
		glow = scol.rgb * max(co * 0.95, wet * 0.52) * pool_mask * pulse;
	} else if (reg == 6) {
		// MIST (Fryer Oil): golden spatter dots + rapid sizzle specks
		base_stain = vec3(0.07, 0.042, 0.015);
		float sizzle = step(0.84 - 0.18 * co, sc_hash(px + floor(TIME * 20.0) * 5.0)) * co;
		glow = mix(scol.rgb, vec3(1.0, 0.96, 0.72), 0.4) * sizzle * 1.15;
	} else {
		// GREASE (Lard, 0) & JET (Hooch, 4): greasy slick / clean char + flickering embers
		float ember = step(0.62 - 0.24 * co, sc_noise(px * 0.45 + vec2(TIME * 0.6, 0.0))) * co;
		float flick = 0.65 + 0.35 * sin(TIME * 9.0 + sc_hash(px) * 6.283);
		glow = mix(scol.rgb * 0.65, scol.rgb * 1.15, co) * ember * flick;
	}

	COLOR = vec4(base_stain * a + glow, a);
}
