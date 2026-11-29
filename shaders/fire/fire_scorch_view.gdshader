// FireSim 2.0 Crunch-Ink Road-Plane Ground Renderer (_scorch_view / _ground_view, beneath mutants):
//   - Crisp 2x2 pixel-grid quantization
//   - 3:1 perspective material textures (Grease, Tar, Cracked Slag, Ozone Static, Flash Ash, Cherenkov Fallout, Oil Spatter)
//   - 1-cell dark Crunch-Ink outer rim around active puddles & crusts
//   - Crisp 1-cell pulsed hazard rim around gameplay-damaging zones (Hot Plate firebands, Toxic clouds)
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 grid = vec2(640.0, 360.0);
uniform float char_max = 0.68;
uniform vec4 scorch_col4[4];
uniform vec4 regime4 = vec4(0.0);
uniform float cryo_rime = 0.0;
uniform vec4 haz_pos[8];
uniform vec4 haz_dat[8];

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
	vec2 px = floor(UV * grid);
	vec2 uv_q = (px + 0.5) / grid;
	vec4 s = texture(TEXTURE, uv_q);
	vec2 step_uv = 1.0 / grid;
	vec4 s_e = texture(TEXTURE, uv_q + vec2(step_uv.x, 0.0));
	vec4 s_w = texture(TEXTURE, uv_q - vec2(step_uv.x, 0.0));
	vec4 s_n = texture(TEXTURE, uv_q - vec2(0.0, step_uv.y));
	vec4 s_s = texture(TEXTURE, uv_q + vec2(0.0, step_uv.y));

	bool is_haz = s.b >= 1.0;
	int slot = int(clamp(floor(fract(s.b) * 4.0), 0.0, 3.0));
	int reg = int(pick4v(regime4, slot) + 0.5);
	vec4 scol = col4v(slot);

	// 3:1 perspective noise coordinates so puddles, slag cracks, and ripples lie flat on the road!
	vec2 ppx = vec2(px.x * 0.34, px.y);
	float patchy = 0.48 + 0.52 * sc_noise(ppx * 0.22);
	float ch = clamp(max(s.r, s.a * 0.88) * patchy * 1.32, 0.0, 1.0);
	float lvl = ch * 4.0;
	float a = (floor(lvl) + step(bayer4(px), fract(lvl))) / 4.0 * char_max * clamp(0.45 + 0.65 * scol.a, 0.35, 1.1);

	vec3 base_stain = vec3(0.042, 0.030, 0.022);
	float co = clamp(s.g, 0.0, 1.0);
	float wet = clamp(s.a, 0.0, 1.0);
	vec3 glow = vec3(0.0);

	float pool_here = step(0.32, max(wet, co * 0.85) * patchy);
	float pool_min_nb = min(
		min(step(0.32, max(s_e.a, s_e.g * 0.85) * patchy), step(0.32, max(s_w.a, s_w.g * 0.85) * patchy)),
		min(step(0.32, max(s_n.a, s_n.g * 0.85) * patchy), step(0.32, max(s_s.a, s_s.g * 0.85) * patchy)));
	float ink_rim = pool_here * (1.0 - pool_min_nb);

	if (reg == 1) {
		// GEL (Napalm): dark-olive inked tar mat + popping lime blisters
		base_stain = vec3(0.035, 0.052, 0.018);
		a = max(a, pool_here * 0.76);
		float blister = step(0.66 - 0.20 * co, sc_noise(ppx * 0.36 + vec2(0.0, -TIME * 1.6))) * co;
		glow = mix(vec3(0.34, 0.58, 0.06), scol.rgb, floor(co * 3.0 + 0.5) / 3.0) * blister * 0.92;
	} else if (reg == 2) {
		// SLAG (Thermite): bright white-orange cracked molten metal crust with dark iron borders
		base_stain = vec3(0.055, 0.028, 0.018);
		a = max(a, pool_here * 0.70);
		float crust = sc_noise(ppx * 0.40);
		float crack = step(0.50 - 0.28 * co, crust) * co;
		float qb = floor(co * crust * 4.0 + 0.5) / 4.0;
		glow = mix(vec3(0.92, 0.26, 0.04), vec3(1.0, 0.95, 0.74), qb) * crack * 1.35;
	} else if (reg == 3) {
		// PLASMA (Ion): indigo ozone burn + pixel-snapped static sparks
		base_stain = vec3(0.022, 0.032, 0.068);
		float rdg = 1.0 - abs(sc_noise(ppx * 0.28 + floor(TIME * 16.0) * vec2(2.7, -1.9)) * 2.0 - 1.0);
		float spark = step(0.90 - 0.12 * co, rdg) * co;
		glow = mix(scol.rgb, vec3(0.90, 0.98, 1.0), 0.5) * spark * 1.4;
	} else if (reg == 5) {
		// SLUDGE (Rad Syrup): glowing Cherenkov fallout puddle with stepped concentric ripples
		base_stain = vec3(0.025, 0.075, 0.018);
		a = max(a, pool_here * 0.68);
		float pulse = floor((0.65 + 0.35 * sin(TIME * 5.8 + sc_noise(ppx * 0.14) * 6.283)) * 3.0 + 0.5) / 3.0;
		glow = scol.rgb * max(co * 0.92, wet * 0.55) * pool_here * pulse;
	} else if (reg == 6) {
		// MIST (Fryer Oil): golden sizzling spatter + cross specks
		base_stain = vec3(0.068, 0.040, 0.014);
		float sizzle = step(0.83 - 0.18 * co, sc_hash(px + floor(TIME * 20.0) * 5.0)) * co;
		glow = mix(scol.rgb, vec3(1.0, 0.96, 0.74), 0.42) * sizzle * 1.2;
	} else {
		// GREASE (Lard, 0) & JET (Hooch, 4)
		if (reg == 0) {
			a = max(a, pool_here * 0.64);
		}
		float ember = step(0.60 - 0.24 * co, sc_noise(ppx * 0.46 + vec2(TIME * 0.6, 0.0))) * co;
		float flick = 0.65 + 0.35 * sin(TIME * 9.0 + sc_hash(px) * 6.283);
		glow = mix(scol.rgb * 0.65, scol.rgb * 1.15, co) * ember * flick;
	}

	// 1-cell Crunch-Ink dark outline around thick pools (or frosted cyan rime on Cryo builds!)
	if (ink_rim > 0.5 && (reg == 0 || reg == 1 || reg == 2 || reg == 5 || cryo_rime > 0.25)) {
		if (cryo_rime > 0.25) {
			glow = mix(glow * 0.35, vec3(0.56, 0.93, 1.0) * 0.85, cryo_rime);
			base_stain = mix(vec3(0.022, 0.018, 0.020), vec3(0.10, 0.28, 0.44), cryo_rime);
			a = max(a, 0.82);
		} else {
			glow *= 0.25;
			base_stain = vec3(0.022, 0.018, 0.020);
			a = max(a, 0.80);
		}
	}

	// Crisp 1-cell pulsed hazard rim around active gameplay-damaging zones (Hot Plate firebands, Toxic clouds)
	bool in_haz = false;
	bool haz_rim = false;
	int haz_slot = slot;
	for (int i = 0; i < 8; i++) {
		if (haz_dat[i].w > 0.5) {
			vec2 hc = haz_pos[i].xy;
			vec2 hr = max(haz_pos[i].zw, vec2(1.0));
			vec2 d0 = ((px + 0.5) - hc) / hr;
			if (dot(d0, d0) <= 1.0) {
				in_haz = true;
				haz_slot = int(clamp(floor(fract(haz_dat[i].z) * 4.0), 0.0, 3.0));
				vec2 de = ((px + vec2(1.5, 0.5)) - hc) / hr;
				vec2 dw = ((px + vec2(-0.5, 0.5)) - hc) / hr;
				vec2 dn = ((px + vec2(0.5, -0.5)) - hc) / hr;
				vec2 ds = ((px + vec2(0.5, 1.5)) - hc) / hr;
				if (dot(de, de) > 1.0 || dot(dw, dw) > 1.0 || dot(dn, dn) > 1.0 || dot(ds, ds) > 1.0) {
					haz_rim = true;
				}
			}
		}
	}
	if (haz_rim) {
		vec4 hcol = col4v(haz_slot);
		float hpulse = 0.76 + 0.24 * sin(TIME * 10.5 + (px.x + px.y) * 0.14);
		vec3 rim_c = mix(hcol.rgb, vec3(1.0, 0.96, 0.82), 0.42) * hpulse;
		COLOR = vec4(rim_c * 0.92, 0.92);
	} else {
		if (in_haz) {
			vec4 hcol = col4v(haz_slot);
			a = max(a, 0.62);
			glow = max(glow, hcol.rgb * (0.28 + 0.20 * co));
		}
		COLOR = vec4(base_stain * a + glow, a);
	}
}
