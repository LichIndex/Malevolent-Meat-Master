// Live fire: shared definitions and per-fuel physical nozzle regimes.
// Regimes (per tank slot in regime4):
//   0 = Grease (Rendered Lard): billowing convective lobes, heavy curl & soot
//   1 = Gel    (Swamp Napalm): discrete whipping viscoelastic ropes, heavy pooling
//   2 = Slag   (Thermite Slurry): focused ballistic molten-metal streams
//   3 = Plasma (Ion Gel): snapping angular cold-plasma filaments
//   4 = Jet    (Rocket Hooch): separated supersonic blowtorch plumes with Mach diamonds
//   5 = Sludge (Rad Syrup): heavy negative-buoyancy radioactive pour
//   6 = Mist   (Fryer Oil): broken atomized boiling droplet clusters

uniform vec2 grid = vec2(640.0, 360.0);
uniform float cell_px = 2.0;
uniform float dt = 0.0166667;
uniform float t = 0.0;
uniform float reset = 0.0;
uniform float fs = 1.0;
uniform sampler2D mask_tex : filter_nearest, repeat_disable;

uniform int firing = 0;
uniform int mode = 0;
uniform vec2 muzzle;            // cells
uniform float aim;
uniform vec2 ring_c;            // cells
uniform float ring_r0 = 12.0;   // cells
uniform float nozzle_r = 2.2;   // cells
uniform float wob = 0.0;
uniform float puff = 1.0;
uniform float lead = 0.0;
uniform int tongues = 1;
uniform float tongue_span = 0.0;
uniform float tongue_half = 0.1;
uniform float tongue_feed = 0.0;
uniform float steer_len = 0.0;
uniform float steer_mix = 0.2;
uniform int fan = 0;
uniform float flow_k = 0.5;
uniform int braid_feed = 0;
uniform int fan_style = 0;
uniform float fan_half = 0.3;
uniform float reach_cells = 0.0;
uniform float reach_cool = 10.0;
uniform int n_stripes = 1;
uniform vec4 stripe_slot = vec4(0.0);
uniform vec4 stripe_speed = vec4(400.0);
uniform vec4 stripe_half = vec4(0.2);
uniform vec4 regime4 = vec4(0.0);
uniform vec4 burn_rate4 = vec4(5.0);
uniform vec4 bursts[4];
uniform int n_bursts = 0;
uniform vec4 burst_slot = vec4(0.0);

uniform float combust = 0.0;
uniform float burn_rate = 5.0;
uniform float ignite_lo = 0.1;
uniform float ignite_hi = 0.4;

float pick4(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
}

float burn_of_slot(float F, float T, float br, int reg) {
	if (combust < 0.5) {
		return 0.0;
	}
	float lo = (reg == 4 || reg == 3) ? 0.04 : (reg == 6 ? 0.08 : ignite_lo);
	float hi = (reg == 4) ? 0.24 : ((reg == 1 || reg == 5) ? 0.52 : ignite_hi);
	return br * F * smoothstep(lo, hi, T);
}

float burn_of(float F, float T) {
	return combust > 0.5 ? burn_rate * F * smoothstep(ignite_lo, ignite_hi, T) : 0.0;
}

ivec2 clampc(ivec2 c) {
	return clamp(c, ivec2(0), ivec2(grid) - 1);
}

ivec2 fclamp(ivec2 c) {
	return clamp(c, ivec2(0), ivec2(grid / fs) - 1);
}

bool in_flow(ivec2 c) {
	return c.x >= 0 && c.y >= 0 && c.x < int(grid.x / fs) && c.y < int(grid.y / fs);
}

bool in_grid(ivec2 c) {
	return c.x >= 0 && c.y >= 0 && c.x < int(grid.x) && c.y < int(grid.y);
}

vec4 onehot(float slot) {
	int s = int(slot + 0.5);
	return vec4(s == 0 ? 1.0 : 0.0, s == 1 ? 1.0 : 0.0, s == 2 ? 1.0 : 0.0, s == 3 ? 1.0 : 0.0);
}

float h21(vec2 p) {
	p = fract(p * vec2(443.897, 441.423));
	p += dot(p, p.yx + 19.19);
	return fract((p.x + p.y) * p.x);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}

int pick_stripe(float frac, float along, float cone_h) {
	if (n_stripes <= 1) {
		return 0;
	}
	if (braid_feed == 1) {
		float reps = max(1.0, floor(cone_h * 2.0 / (float(n_stripes) * 0.24) + 0.5));
		float bands = float(n_stripes) * reps;
		float weave = (vn(vec2(along * 0.02 - t * 1.8, floor(frac * bands) * 3.7 + 11.0)) - 0.5) * 1.1 / bands;
		return int(mod(floor(clamp(frac + weave, 0.0, 0.9999) * bands), float(n_stripes)));
	}
	return clamp(int(floor(clamp(frac, 0.0, 0.9999) * float(n_stripes))), 0, n_stripes - 1);
}

int jet_at(vec2 cell, out vec2 dir, out float liq_out, out bool air_only) {
	dir = vec2(0.0);
	liq_out = 0.0;
	air_only = false;
	if (firing == 0) {
		return -1;
	}
	float vmax = max(max(stripe_speed.x, stripe_speed.y), max(stripe_speed.z, stripe_speed.w));
	float jet_len = max(3.5, vmax * dt * 1.35) + 1.0;

	if (mode == 1) {
		vec2 rel = cell - ring_c;
		float r = length(rel);
		if (r < ring_r0 || r > ring_r0 + min(jet_len, 16.0 / cell_px)) {
			return -1;
		}
		float ang = atan(rel.y, rel.x);
		float turn = fract(ang / 6.2831853 + t * 0.12);
		if (fract(turn * 10.0) > 0.40) {
			return -1;
		}
		int k = clamp(int(floor(turn * float(n_stripes))), 0, n_stripes - 1);
		float sw = wob * pick4(stripe_half, k) * 0.5;
		dir = vec2(cos(ang + sw), sin(ang + sw));
		liq_out = h21(floor(cell * 0.5) + floor(t * 20.0)) < 0.12 ? 0.7 : 0.0;
		return k;
	}

	vec2 rel = cell - muzzle;
	vec2 aim_d = vec2(cos(aim), sin(aim));
	float along_ax = dot(rel, aim_d);
	float across_ax = dot(rel, vec2(-aim_d.y, aim_d.x));
	if (along_ax < -1.0) {
		return -1;
	}
	float r_dist = length(rel);
	float a = atan(rel.y, rel.x) - aim;
	a = mod(a + 3.14159265, 6.2831853) - 3.14159265;

	float base_h = fan == 1 ? fan_half : max(fan_half * 0.85, pick4(stripe_half, 0));
	float frac0 = clamp(a / max(base_h, 0.03), -1.0, 1.0) * 0.5 + 0.5;
	int k = pick_stripe(frac0, r_dist, base_h);
	int slot = int(pick4(stripe_slot, k) + 0.5);
	int reg = int(pick4(regime4, slot) + 0.5);

	float reach = max(reach_cells, 140.0);
	// Compact throat right at the barrel (11 cells = 22 px so tint/pilot checks at +20 px always hit,
	// while letting multi-plume Jet & ropy Gel streams split cleanly right past the barrel!)
	float mouth_len = 11.5;
	float mouth_w = nozzle_r * 1.25 + max(along_ax, 0.0) * tan(min(base_h, 0.32));
	if (along_ax >= -0.5 && along_ax <= mouth_len && abs(across_ax) <= mouth_w) {
		float u_m = clamp(a / max(base_h, 0.04), -1.0, 1.0);
		float ang_m = aim + u_m * min(base_h, 0.35) * 0.9 + wob * 0.15 * base_h;
		dir = vec2(cos(ang_m), sin(ang_m));
		air_only = false;
		liq_out = (reg == 1 || reg == 5) ? 0.95 : ((reg == 0 || reg == 2 || reg == 6) ? 0.60 : 0.0);
		return k;
	}

	float cone_h = base_h;
	float feed = max(jet_len, tongue_feed);
	float steer = steer_len;
	if (reg == 0) {
		// GREASE (Lard): full cone, rolling convective billows
		cone_h = base_h * 1.0;
		feed = max(jet_len, reach * (0.20 + 0.05 * flow_k));
		steer = reach * 0.34;
	} else if (reg == 1) {
		// GEL (Napalm): discrete whipping viscoelastic ropes that part cleanly across the cone
		cone_h = base_h * 0.98;
		feed = max(jet_len, reach * 0.25);
		steer = reach * 0.36;
	} else if (reg == 2) {
		// SLAG (Thermite): focused high-speed molten-iron streams
		cone_h = base_h * (fan == 1 ? 0.74 : 0.62);
		feed = max(jet_len, reach * 0.24);
		steer = reach * 0.66;
	} else if (reg == 3) {
		// PLASMA (Ion): jagged electric channels across the cone
		cone_h = base_h * 1.02;
		feed = max(jet_len, reach * 0.24);
		steer = reach * 0.44;
	} else if (reg == 4) {
		// JET (Rocket Hooch): distinct supersonic afterburner plumes (1 on narrow, 3 on wide cones)
		cone_h = base_h * (fan == 1 ? 0.82 : 0.55);
		feed = max(jet_len, reach * 0.28);
		steer = reach * 0.76;
	} else if (reg == 5) {
		// SLUDGE (Rad Syrup): heavy slumping radioactive pour (short throw -> bends down into pools!)
		cone_h = base_h * 0.88;
		feed = max(jet_len, reach * 0.19);
		steer = reach * 0.24;
	} else {
		// MIST (Fryer Oil): wide broken aerosol clusters
		cone_h = base_h * 1.06;
		feed = max(jet_len, reach * 0.22);
		steer = reach * 0.36;
	}

	float max_r = max(max(feed, lead), steer);
	if (r_dist > max_r) {
		return -1;
	}
	float env_w = nozzle_r * 1.3 + r_dist * tan(max(cone_h, 0.04));
	if (abs(across_ax) > env_w && abs(a) > cone_h * 1.06) {
		return -1;
	}

	air_only = r_dist > max(feed, lead * 0.50);
	float edge_r = abs(a) / max(cone_h, 0.03);
	float edge_keep = 1.0 - smoothstep(0.75, 1.05, edge_r);
	float share = 1.0;
	float steer_w = 1.0;
	float ang_out = aim + clamp(a, -cone_h, cone_h);

	if (reg == 0) {
		// GREASE: rolling convective gouts with pockets of cooler soot between billows
		float ph = r_dist * (0.10 - 0.025 * flow_k) - t * (8.5 + 3.5 * flow_k) + sin(a * 3.0 + t * 1.1) * 1.5;
		float wave = pow(0.5 + 0.5 * sin(ph), 2.8 - 0.8 * flow_k);
		float billow = vn(vec2(a * 5.5 + t * 1.4, r_dist * 0.065 - t * 6.5));
		share = clamp((0.18 + 0.90 * wave) * (0.35 + 0.80 * billow), 0.0, 1.0) * (0.35 + 0.65 * edge_keep);
		ang_out += wob * 0.28 * cone_h + (billow - 0.5) * 0.12;
		liq_out = wave > 0.60 ? 0.65 : 0.15;
		steer_w = 0.52 * (0.35 + 0.65 * wave);
	} else if (reg == 1) {
		// GEL (Napalm): 3..4 distinct whipping viscoelastic gel ropes with real air gaps between them!
		int n_ropes = fan == 1 ? clamp(int(floor(cone_h * 2.0 / 0.34 + 0.5)), 3, 4) : 1;
		float u_norm = clamp(a / max(cone_h, 0.03), -1.0, 1.0);
		float rope_f = (u_norm * 0.5 + 0.5) * float(n_ropes);
		float r_idx = clamp(floor(rope_f), 0.0, float(n_ropes - 1));
		float r_center = n_ropes == 1 ? 0.0 : (-cone_h * 0.82 + (2.0 * cone_h * 0.82) * r_idx / float(n_ropes - 1));
		float whip = sin(r_dist * 0.062 - t * 8.6 + r_idx * 2.3) * (n_ropes == 1 ? 0.08 : (cone_h / float(n_ropes)) * 0.42);
		whip += wob * 0.26 * cone_h;
		float rope_a = r_center + whip;
		float half_rope = n_ropes == 1 ? max(0.05, cone_h * 0.42) : max(0.028, (cone_h / float(n_ropes)) * (0.28 + 0.08 * flow_k));
		float da = abs(a - rope_a);
		if (da > half_rope * 1.15) {
			return -1;
		}
		float core_k = 1.0 - smoothstep(half_rope * 0.3, half_rope * 1.1, da);
		float glob = 0.5 + 0.5 * sin(r_dist * 0.14 - t * 11.5 + r_idx * 1.9);
		share = clamp(core_k * (0.62 + 0.45 * glob), 0.0, 1.0);
		ang_out = aim + rope_a + 0.09 * clamp(r_dist / max(reach, 1.0), 0.0, 1.0);
		liq_out = clamp(core_k * (0.78 + 0.32 * glob), 0.0, 1.0);
		steer_w = 0.68 * core_k;
	} else if (reg == 2) {
		// SLAG (Thermite): needle-sharp ballistic molten lances (1 on narrow, 3 on wide cones)
		int n_lances = fan == 1 ? 3 : 1;
		float lance_a = a;
		float core_k = edge_keep;
		if (n_lances > 1) {
			float u_norm = clamp(a / max(cone_h, 0.03), -1.0, 1.0);
			float lf = (u_norm * 0.5 + 0.5) * float(n_lances);
			float li = clamp(floor(lf), 0.0, float(n_lances - 1));
			float lc = -cone_h * 0.80 + (2.0 * cone_h * 0.80) * li / float(n_lances - 1);
			float lh = max(0.028, (cone_h / float(n_lances)) * 0.34);
			float da = abs(a - lc);
			if (da > lh * 1.15) {
				return -1;
			}
			lance_a = lc + (a - lc) * 0.35;
			core_k = 1.0 - smoothstep(lh * 0.35, lh * 1.1, da);
		}
		float streak = vn(vec2(a * 18.0, r_dist * 0.09 - t * 24.0));
		share = clamp(core_k * (0.58 + 0.60 * streak), 0.0, 1.0);
		ang_out = aim + lance_a + wob * 0.06 * cone_h;
		liq_out = streak > 0.52 ? 0.85 : 0.20;
		steer_w = 1.2 * core_k;
	} else if (reg == 3) {
		// PLASMA (Ion): snapping jagged plasma filaments with dark gaps between arcs
		float tq = floor(t * 18.0);
		float lanes = max(5.0, cone_h * 2.0 * 10.0);
		float u_norm = a / max(cone_h, 0.03);
		float jag = (vn(vec2(r_dist * 0.09, tq * 3.7 + floor(u_norm * 3.0) * 5.1)) - 0.5) * 0.65;
		float rdg = 1.0 - abs(vn(vec2(u_norm * lanes * 0.55 + jag, r_dist * 0.04 - t * 12.0)) * 2.0 - 1.0);
		float web = pow(clamp(rdg, 0.0, 1.0), 2.2);
		share = clamp((0.12 + 1.05 * web) * (0.35 + 0.65 * edge_keep), 0.0, 1.0);
		ang_out = aim + a + jag * 0.20 * cone_h;
		liq_out = 0.0;
		steer_w = 0.72 * (0.25 + 0.75 * web);
	} else if (reg == 4) {
		// JET (Rocket Hooch): 1 supersonic plume on narrow cones, 3 razor-separated rocket plumes on wide cones!
		int n_jets = fan == 1 ? 3 : 1;
		float jet_a = 0.0;
		float core_k = 1.0;
		if (n_jets > 1) {
			float u_norm = clamp(a / max(cone_h, 0.03), -1.0, 1.0);
			float jf = (u_norm * 0.5 + 0.5) * float(n_jets);
			float ji = clamp(floor(jf), 0.0, float(n_jets - 1));
			jet_a = -cone_h * 0.78 + (2.0 * cone_h * 0.78) * ji / float(n_jets - 1);
			float jh = max(0.024, (cone_h / float(n_jets)) * 0.27);
			float da = abs(a - jet_a);
			if (da > jh * 1.1) {
				return -1;
			}
			core_k = 1.0 - smoothstep(jh * 0.35, jh * 1.05, da);
			ang_out = aim + jet_a + (a - jet_a) * 0.22;
		} else {
			float jh = max(0.034, cone_h * 0.55);
			if (abs(a) > jh * 1.15) {
				return -1;
			}
			core_k = 1.0 - smoothstep(jh * 0.4, jh * 1.1, abs(a));
			ang_out = aim + a * 0.45 + wob * 0.04 * cone_h;
		}
		share = clamp(0.65 + 0.45 * core_k, 0.0, 1.0);
		liq_out = 0.0;
		steer_w = 1.45 * core_k;
	} else if (reg == 5) {
		// SLUDGE (Rad Syrup): heavy globs that slump downward into glowing pools
		float pulse = pow(0.5 + 0.5 * sin(r_dist * 0.09 - t * 7.2 + sin(a * 4.0) * 1.4), 2.3);
		float clump = vn(vec2(a * 6.0, r_dist * 0.06 - t * 5.2));
		// Suppress top half of wide fans past short distance so sludge visibly pours downward, never upward!
		float droop_cut = a < -0.10 ? (1.0 - smoothstep(22.0, 68.0, r_dist) * clamp(-a / max(cone_h, 0.1), 0.0, 0.85)) : 1.0;
		share = clamp((0.20 + 0.88 * pulse) * (0.35 + 0.80 * clump) * droop_cut, 0.0, 1.0) * (0.35 + 0.65 * edge_keep);
		ang_out = aim + a * 0.82 + 0.18 * clamp(r_dist / max(reach * 0.65, 1.0), 0.0, 1.0);
		liq_out = clamp(0.60 + 0.40 * pulse * clump, 0.0, 1.0);
		steer_w = 0.42 * droop_cut;
	} else {
		// MIST (Fryer Oil): broken aerosol droplet puffs (not a solid wall!)
		float mist1 = vn(vec2(a * 10.0 + t * 2.4, r_dist * 0.12 - t * 11.5));
		float mist2 = vn(vec2(a * 20.0 - t * 3.8, r_dist * 0.22 - t * 17.0));
		float cloud = pow(clamp(mist1 * 0.65 + mist2 * 0.5, 0.0, 1.0), 2.1);
		share = clamp((0.14 + 1.05 * cloud) * (0.35 + 0.65 * edge_keep), 0.0, 1.0);
		ang_out = aim + a + (mist1 - 0.5) * 0.18 + wob * 0.22 * cone_h;
		liq_out = h21(floor(rel * 0.5) + floor(t * 36.0)) > 0.38 ? (0.55 + 0.45 * cloud) : 0.08;
		steer_w = 0.58 * (0.3 + 0.7 * cloud);
	}

	if (!air_only && r_dist > mouth_len * 1.15 && h21(floor(rel * 0.5) + floor(t * 30.0)) > share) {
		return -1;
	}
	dir = vec2(cos(ang_out), sin(ang_out));
	if (air_only) {
		float fade = 1.0 - smoothstep(feed, max(feed + 1.0, steer), r_dist);
		dir *= clamp(edge_keep * fade * steer_w, 0.0, 1.45);
	}
	return k;
}
