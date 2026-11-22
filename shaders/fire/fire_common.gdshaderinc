// Live fire (v0.5): shared by the sim passes. The grid covers the arena; one
// cell is cell_px x cell_px game pixels; +y is down. Velocity is in cells per
// second, so the sim runs the same at any frame rate.
// mask: R = mutant body (fire slows hard inside it), G = burning (flames lick
// up off the body), B = burning pool on the ground, A = which tank's fuel (slot).

uniform vec2 grid = vec2(640.0, 360.0);
uniform float cell_px = 2.0;
uniform float dt = 0.0166667;
uniform float t = 0.0;
uniform float reset = 0.0;
// v0.9.83: the flow can run on a coarser grid than the dye: fs = dye cells per flow cell (1 or 2).
// Positions, lengths and speeds stay in dye cells everywhere; only the flow passes' own neighbour
// look-ups (and the spacing of their differences) are in flow cells.
uniform float fs = 1.0;
uniform sampler2D mask_tex : filter_nearest, repeat_disable;

// The nozzle. mode 0 = cone, 1 = ring around the pig (Backdraft Ring).
uniform int firing = 0;
uniform int mode = 0;
uniform vec2 muzzle;            // cells
uniform float aim;
uniform vec2 ring_c;            // cells
uniform float ring_r0 = 12.0;   // cells
uniform float nozzle_r = 2.2;   // cells
uniform float wob = 0.0;
uniform float puff = 1.0;
uniform float lead = 0.0;       // cells: when the trigger goes down the jet shoots out as a column this long, then lets go
// v0.6.9: a wide nozzle fires several tongues fanned across its cone (1 = the single jet)
uniform int tongues = 1;
uniform float tongue_span = 0.0;  // radians: the outer tongues' angle off the aim
uniform float tongue_half = 0.1;  // radians: each tongue's own spread
uniform float tongue_feed = 0.0;  // cells: how far out each tongue is fed (so they part before the air takes over)
uniform float steer_len = 0.0;    // cells: how far past the nozzle each tongue's lane steers the air
uniform float steer_mix = 0.2;    // how hard (per frame, toward the tongue's own speed)
uniform int fan = 0;              // v0.9.22: 1 = a wide cone is one continuous fan (below), not tongues
uniform float flow_k = 0.5;       // fire-style study: 0 = a starter's flow, 1 = the most a late kit pumps
uniform int braid_feed = 0;       // fire-style study: 1 = a multi-fuel fan sprays its fuels as many thin interleaved bands
uniform int fan_style = 0;        // fire-style study: 2/5 = streaks, 3 = rolling gouts (see FireSim.STYLE)
uniform float fan_half = 0.3;     // radians: the fan's half angle (the cone's)
uniform float reach_cells = 0.0;  // cells: heat past the gun's range cools off fast (0 = off)
uniform float reach_cool = 10.0;  // per second, on top of the fuel's own cooling
uniform int n_stripes = 1;      // Gatling Drum: one stripe per firing tank
uniform vec4 stripe_slot = vec4(0.0);
uniform vec4 stripe_speed = vec4(400.0);   // cells / s
uniform vec4 stripe_half = vec4(0.2);      // radians
uniform vec4 bursts[4];         // x, y, radius (cells), strength 0..1
uniform int n_bursts = 0;
uniform vec4 burst_slot = vec4(0.0);

// LIVE ULTRA (v0.7.5): combustion. The nozzle sprays fuel vapour (fire_fuel pass) that burns
// wherever the air is hot enough; the dye pass turns what burns into heat and soot. Both passes
// use burn_of() so they agree on how much burnt.
uniform float combust = 0.0;
uniform float burn_rate = 6.0;    // share of the vapour that burns a second at full heat
uniform float ignite_lo = 0.1;    // heat where vapour starts to catch...
uniform float ignite_hi = 0.4;    // ...and where it burns flat out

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

float pick4(vec4 v, int i) {
	return i == 0 ? v.x : (i == 1 ? v.y : (i == 2 ? v.z : v.w));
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

// v0.6.9: the tongue fan. A cell belongs to the tongue nearest it in angle. Each tongue is fed
// at the nozzle like the single jet; past it (air_only) its lane only steers the air along
// the tongue, softly (dir's length = how hard, falling off to the lane's edge), so the tongues
// spread across the cone and still curl and break up like the single jet.
int tongue_at(vec2 rel, float jet_len, out vec2 dir, out bool core, out bool air_only) {
	float a = atan(rel.y, rel.x) - aim;
	a = mod(a + 3.14159265, 6.2831853) - 3.14159265;
	float stp = 2.0 * tongue_span / float(tongues - 1);
	int j = clamp(int(floor((a + tongue_span) / stp + 0.5)), 0, tongues - 1);
	float ta = -tongue_span + stp * float(j);
	ta += tongue_half * (0.5 * sin(t * 6.3 + float(j) * 2.1) + 0.6 * wob);
	if (fan_style == 1) {
		ta += tongue_half * 1.6 * (vn(vec2(float(j) * 7.3, t * 1.7)) - 0.5);       // braided jets: each wanders on its own
	}
	vec2 d = vec2(cos(aim + ta), sin(aim + ta));
	float along = dot(rel, d);
	float across = dot(rel, vec2(-d.y, d.x));
	float feed = max(jet_len, tongue_feed);
	float wdt = nozzle_r * 0.5 + max(along, 0.0) * tan(tongue_half);
	if (along < -0.5 || abs(across) > wdt || along > max(max(feed, lead), steer_len)) {
		return -1;
	}
	air_only = along > feed;
	int k = j % max(1, n_stripes);
	float kr = clamp(across / wdt, -1.0, 1.0);
	float ang = aim + ta + kr * tongue_half * 0.9;
	dir = vec2(cos(ang), sin(ang));
	if (air_only) {
		// steer hardest down the lane's middle and fade out with distance, so the tongue lets go
		float fade = 1.0 - smoothstep(feed, max(feed + 1.0, steer_len), along);
		dir *= (1.0 - smoothstep(0.4, 1.0, abs(kr))) * fade;
	}
	core = abs(across) <= max(0.6, 2.0 / cell_px);
	return k;
}

// v0.9.22: the fan. A wide cone used to fire 2 to 5 tongues on fixed lanes, which read as prongs. The
// fan feeds the whole sector at once: every cell inside the cone within the feed distance gets fuel,
// blown straight out from the muzzle, with the share across the arc rolling as drifting sheets (value
// noise over angle and time, never a fixed lane) and thinning toward the edges; past the feed the air
// is steered radially and lets go with distance, so the sim's billow takes it from there as one flame.
int fan_at(vec2 rel, float jet_len, out vec2 dir, out bool core, out bool air_only) {
	float a = atan(rel.y, rel.x) - aim;
	a = mod(a + 3.14159265, 6.2831853) - 3.14159265;
	float along = length(rel);
	float feed = max(jet_len, tongue_feed);
	if (along < 0.0 || along > max(max(feed, lead), steer_len)) {
		return -1;
	}
	// the mouth: the nozzle's own width right at the muzzle, opening to the cone
	float edge_r = abs(a) / max(fan_half, 0.02);
	float mouth = nozzle_r * 1.2;
	if (abs(rel.y * cos(aim) - rel.x * sin(aim)) > mouth + max(along, 0.0) * tan(fan_half)) {
		return -1;
	}
	if (edge_r > 1.0 && along > mouth * 2.0) {
		return -1;
	}
	air_only = along > feed;
	// sheets: the fuel share rolls across the arc and along the jet, so the fan is never flat
	float sheet = vn(vec2(a * 4.0 + t * 1.3, along * 0.07 - t * 7.0)) * 0.65 + vn(vec2(a * 9.0 - t * 2.1, along * 0.18 + t * 3.5)) * 0.35;
	sheet = pow(clamp(sheet, 0.0, 1.0), 1.7);
	float edge = 1.0 - smoothstep(0.6, 1.0, edge_r);
	float share = (0.12 + 0.88 * sheet) * (0.25 + 0.75 * edge);
	if (fan_style == 2 || fan_style == 5) {
		// streaks: thin radial filaments that wander slowly across the arc, with real gaps between them
		float lanes = max(6.0, fan_half * 2.0 * 11.0);
		float s1 = vn(vec2(a / max(fan_half, 0.02) * lanes * 0.5 + sin(t * 0.9) * 0.6, along * 0.012 - t * 2.2));
		float s2 = vn(vec2(a / max(fan_half, 0.02) * lanes * 1.3 - t * 0.7, along * 0.03 - t * 5.0));
		sheet = pow(clamp(s1 * 0.7 + s2 * 0.45, 0.0, 1.0), 3.2) * 1.9;
		share = clamp(0.015 + sheet, 0.0, 1.0) * (0.3 + 0.7 * edge);
	} else if (fan_style == 3) {
		// rolling gouts: the fuel leaves in waves that travel outward, each a little off the last
		// more flow: bigger gouts closer together; less: short puffs with gaps
		float ph = along * (0.105 - 0.035 * flow_k) - t * (9.0 + 4.0 * flow_k) + sin(a * 2.0 + t * 0.6) * 1.5;      // (the renderer draws the same wave: fire_render gout)
		float wave = pow(0.5 + 0.5 * sin(ph), 4.0 - 2.0 * flow_k);
		share = clamp((0.22 + 0.16 * flow_k + 1.1 * wave) * (0.35 + 0.65 * sheet), 0.0, 1.0) * (0.25 + 0.75 * edge);
		sheet = wave;
	}
	if (!air_only && along > mouth * 2.0 && h21(floor(rel * 0.5) + floor(t * 30.0)) > share) {
		return -1;                                     // a thinner spray where the sheet is thin
	}
	float ang = aim + clamp(a, -fan_half, fan_half) + wob * 0.3 * fan_half;
	dir = vec2(cos(ang), sin(ang));
	if (air_only) {
		float fade = 1.0 - smoothstep(feed, max(feed + 1.0, steer_len), along);
		dir *= edge * fade * (0.4 + 0.6 * sheet);
	}
	core = along < mouth * 3.0 && abs(a) < fan_half * 0.25;
	float frac = clamp(a / max(fan_half, 0.02), -1.0, 1.0) * 0.5 + 0.5;
	if (braid_feed == 1 && n_stripes > 1) {
		// braided: each fuel sprays as several thin bands that weave across each other, not one wedge
		float reps = max(1.0, floor(fan_half * 2.0 / (float(n_stripes) * 0.26) + 0.5));
		float bands = float(n_stripes) * reps;
		float weave = (vn(vec2(along * 0.018 - t * 1.6, floor(frac * bands) * 3.7 + 11.0)) - 0.5) * 1.1 / bands;
		return int(mod(floor(clamp(frac + weave, 0.0, 0.9999) * bands), float(n_stripes)));
	}
	int k = clamp(int(floor(frac * float(n_stripes))), 0, n_stripes - 1);
	return k;
}

// Where the nozzle is feeding fuel this frame. Returns the stripe (0..3) or -1;
// dir = the direction it blasts; core = true in the middle of the jet (liquid goes there);
// air_only = true in the opening column past the nozzle, which only gets the air moving.
int jet_at(vec2 cell, out vec2 dir, out bool core, out bool air_only) {
	dir = vec2(0.0);
	core = false;
	air_only = false;
	if (firing == 0) {
		return -1;
	}
	float vmax = max(max(stripe_speed.x, stripe_speed.y), max(stripe_speed.z, stripe_speed.w));
	float jet_len = max(3.0, vmax * dt * 1.3) + 1.0;
	if (mode == 1) {
		// Backdraft Ring: spokes of flame burst outward from a ring around the pig, turning slowly
		vec2 rel = cell - ring_c;
		float r = length(rel);
		if (r < ring_r0 || r > ring_r0 + min(jet_len, 8.0 / cell_px * 2.0)) {
			return -1;
		}
		float ang = atan(rel.y, rel.x);
		float turn = fract(ang / 6.2831853 + t * 0.12);
		if (fract(turn * 10.0) > 0.38) {
			return -1;
		}
		int k = clamp(int(floor(turn * float(n_stripes))), 0, n_stripes - 1);
		float sw = wob * pick4(stripe_half, k) * 0.5;
		dir = vec2(cos(ang + sw), sin(ang + sw));
		core = h21(floor(cell * 0.5) + floor(t * 20.0)) < 0.04;    // a little liquid: the ring sprays all round
		return k;
	}
	vec2 rel = cell - muzzle;
	if (fan == 1) {
		return fan_at(rel, jet_len, dir, core, air_only);
	}
	if (tongues > 1) {
		return tongue_at(rel, jet_len, dir, core, air_only);
	}
	vec2 d = vec2(cos(aim), sin(aim));
	float along = dot(rel, d);
	float across = dot(rel, vec2(-d.y, d.x));
	float hmax = max(max(stripe_half.x, stripe_half.y), max(stripe_half.z, stripe_half.w));
	float wdt = nozzle_r + clamp(along, 0.0, jet_len * 2.0) * tan(hmax) * 0.6;
	air_only = along > jet_len;
	if (along < -0.5 || along > max(jet_len, lead) || abs(across) > wdt) {
		return -1;
	}
	float kr = clamp(across / wdt, -1.0, 1.0);
	int k = clamp(int(floor((kr * 0.5 + 0.5) * float(n_stripes))), 0, n_stripes - 1);
	float hh = pick4(stripe_half, k);
	float ang = aim + kr * hh * 0.9 + wob * hh;
	dir = vec2(cos(ang), sin(ang));
	core = abs(across) <= max(0.6, 2.0 / cell_px);
	return k;
}
