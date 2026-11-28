// Live fire pass 1: move the air (velocity carries itself), then push it: hot
// gas rises, liquid drags it down, swirls are kept alive (vorticity
// confinement), turbulence, drag, mutants slow it hard, the nozzle, oil-mist
// micro-pops, and blasts push fire in. Physics numbers are per tank slot,
// mixed by which fuel is in each cell.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/fire/fire_common.gdshaderinc"

uniform sampler2D scr : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D dye_tex : filter_linear, repeat_disable;
uniform sampler2D tint_tex : filter_linear, repeat_disable;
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

		// Inside the pressurized gameplay cone stream, forward jet momentum dominates over buoyancy/gravity
		// so the core plume tracks the cone, then rises/falls freely as it spills outside the lines!
		float u_rad_c, u_ang_c, sa_c;
		float in_cone = cone_envelope(cell, u_rad_c, u_ang_c, sa_c);
		float grav_free = mix(1.0, 0.24, in_cone);
		v.y += (-dot(w, buoy4) * d.x + dot(w, weight4) * (d.z + d.w * 0.25)) * grav_free * dt;

		float calm = mode == 0 ? clamp(length(cell - muzzle) * cell_px / 130.0, 0.2, 1.0) : 1.0;
		float turb_scale = mix(1.0, 0.58, in_cone);
		v += curl_noise(cell * cell_px, t) * dot(w, noise4) * calm * turb_scale * clamp(d.x * 1.4 + d.z * 0.6, 0.0, 1.0) * dt;

		// Vorticity confinement keeps Lard/Ion swirls crisp while Hooch/Thermite stay laminar
		float wc = W(fi);
		float gx = 0.5 * (abs(W(fi + ivec2(1, 0))) - abs(W(fi - ivec2(1, 0))));
		float gy = 0.5 * (abs(W(fi + ivec2(0, 1))) - abs(W(fi - ivec2(0, 1))));
		float gl = length(vec2(gx, gy)) + 1e-5;
		v += dot(w, vort4) * calm * 0.5 * half_vort * vec2(gy / gl * wc, -gx / gl * wc) * (dt * 60.0);

		// Fryer Oil droplet micro-pops kick outward velocity pockets once clear of the barrel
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
					// Bias forward along aim so pops never blow backward onto the pig
					vec2 aim_v = vec2(cos(aim), sin(aim));
					kick_d = normalize(kick_d + aim_v * 0.55);
					v += kick_d * (115.0 / cell_px) * (1.0 - pr / 4.2);
				}
			}
		}

		v *= exp(-dot(w, drag4) * dt);
		// Decelerate nozzle jet past ~88% of cone range so plumes billow and curl out around the cone arc
		// instead of blasting 40% past the actual damage range!
		if (firing == 1 && mode == 0 && u_rad_c > 0.86) {
			float end_drag = smoothstep(0.86, 1.12, u_rad_c) * 16.0;
			v *= exp(-end_drag * dt);
		}
		float sol = texelFetch(mask_tex, ci, 0).r;
		v *= pow(0.12, sol * dt * 60.0);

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
		outc = vec4(v, p * 0.9, 0.0);
	}
	COLOR = outc;
}
