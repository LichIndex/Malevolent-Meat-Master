// Live fire renderer: draws heat, smoke, airborne liquid, and ground pools in each fuel's
// physical regime (0 Grease, 1 Gel, 2 Slag, 3 Plasma, 4 Jet, 5 Sludge, 6 Mist), mixed by
// which tank's fuel occupies each cell. Pixel-crisp on 2x2 / 1x1 grids, premultiplied alpha.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 grid = vec2(640.0, 360.0);
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform sampler2D vis_tex : filter_linear, repeat_disable;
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
uniform float seam = 0.0;
uniform int active_slot = 0;
uniform float detail = 0.0;
uniform sampler2D dye_lin : filter_linear, repeat_disable;
uniform vec2 torch_pos = vec2(-1000.0);
uniform vec2 torch_dir = vec2(1.0, 0.0);
uniform float torch_len = 0.0;
uniform float torch_half = 0.3;
uniform float tone = 0.0;
uniform float smoke_lit = 0.0;
uniform float smoke_dark = 1.0;
uniform sampler2D light_tex : filter_linear, repeat_disable;
uniform float core_len = 0.0;
uniform float core_half = 0.2;
uniform float core_gain = 1.0;
uniform sampler2D fuel_tex : filter_linear, repeat_disable;
uniform float soot = 0.0;
uniform float lick = 0.0;
uniform float lick_half = 0.5;
uniform float gout = 0.0;
uniform float sim_t = 0.0;
uniform float front_r = -1.0;
uniform float front_gain = 0.0;
uniform int react_kind = 0;
uniform vec3 react_col = vec3(1.0);
uniform int old_slot = 0;
uniform vec4 rx[8];
uniform float rx_kind[8];
uniform vec3 rx_col[8];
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

vec4 react_shape(int kind, vec3 col, vec2 rel, float R, float age, vec2 cell) {
	float dist = length(rel);
	float fade = (1.0 - age) * (1.0 - age);
	float ang = atan(rel.y, rel.x);
	vec3 hotc = mix(col, vec3(1.0, 0.96, 0.85), 0.35);
	if (kind == 1) {
		float rr0 = R * (0.3 + 1.1 * age);
		float band = 1.0 - smoothstep(0.0, R * 0.22, abs(dist - rr0));
		float drops = step(0.55, fl_hash(vec2(floor(ang * 5.0), floor(dist * 0.25))));
		return vec4(hotc, band * drops * fade * 1.3);
	} else if (kind == 7) {
		float up = -rel.y / (R * 2.2);
		float col_w = R * 0.45 * (1.0 - 0.5 * up);
		float inside = step(abs(rel.x), col_w) * step(0.0, up) * step(up, 0.3 + 0.9 * age);
		float streak = step(0.72, fl_hash(vec2(floor(rel.x * 0.5), floor((rel.y + TIME * 90.0) * 0.12))));
		return vec4(mix(col, vec3(1.0), 0.6), inside * streak * fade * 1.4);
	} else if (kind == 9) {
		vec2 g = floor(rel / 7.0);
		vec2 f = rel - (g + 0.5) * 7.0;
		float on = step(0.5, fl_hash(g + floor(TIME * 9.0) * 3.0)) * step(dist, R * 1.1);
		float bub = 1.0 - smoothstep(0.6, 1.4, abs(length(f) - 2.4));
		return vec4(hotc, on * bub * fade * 1.2);
	} else if (kind == 2) {
		float jig = (fl_noise(vec2(rel.y * 0.16, floor(TIME * 20.0))) - 0.5) * R * 0.5;
		float bolt = (1.0 - smoothstep(0.6, 1.8, abs(rel.x - jig))) * step(rel.y, 0.0) * step(-R * 2.4, rel.y);
		float jig2 = (fl_noise(vec2(rel.x * 0.16, floor(TIME * 20.0) + 9.0)) - 0.5) * R * 0.35;
		float fork = (1.0 - smoothstep(0.5, 1.4, abs(rel.y - jig2))) * step(abs(rel.x), R * 0.9);
		float on = step(0.35, fract(TIME * 11.0));
		return vec4(mix(col, vec3(1.0), 0.7), max(bolt, fork * 0.8) * on * step(age, 0.8) * 1.5);
	} else if (kind == 3) {
		float up = clamp(-rel.y / (R * 2.0), 0.0, 1.0);
		float wdt = R * 0.55 * (1.0 - up) * (0.75 + 0.35 * fl_noise(vec2(rel.y * 0.12 + TIME * 9.0, 3.0)));
		float tongue = (1.0 - smoothstep(wdt * 0.5, wdt, abs(rel.x))) * step(rel.y, R * 0.3) * step(0.001, 1.0 - up);
		return vec4(mix(col, vec3(1.0, 0.95, 0.6), 0.45 * (1.0 - up)), tongue * fade * 1.1);
	} else if (kind == 4) {
		float flash = (1.0 - smoothstep(R * 0.5, R * 0.9, dist)) * clamp(1.0 - age * 4.0, 0.0, 1.0);
		float rr0 = R * (0.6 + 1.5 * age);
		float ring = 1.0 - smoothstep(0.0, 2.5, abs(dist - rr0));
		return vec4(mix(col, vec3(1.0), 0.75), max(flash, ring * (1.0 - age)) * 1.2);
	} else if (kind == 5) {
		float rip = pow(0.5 + 0.5 * sin(dist * 0.55 - age * 16.0), 6.0) * (1.0 - smoothstep(R * 0.9, R * 1.3, dist));
		return vec4(col, rip * (1.0 - age) * 0.95);
	} else if (kind == 6) {
		float lane = floor(rel.x / 5.0);
		float len = R * (0.5 + 1.2 * fl_hash(vec2(lane, 4.0))) * smoothstep(0.0, 0.6, age);
		float gob = step(abs(rel.x), R * 0.8) * step(0.0, rel.y + R * 0.3) * step(rel.y, len) * step(0.35, fl_hash(vec2(lane, 9.0)));
		float head = 1.0 - smoothstep(1.5, 3.5, length(vec2(rel.x - (lane + 0.5) * 5.0, rel.y - len)));
		return vec4(vec3(0.09, 0.055, 0.035), max(gob * 0.85, head * step(0.35, fl_hash(vec2(lane, 9.0)))) * (1.0 - age * age));
	} else if (kind == 10) {
		float rr0 = R * (0.35 + 0.9 * age) * (0.85 + 0.3 * fl_noise(vec2(ang * 4.0, TIME * 6.0)));
		float ring = 1.0 - smoothstep(0.0, R * 0.2, abs(dist - rr0));
		return vec4(mix(col, vec3(1.0, 0.6, 0.15), 0.5), ring * fade * 1.3);
	} else if (kind == 8) {
		float j1 = (fl_noise(vec2((rel.x + rel.y) * 0.2, 2.0)) - 0.5) * 4.0;
		float cr = min(abs(rel.x - rel.y + j1), abs(rel.x + rel.y - j1));
		float crack = (1.0 - smoothstep(0.5, 1.8, cr)) * step(dist, R * (0.4 + 1.0 * smoothstep(0.0, 0.3, age)));
		return vec4(mix(vec3(1.0), col, 0.2), crack * (1.0 - age) * 1.4);
	}
	return vec4(col, 0.0);
}

// Shader-native supersonic Mach shock diamonds along Rocket Hooch plumes spanning the cone.
float mach_diamonds(vec2 simc, float lag_ang) {
	vec2 rel = simc - torch_pos;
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
	float node = 1.0 - smoothstep(0.32, 0.72, d_shape);
	float xwave = 1.0 - smoothstep(0.0, 0.20, abs(abs(cell_u - 0.46) * 1.5 - side_px / max(jet_w, 1.0)));
	float len_fade = (1.0 - smoothstep(lick_reach * 0.55, lick_reach * 0.95, rr)) * smoothstep(4.0, 11.0, rr);
	return clamp((node * 1.25 + xwave * 0.55) * len_fade, 0.0, 1.4);
}

vec4 look(int s, int reg, float T, float S, float M, float L, vec2 cell, vec2 simc, vec3 lit, float root, float sooty, float lag_ang) {
	float row = (float(s) + 0.5) / 4.0;
	vec3 pal_cool = texture(palettes, vec2(0.06, row)).rgb;
	vec3 pal_mid = texture(palettes, vec2(0.52, row)).rgb;
	vec3 pal_hot = texture(palettes, vec2(0.97, row)).rgb;

	// 1. Smoke base (suppressed inside bright active flame cores so smoke wraps billowing edges/tails)
	float smoke_mask = 1.0 - smoothstep(0.40, 0.84, T);
	float sa = clamp(S * smoke4[s].a * 1.55 * (0.24 + 0.76 * smoke_mask), 0.0, 0.74);
	float lvl = sa * 3.0;
	sa = (floor(lvl) + step(bayer4(cell), fract(lvl))) / 3.0;
	vec3 sc = smoke4[s].rgb * smoke_dark;
	float lq = floor(clamp(dot(lit, vec3(0.333)) * smoke_lit, 0.0, 1.0) * 3.0 + 0.5) / 3.0;
	sc = sc * (1.0 + lq * 0.75);
	vec3 col = sc * sa;
	float a = sa;

	// 2. Liquid / Gel / Sludge / Mist body
	float liq = max(M, L * 0.90);
	float liq_thresh = (reg == 1 || reg == 5) ? 0.12 : 0.20;
	bool has_liq = liq > liq_thresh;
	vec3 liq_col = vec3(0.0);
	float liq_a = 0.0;
	if (has_liq) {
		liq_a = (reg == 1 || reg == 5) ? 0.66 : 0.56;
		liq_col = mix(gel4[s].rgb, gel_hot4[s].rgb, clamp(T * 0.85, 0.0, 1.0));
		if (reg == 1) {
			// GEL (Napalm): dark olive-green bog gel core with bright lime specular highlights
			float spec = step(0.66, fl_noise(cell * 0.24 + vec2(-TIME * 2.5, TIME * 1.2))) * step(0.30, liq);
			liq_col = mix(gel4[s].rgb * 0.82, gel_hot4[s].rgb, spec * 0.85);
		} else if (reg == 5) {
			// SLUDGE (Rad Syrup): dark toxic emerald sludge + pulsing neon-chartreuse Cherenkov rings!
			float rip = pow(0.5 + 0.5 * sin(length(simc - torch_pos) * 0.42 - TIME * 7.5), 2.0);
			liq_col = mix(gel4[s].rgb * 0.75, gel_hot4[s].rgb, 0.30 + 0.70 * rip);
		} else if (reg == 6) {
			liq_a *= step(0.38, fl_hash(cell + floor(TIME * 24.0)));
		}
		col = liq_col * liq_a + col * (1.0 - liq_a);
		a = liq_a + a * (1.0 - liq_a);
	}

	// 3. Flame body: uses real premultiplied body opacity `fa` so colours stay saturated & crisp
	// against bright daytime/sunset arenas instead of blowing out to solid white!
	float lo = (reg == 4) ? 0.14 : ((reg == 3 || reg == 5) ? 0.10 : 0.12);
	if (T > lo) {
		float tt = clamp((T - lo) / (1.0 - lo), 0.0, 0.999);
		// Compress T curve so only the true spine reaches the top white band (prevents flat white interior!)
		float curve = reg == 2 ? 1.15 : (reg == 4 ? 2.2 : (reg == 1 || reg == 5 ? 1.95 : 1.75));
		tt = pow(tt, curve);
		// Quantize slightly into 6 crisp pixel-art tonal bands
		float t_band = mix(tt, floor(tt * 6.0 + 0.35 * fl_hash(cell)) / 6.0, 0.45);
		vec3 fc = texture(palettes, vec2(clamp(t_band, 0.02, 0.98), row)).rgb;

		fc = mix(fc, pal_cool * 0.82, tone * (1.0 - smoothstep(0.0, 0.22, tt)));
		if (reg == 0 || reg == 1 || reg == 6) {
			float soot_amt = sooty * (reg == 0 ? 1.3 : (reg == 1 ? 0.9 : 0.6));
			fc = mix(fc, pal_cool * 0.55, clamp(soot_amt, 0.0, 0.85) * (1.0 - smoothstep(0.50, 0.86, tt)) * smoothstep(0.06, 0.32, tt));
		} else if (reg == 3) {
			// PLASMA (Ion): cellular deep-cobalt to electric-cyan bands
			float cell_band = step(0.52, fl_noise(cell * 0.19 + vec2(floor(TIME * 16.0) * 2.3, 0.0)));
			fc = mix(pal_cool * 1.1, fc, 0.55 + 0.45 * cell_band);
		} else if (reg == 4) {
			// JET (Rocket Hooch): clean cobalt-blue Bunsen outer sheath + brilliant white-ice Mach shock diamonds!
			float md = mach_diamonds(simc, lag_ang);
			vec3 bunsen = mix(vec3(0.08, 0.22, 0.84), vec3(0.38, 0.72, 1.0), clamp(T * 0.9 + md * 0.35, 0.0, 1.0));
			fc = mix(bunsen, vec3(0.97, 0.99, 1.0) * 1.42, clamp(md * smoothstep(0.14, 0.32, T), 0.0, 1.0));
		} else if (reg == 2) {
			// SLAG (Thermite): fast incandescent molten streaks
			vec2 rels = simc - torch_pos;
			float streak = step(0.74, fl_noise(vec2(atan(rels.y, rels.x) * 28.0, length(rels) * 0.09 - TIME * 26.0)));
			fc = mix(fc, vec3(1.0, 0.96, 0.82) * 1.25, streak * smoothstep(0.35, 0.75, T) * 0.7);
		}

		// Body opacity attenuates bright background orange so blue/cyan/green/amber stay rich,
		// while keeping fire translucent enough for wasteland details to read through.
		float base_op = reg == 4 ? 0.56 : (reg == 3 ? 0.54 : (reg == 2 ? 0.66 : 0.62));
		float fa = clamp(smoothstep(0.0, 0.35, (T - lo) / (1.0 - lo)) * base_op * opacity4[s], 0.0, 0.72);
		float emissive = reg == 2 ? 0.45 : (reg == 4 ? 0.18 : 0.22);
		if (has_liq && (reg == 1 || reg == 5)) {
			// Keep liquid gel/sludge texture visible inside the flame instead of washing over it!
			vec3 blend_c = mix(liq_col, fc, 0.52 * smoothstep(0.25, 0.9, T));
			col = blend_c * max(a, fa) + fc * emissive * tt;
			a = max(a, fa);
		} else {
			col = fc * fa + col * (1.0 - fa) + fc * emissive * tt;
			a = fa + a * (1.0 - fa);
		}
	}

	// 4. Incandescent core (dominant on Thermite Slag 2, tight throat on others)
	float co = max(core4[s] * (reg == 2 ? 1.0 : 0.45), root * (reg == 2 ? 1.1 : (reg == 4 ? 0.65 : 0.35)));
	if (co > 0.0 && T > 0.62) {
		float k = clamp((T - 0.62) / 0.32, 0.0, 1.0) * co;
		vec3 core_col = reg == 3 ? vec3(0.85, 0.98, 1.0) : (reg == 5 ? vec3(0.88, 1.0, 0.68) : vec3(1.0, 0.99, 0.92));
		col = mix(col, core_col * 1.35, clamp(k, 0.0, 0.92));
	}

	// 5. PLASMA (Ion Gel): sharp branching Lichtenberg lightning veins over deep electric plasma!
	float cr = crackle4[s];
	if (cr > 0.0 && T > 0.18) {
		float tq = floor(TIME * 18.0);
		float n = fl_noise(cell * 0.10 + vec2(tq * 7.13, tq * 3.71));
		float n2 = fl_noise(cell * 0.24 + vec2(tq * 1.7, -tq * 5.3));
		float main_bolt = step(0.5, 1.0 - smoothstep(0.0, 0.036, abs(n - 0.5) + abs(n2 - 0.5) * 0.32));
		float branch = step(0.5, 1.0 - smoothstep(0.0, 0.020, abs(n2 - 0.5))) * smoothstep(0.38, 0.52, n);
		float bolt_k = clamp((main_bolt * 1.2 + branch * 0.65) * cr * smoothstep(0.18, 0.50, T), 0.0, 1.3);
		col = mix(col, vec3(0.92, 0.99, 1.0) * 1.35, clamp(bolt_k, 0.0, 0.95));
		a = max(a, clamp(bolt_k, 0.0, 0.9));
	}

	// 6. MIST (Fryer Oil): sizzling micro-pop cross-sparkles!
	float pp = pick4r(pops4, s);
	if (pp > 0.0 && T > 0.65) {
		vec2 pg = floor(simc * 0.22);
		float hp = fl_hash(pg + floor(TIME * 24.0) * 3.1);
		if (hp < 0.065 * pp) {
			vec2 d_px = abs(floor(simc) - floor((pg + 0.5) / 0.22));
			float star = (d_px.x <= 1.0 && d_px.y <= 3.0) || (d_px.y <= 1.0 && d_px.x <= 3.0) ? 1.0 : 0.0;
			col = mix(col, vec3(1.0, 0.98, 0.82) * 1.35, star * 0.9);
		}
	}

	return vec4(col, a);
}

void fragment() {
	vec4 d = texture(TEXTURE, UV);
	vec2 cell = floor(UV * grid);
	vec2 simc = UV * grid;
	float vis_c = texture(vis_tex, UV).a;
	vec2 vpx = 2.4 / grid;
	float vn_e = texture(vis_tex, UV + vec2(vpx.x, 0.0)).a;
	float vn_w = texture(vis_tex, UV - vec2(vpx.x, 0.0)).a;
	float vn_s = texture(vis_tex, UV + vec2(0.0, vpx.y)).a;
	float vn_n = texture(vis_tex, UV - vec2(0.0, vpx.y)).a;
	float vis_h = max(vis_c, max(max(vn_e, vn_w), max(vn_s, vn_n)));
	float vis_soft = clamp(vis_c * 0.48 + (vn_e + vn_w + vn_s + vn_n) * 0.13, 0.0, 1.0);
	float vis_rim = clamp(vis_h - vis_c * 0.85, 0.0, 1.0);

	vec4 w_raw = texture(tint_tex, UV);
	float ws_raw = w_raw.x + w_raw.y + w_raw.z + w_raw.w;
	vec4 w_dom = ws_raw > 0.001 ? w_raw / ws_raw : vec4(active_slot == 0 ? 1.0 : 0.0, active_slot == 1 ? 1.0 : 0.0, active_slot == 2 ? 1.0 : 0.0, active_slot == 3 ? 1.0 : 0.0);
	int dom_slot = w_dom.x >= max(w_dom.y, max(w_dom.z, w_dom.w)) ? 0 : (w_dom.y >= max(w_dom.z, w_dom.w) ? 1 : (w_dom.z >= w_dom.w ? 2 : 3));
	int dom_reg = int(pick4r(regime4, dom_slot) + 0.5);

	if (detail > 0.5) {
		d = texture(dye_lin, UV);
		cell = floor(UV * grid * 2.0);
		float flick_amp = dom_reg == 4 ? 0.10 : (dom_reg == 3 ? 0.34 : 0.38);
		float n = fl_noise(cell * vec2(0.21, 0.15) + vec2(0.0, TIME * (dom_reg == 3 ? 14.0 : 7.0)));
		d.x = clamp(d.x * (1.0 - flick_amp * 0.52 + flick_amp * n), 0.0, 1.0);
	}

	if (relief > 0.0 && d.x > 0.08) {
		float rel_k = dom_reg == 0 ? 1.45 : ((dom_reg == 4 || dom_reg == 3) ? 0.25 : 1.0);
		vec2 px = 1.5 / grid;
		vec2 g = vec2(texture(dye_lin, UV + vec2(px.x, 0.0)).x - texture(dye_lin, UV - vec2(px.x, 0.0)).x,
				texture(dye_lin, UV + vec2(0.0, px.y)).x - texture(dye_lin, UV - vec2(0.0, px.y)).x);
		vec2 tg = torch_pos - simc;
		vec2 lv = tg / max(length(tg), 1.0) + vec2(0.0, -0.45);
		vec2 ldir = length(lv) > 0.0001 ? normalize(lv) : vec2(0.0, -1.0);
		float sh = clamp(dot(-g, ldir) * 1.8, -0.26, 0.24);
		d.x = clamp(d.x + relief * rel_k * sh * smoothstep(0.08, 0.3, d.x), 0.0, 1.0);
	}

	if (ride > 0.0 && d.x > 0.03 && dom_reg != 4) {
		vec4 o = texture(ride_tex, UV);
		vec2 scale_p = dom_reg == 1 ? vec2(0.06, 0.20) : (dom_reg == 6 ? vec2(0.24, 0.24) : vec2(0.11, 0.11));
		vec2 pa = (simc + o.xy) * scale_p;
		vec2 pb = (simc + o.zw + vec2(37.0, 91.0)) * scale_p;
		float na = fl_noise(pa) * 0.6 + fl_noise(pa * 2.5) * 0.4;
		float nb = fl_noise(pb) * 0.6 + fl_noise(pb * 2.5) * 0.4;
		float rn = na * ride_w.x + nb * ride_w.y;
		rn = clamp(0.5 + (rn - 0.5) * (1.0 + 0.6 * (1.0 - abs(ride_w.x - ride_w.y))), 0.0, 1.0);
		float far = smoothstep(6.0, 22.0, length(simc - torch_pos));
		float ride_amt = dom_reg == 1 ? 1.15 : (dom_reg == 3 ? 0.65 : 0.95);
		d.x = clamp(d.x * mix(1.0, 0.38 + 1.08 * rn, min(ride * ride_amt, 1.0) * far), 0.0, 1.0);
	}

	vec2 relk = simc - torch_pos;
	float rr = length(relk);
	float lg = clamp(rr / max(lick_reach, 1.0), 0.0, 1.33) * 3.0;
	float lag = lg < 1.0 ? mix(0.0, lick_lag.x, lg) : (lg < 2.0 ? mix(lick_lag.x, lick_lag.y, lg - 1.0) : (lg < 3.0 ? mix(lick_lag.y, lick_lag.z, lg - 2.0) : mix(lick_lag.z, lick_lag.w, lg - 3.0)));

	float lane_id = 0.0;
	float lane_on = 0.0;
	if (lick > 0.0 && d.x > 0.04) {
		float aa = atan(relk.y, relk.x) - atan(torch_dir.y, torch_dir.x);
		aa = mod(aa + lag + 3.14159265, 6.2831853) - 3.14159265;
		float lanes = max(5.0, lick_half * 2.0 * 8.0);
		float u = aa / max(lick_half, 0.05);
		float bend = (fl_noise(vec2(rr * 0.022 - TIME * 1.4, u * 2.0)) - 0.5) * (dom_reg == 4 || dom_reg == 2 ? 0.45 : 2.2);
		float xl = u * lanes * 0.5 + bend + (fl_noise(vec2(rr * 0.06 - TIME * 5.0, u * 9.0)) - 0.5) * 0.5;
		lane_id = floor(xl) + floor(fl_noise(vec2(floor(xl) * 5.3, rr * 0.007 - TIME * 0.8)) * 1.6);
		lane_on = step(abs(u), 1.25) * (1.0 - smoothstep(lick_reach * 0.92, lick_reach * 1.05, rr)) * (1.0 - smoothstep(0.06, 0.22, max(d.z, d.w)));

		float pool_protect = 1.0 - smoothstep(0.08, 0.28, d.w);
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
			float carve = mix(0.46 + 0.58 * tongue, 1.0, max(near, 1.0 - pool_protect));
			d.x = clamp(d.x * carve, 0.0, 1.0);
		}
		if (lane_fuel > 0.0 && lane_on > 0.0) {
			float edge = abs(fract(xl) - 0.5) * 2.0;
			d.x *= 1.0 - 0.35 * smoothstep(0.65, 1.0, edge) * pool_protect;
		}
	}

	if (front_r >= 0.0) {
		float fb = 1.0 - smoothstep(0.0, 22.0, abs(rr - front_r + 10.0));
		d.x = clamp(d.x + 0.12 * fb * front_gain * step(0.06, d.x), 0.0, 1.0);
	}

	vec4 w0 = w_dom;
	if (lane_fuel > 0.0 && lane_on > 0.0 && d.x > 0.12) {
		int li = int(mod(lane_id, float(max(lane_n, 1))));
		float sl = li == 0 ? lane_slots.x : (li == 1 ? lane_slots.y : (li == 2 ? lane_slots.z : lane_slots.w));
		vec4 one = sl < 0.5 ? vec4(1.0, 0.0, 0.0, 0.0) : (sl < 1.5 ? vec4(0.0, 1.0, 0.0, 0.0) : (sl < 2.5 ? vec4(0.0, 0.0, 1.0, 0.0) : vec4(0.0, 0.0, 0.0, 1.0)));
		w0 = mix(w0, one, 0.95 * lane_on * lane_fuel);
	}
	vec4 w = pow(w0, vec4(blend_pow));
	w /= max(0.0001, w.x + w.y + w.z + w.w);
	float meet = 0.0;
	if (seam > 0.0) {
		float m1 = max(max(w0.x, w0.y), max(w0.z, w0.w));
		float sum2 = w0.x + w0.y + w0.z + w0.w - m1;
		meet = clamp(4.0 * m1 * sum2 - 0.55, 0.0, 1.0) * seam * (0.6 + 0.4 * sin(TIME * 28.0 + cell.x * 0.35 + cell.y * 0.2));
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

	// Ground puddles lie on the road beneath standing creatures, never drawn over their bodies
	d.w *= 1.0 - smoothstep(0.10, 0.55, vis_c);

	vec4 outc = vec4(0.0);
	if (d.x > 0.02 || d.y > 0.02 || d.z > 0.10 || d.w > 0.10) {
		vec3 lit = smoke_lit > 0.0 ? texture(light_tex, UV).rgb : vec3(0.0);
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
			float vap = texture(fuel_tex, UV).r;
			float n3 = fl_noise(cell * vec2(0.09, 0.13) + vec2(-TIME * 3.0, TIME * 1.1));
			sooty = clamp((1.0 - vap * 5.5) * soot, 0.0, 1.0) * (0.55 + 0.45 * n3);
			sooty = floor(sooty * 3.0 + 0.5) / 3.0;
		}
		for (int s = 0; s < 4; s++) {
			float ww = w[s];
			if (ww > 0.02) {
				int sreg = int(pick4r(regime4, s) + 0.5);
				outc += look(s, sreg, d.x, d.y, d.z, d.w, cell, simc, lit, root, sooty, lag) * ww;
			}
		}
		if (meet > 0.0 && d.x > 0.2) {
			outc.rgb += vec3(1.0, 0.95, 0.8) * meet * clamp(d.x, 0.0, 1.0) * 0.55;
		}
	}

	for (int q = 0; q < 8; q++) {
		vec4 e = rx[q];
		if (e.w < 1.0 && e.z > 0.0) {
			vec2 rel = UV * grid - e.xy;
			if (abs(rel.x) < e.z * 2.2 && abs(rel.y) < e.z * 2.6) {
				int kq = int(rx_kind[q] + 0.5);
				vec4 ra = react_shape(kq, rx_col[q], rel, e.z, e.w, floor(UV * grid));
				float amt = clamp(ra.a, 0.0, 1.0);
				outc.rgb = mix(outc.rgb, ra.rgb, amt);
				outc.a = max(outc.a, amt);
			}
		}
	}
	if (vis_soft > 0.02) {
		// Part the flame smoothly over creature silhouettes so ~82%+ of the pixel art and dark ink outlines
		// shine cleanly through, keeping a subtle fuel-coloured fiery glaze instead of an opaque wall.
		float veil = mix(1.0, enemy_veil, smoothstep(0.06, 0.72, max(vis_c * 0.85, vis_soft)));
		outc.rgb = min(outc.rgb * veil, vec3(0.24));
		outc.a *= veil;
	}
	if (vis_rim > 0.02 && (d.x > 0.08 || d.z > 0.08)) {
		// Bright parting halo right along the outer silhouette where the stream wraps around the mutant
		float row_d = (float(dom_slot) + 0.5) / 4.0;
		vec3 halo_c = texture(palettes, vec2(0.88, row_d)).rgb;
		float hk = vis_rim * clamp(d.x * 1.15 + d.z * 0.65, 0.0, 1.0);
		outc.rgb += halo_c * hk * 0.30;
		outc.a = max(outc.a, hk * 0.44);
	}
	COLOR = outc;
}
