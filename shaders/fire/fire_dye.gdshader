// Live fire dye pass: carry heat, smoke, airborne liquid, and ground pools.
// Channels: R = heat, G = smoke, B = airborne liquid/gel/sludge/droplets, A = ground pools.
// Each tank slot's physical regime controls combustion speed, surface-tension cohesion,
// 2D ballistic rain-out onto the road, viscous puddle creep, and micro-detonation pops.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_linear, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform int active_slot = 0;
uniform float ground_drop = 35.0;   // nozzle height above pig's feet, cells
uniform vec4 cool4;                 // per second
uniform vec4 soot4;
uniform vec4 smoke_fade4;           // per second
uniform vec4 liquid_fade4;          // per second
uniform vec4 liquid_burn4;
uniform vec4 fall4;                 // cells / s
uniform vec4 pops4;
uniform vec4 blob4;                 // peak liquid each slot's nozzle puts out this frame
uniform vec4 linger4 = vec4(2.0);   // ground pool duration multiplier per slot
uniform vec4 cohesion4 = vec4(0.0); // surface-tension clumping of airborne/ground liquid
uniform sampler2D fuel_tex : filter_nearest, repeat_disable;
uniform float heat_gain = 0.5;
uniform float pilot = 0.6;
uniform sampler2D hat_tex : filter_linear, repeat_disable;
uniform float sharp = 0.0;

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		vec2 v = texture(flow_tex, UV).xy;
		vec4 w = texelFetch(tint_tex, ci, 0);
		float ws = w.x + w.y + w.z + w.w;
		w = ws > 0.001 ? w / ws : onehot(float(active_slot));
		int dom = w.x >= max(w.y, max(w.z, w.w)) ? 0 : (w.y >= max(w.z, w.w) ? 1 : (w.z >= w.w ? 2 : 3));
		int reg = int(pick4(regime4, dom) + 0.5);

		vec4 mk = texelFetch(mask_tex, ci, 0);
		vec4 a = texture(scr, (cell - v * dt) / grid);
		float dist_mz = length(cell - muzzle);
		float ramp = clamp((dist_mz * cell_px - 18.0) / 130.0, 0.0, 1.0);
		if (mode == 1) {
			ramp = clamp((length(cell - ring_c) - ring_r0) * cell_px / 60.0, 0.0, 1.0);
		}
		float fall = dot(w, fall4) * ramp * (1.0 - mk.r);
		float coh = dot(w, cohesion4);
		vec2 m_src = (cell - (v + vec2(0.0, fall)) * dt) / grid;
		float M = texture(scr, m_src).z;
		// Surface-tension cohesion keeps Napalm/Rad/Slag globs chunky instead of diffusing into a grey fog
		if (coh > 0.2 && M > 0.02) {
			float m_near = texelFetch(scr, clampc(ivec2(floor(m_src * grid))), 0).z;
			M = mix(M, max(M, m_near * 0.96), coh * 0.65);
		}

		// Ground pools (L): viscous pools (Gel, Sludge, Grease) slowly creep across neighbouring cells
		float L = texelFetch(scr, ci, 0).w;
		if (coh > 0.35) {
			float l_nb = 0.25 * (
				texelFetch(scr, clampc(ci + ivec2(1, 0)), 0).w +
				texelFetch(scr, clampc(ci - ivec2(1, 0)), 0).w +
				texelFetch(scr, clampc(ci + ivec2(0, 1)), 0).w +
				texelFetch(scr, clampc(ci - ivec2(0, 1)), 0).w);
			if (l_nb > 0.18 || L > 0.04) {
				L = mix(L, max(L * 0.92, l_nb), coh * 2.2 * dt);
			}
		}

		float S = texture(scr, (cell - v * dt + vec2(0.0, 24.0 / cell_px * dt)) / grid).y;
		float T = a.x;
		if (sharp > 0.0) {
			vec2 src = cell - v * dt;
			float back = texture(hat_tex, (cell + v * dt) / grid).r;
			float fixed = a.x + 0.5 * sharp * (texelFetch(scr, ci, 0).x - back);
			ivec2 s0 = clampc(ivec2(floor(src - 0.5)));
			ivec2 s1 = clampc(s0 + ivec2(1));
			float q00 = texelFetch(scr, s0, 0).x;
			float q10 = texelFetch(scr, ivec2(s1.x, s0.y), 0).x;
			float q01 = texelFetch(scr, ivec2(s0.x, s1.y), 0).x;
			float q11 = texelFetch(scr, s1, 0).x;
			T = clamp(fixed, min(min(q00, q10), min(q01, q11)), max(max(q00, q10), max(q01, q11)));
		}

		float Tc = T * exp(-dot(w, cool4) * dt);
		if (reach_cells > 0.0 && mode == 0 && dist_mz > reach_cells) {
			Tc *= exp(-reach_cool * dt);
		}
		S = (S + (T - Tc) * dot(w, soot4)) * exp(-dot(w, smoke_fade4) * dt);

		// Per-slot combustion
		float vap = combust > 0.5 ? texelFetch(fuel_tex, ci, 0).r : 0.0;
		float br = burn_of_slot(vap, T, dot(w, burn_rate4), reg);
		float h_gain = reg == 4 ? heat_gain * 1.45 : (reg == 2 ? heat_gain * 1.25 : heat_gain);
		Tc = min(1.0, Tc + br * h_gain * dt);
		S += br * dt * dot(w, soot4) * 0.25;
		S *= pow(0.8, mk.r * dt * 60.0);

		T = min(1.0, Tc + dot(w, liquid_burn4) * (M + L * 0.55) * dt);
		M *= exp(-dot(w, liquid_fade4) * dt);
		float lng = max(0.25, combust > 0.5 ? dot(w, linger4) : 1.0);
		L *= exp(-dot(w, liquid_fade4) * 0.5 * dt / lng);

		// 2D Stochastic Ballistic Rain-Out onto the road (replaces the old 1D horizontal line artifact!):
		// Liquid drops out smoothly across a natural 2D footprint on the arena floor.
		float road_top = (255.0 + 18.0 * vn(vec2(cell.x * 0.04, 1.7))) / cell_px;
		bool on_road = cell.y > road_top && mk.r < 0.4;
		if (on_road && M > 0.025) {
			float reach_n = dist_mz / max(reach_cells, 140.0);
			float rain_zone = mode == 1 ? 0.55 : smoothstep(0.14, 0.72, reach_n);
			// Heavy falling velocity (Rad Syrup / Napalm / Lard droplets arcing down) increases landing rate
			float down_k = 1.0 + clamp(v.y * cell_px / 180.0, 0.0, 1.8);
			float patch = 0.35 + 0.95 * vn(cell * 0.11 + vec2(t * 0.4, 7.3));
			float rain = clamp(dot(w, fall4) * cell_px / 95.0, 0.0, 2.2) * rain_zone * down_k * patch * dt * 2.6;
			if (rain > 0.001) {
				float deposit = min(M, M * min(rain, 0.85));
				L = min(1.5, L + deposit * 0.88);
				M -= deposit * 0.75;
			}
		}

		// Nozzle injection
		vec2 dir;
		float liq_out;
		bool air_only;
		int k = jet_at(cell, dir, liq_out, air_only);
		if (k >= 0 && !air_only) {
			int slot = int(pick4(stripe_slot, k) + 0.5);
			int sreg = int(pick4(regime4, slot) + 0.5);
			float hot_p = combust > 0.5 ? (sreg == 4 ? 0.78 : (sreg == 2 ? 0.88 : pilot)) : 1.0;
			float fade_f = smoothstep(0.0, max(12.0, tongue_feed * 1.15), dist_mz);
			T = max(T, mix(hot_p, hot_p * 0.76, fade_f));
			float b = pick4(blob4, slot) * liq_out;
			if (b > 0.0) {
				M = max(M, b);
			}
		}

		// Burning mutants: regime-flavoured flames licking off bodies
		if (mk.g > 0.01 && mk.r < 0.5) {
			float n = vn(cell * cell_px * vec2(0.225, 0.15) + vec2(mk.g * 3.7, t * (reg == 3 ? 11.0 : 4.5)));
			float lv = mk.g;
			T = max(T, 0.95 * lv * smoothstep(0.60 - 0.25 * lv, 0.79 - 0.25 * lv, n));
		}
		// Explicit ground hazards (Toxic clouds, Hot Plate pools, etc.)
		if (mk.b > 0.01) {
			L = max(L, 0.5 * mk.b);
		}
		// Ground pool combustion: isotropic 2D flickering tongues (no vertical comb teeth!),
		// steady Cherenkov luminescence on Rad Syrup (5), and white-hot glow on Thermite Slag (2)
		if (L > 0.08 && mk.r < 0.5) {
			float pl = clamp(L, 0.0, 1.0);
			if (reg == 5) {
				float pulse = 0.72 + 0.28 * sin(length(cell - muzzle) * 0.25 - t * 6.5);
				T = max(T, 0.68 * pl * pulse);
			} else if (reg == 2) {
				T = max(T, 0.84 * pl * (0.8 + 0.2 * vn(cell * 0.25 + vec2(t * 3.0, 0.0))));
			} else if (combust > 0.5) {
				float pn = vn(cell * cell_px * vec2(0.16, 0.16) + vec2(pl * 2.1, t * (reg == 1 ? 3.2 : 5.2)));
				T = max(T, 0.88 * pl * smoothstep(0.54 - 0.22 * pl, 0.76 - 0.22 * pl, pn));
			}
		}

		// Fryer Oil (Mist): 2D rounded micro-fireball droplet pops across the spray!
		float pp = dot(w, pops4);
		if (pp > 0.0 && M > 0.08) {
			vec2 pg = floor(cell * 0.22);
			float h_pop = h21(pg + floor(t * 24.0) * 1.73);
			if (h_pop < 0.042 * pp) {
				vec2 pc = (pg + 0.5) / 0.22;
				float pr = length(cell - pc);
				float pop_heat = 1.0 - smoothstep(1.2, 3.8, pr);
				T = max(T, pop_heat);
				S = min(1.0, S + pop_heat * 0.16);
			}
		}

		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			if (length(cell - bursts[i].xy) < bursts[i].z) {
				T = max(T, bursts[i].w);
			}
		}
		outc = vec4(T, S, M, L);
	}
	COLOR = outc;
}
