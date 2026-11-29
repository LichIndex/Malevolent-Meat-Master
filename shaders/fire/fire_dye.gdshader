// FireSim 2.0 airborne matter & combustion pass (_air_vp):
//   R = Heat (T)
//   G = Smoke / Soot (S)
//   B = Airborne Droplets / Gel Ropes / Sludge Globs / Mist (M)
//   A = Unburnt Fuel Vapour (F) -- integrated directly, replacing the old separate _fuel_vp!
// Ground pools live in their own dedicated 3:1 perspective _ground_vp pass beneath enemies.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D flow_tex : filter_linear, repeat_disable;
uniform sampler2D tint_tex : filter_nearest, repeat_disable;
uniform sampler2D imp_tex : filter_linear, repeat_disable;
uniform sampler2D hat_tex : filter_linear, repeat_disable;
uniform int active_slot = 0;
uniform vec4 cool4;                 // per second
uniform vec4 soot4;
uniform vec4 smoke_fade4;           // per second
uniform vec4 liquid_fade4;          // per second
uniform vec4 liquid_burn4;
uniform vec4 fall4;                 // cells / s
uniform vec4 pops4;
uniform vec4 blob4;                 // peak liquid each slot's nozzle puts out this frame
uniform vec4 linger4 = vec4(2.0);
uniform vec4 cohesion4 = vec4(0.0);
uniform vec4 rich4 = vec4(0.85);    // fuel vapour output per slot
uniform vec4 vapour_fade4 = vec4(2.2);
uniform float heat_gain = 0.55;
uniform float pilot = 0.62;
uniform float sharp = 0.0;
uniform float flash_mode = 0.0;
uniform float swap_r = -1.0;

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		vec2 v = texture(flow_tex, UV).xy;
		vec4 w_raw = texelFetch(tint_tex, ci, 0);
		float ws = w_raw.x + w_raw.y + w_raw.z + w_raw.w;
		vec4 w = ws > 0.001 ? w_raw / ws : onehot(float(active_slot));
		int dom = w.x >= max(w.y, max(w.z, w.w)) ? 0 : (w.y >= max(w.z, w.w) ? 1 : (w.z >= w.w ? 2 : 3));
		int reg = int(pick4(regime4, dom) + 0.5);

		vec4 obs = texelFetch(mask_tex, ci, 0);
		vec4 prev_adv = texture(scr, (cell - v * dt) / grid);
		float dist_mz = length(cell - muzzle);
		float ramp = clamp((dist_mz * cell_px - 18.0) / 130.0, 0.0, 1.0);
		if (mode == 1) {
			ramp = clamp((length(cell - ring_c) - ring_r0) * cell_px / 60.0, 0.0, 1.0);
		}
		float u_rad_d, u_ang_d, sa_d;
		float env_d = cone_envelope(cell, u_rad_d, u_ang_d, sa_d);
		float fall = dot(w, fall4) * ramp * (1.0 - obs.a * 0.65) * mix(1.0, 0.28, env_d) * (1.0 - 0.58 * stream_p.y);
		float coh = dot(w, cohesion4);
		vec2 m_src = (cell - (v + vec2(0.0, fall)) * dt) / grid;
		float M = texture(scr, m_src).z;
		if (coh > 0.2 && M > 0.02) {
			float m_near = texelFetch(scr, clampc(ivec2(floor(m_src * grid))), 0).z;
			M = mix(M, max(M, m_near * 0.96), coh * 0.68);
		}

		float S = texture(scr, (cell - v * dt + vec2(0.0, 24.0 / cell_px * dt)) / grid).y;
		float F = prev_adv.w;
		float T = prev_adv.x;
		if (sharp > 0.0) {
			vec2 src = cell - v * dt;
			float back = texture(hat_tex, (cell + v * dt) / grid).r;
			float fixed = prev_adv.x + 0.5 * sharp * (texelFetch(scr, ci, 0).x - back);
			ivec2 s0 = clampc(ivec2(floor(src - 0.5)));
			ivec2 s1 = clampc(s0 + ivec2(1));
			float q00 = texelFetch(scr, s0, 0).x;
			float q10 = texelFetch(scr, ivec2(s1.x, s0.y), 0).x;
			float q01 = texelFetch(scr, ivec2(s0.x, s1.y), 0).x;
			float q11 = texelFetch(scr, s1, 0).x;
			T = clamp(fixed, min(min(q00, q10), min(q01, q11)), max(max(q00, q10), max(q01, q11)));
		}

		float cool_mult = 1.0 + 0.52 * flash_mode - 0.22 * stream_p.y;
		float Tc = T * exp(-dot(w, cool4) * cool_mult * dt);
		float out_cool = 1.0;
		float lobe_n = vn(vec2(sa_d * 6.5 + t * 2.1, t * 3.8)) * 0.65 + vn(vec2(sa_d * 14.0 - t * 3.2, 4.7)) * 0.35;
		float reach_lobe = max(reach_cells, 1.0) * mix(0.85 + 0.26 * lobe_n, 0.99 + 0.06 * lobe_n, stream_p.x);
		if (reach_cells > 0.0 && mode == 0) {
			float over_r = max(0.0, dist_mz / reach_lobe - (0.92 + 0.05 * stream_p.x));
			float over_a = firing == 1 ? max(0.0, u_ang_d - (reg == 5 ? 1.18 : 1.10) - 0.18 * stream_p.y - 0.14 * (lobe_n - 0.5)) : 0.0;
			if (over_r > 0.0 || over_a > 0.0) {
				out_cool = exp(-(over_r * reach_cool * 3.0 + over_a * 14.0) * dt);
				Tc *= out_cool;
			}
		}
		S = (S + (T - Tc) * dot(w, soot4)) * exp(-dot(w, smoke_fade4) * (1.0 - 0.38 * stream_p.y) * dt);
		if (reach_cells > 0.0 && mode == 0 && dist_mz > reach_lobe * 1.08) {
			S *= exp(-3.5 * (dist_mz / reach_lobe - 1.08) * dt * 3.5);
		}

		// Integrated Fuel-Vapour Combustion (active across all LIVE tiers!)
		float br_rate = dot(w, burn_rate4);
		float burned = burn_of_slot(F, T, br_rate, reg);
		F = max(0.0, F - burned * dt) * exp(-dot(w, vapour_fade4) * dt);
		float h_gain = reg == 4 ? heat_gain * 1.45 : (reg == 2 ? heat_gain * 1.25 : heat_gain);
		Tc = min(1.15, Tc + burned * h_gain * dt);
		S += burned * dt * dot(w, soot4) * 0.25;
		S *= pow(0.82, obs.a * dt * 60.0);

		// Mid-air multi-fuel collision ignition boost (when un-normalized tint_tex holds >=2 overlapping fuels)
		float max_w = max(max(w_raw.x, w_raw.y), max(w_raw.z, w_raw.w));
		float overlap = clamp((ws - max_w) * 1.6, 0.0, 1.0);
		if (overlap > 0.08 && Tc > 0.12) {
			Tc = min(1.15, Tc + overlap * 0.55 * dt);
		}

		if (reach_cells > 0.0 && mode == 0) {
			float m_over_r = max(0.0, dist_mz / reach_lobe - 0.98);
			float m_over_a = firing == 1 ? max(0.0, u_ang_d - (reg == 5 ? 1.30 : 1.18) - 0.14 * (lobe_n - 0.5)) : 0.0;
			if (m_over_r > 0.0 || m_over_a > 0.0) {
				M *= exp(-(m_over_r * 24.0 + m_over_a * 11.0) * dt);
			}
		}

		// Ballistic rain-out drains airborne M into _ground_vp once droplets hit the road plane
		float road_top = (255.0 + 18.0 * vn(vec2(cell.x * 0.04, 1.7))) / cell_px;
		if (cell.y > road_top && obs.a < 0.4 && M > 0.025) {
			float reach_n = dist_mz / max(reach_cells, 140.0);
			float rain_zone = mode == 1 ? 0.55 : smoothstep(0.14, 0.72, reach_n);
			float down_k = 1.0 + clamp(v.y * cell_px / 180.0, 0.0, 1.8);
			float patch = 0.35 + 0.95 * vn(cell * 0.11 + vec2(t * 0.4, 7.3));
			float rain = clamp(dot(w, fall4) * cell_px / 95.0, 0.0, 2.2) * rain_zone * down_k * patch * dt * 2.4;
			M = max(0.0, M - M * min(rain, 0.80) * 0.72);
		}

		T = min(1.15, Tc + dot(w, liquid_burn4) * M * out_cool * dt);
		M *= exp(-dot(w, liquid_fade4) * (1.0 - 0.45 * stream_p.y) * dt);

		// Stage 2 Tank-Swap colliding ignition wavefront surge
		if (swap_r >= 0.0 && mode == 0 && u_ang_d < 1.25) {
			float sw_band = 1.0 - smoothstep(0.0, 14.0, abs(dist_mz - swap_r));
			if (sw_band > 0.01 && (ws > 0.05 || F > 0.03)) {
				T = min(1.15, T + sw_band * 8.5 * dt);
				S += sw_band * 0.45 * dt;
			}
		}

		// Nozzle stream injection
		vec2 dir;
		float liq_out;
		bool air_only;
		int k = jet_at(cell, dir, liq_out, air_only);
		if (k >= 0 && !air_only) {
			int slot = int(pick4(stripe_slot, k) + 0.5);
			int sreg = int(pick4(regime4, slot) + 0.5);
			float hot_p = sreg == 4 ? 0.80 : (sreg == 2 ? 0.90 : pilot);
			float fade_f = smoothstep(0.0, max(12.0, tongue_feed * 1.15), dist_mz);
			T = max(T, mix(hot_p, hot_p * 0.72, fade_f));
			F = max(F, pick4(rich4, slot));
			float b = pick4(blob4, slot) * liq_out;
			if (b > 0.0) {
				M = max(M, b);
			}
		}

		// Cone-core thermal & vapour envelope
		if (env_d > 0.02) {
			float n_c1 = vn(vec2(sa_d * (reg == 4 ? 14.0 : 7.5) + t * 1.8, dist_mz * 0.075 - t * (reg == 4 ? 16.0 : 8.5)));
			float n_c2 = vn(vec2(sa_d * 16.0 - t * 2.9, dist_mz * 0.14 - t * 13.0));
			float pat = clamp(n_c1 * 0.62 + n_c2 * 0.44, 0.0, 1.0);
			float rib_mask = 1.0;
			if (reg == 4) {
				int nj = fan_half > 0.38 ? 5 : (fan_half > 0.22 ? 3 : 1);
				if (nj > 1) {
					float u_n = clamp(sa_d / max(fan_half * 0.96, 0.03), -1.0, 1.0);
					float jf = (u_n * 0.5 + 0.5) * float(nj);
					float ji = clamp(floor(jf), 0.0, float(nj - 1));
					float ja = -fan_half * 0.82 + (2.0 * fan_half * 0.82) * ji / float(nj - 1);
					float jh = max(0.026, (fan_half * 0.96 / float(nj)) * 0.36);
					rib_mask = 1.0 - smoothstep(jh * 0.38, jh * 1.02, abs(sa_d - ja));
				}
			} else if (reg == 1) {
				int nr = fan_half > 0.34 ? clamp(int(floor(fan_half * 1.96 / 0.28 + 0.5)), 3, 5) : (fan_half > 0.18 ? 2 : 1);
				if (nr > 1) {
					float u_n = clamp(sa_d / max(fan_half * 0.98, 0.03), -1.0, 1.0);
					float rf = (u_n * 0.5 + 0.5) * float(nr);
					float ri = clamp(floor(rf), 0.0, float(nr - 1));
					float rc_a = -fan_half * 0.82 + (2.0 * fan_half * 0.82) * ri / float(nr - 1);
					rc_a += sin(dist_mz * 0.058 - t * 8.6 + ri * 2.3) * (fan_half / float(nr)) * 0.35;
					float rh = max(0.028, (fan_half * 0.98 / float(nr)) * 0.42);
					rib_mask = 0.22 + 0.78 * (1.0 - smoothstep(rh * 0.4, rh * 1.1, abs(sa_d - rc_a)));
				}
			}
			T = max(T, env_d * rib_mask * (0.20 + 0.38 * pat));
			F = max(F, env_d * rib_mask * dot(w, rich4) * (0.38 + 0.44 * pat));
			// Stage 2 Mist aerosol suspension & Lance focal tip-sear pocket
			if (stream_p.y > 0.05) {
				float aer = vn(vec2(cell.x * 0.14 - t * 4.5, cell.y * 0.14 + t * 2.1));
				M = max(M, env_d * stream_p.y * (0.20 + 0.28 * aer));
			}
			if (stream_p.x > 0.05 && u_rad_d > 0.50 && u_rad_d < 1.00 && u_ang_d < 0.88) {
				float sear_z = sin(clamp((u_rad_d - 0.50) / 0.50, 0.0, 1.0) * 3.14159265) * (1.0 - smoothstep(0.45, 0.88, u_ang_d));
				T = max(T, min(1.15, 0.62 + 0.44 * sear_z * stream_p.x));
				F = max(F, 0.58 * sear_z * stream_p.x);
			}
		}
		if (firing == 1 && mode == 0 && u_rad_d > 0.98) {
			F *= exp(-22.0 * (u_rad_d - 0.98) * 4.0 * dt);
		}

		// Burning mutants: flames lick off the dilated burn halo around the creature's silhouette
		if (obs.g > 0.01 && obs.a < 0.5) {
			float n = vn(cell * cell_px * vec2(0.225, 0.15) + vec2(obs.g * 3.7, t * (reg == 3 ? 11.0 : 4.5)));
			float lv = obs.g;
			T = max(T, 0.95 * lv * smoothstep(0.58 - 0.25 * lv, 0.78 - 0.25 * lv, n));
			F = max(F, 0.45 * lv);
		}

		// Fryer Oil (Mist): 2D rounded micro-fireball droplet pops across the spray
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

		// World impulses from _impulse_vp
		vec4 imp = texture(imp_tex, UV);
		if (imp.b > 0.01) {
			T = min(1.2, max(T, imp.b * 0.85) + imp.b * 0.35);
			F = max(F, imp.b * 0.60);
		} else if (imp.b < -0.01) {
			S *= clamp(1.0 + imp.b, 0.0, 1.0);
		}
		if (imp.a > 0.01) {
			M = min(1.2, M + imp.a * 0.75);
		}

		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			if (length(cell - bursts[i].xy) < bursts[i].z) {
				T = max(T, bursts[i].w);
				F = max(F, 0.7 * bursts[i].w);
			}
		}
		outc = vec4(T, S, M, F);
	}
	COLOR = outc;
}
