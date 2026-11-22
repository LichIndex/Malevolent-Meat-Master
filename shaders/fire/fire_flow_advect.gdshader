// Live fire pass 1: move the air (velocity carries itself), then push it: hot
// gas rises, liquid drags it down, swirls are kept alive (vorticity
// confinement), turbulence, drag, mutants slow it hard, the nozzle and any
// blasts push new fire in. Physics numbers are per tank slot, mixed by which
// fuel is in each cell.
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
uniform float half_vort = 1.0;   // v0.9.83: the swirl push, scaled (tuned up on a half-size flow grid, which smooths swirls away faster)

vec2 V(ivec2 c) {
	return texelFetch(scr, fclamp(c), 0).xy;
}

// (the swirl across one flow cell, not per dye cell: the push that keeps swirls alive is the swirl times
// the cell size, so on a coarser flow grid the two cancel)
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
		ivec2 fi = ivec2(floor(cell / fs));          // this cell, counted in flow cells
		vec2 v0 = V(fi);
		vec2 v = texture(scr, (cell - v0 * dt) / grid).xy;
		float p = texelFetch(scr, fi, 0).z;
		// (read smoothly at the cell's middle: on a half-size flow grid that is the mean of the four dye cells it covers)
		vec4 d = texture(dye_tex, UV);
		vec4 w = texture(tint_tex, UV);
		float ws = w.x + w.y + w.z + w.w;
		w = ws > 0.001 ? w / ws : onehot(float(active_slot));
		v.y += (-dot(w, buoy4) * d.x + dot(w, weight4) * d.z) * dt;
		// the jet leaves the nozzle smooth and breaks up further out
		float calm = mode == 0 ? clamp(length(cell - muzzle) * cell_px / 160.0, 0.25, 1.0) : 1.0;
		v += curl_noise(cell * cell_px, t) * dot(w, noise4) * calm * clamp(d.x * 1.5, 0.0, 1.0) * dt;
		float wc = W(fi);
		float gx = 0.5 * (abs(W(fi + ivec2(1, 0))) - abs(W(fi - ivec2(1, 0))));
		float gy = 0.5 * (abs(W(fi + ivec2(0, 1))) - abs(W(fi - ivec2(0, 1))));
		float gl = length(vec2(gx, gy)) + 1e-5;
		v += dot(w, vort4) * calm * 0.5 * half_vort * vec2(gy / gl * wc, -gx / gl * wc) * (dt * 60.0);
		v *= exp(-dot(w, drag4) * dt);
		float sol = texelFetch(mask_tex, ci, 0).r;
		v *= pow(0.12, sol * dt * 60.0);
		// the nozzle and the tongues' lanes. On a half-size flow grid a flow cell covers four dye cells and a
		// lane can be thinner than that, so each of the four is asked and the push is shared by how many are in
		int subs = fs > 1.5 ? 4 : 1;
		for (int q = 0; q < subs; q++) {
			vec2 sc = subs == 1 ? cell : cell + vec2(float(q % 2) - 0.5, float(q / 2) - 0.5);
			vec2 dir;
			bool core;
			bool air_only;
			int k = jet_at(sc, dir, core, air_only);
			if (k >= 0) {
				float share = 1.0 / float(subs - q);          // (so four hits end at the plain mean, in any order)
				if (air_only && tongues > 1) {
					// a tongue's lane past the nozzle: steer the air along it, softly (v0.6.9)
					float s = length(dir);
					if (s > 0.001) {
						v = mix(v, dir / s * pick4(stripe_speed, k) * puff, steer_mix * s);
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
