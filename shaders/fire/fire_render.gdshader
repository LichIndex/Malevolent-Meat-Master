// FireSim 2.0 Crunch-Ink 2x2 Pixel Renderer:
//   - Smooth float fluid advection underneath, quantized to a crisp 2x2 game-pixel cell grid on output
//   - 5 stepped cel/pixel tonal bands per fuel + 1-cell dark soot/ink outer rim on cooling smoke/gel/sludge
//   - Mid-air multi-fuel collision spark seams (from un-normalized tint_tex)
//   - Active energy-shield bow-shock plasma arc where flame meets _obs_vp.r
//   - ENEMY_VEIL (0.18) silhouette parting over _obs_vp.a so Option A pixel art always stays crisp & legible
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 grid = vec2(640.0, 360.0);
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform sampler2D vis_tex : filter_nearest, repeat_disable;
uniform float enemy_veil = 0.18;
uniform sampler2D palettes : filter_nearest, repeat_disable;
uniform vec4 smoke4[4];
uniform vec4 gel4[4];
uniform vec4 gel_hot4[4];
uniform vec4 opacity4 = vec4(1.0);
uniform vec4 crackle4 = vec4(0.0);
uniform vec4 core4 = vec4(0.0);
uniform vec4 regime4 = vec4(0.0);      // 0 Grease, 1 Gel, 2 Slag, 3 Plasma, 4 Jet, 5 Sludge, 6 Mist
uniform vec4 pops4 = vec4(0.0);
uniform float blend_pow = 2.0;
uniform float seam = 0.8;
uniform int active_slot = 0;
uniform float detail = 0.0;
uniform sampler2D dye_lin : filter_linear, repeat_disable;
uniform vec2 torch_pos = vec2(-1000.0);
uniform vec2 torch_dir = vec2(1.0, 0.0);
uniform float torch_len = 0.0;
uniform float torch_half = 0.3;
uniform float tone = 1.0;
uniform float smoke_lit = 1.2;
uniform float smoke_dark = 0.7;
uniform sampler2D light_tex : filter_linear, repeat_disable;
uniform float core_len = 0.0;
uniform float core_half = 0.2;
uniform float core_gain = 1.0;
uniform float soot = 0.55;
uniform float lick = 1.0;
uniform float lick_half = 0.5;
uniform float gout = 1.0;
uniform float sim_t = 0.0;
uniform float front_r = -1.0;
uniform float front_gain = 0.0;
uniform int react_kind = 0;
uniform vec3 react_col = vec3(1.0);
uniform int old_slot = 0;
uniform vec4 rx[8];
uniform float rx_kind[8];
uniform vec3 rx_col[8];
uniform vec3 rx_col2[8];
uniform vec2 rx_dir[8];
uniform float rx_scale[8];
uniform float react_t = 9.0;
uniform vec4 lick_lag = vec4(0.0);
uniform int lane_n = 1;
uniform vec4 lane_slots = vec4(0.0);
uniform float lane_fuel = 0.0;
uniform sampler2D ride_tex : filter_linear, repeat_disable;
uniform float ride = 0.0;
uniform vec2 ride_w = vec2(1.0, 0.0);
uniform float relief = 0.0;
uniform float flow_k = 0.5;
uniform float lick_reach = 220.0;
uniform vec4 stream_p = vec4(0.0);      // Stage 2: x = Lance, y = Mist, z = Cryo, w = Redline
uniform float gatling_spin = 1.0;
uniform vec4 pulses[4];                 // Stage 2: x = radius_cells, y = aim_rad, z = half_angle, w = intensity

float pick4r(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
}

float fl_hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float fl_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(fl_hash(i), fl_hash(i + vec2(1.0, 0.0)), u.x),
			   mix(fl_hash(i + vec2(0.0, 1.0)), fl_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float bayer4(vec2 px) {
	ivec2 p = ivec2(mod(floor(px), 4.0));
	int i = p.x + p.y * 4;
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[i]) + 0.5) / 16.0;
}

vec4 react_shape(int kind, vec3 col, vec3 col2, vec2 rdir, vec2 rel, float R, float age, vec2 cell) {
	vec2 qrel = floor(rel);
	float dist = length(qrel);
	float fade = (1.0 - age) * (1.0 - age);
	float ang = dist > 0.001 ? atan(qrel.y, qrel.x) : 0.0;
	vec3 dual = mix(col2, col, 0.58);
	vec3 hotc = mix(dual, vec3(1.0, 0.96, 0.85), 0.35);
	if (kind == 1) {
		float rr0 = R * (0.3 + 1.1 * age);
		float band = 1.0 - smoothstep(0.0, R * 0.22, abs(dist - rr0));
		float sector = floor(ang * 5.0);
		float drops = step(0.50, fl_hash(vec2(sector, floor(dist * 0.25))));
		vec3 sc = mod(sector, 2.0) < 0.5 ? hotc : mix(col2, vec3(1.0, 0.92, 0.72), 0.3);
		return vec4(sc, band * drops * fade * 1.3);
	} else if (kind == 7) {
		float up = -qrel.y / (R * 2.2);
		float col_w = R * 0.45 * (1.0 - 0.5 * up);
		float inside = step(abs(qrel.x), col_w) * step(0.0, up) * step(up, 0.3 + 0.9 * age);
		float streak = step(0.68, fl_hash(vec2(floor(qrel.x * 0.5), floor((qrel.y + TIME * 90.0) * 0.12))));
		vec3 pc = mix(col2, mix(col, vec3(1.0), 0.65), clamp(up * 1.4, 0.0, 1.0));
		return vec4(pc, inside * streak * fade * 1.4);
	} else if (kind == 9) {
		vec2 g = floor(qrel / 7.0);
		vec2 f = qrel - (g + 0.5) * 7.0;
		float h_g = fl_hash(g + floor(TIME * 9.0) * 3.0);
		float on = step(0.46, h_g) * step(dist, R * 1.1);
		float bub = 1.0 - smoothstep(0.6, 1.4, abs(length(f) - 2.4));
		return vec4(h_g > 0.74 ? mix(col2, vec3(1.0), 0.4) : hotc, on * bub * fade * 1.25);
	} else if (kind == 2) {
		float jig = (fl_noise(vec2(qrel.y * 0.16, floor(TIME * 20.0))) - 0.5) * R * 0.5;
		float bolt = (1.0 - smoothstep(0.6, 1.8, abs(qrel.x - jig))) * step(qrel.y, 0.0) * step(-R * 2.4, qrel.y);
		float jig2 = (fl_noise(vec2(qrel.x * 0.16, floor(TIME * 20.0) + 9.0)) - 0.5) * R * 0.35;
		float fork = (1.0 - smoothstep(0.5, 1.4, abs(qrel.y - jig2))) * step(abs(qrel.x), R * 0.95);
		float on = step(0.30, fract(TIME * 12.0));
		vec3 bc = bolt >= fork ? mix(col, vec3(1.0), 0.72) : mix(col2, col, 0.45);
		return vec4(bc, max(bolt, fork * 0.85) * on * step(age, 0.85) * 1.5);
	} else if (kind == 3) {
		float up = clamp(-qrel.y / (R * 2.0), 0.0, 1.0);
		float wdt = R * 0.55 * (1.0 - up) * (0.75 + 0.35 * fl_noise(vec2(qrel.y * 0.12 + TIME * 9.0, 3.0)));
		float tongue = (1.0 - smoothstep(wdt * 0.5, wdt, abs(qrel.x))) * step(qrel.y, R * 0.3) * step(0.001, 1.0 - up);
		return vec4(mix(col2, mix(col, vec3(1.0, 0.95, 0.6), 0.45), 1.0 - up * 0.6), tongue * fade * 1.15);
	} else if (kind == 4) {
		float flash = (1.0 - smoothstep(R * 0.5, R * 0.9, dist)) * clamp(1.0 - age * 4.0, 0.0, 1.0);
		float rr0 = R * (0.6 + 1.5 * age);
		float ring = 1.0 - smoothstep(0.0, 2.8, abs(dist - rr0));
		vec3 fc4 = flash > ring ? mix(col, vec3(1.0), 0.78) : mix(col2, col, 0.55);
		return vec4(fc4, max(flash, ring * (1.0 - age)) * 1.25);
	} else if (kind == 5) {
		float rip = step(0.45, pow(0.5 + 0.5 * sin(dist * 0.52 - age * 16.0), 4.0)) * (1.0 - smoothstep(R * 0.9, R * 1.35, dist));
		float inner_r = 1.0 - smoothstep(0.0, 2.2, abs(dist - R * 0.42 * (1.0 - age * 0.5)));
		return vec4(inner_r > 0.4 ? mix(col2, vec3(1.0), 0.45) : col, max(rip * 0.95, inner_r) * (1.0 - age));
	} else if (kind == 6) {
		float lane = floor(qrel.x / 5.0);
		float len = R * (0.5 + 1.2 * fl_hash(vec2(lane, 4.0))) * smoothstep(0.0, 0.6, age);
		float gob = step(abs(qrel.x), R * 0.85) * step(0.0, qrel.y + R * 0.3) * step(qrel.y, len) * step(0.32, fl_hash(vec2(lane, 9.0)));
		float head = 1.0 - smoothstep(1.5, 3.5, length(vec2(qrel.x - (lane + 0.5) * 5.0, qrel.y - len)));
		vec3 tc = head > 0.35 ? mix(col, col2, 0.45) : vec3(0.08, 0.07, 0.03);
		return vec4(tc, max(gob * 0.85, head * step(0.32, fl_hash(vec2(lane, 9.0)))) * (1.0 - age * age));
	} else if (kind == 10) {
		float swirl_a = ang + age * 6.5;
		float rr0 = R * (0.35 + 0.95 * age) * (0.82 + 0.34 * fl_noise(vec2(swirl_a * 3.0, TIME * 6.0)));
		float ring = 1.0 - smoothstep(0.0, R * 0.22, abs(dist - rr0));
		return vec4(mix(col2, mix(col, vec3(1.0, 0.72, 0.20), 0.45), 0.5 + 0.5 * sin(swirl_a * 3.0)), ring * fade * 1.35);
	} else if (kind == 8) {
		// X-Shatter Cross (Thermal Shock / Meltdown Core): dual-colored crossing shell-fracture blades!
		float j1 = (fl_noise(vec2((qrel.x + qrel.y) * 0.2, 2.0)) - 0.5) * 4.0;
		float d_a = abs(qrel.x - qrel.y + j1);
		float d_b = abs(qrel.x + qrel.y - j1);
		float cr = min(d_a, d_b);
		float crack = (1.0 - smoothstep(0.6, 2.2, cr)) * step(dist, R * (0.45 + 1.05 * smoothstep(0.0, 0.28, age)));
		vec3 xc = d_a < d_b ? mix(col2, vec3(1.0), 0.48) : mix(col, vec3(1.0), 0.52);
		return vec4(xc * 1.2, crack * (1.0 - age) * 1.45);
	} else if (kind == 11) {
		// Shaped-Charge / Cutting Lance Cone (Breaching Charge / Blowtorch): punches forward along aim `rdir`!
		vec2 fw = length(rdir) > 0.01 ? normalize(rdir) : vec2(1.0, 0.0);
		vec2 sd = vec2(-fw.y, fw.x);
		float al = dot(qrel, fw);
		float ac = abs(dot(qrel, sd));
		float max_l = R * (0.6 + 2.1 * smoothstep(0.0, 0.45, age));
		float cone_w = max(2.0, al * 0.26);
		float spear = step(0.0, al) * step(al, max_l) * (1.0 - smoothstep(cone_w * 0.45, cone_w, ac));
		float core_line = step(0.0, al) * step(al, max_l * 1.05) * step(ac, 2.0);
		vec3 sc11 = core_line > 0.5 ? vec3(1.0, 0.99, 0.92) : mix(col2, col, clamp(al / max(max_l, 1.0), 0.0, 1.0));
		return vec4(sc11 * 1.25, max(spear * 0.9, core_line) * fade * 1.45);
	} else if (kind == 12) {
		// Weld-Lock Seam Bar (Weld / Arc Weld): incandescent horizontal clamping bar + corner sparks!
		float bar_w = R * (0.85 + 0.35 * (1.0 - age));
		float seam_line = step(abs(qrel.x), bar_w) * (1.0 - smoothstep(1.0, 3.0, abs(qrel.y)));
		float clamp_end = step(abs(abs(qrel.x) - bar_w), 2.2) * step(abs(qrel.y), 6.5);
		vec3 wc = seam_line > clamp_end ? mix(col, vec3(1.0, 0.98, 0.88), 0.65) : col2 * 1.15;
		return vec4(wc, max(seam_line, clamp_end * 0.9) * fade * 1.45);
	} else if (kind == 13) {
		// Steam-Quench Plume (Quench / Temper Oil): billowing Bayer-stepped steam head + scalding core!
		vec2 p_off = qrel + vec2(0.0, age * R * 1.35);
		float r_st = length(p_off * vec2(0.85, 1.15));
		float cloud = (1.0 - smoothstep(R * 0.45, R * 1.05, r_st)) * step(bayer4(cell), (1.0 - age) * 0.92);
		float hot_heart = (1.0 - smoothstep(0.0, R * 0.48, dist)) * clamp(1.0 - age * 2.4, 0.0, 1.0);
		vec3 qc = hot_heart > 0.25 ? mix(col2, col, 0.5) * 1.2 : vec3(0.88, 0.92, 0.96);
		return vec4(qc, max(cloud * 0.78, hot_heart * 1.2));
	} else if (kind == 14) {
		// Flambé / Wok-Hei Sheet (Flambé / Chip-Pan / Flash-Fry): wide horizontal rolling fire sheet!
		float rx_w = R * (0.55 + 1.35 * smoothstep(0.0, 0.55, age));
		float ry_h = R * 0.42;
		float ell = length(vec2(qrel.x / max(rx_w, 1.0), (qrel.y + age * R * 0.35) / max(ry_h, 1.0)));
		float wave = (1.0 - smoothstep(0.55, 1.0, ell)) * step(0.30, ell);
		vec3 flc = qrel.y < 0.0 ? mix(col, vec3(1.0, 0.96, 0.84), 0.45) : col2;
		return vec4(flc * 1.2, wave * fade * 1.35);
	}
	return vec4(col, 0.0);
}

float mach_diamonds(vec2 cell, float lag_ang) {
	vec2 rel = cell - torch_pos;
	float rr = length(rel);
	if (rr < 5.0 || rr > lick_reach * 0.96) {
		return 0.0;
	}
	float aa = atan(rel.y, rel.x) - atan(torch_dir.y, torch_dir.x) + lag_ang * 0.5;
	aa = mod(aa + 3.14159265, 6.2831853) - 3.14159265;
	float cone_h = lick_half * 0.96;
	int n_jets = lick_half > 0.38 ? 5 : (lick_half > 0.22 ? 3 : 1);
	float da = abs(aa);
	float jet_w = 4.2 + rr * 0.036;
	if (n_jets > 1) {
		float u_norm = clamp(aa / max(cone_h, 0.03), -1.0, 1.0);
		float jf = (u_norm * 0.5 + 0.5) * float(n_jets);
		float ji = clamp(floor(jf), 0.0, float(n_jets - 1));
		float ja = -cone_h * 0.85 + (2.0 * cone_h * 0.85) * ji / float(n_jets - 1);
		da = abs(aa - ja);
		jet_w = max(3.0, rr * max(0.028, (cone_h / float(n_jets)) * 0.32));
	}
	float side_px = rr * sin(min(da, 1.4));
	if (side_px > jet_w * 1.25) {
		return 0.0;
	}
	float spacing = 16.0 + 2.5 * flow_k;
	float breath = 1.0 + 0.04 * sin(TIME * 44.0);
	float cell_u = fract((rr - 4.0) / (spacing * breath));
	float d_shape = abs(cell_u - 0.46) * 2.4 + (side_px / max(jet_w, 1.0)) * 0.95;
	float node = step(0.42, 1.0 - d_shape);
	float xwave = step(0.75, 1.0 - abs(abs(cell_u - 0.46) * 1.5 - side_px / max(jet_w, 1.0)) * 4.5);
	float len_fade = (1.0 - smoothstep(lick_reach * 0.55, lick_reach * 0.95, rr)) * smoothstep(4.0, 11.0, rr);
	return clamp((node * 1.25 + xwave * 0.55) * len_fade, 0.0, 1.4);
}

vec4 look(int s, int reg, float T, float S, float M, vec2 cell, vec2 adv_cell, vec3 lit, float root, float sooty, float lag_ang, float ink_edge) {
	float row = (float(s) + 0.5) / 4.0;
	vec3 pal_cool = texture(palettes, vec2(0.06, row)).rgb;

	// 1. Pixel-dithered Smoke base
	float smoke_mask = 1.0 - smoothstep(0.38, 0.80, T);
	float sa = clamp(S * smoke4[s].a * 1.50 * (0.22 + 0.78 * smoke_mask), 0.0, 0.70);
	float lvl = sa * 3.0;
	sa = (floor(lvl) + step(bayer4(cell), fract(lvl))) / 3.0;
	vec3 sc = smoke4[s].rgb * smoke_dark;
	float lq = floor(clamp(dot(lit, vec3(0.333)) * smoke_lit, 0.0, 1.0) * 3.0 + 0.5) / 3.0;
	sc = sc * (1.0 + lq * 0.75);
	vec3 col = sc * sa;
	float a = sa;

	// 2. Crisp Pixel-Stepped Airborne Liquid / Gel / Sludge / Mist
	float liq_thresh = mix((reg == 1 || reg == 5) ? 0.13 : 0.22, 0.075, stream_p.y);
	bool has_liq = M > liq_thresh;
	vec3 liq_col = vec3(0.0);
	if (has_liq) {
		float liq_a = (reg == 1 || reg == 5) ? 0.70 : 0.58;
		float qT = floor(clamp(T * 0.85, 0.0, 1.0) * 4.0 + 0.5) / 4.0;
		liq_col = mix(gel4[s].rgb, gel_hot4[s].rgb, qT);
		if (reg == 1) {
			float spec = step(0.64, fl_noise(adv_cell * 0.18 + vec2(-TIME * 1.6, TIME * 0.9))) * step(0.28, M);
			liq_col = mix(gel4[s].rgb * 0.80, gel_hot4[s].rgb, spec * 0.88);
		} else if (reg == 5) {
			// Organic advected Cherenkov fallout globs (no circular polar rings!)
			vec2 wp = adv_cell * vec2(0.085, 0.15) + vec2(-TIME * 1.2, -TIME * 2.6);
			float warp = fl_noise(wp * 1.7 + vec2(9.1, 3.4));
			float glob = fl_noise(wp + (warp - 0.5) * 2.4);
			float cherenkov = floor(clamp(glob * 1.25, 0.0, 0.999) * 3.0) / 2.0;
			liq_col = mix(gel4[s].rgb * 0.68, gel_hot4[s].rgb, 0.22 + 0.78 * cherenkov);
		} else if (reg == 6 || stream_p.y > 0.25) {
			// Atomized aerosol mist: ordered Bayer stipple + sparkling fuel-palette micro-droplets
			float aer_d = clamp(M * (1.2 + 0.7 * stream_p.y), 0.0, 0.82);
			liq_a *= step(bayer4(cell), aer_d);
			float twk = step(0.92 - 0.05 * stream_p.y, fl_hash(cell + floor(TIME * 20.0) * 3.7));
			liq_col = mix(liq_col, texture(palettes, vec2(0.92, row)).rgb * 1.25, twk * stream_p.y);
		}
		col = liq_col * liq_a + col * (1.0 - liq_a);
		a = liq_a + a * (1.0 - liq_a);
	}

	// 3. Stepped Crunch-Ink Flame Body (5 crisp cel/pixel tonal bands + 1-cell soot/ink outer contour)
	float lo = (reg == 4) ? 0.15 : ((reg == 3 || reg == 5) ? 0.11 : 0.13);
	if (T > lo) {
		float tt = clamp((T - lo) / (1.0 - lo), 0.0, 0.999);
		float curve = reg == 2 ? 1.15 : (reg == 4 ? 2.15 : (reg == 1 || reg == 5 ? 1.90 : 1.70));
		tt = pow(tt, curve);
		// Hard 5-band Crunch-Ink quantization (minimal dither jitter so tonal steps stay crisp!)
		float t_band = clamp((floor(tt * 5.0 + 0.22 * (bayer4(cell) - 0.5)) + 0.5) / 5.0, 0.04, 0.96);
		vec3 fc = texture(palettes, vec2(t_band, row)).rgb;

		fc = mix(fc, pal_cool * 0.80, tone * (1.0 - step(0.22, tt)));
		if (reg == 0 || reg == 1 || reg == 6) {
			float soot_amt = sooty * (reg == 0 ? 1.25 : (reg == 1 ? 0.90 : 0.55));
			fc = mix(fc, pal_cool * 0.50, clamp(soot_amt, 0.0, 0.85) * (1.0 - step(0.72, tt)) * step(0.14, tt));
		} else if (reg == 3) {
			float cell_band = step(0.52, fl_noise(cell * 0.19 + vec2(floor(TIME * 16.0) * 2.3, 0.0)));
			fc = mix(pal_cool * 1.1, fc, 0.52 + 0.48 * cell_band);
		} else if (reg == 4) {
			float md = mach_diamonds(cell, lag_ang);
			vec3 bunsen = mix(vec3(0.07, 0.20, 0.82), vec3(0.36, 0.72, 1.0), floor(clamp(T * 0.9 + md * 0.35, 0.0, 1.0) * 4.0 + 0.5) / 4.0);
			fc = mix(bunsen, vec3(0.97, 0.99, 1.0) * 1.40, clamp(md * step(0.20, T), 0.0, 1.0));
		} else if (reg == 2) {
			vec2 rels = cell - torch_pos;
			float ang_s = length(rels) > 0.001 ? atan(rels.y, rels.x) : 0.0;
			float streak = step(0.74, fl_noise(vec2(ang_s * 28.0, length(rels) * 0.09 - TIME * 26.0)));
			fc = mix(fc, vec3(1.0, 0.96, 0.82) * 1.25, streak * step(0.45, T) * 0.75);
		}

		// Stage 2 Cryo / Endothermic Frost-Fire: fuel keeps its interior palette while outer cooling band & 1-cell rim crystallize into cyan frost!
		if (stream_p.z > 0.05 && tt < 0.36) {
			float frost_band = (1.0 - step(0.24, tt)) * stream_p.z;
			fc = mix(fc, vec3(0.14, 0.46, 0.72), frost_band * 0.78);
		}

		// 1-cell Crunch-Ink outer rim where active flame/gel meets cool air
		if (ink_edge > 0.5 && tt < 0.45) {
			if (stream_p.z > 0.20) {
				vec3 rime_c = mix(vec3(0.45, 0.88, 1.0), vec3(0.90, 0.99, 1.0), step(0.45, fl_hash(cell + floor(TIME * 10.0))));
				fc = mix(fc, rime_c * 1.15, clamp(stream_p.z * 0.92, 0.0, 0.95));
			} else {
				float ink_k = (reg == 1 || reg == 5) ? 0.82 : (reg == 0 ? 0.76 : (reg == 2 ? 0.52 : 0.48));
				vec3 ink_c = reg == 3 ? vec3(0.03, 0.06, 0.16) : (reg == 4 ? vec3(0.03, 0.05, 0.15) : (reg == 5 ? vec3(0.03, 0.08, 0.02) : pal_cool * 0.22));
				fc = mix(fc, ink_c, ink_k);
			}
		}

		float base_op = reg == 4 ? 0.58 : (reg == 3 ? 0.56 : (reg == 2 ? 0.68 : 0.64));
		float fa = clamp((ink_edge > 0.5 ? 0.74 : step(0.02, T - lo) * base_op) * opacity4[s], 0.0, 0.74);
		float emissive = reg == 2 ? 0.42 : (reg == 4 ? 0.16 : 0.20);
		if (has_liq && (reg == 1 || reg == 5)) {
			vec3 blend_c = mix(liq_col, fc, 0.52 * step(0.38, T));
			col = blend_c * max(a, fa) + fc * emissive * tt;
			a = max(a, fa);
		} else {
			col = fc * fa + col * (1.0 - fa) + fc * emissive * tt;
			a = fa + a * (1.0 - fa);
		}
	} else if (has_liq && ink_edge > 0.5) {
		col = mix(col, vec3(0.025, 0.020, 0.018) * a, 0.72);
	}

	// 4. Incandescent Core (+ Stage 2 Redliner white-hot overpressure throat!)
	float co = max(core4[s] * (reg == 2 ? 1.0 : 0.45), root * (reg == 2 ? 1.1 : (reg == 4 ? 0.65 : 0.35) + 0.95 * stream_p.w));
	if (co > 0.0 && T > (0.64 - 0.16 * stream_p.w)) {
		float k = clamp((T - (0.64 - 0.16 * stream_p.w)) / 0.30, 0.0, 1.0) * co;
		vec3 core_col = reg == 3 ? vec3(0.85, 0.98, 1.0) : (reg == 5 ? vec3(0.88, 1.0, 0.68) : vec3(1.0, 0.99, 0.92));
		if (stream_p.w > 0.15) {
			core_col = mix(core_col, vec3(1.0, 0.98, 0.90) * 1.18, stream_p.w);
		}
		col = mix(col, core_col * 1.32, clamp(k, 0.0, 0.94));
	}

	// 4b. Stage 2 Cryo diamond ice-crystal motes glinting inside outer flame
	if (stream_p.z > 0.15 && T > 0.10 && T < 0.78) {
		vec2 cg = floor(adv_cell * 0.16);
		float hc = fl_hash(cg + floor(TIME * 8.0) * 1.7);
		if (hc < 0.055 * stream_p.z) {
			vec2 dp = abs(adv_cell - (cg + 0.5) / 0.16);
			float diamond = step(dp.x + dp.y, 2.2);
			col = mix(col, vec3(0.82, 0.98, 1.0) * 1.30, diamond * 0.92);
			a = max(a, diamond * 0.88);
		}
	}

	// 5. PLASMA (Ion Gel): pixel-stepped Lichtenberg lightning veins
	float cr = crackle4[s];
	if (cr > 0.0 && T > 0.18) {
		float tq = floor(TIME * 18.0);
		float n = fl_noise(cell * 0.10 + vec2(tq * 7.13, tq * 3.71));
		float n2 = fl_noise(cell * 0.24 + vec2(tq * 1.7, -tq * 5.3));
		float main_bolt = step(0.5, 1.0 - smoothstep(0.0, 0.034, abs(n - 0.5) + abs(n2 - 0.5) * 0.32));
		float branch = step(0.5, 1.0 - smoothstep(0.0, 0.018, abs(n2 - 0.5))) * step(0.42, n);
		float bolt_k = clamp((main_bolt * 1.2 + branch * 0.65) * cr * step(0.22, T), 0.0, 1.3);
		col = mix(col, vec3(0.92, 0.99, 1.0) * 1.35, clamp(bolt_k, 0.0, 0.95));
		a = max(a, clamp(bolt_k, 0.0, 0.9));
	}

	// 6. MIST (Fryer Oil): sizzling micro-pop cross-sparkles
	float pp = pick4r(pops4, s);
	if (pp > 0.0 && T > 0.65) {
		vec2 pg = floor(cell * 0.22);
		float hp = fl_hash(pg + floor(TIME * 24.0) * 3.1);
		if (hp < 0.065 * pp) {
			vec2 d_px = abs(cell - floor((pg + 0.5) / 0.22));
			float star = (d_px.x <= 1.0 && d_px.y <= 3.0) || (d_px.y <= 1.0 && d_px.x <= 3.0) ? 1.0 : 0.0;
			col = mix(col, vec3(1.0, 0.98, 0.82) * 1.35, star * 0.9);
		}
	}

	return vec4(col, a);
}

void fragment() {
	// Strict 2x2 sim-cell pixel snapping: every calculation runs at integer `cell` center!
	vec2 cell = floor(UV * grid);
	vec2 uv_q = (cell + 0.5) / grid;
	vec2 px_step = 1.0 / grid;

	vec4 d = texture(TEXTURE, uv_q);
	vec4 obs = texture(vis_tex, uv_q);
	float vis_c = obs.a;
	float vn_e = texture(vis_tex, uv_q + vec2(px_step.x, 0.0)).a;
	float vn_w = texture(vis_tex, uv_q - vec2(px_step.x, 0.0)).a;
	float vn_s = texture(vis_tex, uv_q + vec2(0.0, px_step.y)).a;
	float vn_n = texture(vis_tex, uv_q - vec2(0.0, px_step.y)).a;
	float vis_h = max(vis_c, max(max(vn_e, vn_w), max(vn_s, vn_n)));
	float vis_soft = clamp(vis_c * 0.52 + (vn_e + vn_w + vn_s + vn_n) * 0.12, 0.0, 1.0);
	float vis_rim = step(0.35, vis_h) * (1.0 - step(0.45, vis_c));

	vec4 w_raw = texture(tint_tex, uv_q);
	float ws_raw = w_raw.x + w_raw.y + w_raw.z + w_raw.w;
	vec4 w_dom = ws_raw > 0.001 ? w_raw / ws_raw : vec4(active_slot == 0 ? 1.0 : 0.0, active_slot == 1 ? 1.0 : 0.0, active_slot == 2 ? 1.0 : 0.0, active_slot == 3 ? 1.0 : 0.0);
	int dom_slot = w_dom.x >= max(w_dom.y, max(w_dom.z, w_dom.w)) ? 0 : (w_dom.y >= max(w_dom.z, w_dom.w) ? 1 : (w_dom.z >= w_dom.w ? 2 : 3));
	int dom_reg = int(pick4r(regime4, dom_slot) + 0.5);

	if (detail > 0.5 && d.x > 0.05 && dom_reg != 4) {
		float flick_amp = dom_reg == 3 ? 0.30 : 0.34;
		float n = fl_noise(cell * vec2(0.22, 0.16) + vec2(0.0, TIME * (dom_reg == 3 ? 14.0 : 7.5)));
		d.x = clamp(d.x * (1.0 - flick_amp * 0.50 + flick_amp * n), 0.0, 1.15);
	}

	if (relief > 0.0 && d.x > 0.08) {
		float rel_k = dom_reg == 0 ? 1.45 : ((dom_reg == 4 || dom_reg == 3) ? 0.25 : 1.0);
		vec2 g = vec2(
			texture(TEXTURE, uv_q + vec2(px_step.x, 0.0)).x - texture(TEXTURE, uv_q - vec2(px_step.x, 0.0)).x,
			texture(TEXTURE, uv_q + vec2(0.0, px_step.y)).x - texture(TEXTURE, uv_q - vec2(0.0, px_step.y)).x);
		vec2 tg = torch_pos - cell;
		vec2 lv = tg / max(length(tg), 1.0) + vec2(0.0, -0.45);
		vec2 ldir = length(lv) > 0.0001 ? normalize(lv) : vec2(0.0, -1.0);
		float sh = clamp(dot(-g, ldir) * 1.8, -0.26, 0.24);
		d.x = clamp(d.x + relief * rel_k * sh * smoothstep(0.08, 0.3, d.x), 0.0, 1.15);
	}

	vec2 adv_cell = cell;
	if (ride > 0.0) {
		vec4 o0 = texture(ride_tex, uv_q);
		adv_cell = cell + o0.xy * ride_w.x + o0.zw * ride_w.y;
	}
	if (ride > 0.0 && d.x > 0.03 && dom_reg != 4) {
		vec4 o = texture(ride_tex, uv_q);
		vec2 scale_p = dom_reg == 1 ? vec2(0.06, 0.20) : (dom_reg == 6 ? vec2(0.24, 0.24) : vec2(0.11, 0.11));
		vec2 pa = (cell + o.xy) * scale_p;
		vec2 pb = (cell + o.zw + vec2(37.0, 91.0)) * scale_p;
		float na = fl_noise(pa) * 0.6 + fl_noise(pa * 2.5) * 0.4;
		float nb = fl_noise(pb) * 0.6 + fl_noise(pb * 2.5) * 0.4;
		float rn = na * ride_w.x + nb * ride_w.y;
		rn = clamp(0.5 + (rn - 0.5) * (1.0 + 0.6 * (1.0 - abs(ride_w.x - ride_w.y))), 0.0, 1.0);
		float far = smoothstep(6.0, 22.0, length(cell - torch_pos));
		float ride_amt = dom_reg == 1 ? 1.15 : (dom_reg == 3 ? 0.65 : 0.95);
		d.x = clamp(d.x * mix(1.0, 0.38 + 1.08 * rn, min(ride * ride_amt, 1.0) * far), 0.0, 1.15);
	}

	vec2 relk = cell - torch_pos;
	float rr = length(relk);
	float lag_t = clamp(rr / max(lick_reach, 1.0), 0.0, 1.0) * 3.0;
	int li0 = int(min(floor(lag_t), 2.0));
	float lag = mix(li0 == 0 ? lick_lag.x : (li0 == 1 ? lick_lag.y : lick_lag.z),
			li0 == 0 ? lick_lag.y : (li0 == 1 ? lick_lag.z : lick_lag.w), lag_t - float(li0));
	if (lick > 0.0 && rr > 4.0) {
		float aa = atan(relk.y, relk.x) - atan(torch_dir.y, torch_dir.x) + lag;
		aa = mod(aa + 3.14159265, 6.2831853) - 3.14159265;
		float u = aa / max(lick_half, 0.05);
		float lane_on = smoothstep(5.0, 16.0, rr);
		float lanes = max(3.0, floor(lick_half * (10.0 - 4.5 * flow_k) + 0.5));
		float bend = (fl_noise(vec2(rr * 0.014 - TIME * 2.0, u * 1.5)) - 0.5) * 0.55;
		float xl = (u * 0.5 + 0.5) * lanes + bend;
		float lane_id = floor(xl);
		if (dom_reg == 0 || dom_reg == 6 || dom_reg == 3) {
			float k1 = fl_noise(vec2(u * lanes * 0.5 + bend, rr * 0.016 - TIME * (2.6 + 1.6 * flow_k)));
			float k2 = fl_noise(vec2(u * lanes * 1.3 - bend * 0.6, rr * 0.048 - TIME * 7.5));
			float tongue = smoothstep(0.36 - 0.08 * flow_k, 0.74 - 0.08 * flow_k, clamp(k1 * 0.72 + k2 * 0.42, 0.0, 1.0));
			if (gout > 0.0 && dom_reg == 0) {
				float ph = rr * (0.10 - 0.025 * flow_k) - sim_t * (8.5 + 3.5 * flow_k) + sin(aa * 2.5 + sim_t * 0.8) * 1.4;
				float crest = pow(0.5 + 0.5 * sin(ph), 2.2);
				tongue = clamp(tongue * (0.68 + 0.55 * crest) + 0.25 * crest * crest, 0.0, 1.0);
			}
			float near = 1.0 - smoothstep(5.0, 16.0 + 14.0 * flow_k, rr);
			d.x = clamp(d.x * mix(0.46 + 0.58 * tongue, 1.0, near), 0.0, 1.15);
		}
		if (lane_fuel > 0.0 && lane_on > 0.0) {
			float edge = abs(fract(xl) - 0.5) * 2.0;
			d.x *= 1.0 - 0.35 * smoothstep(0.65, 1.0, edge);
		}
	}

	if (front_r >= 0.0) {
		float fb = 1.0 - smoothstep(0.0, 18.0, abs(rr - front_r + 8.0));
		d.x = clamp(d.x + 0.22 * fb * front_gain * step(0.06, d.x), 0.0, 1.15);
	}

	vec4 w0 = w_dom;
	if (lane_fuel > 0.0 && d.x > 0.12 && rr > 8.0) {
		float aa_l = atan(relk.y, relk.x) - atan(torch_dir.y, torch_dir.x) + lag;
		aa_l = mod(aa_l + 3.14159265, 6.2831853) - 3.14159265;
		float h_warp = (fl_noise(adv_cell * 0.08 + vec2(-TIME * 3.5, 2.7)) - 0.5) * 0.72;
		float helix = (aa_l / max(lick_half, 0.05) * 0.5 + 0.5) * float(max(lane_n, 2)) * 1.25
			+ sin(rr * (0.036 + 0.014 * gatling_spin) - TIME * (10.5 + 5.5 * gatling_spin)) * 0.55 + h_warp;
		int li = int(mod(floor(helix), float(max(lane_n, 1))));
		float sl = li == 0 ? lane_slots.x : (li == 1 ? lane_slots.y : (li == 2 ? lane_slots.z : lane_slots.w));
		vec4 one = sl < 0.5 ? vec4(1.0, 0.0, 0.0, 0.0) : (sl < 1.5 ? vec4(0.0, 1.0, 0.0, 0.0) : (sl < 2.5 ? vec4(0.0, 0.0, 1.0, 0.0) : vec4(0.0, 0.0, 0.0, 1.0)));
		w0 = mix(w0, one, 0.90 * lane_fuel);
	}
	vec4 w = pow(w0, vec4(blend_pow));
	w /= max(0.0001, w.x + w.y + w.z + w.w);
	float meet = 0.0;
	if (seam > 0.0) {
		float m1 = max(max(w0.x, w0.y), max(w0.z, w0.w));
		float sum2 = w0.x + w0.y + w0.z + w0.w - m1;
		float spark_cell = step(0.68, fl_hash(floor(cell * 0.5) + floor(TIME * 20.0) * 3.0));
		meet = clamp(4.0 * m1 * sum2 - 0.52, 0.0, 1.0) * seam * spark_cell;
	}

	if (core_len > 0.0) {
		float c_scale = dom_reg == 2 ? 0.65 : (dom_reg == 4 ? 0.22 : 0.12);
		float clen = core_len * c_scale;
		float along = dot(relk, torch_dir);
		float side = relk.x * torch_dir.y - relk.y * torch_dir.x;
		if (along > -2.5 && along < clen) {
			float u = clamp(along / max(clen, 1.0), 0.0, 1.0);
			float wdt = 2.0 + max(along, 0.0) * tan(core_half * (dom_reg == 2 ? 0.65 : 0.45));
			float n1 = fl_noise(vec2(along * 0.12 - TIME * 11.0, side > 0.0 ? 7.0 : 19.0));
			wdt *= 0.80 + 0.35 * n1;
			float across = clamp(1.0 - abs(side) / max(wdt, 0.5), 0.0, 1.0);
			float fade = 1.0 - smoothstep(0.30, 1.0, u);
			float coreT = pow(across, 1.25) * fade * core_gain * (dom_reg == 2 ? 0.95 : 0.72);
			coreT = max(coreT, (along < 3.5 && abs(side) < 2.0) ? 0.76 : 0.0);
			d.x = max(d.x, coreT);
		}
	}

	// Detect 1-cell Crunch-Ink outer flame/liquid contour on the 2x2 grid
	float body_here = step(0.13, max(d.x, d.z * 0.9));
	vec4 d_e = texture(TEXTURE, uv_q + vec2(px_step.x, 0.0));
	vec4 d_w = texture(TEXTURE, uv_q - vec2(px_step.x, 0.0));
	vec4 d_n = texture(TEXTURE, uv_q - vec2(0.0, px_step.y));
	vec4 d_s = texture(TEXTURE, uv_q + vec2(0.0, px_step.y));
	float nb_min = min(
		min(step(0.13, max(d_e.x, d_e.z * 0.9)), step(0.13, max(d_w.x, d_w.z * 0.9))),
		min(step(0.13, max(d_n.x, d_n.z * 0.9)), step(0.13, max(d_s.x, d_s.z * 0.9))));
	float ink_edge = body_here * (1.0 - nb_min);

	vec4 outc = vec4(0.0);
	if (d.x > 0.02 || d.y > 0.02 || d.z > 0.10) {
		vec3 lit = smoke_lit > 0.0 ? texture(light_tex, uv_q).rgb : vec3(0.0);
		float root = 0.0;
		if (torch_len > 0.0) {
			float tlen = torch_len * (dom_reg == 2 ? 1.0 : (dom_reg == 4 ? 0.45 : 0.35));
			float along = dot(relk, torch_dir);
			float side = abs(relk.x * torch_dir.y - relk.y * torch_dir.x);
			if (along > -3.0 && along < tlen) {
				float spine_w = 1.5 + max(along, 0.0) * tan(torch_half) * 0.22;
				float cone = side < spine_w ? 1.0 : 0.0;
				float fade = 1.0 - smoothstep(tlen * 0.25, tlen, along);
				root = cone * fade * (0.8 + 0.2 * sin(TIME * 31.0 + along * 0.25)) * 0.65;
			}
		}
		float sooty = 0.0;
		if (soot > 0.0 && d.x > 0.14) {
			// d.w now directly holds unburnt fuel vapour F inside _air_vp!
			float vap = d.w;
			float n3 = fl_noise(cell * vec2(0.09, 0.13) + vec2(-TIME * 3.0, TIME * 1.1));
			sooty = clamp((1.0 - vap * 5.0) * soot, 0.0, 1.0) * (0.55 + 0.45 * n3);
			sooty = floor(sooty * 3.0 + 0.5) / 3.0;
		}
		for (int s = 0; s < 4; s++) {
			float ww = w[s];
			if (ww > 0.02) {
				int sreg = int(pick4r(regime4, s) + 0.5);
				outc += look(s, sreg, d.x, d.y, d.z, cell, adv_cell, lit, root, sooty, lag, ink_edge) * ww;
			}
		}
		if (meet > 0.0 && d.x > 0.25) {
			outc.rgb = mix(outc.rgb, vec3(1.0, 0.96, 0.80), meet * 0.55);
		}
	}

	// Stage 2 Accent A: Lance / Sniper Collimated Needle Spine & Focal Tip-Sear Zone (outer 54%-98% reach)
	if (stream_p.x > 0.08 && core_len > 0.0 && lick_reach > 20.0) {
		float along_l = dot(relk, torch_dir);
		float side_l = relk.x * torch_dir.y - relk.y * torch_dir.x + lag * max(along_l, 0.0) * 0.45;
		if (along_l > 2.0 && along_l < lick_reach * 0.99) {
			float u_l = along_l / lick_reach;
			float row_a = (float(active_slot) + 0.5) / 4.0;
			vec3 f_hot_l = texture(palettes, vec2(0.94, row_a)).rgb;
			vec3 sear_c = mix(f_hot_l, vec3(1.0, 0.99, 0.90), 0.58);
			// Tight 1.5-cell collimated inner laser-flame spine
			float spine_w = 1.35 + 0.65 * sin(TIME * 32.0 + along_l * 0.18);
			float spine = (1.0 - smoothstep(spine_w * 0.5, spine_w + 0.8, abs(side_l))) * step(0.16, d.x);
			// Focal Tip-Sear bloom across outer 54%..98% reach
			float tip_u = clamp((u_l - 0.54) / 0.44, 0.0, 1.0);
			float tip_env = sin(tip_u * 3.14159265) * step(0.54, u_l);
			float tip_w = (3.0 + 7.5 * tip_env) * (0.85 + 0.25 * fl_noise(vec2(along_l * 0.16 - TIME * 18.0, 3.1)));
			float sear_head = step(abs(side_l), tip_w) * tip_env * step(0.10, d.x);
			float sear_rim = step(tip_w - 1.2, abs(side_l)) * sear_head;
			float lk = clamp((spine * 0.68 + sear_head * 0.78) * stream_p.x, 0.0, 0.92);
			if (lk > 0.02) {
				vec3 hc = sear_rim > 0.5 ? f_hot_l * 1.15 : sear_c * 1.25;
				outc.rgb = mix(outc.rgb, hc, lk);
				outc.a = max(outc.a, lk * 0.88);
			}
		}
	}

	// Stage 2 Accent B: Flash / Capacitor / Last Call Travelling Shock-Pulse Bow-Waves
	for (int p_i = 0; p_i < 4; p_i++) {
		vec4 pl = pulses[p_i];
		if (pl.w > 0.02 && pl.x > 2.0) {
			vec2 p_dir = vec2(cos(pl.y), sin(pl.y));
			float pa = atan(relk.y, relk.x) - pl.y + lag * 0.5;
			pa = mod(pa + 3.14159265, 6.2831853) - 3.14159265;
			float half_w = max(pl.z, 0.12);
			if (abs(pa) <= half_w * 1.12) {
				float bow_curve = pl.x - (pa / half_w) * (pa / half_w) * 6.0;
				float jag = (fl_noise(vec2(pa * 14.0, TIME * 22.0 + float(p_i) * 5.0)) - 0.5) * 2.4;
				float dr = rr - (bow_curve + jag);
				float arc_band = (1.0 - smoothstep(0.0, 2.8, abs(dr))) * (1.0 - smoothstep(half_w * 0.82, half_w * 1.12, abs(pa)));
				float wake_teeth = step(-7.5, dr) * step(dr, -1.5) * step(0.66, fl_hash(vec2(floor(pa * 26.0), floor(TIME * 24.0))));
				float pk = clamp((arc_band * 0.92 + wake_teeth * 0.52) * pl.w, 0.0, 0.95);
				if (pk > 0.02) {
					float row_a = (float(active_slot) + 0.5) / 4.0;
					vec3 p_col = mix(texture(palettes, vec2(0.92, row_a)).rgb, vec3(1.0, 0.99, 0.90), 0.62);
					outc.rgb = mix(outc.rgb, p_col * 1.30, pk);
					outc.a = max(outc.a, pk * 0.90);
				}
			}
		}
	}

	// Stage 2 Accent C: Tank-Swap Dual-Fuel Colliding Ignition Wavefront
	if (front_r >= 2.0 && front_gain > 0.02) {
		float aa_sw = atan(relk.y, relk.x) - atan(torch_dir.y, torch_dir.x) + lag * 0.6;
		aa_sw = mod(aa_sw + 3.14159265, 6.2831853) - 3.14159265;
		float sw_half = max(lick_half, 0.16) * 1.18;
		if (abs(aa_sw) <= sw_half) {
			float jag_sw = (fl_noise(vec2(aa_sw * 16.0, TIME * 24.0)) - 0.5) * 3.5;
			float curve_sw = front_r - (aa_sw / sw_half) * (aa_sw / sw_half) * 5.0 + jag_sw;
			float dist_sw = abs(rr - curve_sw);
			float old_conc = pick4r(w_raw, clamp(old_slot, 0, 3));
			float overlap_boost = 1.0 + 0.55 * smoothstep(0.02, 0.25, old_conc);
			float front_arc = (1.0 - smoothstep(0.0, 3.4, dist_sw)) * (1.0 - smoothstep(sw_half * 0.80, sw_half, abs(aa_sw)));
			float spark_t = step(dist_sw, 6.5) * step(0.72, fl_hash(floor(cell * 0.5) + floor(TIME * 28.0)));
			float sw_k = clamp((front_arc * 0.85 + spark_t * 0.55) * front_gain * overlap_boost * step(0.04, d.x + old_conc), 0.0, 0.95);
			if (sw_k > 0.02) {
				float row_new = (float(active_slot) + 0.5) / 4.0;
				vec3 new_hot = texture(palettes, vec2(0.92, row_new)).rgb;
				vec3 seam_col = mix(mix(react_col, new_hot, 0.52), vec3(1.0, 0.97, 0.84), 0.45 + 0.35 * spark_t);
				outc.rgb = mix(outc.rgb, seam_col * 1.28, sw_k);
				outc.a = max(outc.a, sw_k * 0.90);
			}
		}
	}

	for (int q = 0; q < 8; q++) {
		vec4 e = rx[q];
		if (e.w < 1.0 && e.z > 0.0) {
			vec2 rel = cell - e.xy;
			if (abs(rel.x) < e.z * 2.8 && abs(rel.y) < e.z * 2.8) {
				int kq = int(rx_kind[q] + 0.5);
				vec4 ra = react_shape(kq, rx_col[q], rx_col2[q], rx_dir[q], rel, e.z, e.w, cell);
				float amt = clamp(ra.a * rx_scale[q], 0.0, 1.0);
				outc.rgb = mix(outc.rgb, ra.rgb, amt);
				outc.a = max(outc.a, amt);
			}
		}
	}

	// Active Energy-Shield Bow-Shock Arc: flares brightly where stream heat/droplets hit _obs_vp.r!
	if (obs.r > 0.65 && (d.x > 0.06 || d.z > 0.05)) {
		float row_d = (float(dom_slot) + 0.5) / 4.0;
		vec3 f_hot = texture(palettes, vec2(0.92, row_d)).rgb;
		float arc_fl = step(0.28, fl_noise(cell * 0.25 + vec2(TIME * 22.0, -TIME * 14.0)));
		vec3 bow_c = mix(vec3(0.32, 0.92, 1.0), f_hot, 0.42);
		float bk = clamp((d.x * 1.35 + d.z * 0.85), 0.0, 1.0) * (0.65 + 0.35 * arc_fl);
		outc.rgb = mix(outc.rgb, bow_c * 1.25, bk * 0.82);
		outc.a = max(outc.a, bk * 0.85);
	}

	// Silhouette Parting (ENEMY_VEIL = 0.18) so Option A pixel art always stays crisp & legible
	if (vis_soft > 0.02) {
		float veil = mix(1.0, enemy_veil, smoothstep(0.06, 0.72, max(vis_c * 0.85, vis_soft)));
		outc.rgb = min(outc.rgb * veil, vec3(0.24));
		outc.a *= veil;
	}
	if (vis_rim > 0.5 && obs.r < 0.35 && (d.x > 0.08 || d.z > 0.08)) {
		float row_d = (float(dom_slot) + 0.5) / 4.0;
		vec3 halo_c = texture(palettes, vec2(0.88, row_d)).rgb;
		float hk = clamp(d.x * 1.15 + d.z * 0.65, 0.0, 1.0);
		outc.rgb += halo_c * hk * 0.32;
		outc.a = max(outc.a, hk * 0.48);
	}
	COLOR = outc;
}
