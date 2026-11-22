// Live fire: draws the sim (heat, smoke, liquid, puddles) in each fuel's
// colours, mixed by which tank's fuel is in each cell. Pixel-crisp: hard
// palette bands, dithered smoke. Premultiplied: smoke and liquid hide what
// is behind them, flame adds light.
// LIVE ULTRA (v0.7.5, detail = 1): the sim is read smoothly and drawn at 1 game pixel, with
// fine flickering licks, so the flame's edges are finer than the sim's 2 x 2 cells.
shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform vec2 grid = vec2(640.0, 360.0);
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform sampler2D palettes : filter_nearest, repeat_disable;   // one row per tank slot, coolest -> hottest
uniform vec4 smoke4[4];
uniform vec4 gel4[4];
uniform vec4 gel_hot4[4];
uniform vec4 opacity4 = vec4(1.0);
uniform vec4 crackle4 = vec4(0.0);
uniform vec4 core4 = vec4(0.0);        // v0.9.4: a white-hot core in the hottest flame (Thermite)
uniform float blend_pow = 6.0;         // v0.9.4: how crisply fuels part where they meet (6 = the v0.5 look)
uniform float seam = 0.0;              // v0.9.4: a flickering seam where two fuels meet
uniform int active_slot = 0;
uniform float detail = 0.0;
uniform sampler2D dye_lin : filter_linear, repeat_disable;
// v0.9.15 (LIVE ULTRA): the torch root, the tonal range and lit smoke
uniform vec2 torch_pos = vec2(-1000.0);   // the nozzle, in sim cells
uniform vec2 torch_dir = vec2(1.0, 0.0);
uniform float torch_len = 0.0;            // cells: how far from the nozzle the root glows white-hot (0 = off)
uniform float torch_half = 0.3;           // the root cone's half angle (radians)
uniform float tone = 0.0;                 // 0 = the v0.7.5 look; 1 = deeper reds at the edges, brighter inside
uniform float smoke_lit = 0.0;            // how much the fire's own light colours the smoke
uniform float smoke_dark = 1.0;           // the smoke's colour, scaled
uniform sampler2D light_tex : filter_linear, repeat_disable;
// v0.9.19 (LIVE ULTRA): the flame core, a drawn torch shape along the aim for the first part of the
// range, blended into the sim's heat so the jet leaves the gun as one flame (the sim fed each tongue a
// thin line for the first ~80 px and the billow took over past it)
uniform float core_len = 0.0;             // cells: how far the core reaches (0 = off)
uniform float core_half = 0.2;            // radians: the core cone's half angle
uniform float core_gain = 1.0;            // how hot the core reads (1 = the palette's top at its spine)
// v0.9.19 (E2): soot: heat with no fuel vapour left in it is burnt-out and reads darker orange, so the
// body of the flame has structure that moves with the flow (fresh vapour burns bright)
uniform sampler2D fuel_tex : filter_linear, repeat_disable;
uniform float soot = 0.0;
uniform float lick = 0.0;                 // fire-style study: 1 = licks and veins drawn into a wide fan
uniform float lick_half = 0.5;
uniform float gout = 0.0;                  // fire-style study: 1 = the licks swell and thin with the gouts rolling out (the sim's own wave)
uniform float sim_t = 0.0;
uniform float front_r = -1.0;              // cells: how far the new fuel has got since a tank swap (-1 = no swap under way)
uniform float front_gain = 0.0;
uniform int react_kind = 0;                // the old fuel's reaction where the new fuel overruns it: 1 specks, 2 arcs, 3 flare, 4 flash, 5 glow
uniform vec3 react_col = vec3(1.0);
uniform int old_slot = 0;
uniform vec4 rx[8];                        // reactions going off: x, y (cells), radius (cells), age 0..1
uniform float rx_kind[8];
uniform vec3 rx_col[8];
uniform float react_t = 9.0;               // seconds since the new fuel lit
uniform vec4 lick_lag = vec4(0.0);          // how far the aim has turned since fire now at 1/3, 2/3, 3/3 and 4/3 of the range left the gun (radians)
uniform int lane_n = 1;                    // how many fuels are firing, and which tank slots
uniform vec4 lane_slots = vec4(0.0);
uniform float lane_fuel = 0.0;             // fire-style study: 1 = where fuels mix, each lick shows one of them (woven tongues, not confetti)
// v0.9.82: detail that rides the flow (ride_tex: per cell, how far back its fire was when each of two
// layers began; see fire_detail.gdshader), and the flame shaded as a body (relief)
uniform sampler2D ride_tex : filter_linear, repeat_disable;
uniform float ride = 0.0;
uniform vec2 ride_w = vec2(1.0, 0.0);
uniform float relief = 0.0;
uniform float flow_k = 0.5;                // fire-style study: 0 = a starter's flow, 1 = the most a late kit pumps
uniform float lick_reach = 220.0;        // cells: the gun's range                 // 0 = off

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

// fire-style study: what a reaction looks like. 1 specks (Spatter, Breach, Hot oil), 2 arcs (Static jolt),
// 3 flare (Burn-off), 4 flash (Flashover), 5 glow (Fallout). rgb = its colour, a = how much of it here.
vec4 react_look(int kind, vec3 col, vec2 cell, float r) {
	if (kind == 1) {
		return vec4(mix(col, vec3(1.0), 0.5), step(0.88, fl_hash(floor(cell * 0.5) + floor(TIME * 24.0) * 7.0)) * 1.5);
	} else if (kind == 2) {
		float rdg = 1.0 - abs(fl_noise(cell * 0.085 + floor(TIME * 18.0) * vec2(3.1, -1.7)) * 2.0 - 1.0);
		return vec4(mix(col, vec3(1.0), 0.65), smoothstep(0.90, 0.985, rdg) * 1.7);
	} else if (kind == 3) {
		return vec4(mix(col, vec3(1.0, 0.95, 0.75), 0.55), 0.75 + 0.25 * sin(TIME * 30.0 + cell.x * 0.3));
	} else if (kind == 4) {
		return vec4(1.0, 0.97, 0.9, 1.3);
	}
	if (kind == 6) {                                            // tar: dark sticky gobs
		return vec4(vec3(0.10, 0.06, 0.04), step(0.55, fl_noise(cell * 0.16 + vec2(0.0, -TIME * 1.5))) * 1.2);
	} else if (kind == 8) {                                     // thermal shock: a white crack with arcs in it
		float rdg = 1.0 - abs(fl_noise(cell * 0.06 + floor(TIME * 14.0) * vec2(2.3, 1.9)) * 2.0 - 1.0);
		return vec4(mix(vec3(1.0), col, 0.25 * rdg), 0.55 + smoothstep(0.85, 0.98, rdg) * 1.2);
	}
	return vec4(col, 0.5 + 0.5 * sin(TIME * 16.0 - r * 0.2));
}

// fire-style study: a reaction's shape. rel = cells from the mutant, R = its size (cells), age 0..1.
//   1 Spatter: droplets thrown out in a ring       7 Breach: a shower of sparks straight up
//   9 Hot oil: popping bubbles                     2 Static jolt: a bolt down onto it, forks at the foot
//   3 Burn-off: a tall tongue of flame             4 Flashover: a flash, then a shock ring racing out
//   5 Fallout: slow ripples                        6 Tar: dark gobs running down
//  10 Inferno: a wide toothed ring of fire         8 Thermal shock: a white cross crack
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

vec4 look(int s, float T, float S, float M, float L, vec2 cell, vec3 lit, float root, float sooty) {
	float sa = clamp(S * smoke4[s].a * 1.6, 0.0, 0.66);
	float lvl = sa * 3.0;
	sa = (floor(lvl) + step(bayer4(cell), fract(lvl))) / 3.0;
	// v0.9.15: darker smoke, lit from below by the fire near it (the glow pass), in bands
	vec3 sc = smoke4[s].rgb * smoke_dark;
	float lq = floor(clamp(dot(lit, vec3(0.333)) * smoke_lit, 0.0, 1.0) * 3.0 + 0.5) / 3.0;
	sc = sc * (1.0 + lq * 0.8);          // a touch brighter where the fire lights it (its own colour; never a glow of its own)
	vec3 col = sc * sa;
	float a = sa;
	float liq = max(M, L * 0.8);
	float ga = step(0.2, liq) * 0.95;
	vec3 gc = mix(gel4[s].rgb, gel_hot4[s].rgb, clamp(T * 1.3, 0.0, 1.0));
	col = gc * ga + col * (1.0 - ga);
	a = ga + a * (1.0 - ga);
	float lo = 0.14;
	if (T > lo) {
		float tt = clamp((T - lo) / (1.0 - lo), 0.0, 0.999);
		// v0.9.15 tone: the edges sit deeper in the palette's reds, the inside climbs to its yellows
		tt = mix(tt, pow(tt, 1.3), tone);
		vec3 fc = texture(palettes, vec2(tt, (float(s) + 0.5) / 4.0)).rgb;
		// the hottest band climbs toward white (a spine down the jet), the coolest edge drops toward ember-red
		fc = mix(fc, vec3(1.0, 0.97, 0.86), tone * 0.55 * smoothstep(0.86, 1.0, tt));
		fc = mix(fc, fc * vec3(0.72, 0.42, 0.3), tone * (1.0 - smoothstep(0.0, 0.16, tt)));
		// v0.9.19 soot: the burnt-out middle of the body drops toward a darker orange, in a band
		fc = mix(fc, fc * vec3(0.7, 0.5, 0.38), sooty * (1.0 - smoothstep(0.55, 0.9, tt)) * smoothstep(0.05, 0.3, tt));
		col += fc * opacity4[s];
	}
	float co = max(core4[s], root);
	if (co > 0.0 && T > 0.5) {
		float k = clamp((T - 0.5) / 0.35, 0.0, 1.0) * co;
		col = mix(col, vec3(1.0, 0.99, 0.96) * 1.6, clamp(k, 0.0, 1.0));
	}
	float cr = crackle4[s];
	if (cr > 0.0 && T > 0.3) {
		float tq = floor(TIME * 15.0);
		float n = fl_noise(cell * 0.11 + vec2(tq * 7.13, tq * 3.71));
		float n2 = fl_noise(cell * 0.23 + vec2(tq * 1.7, -tq * 5.3));
		float ln = step(0.5, 1.0 - smoothstep(0.0, 0.035, abs(n - 0.5) + abs(n2 - 0.5) * 0.35));
		col += vec3(0.75, 0.95, 1.0) * ln * cr * smoothstep(0.3, 0.6, T) * 1.4;
	}
	return vec4(col, a);
}

void fragment() {
	vec4 d = texture(TEXTURE, UV);
	vec2 cell = floor(UV * grid);
	if (detail > 0.5) {
		d = texture(dye_lin, UV);
		cell = floor(UV * grid * 2.0);
		float n = fl_noise(cell * vec2(0.21, 0.15) + vec2(0.0, TIME * 7.0));
		d.x = clamp(d.x * (0.8 + 0.42 * n), 0.0, 1.0);
	}
	vec2 simc = UV * grid;
	if (relief > 0.0 && d.x > 0.08) {
		// the heat read as a height: the side of each billow that faces the gun (and a little, the sky) is
		// lit hotter, the far side falls a band cooler, so the body reads as rolls of flame, not a flat sheet
		vec2 px = 1.5 / grid;
		vec2 g = vec2(texture(dye_lin, UV + vec2(px.x, 0.0)).x - texture(dye_lin, UV - vec2(px.x, 0.0)).x,
				texture(dye_lin, UV + vec2(0.0, px.y)).x - texture(dye_lin, UV - vec2(0.0, px.y)).x);
		vec2 tg = torch_pos - simc;
		vec2 ldir = normalize(tg / max(length(tg), 1.0) + vec2(0.0, -0.45));
		float sh = clamp(dot(-g, ldir) * 1.6, -0.22, 0.22);
		d.x = clamp(d.x + relief * sh * smoothstep(0.08, 0.3, d.x), 0.0, 1.0);
	}
	if (ride > 0.0 && d.x > 0.03) {
		// fine detail looked up where this fire came from, so it travels, stretches and curls with the flow
		vec4 o = texture(ride_tex, UV);
		vec2 pa = simc + o.xy;
		vec2 pb = simc + o.zw + vec2(37.0, 91.0);
		float na = fl_noise(pa * 0.1) * 0.6 + fl_noise(pa * 0.26) * 0.4;
		float nb = fl_noise(pb * 0.1) * 0.6 + fl_noise(pb * 0.26) * 0.4;
		float rn = na * ride_w.x + nb * ride_w.y;
		// (two layers part-blended are flatter than one: stretch the middle back out)
		rn = clamp(0.5 + (rn - 0.5) * (1.0 + 0.6 * (1.0 - abs(ride_w.x - ride_w.y))), 0.0, 1.0);
		float far = smoothstep(6.0, 26.0, length(simc - torch_pos));
		d.x = clamp(d.x * mix(1.0, 0.46 + 1.08 * rn, min(ride, 1.0) * far), 0.0, 1.0);
	}
	float lane_id = 0.0;
	float lane_on = 0.0;
	if (lick > 0.0 && d.x > 0.03) {
		// licks: tongues of flame as noise stretched along the rays from the nozzle and travelling outward;
		// between them the heat is cut back, so the fan reads as many flames with darker veins, not one sheet
		vec2 relk = (UV * grid) - torch_pos;
		float rr = length(relk);
		float aa = atan(relk.y, relk.x) - atan(torch_dir.y, torch_dir.x);
		// fire further out left the gun earlier, when the aim was elsewhere: the licks trail a swing like the fire does
		float lg = clamp(rr / max(lick_reach, 1.0), 0.0, 1.33) * 3.0;
		float lag = lg < 1.0 ? mix(0.0, lick_lag.x, lg) : (lg < 2.0 ? mix(lick_lag.x, lick_lag.y, lg - 1.0) : (lg < 3.0 ? mix(lick_lag.y, lick_lag.z, lg - 2.0) : mix(lick_lag.z, lick_lag.w, lg - 3.0)));
		aa = mod(aa + lag + 3.14159265, 6.2831853) - 3.14159265;
		float lanes = max(5.0, lick_half * 2.0 * 8.0);
		float u = aa / max(lick_half, 0.05);
		float bend = (fl_noise(vec2(rr * 0.022 - TIME * 1.4, u * 2.0)) - 0.5) * 2.4;      // the tongues curl as they go out
		float k1 = fl_noise(vec2(u * lanes * 0.5 + bend, rr * 0.014 - TIME * (2.4 + 1.6 * flow_k)));
		float k2 = fl_noise(vec2(u * lanes * 1.3 - bend * 0.6, rr * 0.045 - TIME * 7.0));
		float k = clamp(k1 * 0.72 + k2 * 0.42, 0.0, 1.0);
		// more flow: fatter tongues, shallower veins, a longer whole root; less: thin and wispy
		float tongue = smoothstep(0.36 - 0.12 * flow_k, 0.72 - 0.12 * flow_k, k);
		// the lanes the woven fuels ride: ragged at the edges and shifting along their length, so they break up like flame, not ribbon
		float xl = u * lanes * 0.5 + bend + (fl_noise(vec2(rr * 0.06 - TIME * 5.0, u * 9.0)) - 0.5) * 0.55 + (fl_noise(floor(UV * grid) * 0.21 + vec2(0.0, TIME * 2.0)) - 0.5) * 0.4;
		float crest = 0.5;
		if (gout > 0.0) {
			float ph = rr * (0.105 - 0.035 * flow_k) - sim_t * (9.0 + 4.0 * flow_k) + sin(aa * 2.0 + sim_t * 0.6) * 1.5;
			crest = pow(0.5 + 0.5 * sin(ph), 2.0);
			tongue = clamp(tongue * (0.75 + 0.5 * crest) + 0.35 * crest * crest, 0.0, 1.0);
		}
		if (lane_fuel > 0.0) {
			// woven fuels: a dark seam where one fuel's lick meets the next
			float edge = abs(fract(xl) - 0.5) * 2.0;
			tongue *= 1.0 - 0.45 * smoothstep(0.62, 1.0, edge);
		}
		float near = 1.0 - smoothstep(8.0, 22.0 + 26.0 * flow_k, rr);
		lane_id = floor(xl);
		lane_id += floor(fl_noise(vec2(lane_id * 5.3, rr * 0.007 - TIME * 0.8)) * 1.6);       // a lick changes fuel now and then along its length
		// liquid fire (pools, thrown blobs, fire running on the ground) keeps the fuel it really is
		lane_on = step(abs(u), 1.25) * (1.0 - smoothstep(lick_reach * 0.92, lick_reach * 1.05, rr)) * (1.0 - smoothstep(0.05, 0.2, max(d.z, d.w)));          // the root stays whole
		float out_r = clamp(rr / max(lick_reach, 1.0), 0.0, 1.3);
		if (lick < 1.5) {
			float keep = mix(0.58 + 0.10 * flow_k + 0.46 * tongue, 1.0, near);
			d.x = clamp(d.x * keep + 0.16 * tongue * step(0.25, d.x), 0.0, 1.0);
			// white-hot only at the root and down a thin spine: the body keeps its fuel's colour at any flow
			float hot = max(near, (1.0 - smoothstep(0.0, 0.10, abs(u))) * (1.0 - smoothstep(0.10 + 0.15 * flow_k, 0.25 + 0.30 * flow_k, out_r)));
			d.x = mix(d.x * 0.95, d.x, hot);
			if (gout > 0.0) {
				d.x = clamp(d.x * mix(0.92 + 0.26 * crest, 1.0, near), 0.0, 1.0);
			}
		} else {
			// one big flame: hottest down the spine and near the gun, cooling to the rim and the tips;
			// the licks only bite where it has cooled, so the body stays whole and the edge is ragged
			float spine = 1.0 - pow(clamp(abs(u), 0.0, 1.0), 1.6) * 0.62;
			float len = 1.0 - smoothstep(0.20 + 0.20 * flow_k, 0.95 + 0.15 * flow_k, out_r) * (0.65 - 0.15 * flow_k);
			float body = spine * len;
			float rim = smoothstep(0.75, 0.35, body);
			float keep = mix(1.0, 0.30 + 0.85 * tongue, rim * (1.0 - near));
			d.x = clamp(d.x * (0.34 + 0.95 * body) * keep + (0.06 + 0.16 * flow_k) * (1.0 - rim) * step(0.2, d.x), 0.0, 1.0);
			float hot6 = max(near, (1.0 - smoothstep(0.0, 0.16, abs(u))) * (1.0 - smoothstep(0.20 + 0.20 * flow_k, 0.40 + 0.35 * flow_k, out_r)));
			d.x = mix(d.x * 0.84, d.x, hot6);
		}
	}
	// a tank swap: the new fuel leaves as one strong gout, and its front lights up as it runs out
	float zone = 0.0;
	float rr_f = length((UV * grid) - torch_pos);
	if (front_r >= 0.0) {
		float fb = 1.0 - smoothstep(0.0, 22.0, abs(rr_f - front_r + 10.0));
		d.x = clamp(d.x + 0.12 * fb * front_gain * step(0.06, d.x), 0.0, 1.0);
		zone = smoothstep(front_r - 14.0, front_r + 2.0, rr_f) * (1.0 - smoothstep(front_r + 34.0, front_r + 80.0, rr_f)) * front_gain;
	}
	vec4 w = texture(tint_tex, UV);
	float ws = w.x + w.y + w.z + w.w;
	if (ws < 0.001) {
		w = vec4(active_slot == 0 ? 1.0 : 0.0, active_slot == 1 ? 1.0 : 0.0, active_slot == 2 ? 1.0 : 0.0, active_slot == 3 ? 1.0 : 0.0);
		ws = 1.0;
	}
	// pixel-crisp: each patch of fire shows its main fuel, with only a thin blend where fuels meet
	// (v0.9.4: on LIVE HIGH and ULTRA a softer blend, and a seam that flickers where two meet)
	vec4 w0 = w / ws;
	if (lane_fuel > 0.0 && lane_on > 0.0 && d.x > 0.12) {
		// each lick takes one of the fuels mixed here (by its share), so mixed fire reads as woven tongues
		int li = int(mod(lane_id, float(max(lane_n, 1))));
		float sl = li == 0 ? lane_slots.x : (li == 1 ? lane_slots.y : (li == 2 ? lane_slots.z : lane_slots.w));
		vec4 one = sl < 0.5 ? vec4(1.0, 0.0, 0.0, 0.0) : (sl < 1.5 ? vec4(0.0, 1.0, 0.0, 0.0) : (sl < 2.5 ? vec4(0.0, 0.0, 1.0, 0.0) : vec4(0.0, 0.0, 0.0, 1.0)));
		w0 = mix(w0, one, 0.95 * lane_on * lane_fuel);
	}
	w = pow(w0, vec4(blend_pow));
	w /= max(0.0001, w.x + w.y + w.z + w.w);
	float meet = 0.0;
	if (seam > 0.0) {
		vec4 s4 = w0;
		float m1 = max(max(s4.x, s4.y), max(s4.z, s4.w));
		float sum2 = s4.x + s4.y + s4.z + s4.w - m1;
		meet = clamp(4.0 * m1 * sum2 - 0.55, 0.0, 1.0) * seam;
		meet *= 0.6 + 0.4 * sin(TIME * 28.0 + cell.x * 0.35 + cell.y * 0.2);
	}
	// v0.9.19: the flame core: hottest down its spine, cooler to the edges, the edges licking outward
	// and the whole fading along its length into the sim's own heat (max, so the hand-off is seamless)
	if (core_len > 0.0) {
		vec2 relc = (UV * grid) - torch_pos;
		float along = dot(relc, torch_dir);
		float side = relc.x * torch_dir.y - relc.y * torch_dir.x;
		if (along > -3.0 && along < core_len) {
			float u = clamp(along / core_len, 0.0, 1.0);
			float wdt = 2.5 + max(along, 0.0) * tan(core_half);
			// licks: noise travelling outward along the jet, a different lane each side, displaces the edge
			float lane = side > 0.0 ? 7.0 : 19.0;
			float n1 = fl_noise(vec2(along * 0.10 - TIME * 9.0, lane + along * 0.02));
			float n2 = fl_noise(vec2(along * 0.27 - TIME * 14.0, lane * 1.7));
			wdt *= 0.78 + 0.34 * n1 + 0.16 * n2;
			float across = clamp(1.0 - abs(side) / max(wdt, 0.5), 0.0, 1.0);
			float fade = 1.0 - smoothstep(0.5, 1.0, u);
			float flick = 0.9 + 0.1 * sin(TIME * 27.0 + along * 0.3);
			float coreT = pow(across, 1.15) * fade * flick * core_gain;
			// the first cells out of the nozzle are the torch's throat: always the full flame
			coreT = max(coreT, (along < 4.0 && abs(side) < 2.0) ? 0.8 : 0.0);
			d.x = max(d.x, coreT);
		}
	}
	vec4 outc = vec4(0.0);
	if (d.x > 0.02 || d.y > 0.02 || d.z > 0.1 || d.w > 0.1) {
		vec3 lit = smoke_lit > 0.0 ? texture(light_tex, UV).rgb : vec3(0.0);
		// v0.9.15: the torch root: within torch_len of the nozzle, inside the cone, the flame runs white-hot,
		// fading out along its length (a flicker rides it), so the jet leaves the gun as a torch, not a line
		float root = 0.0;
		if (torch_len > 0.0) {
			vec2 rel = (UV * grid) - torch_pos;
			float along = dot(rel, torch_dir);
			float side = abs(rel.x * torch_dir.y - rel.y * torch_dir.x);
			if (along > -4.0 && along < torch_len) {
				// v0.9.19: a thin white spine (it was the whole root cone, which read as a white blob once the core drew the cone)
				float spine_w = core_len > 0.0 ? (1.5 + along * tan(torch_half) * 0.3) : (6.0 + along * tan(torch_half));
				float cone = side < spine_w ? 1.0 : 0.0;
				float fade = 1.0 - smoothstep(torch_len * 0.35, torch_len, along);
				float flick = 0.8 + 0.2 * sin(TIME * 31.0 + along * 0.25);
				root = cone * fade * flick * 0.7;
			}
		}
		float sooty = 0.0;
		if (soot > 0.0 && d.x > 0.14) {
			float vap = texture(fuel_tex, UV).r;
			float n3 = fl_noise(cell * vec2(0.09, 0.13) + vec2(-TIME * 3.0, TIME * 1.1));
			sooty = clamp((1.0 - vap * 6.0) * soot, 0.0, 1.0) * (0.55 + 0.45 * n3);
			sooty = floor(sooty * 3.0 + 0.5) / 3.0;
		}
		for (int s = 0; s < 4; s++) {
			float ww = w[s];
			if (ww > 0.02) {
				outc += look(s, d.x, d.y, d.z, d.w, cell, lit, root, sooty) * ww;
			}
		}
		if (meet > 0.0 && d.x > 0.2) {
			outc.rgb += vec3(1.0, 0.95, 0.8) * meet * clamp(d.x, 0.0, 1.0) * 0.7;
		}
	}
	// reactions going off on mutants (and where they jump to): each has its own shape and colour, so they
	// tell apart at a glance; drawn over the fire in the fuel's colour (not added as white)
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
	COLOR = outc;
}
