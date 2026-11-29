// FireSim 2.0 pass 1: velocity advection, buoyancy/gravity, curl turbulence, vorticity confinement,
// semi-permeable sprite-normal stream splitting (~40% wrap + Karman wake eddies, ~60% through-flow),
// active energy-shield bow-shock deflection, nozzle jet injection, and _impulse_vp world kicks.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D dye_tex : filter_linear, repeat_disable;
uniform sampler2D tint_tex : filter_linear, repeat_disable;
uniform sampler2D imp_tex : filter_linear, repeat_disable;
uniform int active_slot = 0;
uniform vec4 buoy4;      // cells / s^2 per unit heat
uniform vec4 weight4;    // cells / s^2 per unit liquid
uniform vec4 vort4;
uniform vec4 noise4;     // cells / s^2
uniform vec4 drag4;      // per second
uniform vec4 pops4 = vec4(0.0);
uniform float half_vort = 1.0;

vec2 V(ivec2 c) {
	return texelFetch(scr, fclamp(c), 0).xy;
}

float W(ivec2 c) {
	return 0.5 * ((V(c + ivec2(1, 0)).y - V(c - ivec2(1, 0)).y) - (V(c + ivec2(0, 1)).x - V(c - ivec2(0, 1)).x));
}

vec2 curl_noise(vec2 px, float time) {
	vec2 r = vec2(0.0);
	vec4 m[6] = vec4[6](
		vec4(0.97, 0.24, 28.0, 2.1), vec4(-0.45, 0.89, 40.0, 3.3), vec4(0.62, -0.78, 56.0, 1.7),
		vec4(-0.92, -0.39, 80.0, 2.6), vec4(0.21, 0.98, 110.0, 3.8), vec4(-0.71, 0.70, 150.0, 1.9));
	for (int i = 0; i < 6; i++) {
		vec2 k = m[i].xy * (6.2831853 / m[i].z);
		float c = cos(dot(k, px) + m[i].w * time + float(i) * 1.37) / 6.0;
		r += vec2(c * m[i].y, -c * m[i].x);
	}
	return r;
}

void fragment() {
	vec2 cell = UV * grid;
	ivec2 ci = ivec2(floor(cell));
	vec4 outc = vec4(0.0);
	if (reset < 0.5) {
		ivec2 fi = ivec2(floor(cell / fs));
		vec2 v0 = V(fi);
		vec2 v = texture(scr, (cell - v0 * dt) / grid).xy;
		float p = texelFetch(scr, fi, 0).z;
		vec4 d = texture(dye_tex, UV);
		vec4 w = texture(tint_tex, UV);
		float ws = w.x + w.y + w.z + w.w;
		w = ws > 0.001 ? w / ws : onehot(float(active_slot));

		// Cone-stream momentum vs spill buoyancy/gravity
		float u_rad_c, u_ang_c, sa_c;
		float in_cone = cone_envelope(cell, u_rad_c, u_ang_c, sa_c);
		float grav_free = mix(1.0, 0.24, in_cone);
		v.y += (-dot(w, buoy4) * d.x + dot(w, weight4) * d.z) * grav_free * dt;

		float calm = mode == 0 ? clamp(length(cell - muzzle) * cell_px / 130.0, 0.2, 1.0) : 1.0;
		float turb_scale = mix(1.0, 0.56, in_cone);
		v += curl_noise(cell * cell_px, t) * dot(w, noise4) * calm * turb_scale * clamp(d.x * 1.4 + d.z * 0.6, 0.0, 1.0) * dt;

		// Vorticity confinement
		float wc = W(fi);
		float gx = 0.5 * (abs(W(fi + ivec2(1, 0))) - abs(W(fi - ivec2(1, 0))));
		float gy = 0.5 * (abs(W(fi + ivec2(0, 1))) - abs(W(fi - ivec2(0, 1))));
		float gl = length(vec2(gx, gy)) + 1e-5;
		v += dot(w, vort4) * calm * 0.5 * half_vort * vec2(gy / gl * wc, -gx / gl * wc) * (dt * 60.0);

		// Fryer Oil droplet micro-pops
		float pp = dot(w, pops4);
		if (pp > 0.0 && d.z > 0.12 && length(cell - muzzle) * cell_px > 64.0) {
			vec2 pg = floor(cell * 0.22);
			float h_pop = h21(pg + floor(t * 24.0) * 1.73);
			if (h_pop < 0.032 * pp) {
				vec2 pc = (pg + 0.5) / 0.22;
				vec2 prel = cell - pc;
				float pr = length(prel);
				if (pr > 0.2 && pr < 4.2) {
					vec2 kick_d = prel / pr;
					vec2 aim_v = vec2(cos(aim), sin(aim));
					kick_d = normalize(kick_d + aim_v * 0.55);
					v += kick_d * (115.0 / cell_px) * (1.0 - pr / 4.2);
				}
			}
		}

		// Nozzle stream injection (injected BEFORE obstacle wake deflection so stream splits around close mutants!)
		int subs = fs > 1.5 ? 4 : 1;
		for (int q = 0; q < subs; q++) {
			vec2 sc = subs == 1 ? cell : cell + vec2(float(q % 2) - 0.5, float(q / 2) - 0.5);
			vec2 dir;
			float liq_out;
			bool air_only;
			int k = jet_at(sc, dir, liq_out, air_only);
			if (k >= 0) {
				float share = 1.0 / float(subs - q);
				if (air_only) {
					float s = length(dir);
					if (s > 0.001) {
						v = mix(v, (dir / s) * pick4(stripe_speed, k) * puff, clamp(steer_mix * s, 0.0, 0.65));
					}
				} else {
					v = mix(v, dir * pick4(stripe_speed, k) * puff, subs == 1 ? 1.0 : max(share, 0.5));
				}
			}
		}

		// World impulses from _impulse_vp (reactions, blasts, swap wavefronts, footsteps)
		vec2 imp_v = texture(imp_tex, UV).xy;
		if (length(imp_v) > 0.1) {
			v += imp_v * min(1.0, dt * 18.0);
		}
		for (int i = 0; i < 4; i++) {
			if (i >= n_bursts) {
				break;
			}
			vec2 rel = cell - bursts[i].xy;
			float r = length(rel);
			if (r < bursts[i].z && r > 0.5) {
				v = mix(v, rel / r * bursts[i].z * 9.0, bursts[i].w * 0.6);
			}
		}

		v *= exp(-dot(w, drag4) * dt);
		if (firing == 1 && mode == 0 && u_rad_c > 0.86) {
			float end_drag = smoothstep(0.86, 1.12, u_rad_c) * 16.0;
			v *= exp(-end_drag * dt);
		}

		// Semi-permeable silhouette normal deflection (~40% tangential split + Karman wake eddies, ~60% through-flow)
		// and active shield bubble bow-shock deflection (~75% tangential slide)!
		vec4 obs_c = texelFetch(mask_tex, ci, 0);
		float o_w = texelFetch(mask_tex, clampc(ci - ivec2(2, 0)), 0).a;
		float o_e = texelFetch(mask_tex, clampc(ci + ivec2(2, 0)), 0).a;
		float o_n = texelFetch(mask_tex, clampc(ci - ivec2(0, 2)), 0).a;
		float o_s = texelFetch(mask_tex, clampc(ci + ivec2(0, 2)), 0).a;
		vec2 grad_a = vec2(o_w - o_e, o_n - o_s); // points outward from solid silhouette
		float gl_a = length(grad_a);
		float spd = length(v);

		if (obs_c.r > 0.60 && spd > 4.0) {
			// Active energy shield rim: crisp bow-shock tangential slide (~75% deflection)
			float s_w = texelFetch(mask_tex, clampc(ci - ivec2(2, 0)), 0).r;
			float s_e = texelFetch(mask_tex, clampc(ci + ivec2(2, 0)), 0).r;
			float s_n = texelFetch(mask_tex, clampc(ci - ivec2(0, 2)), 0).r;
			float s_s = texelFetch(mask_tex, clampc(ci + ivec2(0, 2)), 0).r;
			vec2 sn = vec2(s_w - s_e, s_n - s_s);
			vec2 nrm = length(sn) > 0.05 ? normalize(sn) : (gl_a > 0.05 ? grad_a / gl_a : vec2(-1.0, 0.0));
			float into = dot(v, -nrm);
			if (into > 0.0) {
				vec2 tang = vec2(-nrm.y, nrm.x);
				float side_sign = dot(v, tang) >= 0.0 ? 1.0 : -1.0;
				vec2 v_slide = tang * side_sign * spd * 1.08 + nrm * spd * 0.18;
				v = mix(v, v_slide, 0.76);
			}
		} else if (gl_a > 0.08 && spd > 4.0) {
			vec2 nrm = grad_a / gl_a;
			float into = dot(v, -nrm);
			if (into > 0.0) {
				// Upstream edge of mutant: split ~42% tangentially around shoulders/legs, let ~58% pierce through
				vec2 tang = vec2(-nrm.y, nrm.x);
				float side_sign = dot(v, tang) >= 0.0 ? 1.0 : (cell.y < muzzle.y ? -1.0 : 1.0);
				vec2 v_wrap = tang * side_sign * spd * 1.05 + nrm * spd * 0.14;
				v = mix(v, v_wrap, 0.42 * clamp(gl_a * 1.2, 0.0, 1.0));
			} else {
				// Downstream lee edge behind mutant: shed alternating Karman vortex eddies!
				vec2 perp = vec2(-v.y, v.x) / spd;
				float eddy = sin(t * 15.0 + cell.y * 0.16 + cell.x * 0.07);
				v += perp * eddy * spd * 0.34 * clamp(gl_a, 0.0, 1.0) * min(1.0, dt * 30.0);
			}
		}
		if (obs_c.a > 0.5) {
			// Gentle drag inside body interior (~62% speed kept so flames still traverse through to rear pack)
			v *= pow(0.58, obs_c.a * dt * 22.0);
		}

		outc = vec4(v, p * 0.9, 0.0);
	}
	COLOR = outc;
}
